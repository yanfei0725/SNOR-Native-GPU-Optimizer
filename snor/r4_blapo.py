"""SGAO-R4 / BLAPO — block-adaptive calibrated reference implementation.

This file now carries the full revised algorithm spec:
  states S_b = {v_opt, v_raw, d_opt, d_raw, T_b, telemetry}
  dual EMA: v_opt from clipped q, v_raw from raw q
  exact dynamic-beta bias correction d_t = beta*d_{t-1} + (1-beta)
  historical robust clip with rate-limited threshold recovery
  group-level hyper-parameters (c_g, kappa, beta_o/r, rho, delta_rate, ...)
  chunked/tree FP32 reduction, device finite gate, fused R_update telemetry

The native HIP kernel must mirror this state layout; see
`snor/SNOR_R4_IMPLEMENTATION_SPEC.md`. This Python reference is for correctness
and ablation only. Performance conclusions require end-to-end A/B.
"""
from __future__ import annotations

import math
from typing import Dict, Iterable, List, Optional, Sequence

import torch
from torch.optim import Optimizer


def _env_flag(name: str, default: bool = False) -> bool:
    import os
    return os.environ.get(name, "1" if default else "0").strip().lower() not in {
        "0", "false", "no", "off"
    }


def _classify_group_name(name: str, shape: torch.Size) -> str:
    n = name.lower()
    if "embed" in n or "token_emb" in n:
        return "embedding"
    if "norm" in n or "bias" in n or len(shape) <= 1:
        return "norm"
    if "out_proj" in n or "out_head" in n or "head" in n:
        return "output"
    if "attn" in n or "qkv" in n or "proj" in n and len(shape) >= 2:
        return "attention"
    if "ffn" in n or "mlp" in n or "scob" in n or "sxpl" in n:
        return "ffn"
    return "generic"


def build_blapo_groups(model, aux_params: Sequence[torch.nn.Parameter] = (),
                       defaults: Optional[dict] = None) -> List[dict]:
    """Static, shape/name-aware parameter groups for heterogeneous blocks.

    The groups are fixed at construction; no per-step repartitioning.
    """
    buckets: Dict[str, List[torch.nn.Parameter]] = {}
    param_names: Dict[int, str] = {}   # for SRUA gate classification (sub-ULP fix)
    for name, p in model.named_parameters():
        if not p.requires_grad:
            continue
        param_names[id(p)] = name
        buckets.setdefault(_classify_group_name(name, p.shape), []).append(p)
    if aux_params:
        buckets.setdefault("aux", []).extend(list(aux_params))
    out = []
    for name in ("embedding", "attention", "output", "ffn", "norm", "aux", "generic"):
        ps = buckets.get(name)
        if not ps:
            continue
        cfg = dict(defaults or {})
        # Heterogeneous calibration: no single global threshold for all groups.
        if name == "embedding":
            cfg.update(block_min=max(4096, cfg.get("block_min", 1024)),
                       c_g=max(1.2, cfg.get("c_g", 1.2) * 1.2),
                       tau_s=0.5, tau_h=2.0)
        elif name == "norm":
            cfg.update(block_min=max(1024, cfg.get("block_min", 1024)),
                       kappa=cfg.get("kappa", 0.05) * 2.0,
                       beta_o=0.95, beta_r=0.9)
        elif name == "attention":
            cfg.update(rho=cfg.get("rho", 1.0), tau_s=0.2, tau_h=1.5)
        elif name == "ffn":
            cfg.update(block_min=max(2048, cfg.get("block_min", 1024)),
                       chunk_size=max(4096, cfg.get("chunk_size", 4096)))
        cfg["group_name"] = name
        cfg["params"] = ps
        cfg["_param_names"] = param_names   # shared map; BLAPO pops it into SRUAManager
        out.append(cfg)
    return out


class BLAPO(Optimizer):
    """Block-local adaptive preconditioned optimizer (calibrated R4)."""

    def __init__(
        self,
        params: Iterable,
        lr: float = 1e-3,
        beta: float = 0.95,
        beta_o: Optional[float] = None,
        beta_r: Optional[float] = None,
        eps: float = 1e-8,
        eps_w: float = 1e-8,
        eps_c: float = 1e-8,
        d_safe: float = 1e-8,
        weight_decay: float = 0.0,
        rho: float = 1.0,
        cap_max: float = 1.0,
        block_min: int = 1024,
        block_ratio: float = 1.0,
        chunk_size: int = 4096,
        c_g: float = 1.2,
        c_r: float = 1.0,
        delta_rate: float = 0.05,
        threshold_max: float = 1.0e3,
        tau_s: float = 0.2,
        tau_h: float = 1.5,
        t_min: float = 1e-3,  # 2026-12-21 默认提升: 打破 v_opt=0 时 T 冷启动死锁(大/小参数都受影响)
        kappa: float = 0.05,
        beta_min: float = 1e-4,
        beta_max: float = 0.9999,
        smooth_k: float = 3.0,
        exp_weight_decay: bool = False,
        use_trust_ratio: bool = False,
        adaptive_beta: bool = False,
        hybrid_rank1: bool = False,
        beta_schedule: bool = False,
        relative_eps: bool = False,
        lion_branches: bool = False,
        smooth_bound: bool = False,
        host_progress: bool = True,
        # ---- 零初值绝对步长模式（2026-12-18，默认关保证 parity）----
        # BLAPO trust cap rho*max(rw, kappa*r_group)，rw=sqrt(mean(w²))。
        # 零初始化参数 w≈0 → cap≈rho*sqrt(eps_w) → c≈0 → 学不动（实测 20 步
        # ||w||=2e-4 vs AdamW 0.99）。开启后对 rw<zero_init_rms 的块把 cap 换成
        # 绝对步长 sqrt(m_u)*zero_init_abs_lr（与 ||w|| 解耦）；非零块逐位不变。
        zero_init_abs_step: bool = False,
        zero_init_rms: float = 1e-3,
        zero_init_abs_lr: float = 1.0,
        # ---- trust cap 绝对下限（2026-12-21，默认 0 保证 parity）----
        # 小参数/新参数 w≈0 -> rw≈0 -> delta_cap=rho*max(rw,kappa*rg)≈0
        # -> c≈0 -> 步长被自身 RMS 锁死。给 delta_cap 一个绝对下限，让小参数
        # 能起步；大参数 rw 远大于下限时 max 不变，逐位等价。
        min_delta_cap: float = 0.01,  # 2026-12-21 默认启用: 小参数(rw<0.01)trust cap 下限, 大参数parity不变
    ):
        if lr < 0 or not 0.0 < beta < 1.0:
            raise ValueError("BLAPO requires lr>=0 and 0<beta<1")
        if c_g <= 1.0:
            raise ValueError("BLAPO requires c_g > 1 to avoid stale-threshold lock")
        bo = float(beta if beta_o is None else beta_o)
        br = float(beta if beta_r is None else beta_r)
        defaults = dict(
            lr=lr, beta=beta, beta_o=bo, beta_r=br, eps=eps, eps_w=eps_w,
            eps_c=eps_c, d_safe=d_safe, weight_decay=weight_decay, rho=rho,
            cap_max=cap_max, block_min=int(block_min),
            block_ratio=float(block_ratio), chunk_size=int(chunk_size),
            c_g=float(c_g), c_r=float(c_r), delta_rate=float(delta_rate),
            threshold_max=float(threshold_max), tau_s=float(tau_s),
            tau_h=float(tau_h), t_min=float(t_min), kappa=float(kappa),
            beta_min=float(beta_min), beta_max=float(beta_max),
            smooth_k=float(smooth_k), exp_weight_decay=bool(exp_weight_decay),
            use_trust_ratio=bool(use_trust_ratio), adaptive_beta=bool(adaptive_beta),
            hybrid_rank1=bool(hybrid_rank1), beta_schedule=bool(beta_schedule),
            relative_eps=bool(relative_eps), lion_branches=bool(lion_branches),
            smooth_bound=bool(smooth_bound), host_progress=bool(host_progress),
            group_name="generic",
            zero_init_abs_step=bool(zero_init_abs_step),
            zero_init_rms=float(zero_init_rms),
            zero_init_abs_lr=float(zero_init_abs_lr),
            min_delta_cap=float(min_delta_cap),
        )
        super().__init__(params, defaults)
        # ---- SRUA: selective residual update accumulator (bf16 sub-ULP fix) ----
        # 2026-12-19: SRUA 接线在 12-17 重构中丢失（只在 broken_refactor .bak 保留）。
        # 恢复最小接线：gate 用 FP32 残差累积写回，避免亚 ULP 更新被 bf16 舍入吞掉。
        # 无 _param_names 时 SRUA 静默关闭（向后兼容旧调用）。
        try:
            from .srua import SRUAManager
        except ImportError:
            from srua import SRUAManager
        self._srua = SRUAManager()
        self._srua_ids: set = set()
        _names = {}
        for g in self.param_groups:
            _names.update(g.get("_param_names", {}))
        if self._srua.enabled and _names:
            named = [( _names[id(p)], p) for g in self.param_groups for p in g["params"]
                     if id(p) in _names]
            self._srua.register(named)
            self._srua_ids = set(self._srua.residuals.keys())
            if self._srua_ids:
                print(f"[srua] enabled: {len(self._srua_ids)} params, "
                      f"{self._srua.summary()['residual_bytes']} B residual", flush=True)
        self.applied_steps = 0
        self.n_skipped = 0
        self.wd_clamps = 0
        self.last_update_ratio: Dict[int, object] = {}
        self.adaptive_beta = _env_flag("SNOR_R4_ADAPTIVE_BETA", adaptive_beta)
        self.hybrid_rank1 = _env_flag("SNOR_R4_HYBRID", hybrid_rank1)
        self.beta_schedule = _env_flag("SNOR_R4_BETA_SCHED", beta_schedule)
        self.relative_eps = _env_flag("SNOR_R4_REL_EPS", relative_eps)
        self.lion_branches = _env_flag("SNOR_R4_LION_BRANCH", lion_branches)
        self.smooth_bound = _env_flag("SNOR_R4_SMOOTH_BOUND", smooth_bound)
        self._native_plan = None
        # Cold-start elimination: build the full static plan at construction,
        # NOT lazily inside the first step. Descriptors, state buffers, group
        # d, hyper table and launch grid are all fixed here. Params' data_ptr
        # is stable; only grad pointers are refreshed per step.
        self._eager_init_native()

    def _native_eligible(self) -> bool:
        """Native path eligibility: DLL present + no exotic candidate flags."""
        if not _env_flag("SNOR_R4_NATIVE", True):
            return False
        exotic = (self.adaptive_beta or self.hybrid_rank1 or self.beta_schedule
                  or self.relative_eps or self.lion_branches or self.smooth_bound
                  or any(bool(g.get("exp_weight_decay")) for g in self.param_groups))
        if exotic:
            return False
        try:
            from .blapo_native import native_available
        except ImportError:
            from blapo_native import native_available
        return native_available()

    def _eager_init_native(self):
        """Pre-build plan + load DLL at construction time (cold-start off step)."""
        if not self._native_eligible():
            return
        try:
            from .blapo_native import NativeBlapoPlan, _get_ext
        except ImportError:
            from blapo_native import NativeBlapoPlan, _get_ext
        t0 = __import__("time").perf_counter()
        self._native_plan = NativeBlapoPlan(self)
        try:
            from .blapo_native import warmup_native
        except ImportError:
            from blapo_native import warmup_native
        ext = _get_ext()  # DLL load + version check + worker config now
        self._native_plan.small_supported = ext.has_small
        forced_small = __import__("os").environ.get("SNOR_R4_PATH", "auto").strip().lower() == "small"
        if self._native_plan.path == "small" and not ext.has_small:
            if forced_small:
                raise RuntimeError(
                    "[blapo-native] SNOR_R4_PATH=small requires a v4 DLL with "
                    "snor_blapo_step_s; refusing silent fallback.")
            self._native_plan.path = "large"  # v3 DLL auto-fallback
        warmup_native()  # isolated dummy-kernel warmup (clocks/driver/caches)
        dt = (__import__("time").perf_counter() - t0) * 1000.0
        print(f"[blapo-native] eager plan ready: blocks={self._native_plan.total_blocks} "
              f"groups={self._native_plan.G} path={self._native_plan.active_path} "
              f"buffers_resident=1 warmup=1 init={dt:.1f}ms",
              flush=True)

    @staticmethod
    def _block_count(p: torch.Tensor, block_min: int, ratio: float) -> int:
        n = p.numel()
        if p.dim() >= 2:
            m, r = p.shape[-2], p.shape[-1]
            k = max(block_min, int(math.ceil(ratio * (m * r) / max(1, m + r))))
        else:
            k = max(block_min, n)
        return int(k)

    def enabled_report(self) -> dict:
        return dict(
            state="BlockState32(v_opt,v_raw,d_opt,d_raw,T,telemetry)",
            bias_correction="scalar_recurrence_d_opt/d_raw",
            calibration="dual_stats_plus_rate_limited_threshold",
            weight_decay="exp_a_t" if any(g["exp_weight_decay"] for g in self.param_groups)
            else "decoupled_a_t",
            reduction="chunked_tree_reduce",
            finite_gate="device_resident_F_t",
            groups=[g.get("group_name", "generic") for g in self.param_groups],
            adaptive_beta=self.adaptive_beta, hybrid_rank1=self.hybrid_rank1,
            beta_schedule=self.beta_schedule, relative_eps=self.relative_eps,
            lion_branches=self.lion_branches, smooth_bound=self.smooth_bound,
            applied_steps=self.applied_steps, n_skipped=self.n_skipped,
            wd_clamps=self.wd_clamps,
        )

    @staticmethod
    def _tree_reduce_sq(x: torch.Tensor, counts: torch.Tensor,
                        block_size: int, chunk_size: int) -> torch.Tensor:
        nblocks = counts.numel()
        sub = max(256, min(int(chunk_size), int(block_size)))
        kpad = ((int(block_size) + sub - 1) // sub) * sub
        # Always normalise length to nblocks * kpad. Callers may pass either a
        # raw per-parameter tensor (length n) or an already block-padded one;
        # padding with zeros is safe for both square- and count-reductions.
        target = nblocks * kpad
        if x.numel() != target:
            x = torch.nn.functional.pad(x.reshape(-1), (0, max(0, target - x.numel())))
        sums = x.reshape(nblocks, kpad // sub, sub).square().sum(dim=-1).sum(dim=-1)
        return sums / counts.clamp_min(1).to(sums.dtype)

    @staticmethod
    def _sat_reduce(x: torch.Tensor, counts: torch.Tensor,
                    block_size: int, chunk_size: int) -> torch.Tensor:
        """Block saturation ratio mean(|g| > T), same chunked hierarchy."""
        nblocks = counts.numel()
        sub = max(256, min(int(chunk_size), int(block_size)))
        kpad = ((int(block_size) + sub - 1) // sub) * sub
        target = nblocks * kpad
        if x.numel() != target:
            x = torch.nn.functional.pad(x.reshape(-1), (0, max(0, target - x.numel())))
        sums = x.reshape(nblocks, kpad // sub, sub).sum(dim=-1).sum(dim=-1)
        return sums / counts.clamp_min(1).to(sums.dtype)

    @torch.no_grad()
    def _srua_step(self):
        """SRUA gate: 算 BLAPO delta(FP32) -> FP32残差写回，规避 bf16 亚 ULP 冻结。
        单次张量归约 r_group（每组1次同步，非每 gate 一次）。"""
        try:
            from .srua import srua_scalar_delta, srua_update_scalar_gates
        except ImportError:
            from srua import srua_scalar_delta, srua_update_scalar_gates
        for group in self.param_groups:
            gated = [p for p in group["params"]
                     if id(p) in self._srua_ids and p.grad is not None]
            if not gated:
                continue
            flat = torch.cat([p.detach().float().reshape(-1) for p in gated])
            r_group = (float(flat.square().sum()) / max(flat.numel(), 1)) ** 0.5
            scalars = [p for p in gated if p.numel() <= 4]
            if scalars:
                srua_update_scalar_gates(scalars, group, self.state,
                                         self._srua.residuals, r_group,
                                         self.applied_steps)
                for p in scalars:
                    self.last_update_ratio[id(p)] = torch.ones((), device=p.device)
            for p in [q for q in gated if q.numel() > 4]:
                delta = srua_scalar_delta(p, group, self.state[p],
                                          r_group, self.applied_steps)
                self._srua.apply_delta(p, delta)
                self.last_update_ratio[id(p)] = torch.ones((), device=p.device)

    @torch.no_grad()
    def step(self, closure=None):
        loss = None
        if closure is not None:
            with torch.enable_grad():
                loss = closure()

        # ---- native HIP path: Python is glue only ----
        # Plan is pre-built at __init__ (cold-start elimination); no allocation,
        # descriptor build, DLL load or state init happens inside step().
        # SNOR_R4_NATIVE=0 still forces the Python reference even with a
        # prebuilt plan (needed for parity/ablation).
        if self._native_plan is not None and _env_flag("SNOR_R4_NATIVE", True):
            try:
                from .blapo_native import _get_ext
            except ImportError:
                from blapo_native import _get_ext
            # SRUA gates are excluded from the native plan entries; run their
            # FP32 residual writeback in Python first (few hundred scalars).
            if self._srua_ids:
                self._srua_step()
            self._native_plan.step(_get_ext())
            self.applied_steps += 1
            return loss

        step_valid = None
        invalid_count = None

        # SRUA gate 先写回（FP32 残差），后续 Python 参考路径跳过这些参数避免重复更新。
        if self._srua_ids:
            self._srua_step()

        for group in self.param_groups:
            lr = float(group["lr"])
            beta_o0 = float(group["beta_o"])
            beta_r0 = float(group["beta_r"])
            eps = float(group["eps"])
            eps_w = float(group["eps_w"])
            eps_c = float(group["eps_c"])
            d_safe = float(group["d_safe"])
            wd = float(group["weight_decay"])
            rho = float(group["rho"])
            cap_max = float(group["cap_max"])
            K = int(group["block_min"])
            ratio = float(group["block_ratio"])
            chunk_size = int(group["chunk_size"])
            c_g = float(group["c_g"])
            c_r = float(group["c_r"])
            delta_rate = float(group["delta_rate"])
            threshold_max = float(group["threshold_max"])
            tau_s = float(group["tau_s"])
            tau_h = float(group["tau_h"])
            t_min = float(group["t_min"])
            kappa = float(group["kappa"])
            beta_min = float(group["beta_min"])
            beta_max = float(group["beta_max"])
            smooth_k = float(group["smooth_k"])

            if bool(group["exp_weight_decay"]):
                a_g = math.exp(-lr * wd)
            else:
                a_g = 1.0 - lr * wd
            if not (0.0 <= a_g <= 1.0):
                a_g = min(1.0, max(0.0, a_g))
                self.wd_clamps += 1

            if self.beta_schedule:
                sched = 1.0 - 0.1 / ((float(self.applied_steps + 1) + 10.0) ** 0.3)
                beta_o0 = min(beta_max, max(beta_min, sched))
                beta_r0 = min(beta_max, max(beta_min, sched * 0.95))

            ss = None
            cnt = 0
            for p in group["params"]:
                if p.grad is None or not p.requires_grad or id(p) in self._srua_ids:
                    continue
                w = p.detach().float().reshape(-1)
                s = w.square().sum()
                ss = s if ss is None else ss + s
                cnt += w.numel()
            r_group = torch.sqrt(ss / max(cnt, 1) + eps_w) if ss is not None \
                else torch.sqrt(torch.tensor(eps_w, device=self._default_device()))

            for p in group["params"]:
                if p.grad is None or not p.requires_grad or id(p) in self._srua_ids:
                    continue
                gf = p.grad.float().reshape(-1)
                wf = p.detach().float().reshape(-1)
                n = gf.numel()
                k = self._block_count(p, K, ratio)
                nblocks = (n + k - 1) // k
                valid = torch.isfinite(gf).all() & torch.isfinite(wf).all()
                if step_valid is None:
                    step_valid = valid
                    invalid_count = torch.zeros((), dtype=torch.int32, device=p.device)
                else:
                    step_valid = step_valid & valid.to(step_valid.device)
                invalid_count = invalid_count + (~valid).to(torch.int32)

                st = self.state[p]
                v_opt = st.get("v_opt")
                if v_opt is None or v_opt.numel() != nblocks:
                    z = torch.zeros(nblocks, dtype=torch.float32, device=p.device)
                    st.update(v_opt=z.clone(), v_raw=z.clone(), d_opt=z.clone(),
                              d_raw=z.clone(), T=z.clone() + t_min,
                              update_rms=z.clone(), raw_energy=z.clone(),
                              flags=z.clone())
                v_opt, v_raw = st["v_opt"], st["v_raw"]
                d_opt, d_raw, T_prev = st["d_opt"], st["d_raw"], st["T"]

                counts = (torch.arange(nblocks, device=p.device) * k)
                counts = (n - counts).clamp(min=0, max=k)
                idx = torch.arange(n, device=p.device) // k

                vhat_opt_prev = v_opt / d_opt.clamp_min(d_safe)
                vhat_raw_prev = v_raw / d_raw.clamp_min(d_safe)
                T_init = torch.maximum(
                    torch.full_like(T_prev, t_min), kappa * r_group.to(T_prev.device)
                )
                T_base = c_g * torch.sqrt(vhat_opt_prev + eps)
                T_target = torch.maximum(
                    torch.maximum(T_base, c_r * torch.sqrt(vhat_raw_prev + eps)),
                    T_init,
                ).clamp(max=threshold_max)
                T = torch.where(
                    T_target > T_prev,
                    torch.minimum(T_target, T_prev * (1.0 + delta_rate)),
                    torch.maximum(T_target, T_prev * (1.0 - delta_rate)),
                ).clamp(min=t_min, max=threshold_max)

                gc = gf.clamp(min=-T[idx], max=T[idx])
                pad = nblocks * k - n
                gcp = torch.nn.functional.pad(gc, (0, pad)) if pad else gc
                rawp = torch.nn.functional.pad(gf, (0, pad)) if pad else gf
                wp = torch.nn.functional.pad(wf, (0, pad)) if pad else wf
                q_clip = self._tree_reduce_sq(gcp, counts, k, chunk_size)
                q_raw = self._tree_reduce_sq(rawp, counts, k, chunk_size)
                rw2 = self._tree_reduce_sq(wp, counts, k, chunk_size)
                sat = self._sat_reduce(
                    (gf.abs() > T[idx]).to(torch.float32), counts, k, chunk_size)

                if self.adaptive_beta:
                    rb = (q_clip.clamp_min(eps) / v_opt.clamp_min(eps)).log().abs()
                    bo = (beta_o0 - beta_min) * torch.exp(-2.0 * rb) + beta_min
                    br = (beta_r0 - beta_min) * torch.exp(-2.0 * rb) + beta_min
                else:
                    bo = torch.full_like(q_clip, beta_o0)
                    br = torch.full_like(q_raw, beta_r0)
                bo, br = bo.clamp(beta_min, beta_max), br.clamp(beta_min, beta_max)

                v_opt_n = v_opt * bo + q_clip * (1.0 - bo)
                v_raw_n = v_raw * br + q_raw * (1.0 - br)
                d_opt_n = d_opt * bo + (1.0 - bo)
                d_raw_n = d_raw * br + (1.0 - br)
                v_opt = torch.where(valid, v_opt_n, v_opt)
                v_raw = torch.where(valid, v_raw_n, v_raw)
                d_opt = torch.where(valid, d_opt_n, d_opt)
                d_raw = torch.where(valid, d_raw_n, d_raw)
                T = torch.where(valid, T, T_prev)
                st.update(v_opt=v_opt, v_raw=v_raw, d_opt=d_opt, d_raw=d_raw, T=T)

                vhat_opt = v_opt / d_opt.clamp_min(d_safe)
                denom = vhat_opt + eps
                if self.relative_eps:
                    denom = denom + 0.01 * denom
                if self.hybrid_rank1:
                    lam = (q_clip / (q_clip + denom + eps)).clamp(max=0.25)
                    denom = (1.0 - lam) * denom + lam * q_clip

                m_u = q_clip / (denom + eps_c)
                rw = torch.sqrt(rw2 + eps_w)
                delta_cap = rho * torch.maximum(rw, kappa * r_group.to(rw.device))
                # ---- trust cap 绝对下限（2026-12-21，默认 0 逐位等价）----
                # 与 native slot 26 保持一致；小参数 rw≈0 时给 cap 兜底。
                _mincap = float(group.get("min_delta_cap", 0.0))
                if _mincap > 0.0:
                    delta_cap = torch.maximum(delta_cap, torch.full_like(delta_cap, _mincap))
                # ---- 零初值绝对步长（默认关，逐位等价）----
                if bool(group.get("zero_init_abs_step", False)):
                    _zthr = float(group.get("zero_init_rms", 1e-3))
                    _zfac = float(group.get("zero_init_abs_lr", 1.0))
                    _is_zero = rw < _zthr
                    _abs_cap = _zfac * torch.sqrt(m_u.clamp_min(0.0))
                    delta_cap = torch.where(_is_zero, _abs_cap, delta_cap)
                c = torch.where(
                    m_u <= delta_cap * delta_cap,
                    torch.ones_like(m_u),
                    delta_cap * torch.rsqrt(m_u + eps_c),
                ).clamp(max=cap_max)
                if bool(group["use_trust_ratio"]):
                    c = (delta_cap * torch.rsqrt(m_u + eps_c)).clamp(max=cap_max)

                h = (v_raw + eps) / (v_opt + eps)
                alert = ((sat > tau_s) & (h > tau_h)).to(torch.float32)
                alpha = float(st.get("branch_alpha", 1.0)) if self.lion_branches else 1.0
                c = c * alpha * (1.0 - 0.5 * alert)

                inv = torch.rsqrt(denom + eps)
                u = gc * inv[idx]
                if self.smooth_bound:
                    tau = smooth_k * torch.sqrt(m_u)[idx] + eps
                    u = u / torch.sqrt(1.0 + (u / tau).square())
                up = torch.addcmul(wf * a_g, u, c[idx], value=-lr)
                new = torch.where(valid, up, wf)
                p.copy_(new.reshape_as(p))

                # Telemetry: no separate full-size Delta tensor is retained.
                upd_rms = torch.sqrt(
                    self._tree_reduce_sq(new - wf, counts, k, chunk_size) /
                    (self._tree_reduce_sq(wf, counts, k, chunk_size) + eps_w)
                )
                st["update_rms"] = torch.where(valid, upd_rms, st["update_rms"])
                st["raw_energy"] = torch.where(valid, q_raw, st["raw_energy"])
                st["flags"] = torch.where(valid, alert, st["flags"])
                self.last_update_ratio[id(p)] = c

        if bool(group.get("host_progress", True)) and step_valid is not None:
            if bool(step_valid):
                self.applied_steps += 1
            self.n_skipped += int(invalid_count.to("cpu").item())
        return loss

    def _default_device(self):
        for g in self.param_groups:
            for p in g["params"]:
                return p.device
        return torch.device("cpu")
