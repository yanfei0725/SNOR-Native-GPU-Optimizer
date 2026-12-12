"""SNOR / BLAPO native CUDA backend (2026-12-12).

设计原则（来自 docs/cuda_spec_20261212.md + SHARED_NUMERICAL_CONTRACT.md）：
  * 不是 HIP 语法转译：按 SM 8.6 / 8.9 / 12.0 分别选择 launch profile；
  * 编译期覆盖 sm_86 / sm_89 / sm_120，运行期按实际 device capability dispatch；
  * fused BLAPO+INE：参数更新与 stored(w)^2 累加同 kernel 完成；
  * 两级归约：warp shuffle -> CTA shared -> S_partial -> finalize；
  * 全局 finite gate 每步最多一次 D2H 同步；默认关闭，走 per-block skip；
  * state_dict / load_state_dict 真正序列化 native 状态（HIP 后端当前缺口）；
  * 无 CUDA kernel 时**显式报错**，不静默回落到不同公式。

当前机器是 AMD ROCm，只能保证源码/接口/数值契约；NV 实测见 docs/CUDA_BACKEND_STATUS.md。
"""
from __future__ import annotations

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
                 global_finite=False, device: int = 0):
        groups = build_blapo_groups(params, defaults=dict(
            lr=lr, beta=beta, eps=eps, eps_w=eps_w, eps_c=eps_c, d_safe=d_safe,
            weight_decay=weight_decay, rho=rho, cap_max=cap_max,
            block_min=block_min, block_ratio=block_ratio, chunk_size=chunk_size,
            c_g=c_g, c_r=c_r, delta_rate=delta_rate, threshold_max=threshold_max,
            tau_s=tau_s, tau_h=tau_h, t_min=t_min, kappa=kappa))
        super().__init__(groups, dict(lr=lr))
        self.profile = detect_profile(device)
        self.device_id = device
        self.global_finite = bool(global_finite)
        self._ext = None
        self._plan_ready = False
        self.applied_steps = 0
        self.last_skip_all = False

    @property
    def ext(self):
        if self._ext is None:
            self._ext = _load_ext()
        return self._ext

    def _build_plan(self):
        """只在首步构造一次指针/元数据；后续 step 无 host 分配。"""
        dev = torch.device("cuda", self.device_id)
        flat = []
        for group in self.param_groups:
            for p in group["params"]:
                if not p.requires_grad:
                    continue
                n = p.numel()
                k = max(int(group["block_min"]), n)
                nb = (n + k - 1) // k
                flat.append(dict(p=p, group=group, n=n, k=k, nb=nb))
        total_blocks = sum(x["nb"] for x in flat)
        ptrs = torch.empty(total_blocks * 9, dtype=torch.int64, device=dev)
        gfirst = torch.empty(len(self.param_groups), dtype=torch.int32, device=dev)
        rcount = torch.empty(len(self.param_groups), dtype=torch.int32, device=dev)
        b = 0
        for gi, group in enumerate(self.param_groups):
            gfirst[gi] = b
            cnt = 0
            for x in flat:
                if x["group"] is not group:
                    continue
                for j in range(x["nb"]):
                    s = j * x["k"]
                    e = min(s + x["k"], x["n"])
                    p = x["p"]
                    vals = [p.grad, p,
                            self.state[p].get("v_opt"), self.state[p].get("v_raw"),
                            self.state[p].get("d_opt"), self.state[p].get("d_raw"),
                            self.state[p].get("T"), self.state[p].get("c"),
                            self.state[p].get("inv")]
                    for slot, t in enumerate(vals):
                        ptrs[(b + j) * 9 + slot] = t.data_ptr()
                    cnt += e - s
                b += x["nb"]
            rcount[gi] = max(1, cnt)
        workers = int(self.profile["workers"])
        NB = total_blocks
        G = len(self.param_groups)
        self.buffers = dict(
            v_opt=torch.zeros(NB, dtype=torch.float32, device=dev),
            v_raw=torch.zeros(NB, dtype=torch.float32, device=dev),  # CUDA 用 FP32 状态（比 HIP bf16 更保守）
            d_opt=torch.zeros(NB, dtype=torch.float32, device=dev),
            d_raw=torch.zeros(NB, dtype=torch.float32, device=dev),
            T=torch.zeros(NB, dtype=torch.float32, device=dev),
            c=torch.zeros(NB, dtype=torch.float32, device=dev),
            inv=torch.zeros(NB, dtype=torch.float32, device=dev),
            S_partial=torch.zeros(G * workers, dtype=torch.float32, device=dev),
            S_group=torch.zeros(G, dtype=torch.float32, device=dev),
            rgroup=torch.zeros(G, dtype=torch.float32, device=dev),
            bad=torch.zeros(1, dtype=torch.int32, device=dev),
        )
        self.meta = dict(ptrs=ptrs, gfirst=gfirst, rcount=rcount,
                         nblocks=NB, k=max(x["k"] for x in flat),
                         n_total=max(x["n"] for x in flat), workers=workers,
                         flat=flat)
        self._plan_ready = True
        self.recalibrate()

    def recalibrate(self):
        if not self._plan_ready:
            return
        self.ext.cuda_recalib(
            self.meta["ptrs"], self.meta["gfirst"], len(self.param_groups),
            self.buffers["S_group"], self.buffers["rgroup"], self.meta["rcount"],
            self.meta["nblocks"], self.meta["k"], self.meta["n_total"],
            self.profile["threads"], self.param_groups[0]["eps_w"])

    @torch.no_grad()
    def step(self, closure=None):
        loss = closure() if closure is not None else None
        if not self._plan_ready:
            self._build_plan()
        g = self.param_groups[0]
        self.ext.cuda_step(
            self.meta["ptrs"], self.meta["gfirst"], len(self.param_groups),
            self.buffers["v_opt"], self.buffers["v_raw"], self.buffers["d_opt"],
            self.buffers["d_raw"], self.buffers["T"], self.buffers["c"],
            self.buffers["inv"], self.buffers["S_partial"], self.buffers["S_group"],
            self.buffers["rgroup"], self.meta["rcount"],
            self.meta["nblocks"], self.meta["k"], self.meta["n_total"],
            self.meta["workers"], g["lr"], g["beta"], g["beta"],
            g["eps"], g["eps_w"], g["eps_c"], g["d_safe"], g["rho"],
            g["cap_max"], g["kappa"], g["t_min"], g["c_g"], g["c_r"],
            g["delta_rate"], g["threshold_max"], g["tau_s"], g["tau_h"],
            self.profile["threads"], int(self.global_finite), 1,
            self.buffers["bad"])
        self.applied_steps += 1
        return loss

    def state_dict(self):
        sd = super().state_dict()
        sd["_snor_cuda"] = {k: v.detach().cpu().clone()
                            for k, v in self.buffers.items()}
        sd["_snor_profile"] = dict(self.profile)
        sd["_snor_step"] = self.applied_steps
        return sd

    def load_state_dict(self, state_dict):
        extra = state_dict.pop("_snor_cuda", None)
        state_dict.pop("_snor_profile", None)
        self.applied_steps = int(state_dict.pop("_snor_step", 0))
        super().load_state_dict(state_dict)
        if extra is not None and self._plan_ready:
            for k, v in extra.items():
                self.buffers[k].copy_(v.to(self.buffers[k].device))
            self.recalibrate()
