"""SNOR / BLAPO native CUDA backend (2026-12-12, v2).

设计原则（来自 docs/cuda_spec_20261212.md + SHARED_NUMERICAL_CONTRACT.md）：
  * 不是 HIP 语法转译：按 SM 8.6 / 8.9 / 12.0 分别选择 launch profile；
  * 编译期覆盖 sm_86 / sm_89 / sm_120，运行期按实际 device capability dispatch；
  * fused BLAPO+INE：参数更新与 stored(w)^2 累加同 kernel 完成；
  * 两级归约：warp shuffle -> CTA shared -> S_partial -> finalize；
  * 全局 finite gate 每步最多一次 D2H 同步；默认关闭，走 per-block skip；
  * state_dict / load_state_dict 真正序列化 native 状态（HIP 后端当前缺口）；
  * 无 CUDA kernel 时**显式报错**，不静默回落到不同公式。

v2 修复（docs/cuda_spec_20261212.md §正确性 1-6）：
  1. 每 block 只更新一次：grid=(nblocks,1)，workers 只当 INE 桶数（bucket=b%workers）；
  2. 参数内偏移用 boff[b]，不再用全局块号 b*k；
  3. 状态指针不再来自 self.state[p]（首次为 None）：2..8 槽位直接指向
     per-block 状态缓冲区 v_opt[b] / v_raw[b] / ...，天然非空；
  4. recalib 走独立 finalize，不再被零 partial 的 ine_final 覆盖；
  5. dtype 显式分派 float32 / bfloat16 / float16，不静默按 float 解释；
  6. weight decay 真正接入：每组 a_g = exp(-lr*wd) 或 1-lr*wd，clamp[0,1]。

当前机器是 AMD ROCm，只能保证源码/接口/数值契约；NV 实测见 docs/CUDA_BACKEND_STATUS.md。
"""
from __future__ import annotations

import math
import os
from pathlib import Path

import torch

from .r4_blapo import build_blapo_groups

# 运行期 profile，不可硬编码设备名
ARCH_PROFILES = {
    (8, 6): dict(name="ampere_sm86", threads=256, workers=256, elems_per_thread=4),
    (8, 9): dict(name="ada_sm89", threads=256, workers=512, elems_per_thread=4),
    (12, 0): dict(name="blackwell_sm120", threads=512, workers=512, elems_per_thread=8),
}
GENERIC_PROFILE = dict(name="generic_cuda", threads=256, workers=256, elems_per_thread=4)
MIN_CC = (8, 6)

_DTYPE_ID = {torch.float32: 0, torch.bfloat16: 1, torch.float16: 2}


def detect_profile(device: int = 0) -> dict:
    if not torch.version.cuda:
        raise RuntimeError("[snor-cuda] 当前 torch 不是 CUDA build")
    cc = torch.cuda.get_device_capability(device)
    if cc < MIN_CC:
        raise RuntimeError(f"[snor-cuda] unsupported compute capability {cc}; require >= {MIN_CC}")
    p = dict(ARCH_PROFILES.get(cc, GENERIC_PROFILE))
    p["cc"] = cc
    return p


def _load_ext():
    from torch.utils.cpp_extension import load
    here = Path(__file__).resolve().parent / "native"
    name = os.environ.get("SNOR_CUDA_EXT_NAME", "snor_blapo_cuda")
    return load(name=name,
                sources=[str(here / "blapo_cuda.cpp"), str(here / "blapo_cuda.cu")],
                extra_cuda_cflags=["-O3", "--use_fast_math",
                                   "-gencode=arch=compute_86,code=sm_86",
                                   "-gencode=arch=compute_89,code=sm_89",
                                   "-gencode=arch=compute_120,code=sm_120"],
                extra_cflags=["-O3"],
                verbose=bool(int(os.environ.get("SNOR_CUDA_BUILD_VERBOSE", "0"))))


class CUDABlapo(torch.optim.Optimizer):
    """PyTorch-facing optimizer，公式与 r4_blapo.py 完全一致。"""

    def __init__(self, params, lr=1e-3, beta=0.95, eps=1e-8, eps_w=1e-8,
                 eps_c=1e-8, d_safe=1e-8, weight_decay=0.0, rho=1.0,
                 cap_max=1.0, block_min=1024, block_ratio=1.0, chunk_size=4096,
                 c_g=1.2, c_r=1.0, delta_rate=0.05, threshold_max=1e3,
                 tau_s=0.2, tau_h=1.5, t_min=1e-8, kappa=0.05,
                 use_trust_ratio=False, exp_weight_decay=False,
                 global_finite=False, device: int = 0,
                 cx_lambda_max: float = 0.0, cx_ramp: int = 512):
        groups = build_blapo_groups(params, defaults=dict(
            lr=lr, beta=beta, eps=eps, eps_w=eps_w, eps_c=eps_c, d_safe=d_safe,
            weight_decay=weight_decay, rho=rho, cap_max=cap_max,
            block_min=block_min, block_ratio=block_ratio, chunk_size=chunk_size,
            c_g=c_g, c_r=c_r, delta_rate=delta_rate, threshold_max=threshold_max,
            tau_s=tau_s, tau_h=tau_h, t_min=t_min, kappa=kappa,
            use_trust_ratio=use_trust_ratio, exp_weight_decay=exp_weight_decay))
        super().__init__(groups, dict(lr=lr))
        self.profile = detect_profile(device)
        self.device_id = device
        self.global_finite = bool(global_finite)
        self.cx_lambda_max = float(cx_lambda_max)
        self.cx_ramp_n = max(1, int(cx_ramp))
        self.cx_age = 0
        self._ext = None
        self._plan_ready = False
        self.applied_steps = 0
        self.last_skip_all = False
        self._grad_sig = None

    @property
    def ext(self):
        if self._ext is None:
            self._ext = _load_ext()
        return self._ext

    # ------------------------------------------------------------------ plan
    def _blocks(self):
        flat = []
        for group in self.param_groups:
            for p in group["params"]:
                if not p.requires_grad:
                    continue
                if p.grad is not None and p.grad.dtype != p.dtype:
                    raise RuntimeError(
                        f"[snor-cuda] grad dtype {p.grad.dtype} != param dtype {p.dtype}")
                if p.dtype not in _DTYPE_ID:
                    raise RuntimeError(f"[snor-cuda] unsupported param dtype {p.dtype}")
                n = p.numel()
                # 与 r4_blapo._block_count 完全一致：2D+ 走调和平均，1D 走 max(block_min,n)
                bm = int(group["block_min"])
                ratio = float(group.get("block_ratio", 1.0))
                if p.dim() >= 2:
                    m, r = p.shape[-2], p.shape[-1]
                    k = max(bm, int(math.ceil(ratio * (m * r) / max(1, m + r))))
                else:
                    k = max(bm, n)
                nb = (n + k - 1) // k
                flat.append(dict(p=p, group=group, n=n, k=k, nb=nb))
        return flat

    def _build_plan(self):
        """只在首步构造一次指针/元数据；后续 step 无 host 分配。"""
        dev = torch.device("cuda", self.device_id)
        flat = self._blocks()
        total_blocks = sum(x["nb"] for x in flat)
        workers = int(self.profile["workers"])
        G = len(self.param_groups)

        # 1) per-block 状态缓冲区（FP32，比 HIP 的 bf16 状态更保守）
        self.buffers = dict(
            v_opt=torch.zeros(total_blocks, dtype=torch.float32, device=dev),
            v_raw=torch.zeros(total_blocks, dtype=torch.float32, device=dev),
            d_opt=torch.zeros(total_blocks, dtype=torch.float32, device=dev),
            d_raw=torch.zeros(total_blocks, dtype=torch.float32, device=dev),
            T=torch.zeros(total_blocks, dtype=torch.float32, device=dev),
            c=torch.zeros(total_blocks, dtype=torch.float32, device=dev),
            inv=torch.zeros(total_blocks, dtype=torch.float32, device=dev),
            S_partial=torch.zeros(G * workers, dtype=torch.float32, device=dev),
            S_group=torch.zeros(G, dtype=torch.float32, device=dev),
            rgroup=torch.zeros(G, dtype=torch.float32, device=dev),
            agg=torch.ones(G, dtype=torch.float32, device=dev),
            bad=torch.zeros(1, dtype=torch.int32, device=dev),
        )

        # 2) boff / blen / gfirst / rcount（纯 int32，一次性）
        boff = torch.empty(total_blocks, dtype=torch.int32, device=dev)
        blen = torch.empty(total_blocks, dtype=torch.int32, device=dev)
        gfirst = torch.empty(G, dtype=torch.int32, device=dev)
        rcount = torch.empty(G, dtype=torch.int32, device=dev)
        offs, lens, firsts, counts = [], [], [], []
        b = 0
        for gi, group in enumerate(self.param_groups):
            firsts.append(b)
            cnt = 0
            for x in flat:
                if x["group"] is not group:
                    continue
                for j in range(x["nb"]):
                    s = j * x["k"]
                    offs.append(s)
                    lens.append(min(x["k"], x["n"] - s))
                    cnt += min(x["k"], x["n"] - s)
                b += x["nb"]
            counts.append(max(1, cnt))
        boff.copy_(torch.tensor(offs, dtype=torch.int32))
        blen.copy_(torch.tensor(lens, dtype=torch.int32))
        gfirst.copy_(torch.tensor(firsts, dtype=torch.int32))
        rcount.copy_(torch.tensor(counts, dtype=torch.int32))

        # 3) ptrs：9 槽 = grad / param / 7 个 per-block 状态
        self.meta = dict(flat=flat, nblocks=total_blocks, workers=workers,
                         boff=boff, blen=blen, gfirst=gfirst, rcount=rcount,
                         dtype=_DTYPE_ID[flat[0]["p"].dtype])
        self._build_ptrs()
        self._plan_ready = True
        self._refresh_agg()
        self.recalibrate()

    def _build_ptrs(self):
        """槽位 0=grad，1=param，2..8=v_opt/v_raw/d_opt/d_raw/T/c/inv 的块视图。"""
        dev = torch.device("cuda", self.device_id)
        NB = self.meta["nblocks"]
        buf = self.buffers
        ptrs = torch.empty(NB * 9, dtype=torch.int64, device=dev)
        items = []
        for x in self.meta["flat"]:
            p = x["p"]
            base = p.data_ptr()
            # 每个 block 的 grad 指针：grad 与 param 同 layout，按元素步长推
            grad_base = p.grad.data_ptr() if p.grad is not None else 0
            esz = p.element_size()
            nb = x["nb"]
            k = x["k"]
            idx = torch.arange(nb, dtype=torch.int64) * (k * esz)
            items.append((base, grad_base, idx, nb))
        # 参数指针
        param_ptr, grad_ptr = [], []
        for base, gbase, idx, nb in items:
            param_ptr.append(idx + base)
            grad_ptr.append(idx + gbase)
        param_ptr = torch.cat(param_ptr) if param_ptr else torch.empty(0, dtype=torch.int64)
        grad_ptr = torch.cat(grad_ptr) if grad_ptr else torch.empty(0, dtype=torch.int64)
        ptrs[0::9] = grad_ptr.to(dev)
        ptrs[1::9] = param_ptr.to(dev)
        for slot, name in enumerate(("v_opt", "v_raw", "d_opt", "d_raw", "T", "c", "inv")):
            t = buf[name]
            ptrs[(2 + slot)::9] = (torch.arange(NB, dtype=torch.int64) * 4
                                   + t.data_ptr()).to(dev)
        self.meta["ptrs"] = ptrs
        self._grad_sig = tuple((id(x["p"]), x["p"].grad.data_ptr() if x["p"].grad is not None
                                else 0) for x in self.meta["flat"])

    def _maybe_refresh_grads(self):
        """grad 缓冲区可能因 zero_grad(set_to_none=True) 换地址；只在变化时重建。"""
        missing = [i for i, x in enumerate(self.meta["flat"]) if x["p"].grad is None]
        if missing:
            raise RuntimeError(
                f"[snor-cuda] {len(missing)} 个参数没有梯度（例如第 {missing[0]} 个）；"
                f"step() 前必须完成 backward，否则 kernel 会读到空指针")
        sig = tuple((id(x["p"]), x["p"].grad.data_ptr()) for x in self.meta["flat"])
        if sig == self._grad_sig:
            return
        self._build_ptrs()

    def _refresh_agg(self):
        """a_g = exp(-lr*wd) 或 1-lr*wd，clamp[0,1]（契约 §1 衰减因子）。"""
        vals = []
        for g in self.param_groups:
            wd = float(g.get("weight_decay", 0.0))
            lr = float(g["lr"])
            if wd <= 0.0:
                vals.append(1.0)
            elif g.get("exp_weight_decay", False):
                vals.append(max(0.0, min(1.0, pow(2.718281828459045, -lr * wd))))
            else:
                vals.append(max(0.0, min(1.0, 1.0 - lr * wd)))
        self.buffers["agg"].copy_(torch.tensor(vals, dtype=torch.float32,
                                               device=self.buffers["agg"].device))

    def recalibrate(self):
        if not self._plan_ready:
            return
        self.ext.cuda_recalib(
            self.meta["ptrs"], self.meta["boff"], self.meta["blen"],
            self.meta["gfirst"], len(self.param_groups),
            self.buffers["S_group"], self.buffers["rgroup"], self.meta["rcount"],
            self.meta["nblocks"], self.profile["threads"],
            float(self.param_groups[0]["eps_w"]), self.meta["dtype"])

    # ------------------------------------------------------------------ step
    @torch.no_grad()
    def step(self, closure=None):
        loss = closure() if closure is not None else None
        if not self._plan_ready:
            self._build_plan()
        self._maybe_refresh_grads()
        self._refresh_agg()
        g = self.param_groups[0]
        self.ext.cuda_step(
            self.meta["ptrs"], self.meta["boff"], self.meta["blen"],
            self.meta["gfirst"], len(self.param_groups),
            self.buffers["v_opt"], self.buffers["v_raw"], self.buffers["d_opt"],
            self.buffers["d_raw"], self.buffers["T"], self.buffers["c"],
            self.buffers["inv"], self.buffers["S_partial"], self.buffers["S_group"],
            self.buffers["rgroup"], self.meta["rcount"],
            self.meta["nblocks"], self.meta["workers"], 1,
            g["lr"], g["beta"], g["beta"],
            g["eps"], g["eps_w"], g["eps_c"], g["d_safe"], g["rho"],
            g["cap_max"], g["kappa"], g["t_min"], g["c_g"], g["c_r"],
            g["delta_rate"], g["threshold_max"], g["tau_s"], g["tau_h"],
            self.buffers["agg"], int(bool(g.get("use_trust_ratio", False))),
            float(self.cx_lambda_max),
            float(min(1.0, self.cx_age / self.cx_ramp_n)
                  if self.cx_lambda_max > 0.0 else 0.0),
            self.profile["threads"], int(self.global_finite),
            self.meta["dtype"], self.buffers["bad"])
        self.last_skip_all = False
        self.applied_steps += 1
        if self.cx_lambda_max > 0.0:
            self.cx_age += 1
        return loss

    # ------------------------------------------------------------ persistence
    def state_dict(self):
        sd = super().state_dict()
        sd["_snor_cuda"] = {k: v.detach().cpu().clone()
                            for k, v in self.buffers.items()}
        sd["_snor_profile"] = dict(self.profile)
        sd["_snor_step"] = self.applied_steps
        sd["_snor_cx"] = dict(lambda_max=self.cx_lambda_max,
                              ramp=self.cx_ramp_n, age=self.cx_age)
        sd["_snor_meta"] = dict(nblocks=self.meta["nblocks"],
                                workers=self.meta["workers"],
                                dtype=self.meta["dtype"],
                                blocks=[(x["n"], x["k"], x["nb"])
                                        for x in self.meta["flat"]])
        return sd

    def load_state_dict(self, state_dict):
        extra = state_dict.pop("_snor_cuda", None)
        state_dict.pop("_snor_profile", None)
        meta = state_dict.pop("_snor_meta", None)
        self.applied_steps = int(state_dict.pop("_snor_step", 0))
        cx_sd = state_dict.pop("_snor_cx", None)
        if cx_sd:
            if (float(cx_sd["lambda_max"]) != self.cx_lambda_max
                    or int(cx_sd["ramp"]) != self.cx_ramp_n):
                raise RuntimeError("[snor-cuda] CX 公式配置不匹配，拒绝加载")
            self.cx_age = int(cx_sd.get("age", 0))
        super().load_state_dict(state_dict)
        if not self._plan_ready:
            self._build_plan()
        if meta is not None and meta["nblocks"] != self.meta["nblocks"]:
            raise RuntimeError(
                f"[snor-cuda] ckpt nblocks={meta['nblocks']} != "
                f"model nblocks={self.meta['nblocks']}; 参数集不匹配，拒绝静默加载")
        if extra is not None:
            for k, v in extra.items():
                if k in self.buffers and self.buffers[k].shape == v.shape:
                    self.buffers[k].copy_(v.to(self.buffers[k].device))
