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

from .transaction import (
    Ledger, FiniteSignals, scan, scan_mode_from_env, participating_tensors,
)
from .address import (
    block_count as _shared_block_count, logical_blocks as _shared_logical_blocks,
    audit as _shared_address_audit, assert_backends_agree as _shared_backend_agree,
)


def cx_lambda(q_clip, denom, eps, ramp: float, lambda_max: float):
    """BLAPO-CX QAP 连续切换系数 lambda_b.

        lambda = min(lambda_max, r_t * q_c / (q_c + D + eps))

    ramp==0 或 lambda_max==0 时严格返回 0，保证初始更新逐位等价旧 BLAPO。
    """
    if lambda_max <= 0.0 or ramp <= 0.0:
        return torch.zeros_like(denom)
    ratio = q_clip / (q_clip + denom + eps)
    return (ramp * ratio).clamp(max=lambda_max)


def cx_preconditioner(q_clip, denom, eps, ramp: float, lambda_max: float):
    """DEPRECATED (mathematical no-op in the trust-active branch).

    Old D* = D + lambda*(q_c - D).  In the trust branch the effective step is
    c*inv = Delta / sqrt(q_c + eps_c*D): denom is cancelled and only survives
    inside eps_c*D (~1e-8), below float32 ULP.  Kept for checkpoint/API
    compatibility; NOT used by step() any more.  See docs/BLAPO_CX_FIX.md.
    """
    lam = cx_lambda(q_clip, denom, eps, ramp, lambda_max)
    if isinstance(lam, torch.Tensor) and bool((lam == 0).all()):
        return denom
    return denom + lam * (q_clip - denom)


def cx_step_energy(q_clip, denom, eps, ramp: float, lambda_max: float):
    """Repaired QAP (dual form): q_step = q_c + lambda*(D - q_c).

    The QAP blend must act on the DOMINANT term of the effective step.
    Since c*inv = Delta / sqrt(q_c + eps_c*D) (denom cancels), q_c -- not
    denom -- controls the step.  Blending q_c toward the historical EMA D
    therefore makes lambda effective in BOTH trust branches, while keeping
    the same history/current convex-combination semantics.

    Only the STEP-SIZE energy is changed; the EMA state v_opt/v_raw still
    consumes the original q_c, so history meaning is untouched.
    lambda=0 or ramp=0 -> q_step == q_c bit-exactly (hot-start equivalence).
    q_step > 0 for q_c>0, D>0, 0<=lambda<=1 (verified over 1e-8..1e8).
    """
    lam = cx_lambda(q_clip, denom, eps, ramp, lambda_max)
    if isinstance(lam, torch.Tensor) and bool((lam == 0).all()):
        return q_clip
    return q_clip + lam * (denom - q_clip)


def cx_step_gain(q_clip, q_step, lo: float = 0.8, hi: float = 1.25):
    """Multiplier applied to inv so CX is effective in BOTH trust branches.

        gain = clamp(sqrt(q_c / q_step), lo, hi)

    q_step = q_c + lambda*(D - q_c).  When D >> q_c (gradient collapses while
    the EMA lags, or d_safe dominates), q_step/q_c is unbounded above and the
    raw sqrt(q_c/q_step) tends to 0 -- an unbounded step shrink, which is NOT
    "bounded gain".  The upper side is naturally bounded: q_step >= (1-lambda)q_c
    for D>=0, so gain <= 1/sqrt(1-lambda) = 1.1547 at lambda=0.25.  The lower
    side is clamped explicitly to lo=0.8 (= 1/(1+lambda_max)); hi=1.25 matches
    the upper bound with margin.

    lambda=0 -> q_step==q_c -> gain==1 EXACTLY (sqrt(1)=1, clamp keeps 1).
    Applied to inv, the step c*inv*gc changes in BOTH the c=1 (limit) branch and
    the active branch; applying it only to c (via m_u) fails in the active
    branch.  EMA state keeps the original q_c.  See docs/BLAPO_CX_FIX.md.
    """
    if q_step is q_clip:
        return torch.ones_like(q_clip)
    raw = torch.sqrt(q_clip / q_step)
    return raw.clamp(min=lo, max=hi)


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
    for name, p in model.named_parameters():
        if not p.requires_grad:
            continue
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
        t_min: float = 1e-8,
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
        param_names: Optional[Dict[int, str]] = None,
        # ---- BLAPO-CX (Continuation eXtension) ----
        cx_enabled: bool = True,
        cx_lambda_max: float = 0.0,
        cx_ramp: int = 512,
        # ---- SVO-X view layer (default on; SNOR_SVO=0 rolls back) ----
        svo_enabled: bool = True,
    ):
        self._param_names = dict(param_names or {})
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
        )
        super().__init__(params, defaults)
        # ---- SRUA: selective residual update accumulator (precision fix) ----
        # param_names: optional {id(param): name} supplied by make_optimizer.
        # Without names we cannot classify gates, so SRUA stays off (safe).
        try:
            from .srua import SRUAManager
        except ImportError:
            from srua import SRUAManager
        self._srua = SRUAManager()
        self._srua_ids = set()
        if self._srua.enabled and getattr(self, "_param_names", None):
            named = [(self._param_names[id(p)], p)
                     for g in self.param_groups for p in g["params"]
                     if id(p) in self._param_names]
            self._srua.register(named)
            self._srua_ids = set(self._srua.residuals.keys())
            if self._srua_ids:
                print(f"[srua] enabled: {len(self._srua_ids)} params, "
                      f"{self._srua.summary()['residual_bytes']} B residual", flush=True)
        # ---- R1: single counter block under the transaction gate ----
        # applied_steps/n_skipped are exposed as properties backed by the ledger
        # so every existing reader (native_state_dict, SRUA, tests) keeps working.
        self._ledger = Ledger()
        self.aborted_steps = 0  # legacy mirror; ledger is authoritative
        self.last_gate: Optional[FiniteSignals] = None
        self._txn_global = _env_flag("SNOR_GLOBAL_FINITE", False)
        self._txn_scan = scan_mode_from_env()
        # ---- BLAPO-CX: per-group migration age, 0 => strict BLAPO equivalence ----
        self.cx_enabled = bool(cx_enabled) and _env_flag("SNOR_CX", True)
        self.cx_lambda_max = float(cx_lambda_max)
        if not (0.0 <= self.cx_lambda_max <= 0.25):
            raise ValueError("cx_lambda_max must be in [0, 0.25]")
        self.cx_ramp = max(1, int(cx_ramp))
        self.cx_age = [0 for _ in self.param_groups]  # int per group; persisted
        self.cx_version = 1
        self.wd_clamps = 0
        self.last_update_ratio: Dict[int, object] = {}
        self.adaptive_beta = _env_flag("SNOR_R4_ADAPTIVE_BETA", adaptive_beta)
        self.hybrid_rank1 = _env_flag("SNOR_R4_HYBRID", hybrid_rank1)
        self.beta_schedule = _env_flag("SNOR_R4_BETA_SCHED", beta_schedule)
        self.relative_eps = _env_flag("SNOR_R4_REL_EPS", relative_eps)
        self.lion_branches = _env_flag("SNOR_R4_LION_BRANCH", lion_branches)
        self.smooth_bound = _env_flag("SNOR_R4_SMOOTH_BOUND", smooth_bound)
        self._native_plan = None
        # ---- SVO-X: execution policy (default on, one env var rolls back) ----
        # This is a *view* layer: svo_enabled=True routes the reference path's
        # per-block commit through snor.svo.transition, which is mathematically
        # identical to the inline torch.where(valid, ...) it replaces.  Set
        # SNOR_SVO=0 to restore the exact pre-SVO code path.  No new state and
        # no extra gradient scan is introduced.
        try:
            from .svo.policy import resolve_policy
        except ImportError:
            from svo.policy import resolve_policy
        self.svo_enabled = _env_flag("SNOR_SVO", bool(svo_enabled))
        self._svo_policy = resolve_policy(
            cx_lambda_max=self.cx_lambda_max,
            native_plan=False,
            svo_enabled=self.svo_enabled,
        )
        self._svo_last = None  # last BlockTransition (diagnostic only)
        # Cold-start elimination: build the full static plan at construction,
        # NOT lazily inside the first step. Descriptors, state buffers, group
        # d, hyper table and launch grid are all fixed here. Params' data_ptr
        # is stable; only grad pointers are refreshed per step.
        self._eager_init_native()

    # ---- R1: counters are part of the committed state --------------------
    @property
    def applied_steps(self) -> int:
        return self._ledger.applied_steps

    @applied_steps.setter
    def applied_steps(self, v: int) -> None:
        self._ledger.applied_steps = int(v)

    @property
    def n_skipped(self) -> int:
        return self._ledger.n_skipped

    @n_skipped.setter
    def n_skipped(self, v: int) -> None:
        self._ledger.n_skipped = int(v)

    def _cx_signature(self) -> dict:
        """BLAPO-CX 块签名：热启动前必须完全匹配，禁止静默错位恢复。"""
        params = []
        for gid, group in enumerate(self.param_groups):
            for p in group["params"]:
                params.append((
                    gid, tuple(int(x) for x in p.shape), str(p.dtype),
                    bool(p.requires_grad),
                ))
        # SRUA identity by stable name (id(p) is not stable across processes).
        srua_names = sorted(
            self._param_names.get(pid, str(pid)) for pid in self._srua_ids)
        return dict(
            params=params,
            groups=[g.get("group_name", i) for i, g in enumerate(self.param_groups)],
            srua=srua_names,
            # INE layout: block count from the plan when present; on the Python
            # reference path derive it from the shared address model.
            ine_layout=(int(self._native_plan.total_blocks)
                        if self._native_plan is not None
                        else self.address_audit()["blocks"]),
            double_buffer=bool(self._native_plan is not None),
        )

    def _bump_cx_age(self):
        """Only a committed step advances the migration counter (R1-compatible)."""
        if not self.cx_enabled:
            return
        self.cx_age = [a + 1 for a in self.cx_age]

    def cx_ramp_of(self, gid: int) -> float:
        return min(1.0, self.cx_age[gid] / self.cx_ramp)

    def _load_cx_state(self, cx_sd: dict):
        """BLAPO-CX 热启动：严格校验签名后继承 cx_age/配置。

        旧 BLAPO checkpoint 没有 `_cx` 键 -> cx_age 保持 0，第一步严格等价。
        任何签名/版本不匹配都显式报错，禁止静默错位恢复。
        """
        ver = int(cx_sd.get("version", 0))
        if ver != self.cx_version:
            raise RuntimeError(
                f"[blapo-cx] 公式版本不匹配: ckpt={ver} current={self.cx_version}")
        sig = cx_sd.get("signature")
        cur = self._cx_signature()
        if sig is not None:
            for key in ("params", "groups", "srua", "ine_layout", "double_buffer"):
                if sig.get(key) != cur.get(key):
                    raise RuntimeError(
                        f"[blapo-cx] 块签名不一致 ({key}): "
                        f"ckpt={str(sig.get(key))[:200]} current={str(cur[key])[:200]}")
        cfg_lmax = float(cx_sd.get("lambda_max", self.cx_lambda_max))
        cfg_ramp = int(cx_sd.get("ramp", self.cx_ramp))
        if cfg_lmax != float(self.cx_lambda_max) or cfg_ramp != int(self.cx_ramp):
            raise RuntimeError(
                f"[blapo-cx] 公式配置不一致: ckpt lambda_max={cfg_lmax} "
                f"ramp={cfg_ramp}; current lambda_max={self.cx_lambda_max} "
                f"ramp={self.cx_ramp}")
        age = [int(x) for x in cx_sd.get("age", [0] * len(self.param_groups))]
        if len(age) != len(self.param_groups):
            raise RuntimeError(
                f"[blapo-cx] cx_age 长度不匹配: ckpt={len(age)} "
                f"groups={len(self.param_groups)}")
        self.cx_age = age
        self.cx_enabled = bool(cx_sd.get("enabled", self.cx_enabled))

    def _transaction_gate(self, srua_residuals=None) -> FiniteSignals:
        """Compute the ONE finite decision for this step (R1).

        All participating tensors are scanned before any state is touched:
        gradients, weights and SRUA residuals. Commit <=> all finite. When the
        global gate is off we still return a signal, but callers use per-param
        `valid` for the Python reference / per-block sentinel in the kernel.
        """
        if not self._txn_global and not _env_flag("SNOR_TXN_SCAN_AUDIT", False):
            # Gate disabled: do not pay for an extra full tensor pass. The
            # per-param `valid` / per-block sentinel continues to apply.
            sig = FiniteSignals(all_finite=True, bad_count=0, mode=self._txn_scan)
        else:
            tensors = participating_tensors(
                self.param_groups, srua_residuals=srua_residuals, include_weights=True)
            sig = scan(tensors, self._txn_scan)
        self.last_gate = sig
        return sig

    def address_audit(self) -> dict:
        """R2: audit the resolved block layout shared by HIP and CUDA (CPU only)."""
        entries = []
        for gid, g in enumerate(self.param_groups):
            for p in g["params"]:
                if not p.requires_grad or id(p) in getattr(self, "_srua_ids", set()):
                    continue
                k = self._block_count(p, int(g["block_min"]), float(g["block_ratio"]))
                if p.dtype == torch.float32:
                    dcode = 0
                elif p.dtype == torch.bfloat16:
                    dcode = 1
                elif p.dtype == torch.float16:
                    dcode = 2
                else:
                    dcode = 0
                entries.append(dict(n=p.numel(), ndim=p.dim(),
                                    last2=(int(p.shape[-2]), int(p.shape[-1]))
                                          if p.dim() >= 2 else None,
                                    k=k, gid=gid, dtype=dcode))
        blocks = _shared_logical_blocks(entries)
        rep = _shared_address_audit(blocks)
        rep.update(_shared_backend_agree(blocks))
        return rep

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
        # 契约分歧必须显式拒绝，不允许静默忽略（SHARED_NUMERICAL_CONTRACT.md §4）：
        # Python 参考在 use_trust_ratio=True 时强制 c = clamp(dcap*rsqrt(m_u+eps_c))，
        # native kernel 没有这个分支。静默走 native 会让调用方以为参数生效了。
        _tr = [g.get("group_name", i) for i, g in enumerate(self.param_groups)
               if bool(g.get("use_trust_ratio", False))]
        if _tr:
            raise RuntimeError(
                f"[blapo-native] use_trust_ratio=True 在 native kernel 中未实现"
                f"（分组 {_tr}）。请设 SNOR_R4_NATIVE=0 走 Python 参考实现，"
                f"或显式关闭 use_trust_ratio。禁止静默忽略。")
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

    def _svo_select(self, prev, cand, mask):
        """Commit `cand` where `mask`, else keep `prev` bit-identically.

        Routes through snor.svo.transition when SVO is enabled so the commit
        contract lives in one place; SNOR_SVO=0 restores the inline
        torch.where.  Both are the same operation for a 0-dim mask.
        """
        if self.svo_enabled:
            try:
                from .svo.transition import apply_transition
            except ImportError:
                from svo.transition import apply_transition
            return apply_transition(prev, cand, mask)
        return torch.where(mask, cand, prev)

    def enabled_report(self) -> dict:
        return dict(
            state="BlockState32(v_opt,v_raw,d_opt,d_raw,T,telemetry)",
            bias_correction="scalar_recurrence_d_opt/d_raw",
            calibration="dual_stats_plus_rate_limited_threshold",
            weight_decay="exp_a_t" if any(g["exp_weight_decay"] for g in self.param_groups)
            else "decoupled_a_t",
            reduction="chunked_tree_reduce",
            finite_gate="device_resident_F_t",
            txn_global=bool(self._txn_global),
            txn_scan=self._txn_scan,
            txn_ledger=self._ledger.as_dict(),
            cx=dict(enabled=bool(self.cx_enabled),
                    lambda_max=self.cx_lambda_max, ramp=self.cx_ramp,
                    age=list(self.cx_age), version=self.cx_version),
            svo=dict(enabled=bool(self.svo_enabled),
                     policy=self._svo_policy.report()),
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
    def _srua_step(self, commit: bool = True):
        """对 SRUA 注册参数：算 BLAPO delta（FP32）-> SRUA 残差写回。

        R1: commit=False 时只计算、不写回（权重与残差保持不变）。
        """
        try:
            from .srua import srua_scalar_delta, srua_update_scalar_gates
        except ImportError:
            from srua import srua_scalar_delta, srua_update_scalar_gates
        if not commit:
            return
        # 按 group 计算 r_group（仅用该组的 SRUA 参数，精度语义变更已记录）
        for gid, group in enumerate(self.param_groups):
            gated = [p for p in group["params"]
                     if id(p) in self._srua_ids and p.grad is not None]
            if not gated:
                continue
            # 单次张量归约：原本每个 gate 一次 .item() 同步（252 gate = 252 次/步）。
            # 现在整组拼一个向量，一次 sum().item()，同步次数 = 每组 1 次。
            flat = torch.cat([p.detach().float().reshape(-1) for p in gated])
            r_group = (float(flat.square().sum()) / max(flat.numel(), 1)) ** 0.5
            # 2026-12-15: scalar gates (numel==1) updated in one vectorized call
            # (per-gate Python loop measured 1.05ms/gate -> 0.89s/step for 655 gates).
            scalars = [p for p in gated if p.numel() == 1]
            others = [p for p in gated if p.numel() != 1]
            if scalars:
                srua_update_scalar_gates(scalars, group, self.state,
                                         self._srua.residuals, r_group,
                                         self.applied_steps)
                for p in scalars:
                    self.last_update_ratio[id(p)] = torch.ones((), device=p.device)
            for p in others:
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

        # ---- R1: compute the single transaction decision BEFORE any mutation ----
        # Previously SRUA wrote weights + residuals + its own v/d/T at the top of
        # step(), unconditionally. That broke all-or-nothing: a NaN in a normal
        # gradient still let every SRUA gate commit. Now the finite decision is
        # taken first and shared by SRUA, native and reference paths.
        srua_res = list(self._srua.residuals.values()) if self._srua_ids else None
        gate = self._transaction_gate(srua_res)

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
            # Abort means mutate NOTHING: SRUA, native kernels, double-buffer
            # swap and counters all stay byte-identical to the pre-step state.
            if self._txn_global and not gate.all_finite:
                self._ledger.abort(gate.bad_count)
                self.aborted_steps = self._ledger.aborted_steps
                return loss
            if self._srua_ids:
                self._srua_step()
            self._native_plan.step(_get_ext(), commit=gate.all_finite)
            # The device-side global gate may independently skip the step; the
            # host decision above covers the Python-visible counters for the
            # common path. applied_steps advances only on a committed step.
            self._ledger.commit()
            self._bump_cx_age()
            self.aborted_steps = self._ledger.aborted_steps
            return loss

        # Python reference: global abort takes precedence over per-block sentinels.
        if self._txn_global and not gate.all_finite:
            self._ledger.abort(gate.bad_count)
            self.aborted_steps = self._ledger.aborted_steps
            return loss
        if self._srua_ids:
            self._srua_step()

        step_valid = None
        invalid_count = None

        for gid, group in enumerate(self.param_groups):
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
                # SRUA 参数由 _srua_step 单独处理，Python 参考路径不得重复更新
                if id(p) in self._srua_ids:
                    continue
                if p.grad is None or not p.requires_grad:
                    continue
                w = p.detach().float().reshape(-1)
                s = w.square().sum()
                ss = s if ss is None else ss + s
                cnt += w.numel()
            # 2026-12-13: 原为 "... if ss is not None \\" 换行接 else 的续行写法。
            # 任何格式化工具在反斜杠与 else 之间插入空行都会导致模块无法导入
            # （SyntaxError: expected 'else' after 'if' expression），改为括号表达式。
            r_group = torch.sqrt(
                ss / max(cnt, 1) + eps_w) if ss is not None else torch.sqrt(
                torch.tensor(eps_w, device=self._default_device()))

            for p in group["params"]:
                # SRUA 参数由 _srua_step 单独处理，Python 参考路径不得重复更新
                if id(p) in self._srua_ids:
                    continue
                if p.grad is None or not p.requires_grad:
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
                v_opt = self._svo_select(v_opt, v_opt_n, valid)
                v_raw = self._svo_select(v_raw, v_raw_n, valid)
                d_opt = self._svo_select(d_opt, d_opt_n, valid)
                d_raw = self._svo_select(d_raw, d_raw_n, valid)
                T = self._svo_select(T_prev, T, valid)
                st.update(v_opt=v_opt, v_raw=v_raw, d_opt=d_opt, d_raw=d_raw, T=T)

                vhat_opt = v_opt / d_opt.clamp_min(d_safe)
                denom = vhat_opt + eps
                if self.relative_eps:
                    denom = denom + 0.01 * denom
                if self.hybrid_rank1:
                    lam = (q_clip / (q_clip + denom + eps)).clamp(max=0.25)
                    denom = (1.0 - lam) * denom + lam * q_clip

                # ---- BLAPO-CX: repaired QAP (dual form, acts on q_c) ----
                # Old form modified denom -> cancelled by c*inv in trust branch
                # (mathematical no-op).  New form blends the STEP-SIZE energy
                # q_c toward historical D, which is the dominant surviving term
                # in c*inv = Delta/sqrt(q_c + eps_c*D).  EMA state above already
                # consumed the original q_c, so history meaning is unchanged.
                # lambda=0 / cx_age=0 -> q_step == q_c bit-exactly.
                q_step = q_clip
                if self.cx_enabled and self.cx_lambda_max > 0.0 and self.cx_age[gid] > 0:
                    ramp = min(1.0, self.cx_age[gid] / self.cx_ramp)
                    q_step = cx_step_energy(
                        q_clip, denom, eps, ramp, self.cx_lambda_max)

                # m_u uses ORIGINAL q_c: trust branch selection / c stay exactly
                # as old BLAPO.  CX acts through a bounded gain on inv below,
                # which is the ONLY place effective in both trust branches.
                m_u = q_clip / (denom + eps_c)
                rw = torch.sqrt(rw2 + eps_w)
                delta_cap = rho * torch.maximum(rw, kappa * r_group.to(rw.device))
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

                # ---- Lyapunov guard (zero per-element cost) ----
                # gc = clip(g, -T, T) preserves sign, so <gc,g> = sum |gc_i||g_i|
                # >= 0 identically.  The gradient step v = -lr*c*inv*gc then has
                # <v,g> = -lr*c*inv*<gc,g> <= 0 as long as lr*c >= 0 and inv>0.
                # alpha (lion branch) or a negative lr are the only ways to make
                # lr*c < 0 -> ascent ("learn backwards").  Project back onto the
                # descent half-space by taking |c|: unlike clamping to 0 this
                # KEEPS the step magnitude, so it cures both "learn backwards"
                # and "standing still".  One scalar abs on the block-level c:
                # O(nblocks), no second gradient pass / inner-product reduction
                # / full-size tensor.  Bit-exact to old BLAPO for c>=0 (default).
                c = c.abs()

                inv = torch.rsqrt(denom + eps)
                # CX step gain: scale inv by sqrt(q_c / q_step).  This multiplies
                # the final step in BOTH trust branches (unlike touching c, which
                # dies in the c=1 branch).  lambda=0 -> gain exactly 1.
                if q_step is not q_clip:
                    inv = inv * cx_step_gain(q_clip, q_step)
                u = gc * inv[idx]
                if self.smooth_bound:
                    tau = smooth_k * torch.sqrt(m_u)[idx] + eps
                    u = u / torch.sqrt(1.0 + (u / tau).square())
                # lr>0 in every sane config; a negative lr is the other way
                # lr*c can go negative and turn the step into ascent.  Project
                # it with abs() as a Python scalar (no tensor op, zero cost),
                # same as c above: keeps magnitude, guarantees lr*c >= 0.
                up = torch.addcmul(wf * a_g, u, c[idx],
                                   value=-abs(float(lr)))
                new = self._svo_select(wf, up, valid)
                p.copy_(new.reshape_as(p))

                # Telemetry: no separate full-size Delta tensor is retained.
                upd_rms = torch.sqrt(
                    self._tree_reduce_sq(new - wf, counts, k, chunk_size) /
                    (self._tree_reduce_sq(wf, counts, k, chunk_size) + eps_w)
                )
                st["update_rms"] = self._svo_select(st["update_rms"], upd_rms, valid)
                st["raw_energy"] = self._svo_select(st["raw_energy"], q_raw, valid)
                st["flags"] = self._svo_select(st["flags"], alert, valid)
                self.last_update_ratio[id(p)] = c

        if bool(group.get("host_progress", True)) and step_valid is not None:
            if bool(step_valid):
                self._ledger.commit()
                self._bump_cx_age()
            self._ledger.n_skipped += int(invalid_count.to("cpu").item())
        self.aborted_steps = self._ledger.aborted_steps
        return loss

    def state_dict(self):
        """PyTorch 状态 + native 侧状态（EMA / 阈值 / INE 范数 / 系数）。

        契约此前记录 native 状态不进 state_dict，续训会静默丢状态。这里补齐，
        并用块布局签名 + 形状校验防止错位加载。
        """
        sd = super().state_dict()
        # 2026-12-15: export native arena state BY NAME (plan.export_state) so a
        # resume survives, and when the parameter set grows only the matching
        # params restore (new params start at zero, S_group recalibrates).
        sd["_native"] = (self._native_plan.export_state()
                         if self._native_plan is not None else {})
        sd["_srua"] = self._srua.state_dict()
        # R1: counters are committed state; keep them across resume.
        sd["_txn_ledger"] = self._ledger.as_dict()
        # BLAPO-CX: migration age + formula config + block signature.
        sd["_cx"] = dict(
            version=self.cx_version,
            enabled=bool(self.cx_enabled),
            lambda_max=float(self.cx_lambda_max),
            ramp=int(self.cx_ramp),
            age=list(self.cx_age),
            signature=self._cx_signature(),
        )
        return sd

    def load_state_dict(self, state_dict):
        sd = dict(state_dict)
        nat = sd.pop("_native", None)
        srua_sd = sd.pop("_srua", None)
        ledger_sd = sd.pop("_txn_ledger", None)
        cx_sd = sd.pop("_cx", None)
        super().load_state_dict(sd)
        if cx_sd:
            self._load_cx_state(cx_sd)
        if ledger_sd:
            self._ledger = Ledger(**{k: int(ledger_sd[k]) for k in
                                     ("applied_steps", "n_skipped", "aborted_steps")
                                     if k in ledger_sd})
            self.aborted_steps = self._ledger.aborted_steps
        if srua_sd:
            self._srua.load_state_dict(srua_sd)
        elif self._srua.enabled and self._srua_ids:
            print("[srua] legacy ckpt: residual initialized to 0 "
                  "(lost sub-ULP updates cannot be recovered)", flush=True)
        # PyTorch Optimizer.load_state_dict casts state tensors to the param
        # dtype (bf16 for gates); restore SRUA gate states to FP32 afterwards.
        for g in self.param_groups:
            for p in g["params"]:
                if id(p) in self._srua_ids and p in self.state:
                    st = self.state[p]
                    for k, v in list(st.items()):
                        if torch.is_tensor(v) and v.is_floating_point() \
                                and v.dtype != torch.float32:
                            st[k] = v.float()
        if nat and self._native_plan is not None:
            if "names" in nat:
                n = self._native_plan.import_state(nat)
                print(f"[blapo] native state restored: {n}/"
                      f"{self._native_plan.count} params", flush=True)
            else:
                self._native_plan.load_native_state(nat)
                # load_native_state restores applied_steps from the native blob;
                # re-apply the ledger value so the R1 counter block is authoritative.
                if ledger_sd:
                    self.applied_steps = self._ledger.applied_steps

    def _default_device(self):
        for g in self.param_groups:
            for p in g["params"]:
                return p.device
        return torch.device("cpu")
