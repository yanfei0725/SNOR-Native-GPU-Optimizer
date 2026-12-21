"""BLAPO-R4 native backend: Python is glue only (v3 precision-tuned).

Algorithm lives entirely in native/blapo_ffi.cpp (HIP). This module only:
  1. builds GPU-resident descriptors ONCE (int64 pointer array + int32 index array),
  2. each step writes dynamic grad pointers + lr-dependent hyper in place,
  3. issues ONE FFI call -> 6 device kernels.

Precision policy:
  FP32 state: v_opt, T, coef, group d_opt/d_raw, hyper.
  BF16 state: v_raw (EMA accumulated FP32 then cast), telemetry (update_rms/raw_energy).
  INT32: descriptor indices. No temp tensor materialisation in step path.
"""
from __future__ import annotations

import math
import os
from pathlib import Path
from typing import Optional

import torch

from .workload import analyze_groups, small_workload

_I_STRIDE = 6   # pointer fields (int64)
_X_STRIDE = 6   # index fields (int32): n/dtype/k/nblocks/block_off/gid
_H_STRIDE = 32

# ---- persistent-CTA grid size -------------------------------------------
# The kernel is a grid-stride persistent loop:
#     for (int b = blockIdx.x; b < total_blocks; b += gridDim.x)
# so `workers` is the CTA count, capped at total_blocks.  Measured on
# RX 7900 XT (gfx1100), 344M params / 172032 blocks, median of 15 runs:
#     workers= 256 -> 9.79 ms      workers= 512 -> 9.43 ms
#     workers=1024 -> 9.29 ms      workers=2048 -> 8.67 ms
#     workers=4096 -> 8.34 ms      workers=8192 -> 8.25 ms
#     workers=16384-> 8.22 ms   (saturated; <0.4% past 8192)
# 8192 is the knee: 15.7% faster than the old 512 default, and the output is
# BIT-IDENTICAL across worker counts (verified by sha256 of the weights), so
# this is a pure scheduling change with no numerical effect.
# Effective bandwidth at 8192 is ~500 GB/s of the 7900 XT's 800 GB/s spec.
_DEFAULT_WORKERS = 8192


def default_workers() -> int:
    """CTA count for the persistent loop; BLAPO_WORKERS overrides."""
    return int(os.environ.get("BLAPO_WORKERS", str(_DEFAULT_WORKERS)))


def _dtype_code(dtype: torch.dtype) -> int:
    if dtype == torch.float32:
        return 0
    if dtype == torch.bfloat16:
        return 1
    if dtype == torch.float16:
        return 2
    raise TypeError(f"[blapo-native] unsupported dtype: {dtype}")


class _CtypesBlapoExt:
    def __init__(self, dll_path: Path):
        import ctypes
        self._dll = ctypes.CDLL(str(dll_path))
        U, I = ctypes.c_ulonglong, ctypes.c_int
        # Binary identity check: refuse stale/incompatible DLL (kernel version,
        # ABI, precision layout must match the Python glue layer).
        # v5 = INE shared incremental norm engine (default). v4 kept loadable
        # for explicit rollback via SNOR_INE=0 or SNOR_BLAPO_DLL=v4 backup.
        V4_VER = 4 * 1000000 + 20261213
        V5_VER = 5 * 1000000 + 20261214
        if hasattr(self._dll, "snor_blapo_version"):
            vfn = getattr(self._dll, "snor_blapo_version")
            vfn.restype = I
            got = vfn()
            if got not in (V4_VER, V5_VER):
                raise RuntimeError(
                    f"[blapo-native] DLL version mismatch: got {got}, "
                    f"expected {V5_VER} (or {V4_VER} rollback).")
            self.dll_version = got
        else:
            self.dll_version = V4_VER
        self._step = getattr(self._dll, "snor_blapo_step")
        self._step.argtypes = [U] * 10 + [I] * 4
        self._step.restype = None
        # v5 INE entries. has_ine requires the v5 binary AND all three exports.
        self.has_ine = (self.dll_version == V5_VER and all(
            hasattr(self._dll, n) for n in
            ("snor_blapo_ine_init", "snor_blapo_step_ine", "snor_blapo_step_s_ine")))
        # v6 optional capabilities (feature-gated; v5 DLL remains loadable).
        self.has_tiled_init = hasattr(self._dll, "snor_blapo_ine_init_tiled")
        if self.has_tiled_init:
            self._ine_init_tiled = getattr(self._dll, "snor_blapo_ine_init_tiled")
            self._ine_init_tiled.argtypes = [U] * 7 + [I] * 2
            self._ine_init_tiled.restype = None
        self.has_lowlds = hasattr(self._dll, "snor_blapo_step_s_ine_lowlds")
        if self.has_lowlds:
            self._step_s_ine_lowlds = getattr(self._dll, "snor_blapo_step_s_ine_lowlds")
            self._step_s_ine_lowlds.argtypes = [U] * 13 + [I] * 5
            self._step_s_ine_lowlds.restype = None
        self.has_global_finite = hasattr(self._dll, "snor_blapo_set_global_finite")
        if self.has_global_finite:
            self._set_global_finite = getattr(self._dll, "snor_blapo_set_global_finite")
            self._set_global_finite.argtypes = [I]
            self._set_global_finite.restype = None
            self._finite_or = getattr(self._dll, "snor_blapo_finite_or")
            self._finite_or.argtypes = [I]
            self._finite_or.restype = None
        if self.has_ine:
            self._ine_init = getattr(self._dll, "snor_blapo_ine_init")
            self._ine_init.argtypes = [U] * 6 + [I] * 2
            self._ine_init.restype = None
            self._step_ine = getattr(self._dll, "snor_blapo_step_ine")
            self._step_ine.argtypes = [U] * 10 + [I] * 5
            self._step_ine.restype = None
            self._step_s_ine = getattr(self._dll, "snor_blapo_step_s_ine")
            self._step_s_ine.argtypes = [U] * 13 + [I] * 5
            self._step_s_ine.restype = None
        self._set_workers = getattr(self._dll, "snor_blapo_set_workers")
        self._set_workers.argtypes = [I]
        self._set_workers.restype = None
        self.has_small = hasattr(self._dll, "snor_blapo_step_s")
        if self.has_small:
            self._step_s = getattr(self._dll, "snor_blapo_step_s")
            self._step_s.argtypes = [U] * 15 + [I] * 4
            self._step_s.restype = None
        self.has_profile = hasattr(self._dll, "snor_blapo_profile_get")
        if self.has_profile:
            self._set_profile = getattr(self._dll, "snor_blapo_set_profile")
            self._set_profile.argtypes = [I]
            self._set_profile.restype = None
            self._profile_get = getattr(self._dll, "snor_blapo_profile_get")
            self._profile_get.argtypes = [U]
            self._profile_get.restype = None
        else:
            self._set_profile = None
            self._profile_get = None

    def set_workers(self, n: int):
        self._set_workers(int(n))

    def set_profile(self, on: bool):
        if self._set_profile is not None:
            self._set_profile(int(bool(on)))

    def apply_rank_finite(self, all_finite: bool):
        """DDP/FSDP hook: force device F_t from a cluster-wide all-reduce.
        all_finite=False means some rank saw NaN -> whole step will be skipped.
        Low-frequency path; call after the distributed reduction, before step.
        """
        if getattr(self, "has_global_finite", False):
            self._finite_or(int(bool(all_finite)))

    def profile_last(self, device):
        if self._profile_get is None:
            return None
        # HIP event API is a host call: the output buffer must be pinned/host
        # memory, not a CUDA/HIP device allocation.
        out = torch.zeros(16, dtype=torch.float32)
        self._profile_get(out.data_ptr())
        return [round(float(x), 4) for x in out.tolist()]

    def step_s(self, I, X, F, H, rsum, rcount, rgroup, dopt, draw,
               dopt_next, draw_next, gfirst, diag, counter, group_cta,
               count, G, total_blocks, diag_on):
        self._step_s(I, X, F, H, rsum, rcount, rgroup, dopt, draw,
                     dopt_next, draw_next, gfirst, diag, counter, group_cta,
                     count, G, total_blocks, diag_on)

    def step(self, I: int, X: int, F: int, H: int, rsum: int, rcount: int,
             rgroup: int, dopt: int, draw: int, diag: int, count: int,
             G: int, total_blocks: int, diag_on: int):
        self._step(I, X, F, H, rsum, rcount, rgroup, dopt, draw, diag,
                   count, G, total_blocks, diag_on)

    def ine_init(self, I, X, H, S_group, rcount, rgroup, count, G):
        self._ine_init(I, X, H, S_group, rcount, rgroup, count, G)

    def ine_init_tiled(self, I, X, TD, H, S_group, rcount, rgroup,
                       total_tiles, G):
        self._ine_init_tiled(I, X, TD, H, S_group, rcount, rgroup,
                             total_tiles, G)

    def step_ine(self, I, X, H, S_partial, rcount, rgroup, S_group,
                 dopt, draw, diag, count, G, total_blocks, W, diag_on):
        self._step_ine(I, X, H, S_partial, rcount, rgroup, S_group,
                       dopt, draw, diag, count, G, total_blocks, W, diag_on)

    def step_s_ine(self, I, X, H, S_partial, rcount, rgroup, S_group,
                   dopt, draw, dopt_next, draw_next, gfirst, diag,
                   count, G, total_blocks, W, diag_on, lowlds=False):
        fn = self._step_s_ine_lowlds if (lowlds and self.has_lowlds) else self._step_s_ine
        fn(I, X, H, S_partial, rcount, rgroup, S_group,
           dopt, draw, dopt_next, draw_next, gfirst, diag,
           count, G, total_blocks, W, diag_on)


def _default_native_lib() -> Path:
    """Platform-native BLAPO binary: ELF .so on Linux/WSL, PE .dll on Windows.

    2026-12-18: full WSL migration. native/linux/blapo_ffi.so is built from
    blapo_ffi.cpp with hipcc 7.17 (gfx1100); version ABI=25261214 matches glue.
    Explicit SNOR_BLAPO_DLL env overrides for A/B or custom binaries.
    """
    root = Path(__file__).resolve().parent / "native"
    if os.name == "nt":
        return root / "blapo_ffi.dll"
    so = root / "linux" / "blapo_ffi.so"
    return so if so.is_file() else root / "blapo_ffi.dll"


_DLL = Path(os.environ.get("SNOR_BLAPO_DLL", str(_default_native_lib())))
_EXT: Optional[_CtypesBlapoExt] = None
_WARMED = False


def native_available() -> bool:
    return _DLL.exists()


def warmup_native():
    """Run all 6 kernels once on an ISOLATED dummy buffer, then discard.

    Warms GPU clocks, driver module load and instruction/data caches WITHOUT
    touching any real optimizer state or model weights. Called once at startup.
    """
    global _WARMED
    if _WARMED:
        return
    ext = _get_ext()
    dev = torch.device("cuda", torch.cuda.current_device())
    dummy = torch.nn.Parameter(torch.zeros(1024, device=dev, dtype=torch.float32))
    dummy.grad = torch.zeros(1024, device=dev, dtype=torch.float32)

    class _Duck:
        param_groups = [{
            "params": [dummy], "lr": 1e-4, "beta": 0.95,
            "beta_o": 0.95, "beta_r": 0.95, "eps": 1e-8, "eps_w": 1e-8,
            "eps_c": 1e-8, "d_safe": 1e-8, "weight_decay": 0.0,
            "rho": 1.0, "cap_max": 1.0, "block_min": 1024,
            "block_ratio": 1.0, "chunk_size": 4096, "c_g": 1.2, "c_r": 1.0,
            "delta_rate": 0.05, "threshold_max": 1e3, "tau_s": 0.2,
            "tau_h": 1.5, "t_min": 1e-8, "kappa": 0.05,
            "beta_min": 1e-4, "beta_max": 0.9999, "smooth_k": 3.0,
            "exp_weight_decay": False, "use_trust_ratio": False,
            "adaptive_beta": False, "hybrid_rank1": False,
            "beta_schedule": False, "relative_eps": False,
            "lion_branches": False, "smooth_bound": False,
            "host_progress": False, "group_name": "generic",
        }]

    plan = NativeBlapoPlan(_Duck())
    plan.small_supported = ext.has_small
    # Warm both paths once; the dummy state is discarded afterwards.
    if ext.has_small:
        old_path = plan.path
        plan.path = "small"
        plan.step(ext)
        plan.path = "large"
        plan.step(ext)
        plan.path = old_path
    else:
        plan.step(ext)
    torch.cuda.synchronize(dev)
    _WARMED = True


def _get_ext():
    global _EXT
    if _EXT is None:
        if not _DLL.exists():
            raise RuntimeError(f"[blapo-native] DLL missing: {_DLL}")
        _EXT = _CtypesBlapoExt(_DLL)
        _EXT.set_workers(default_workers())
        if _EXT.has_global_finite:
            gf = os.environ.get("SNOR_GLOBAL_FINITE", "0").strip().lower() not in {
                "0", "false", "no", "off"}
            _EXT._set_global_finite(int(gf))
        prof = os.environ.get("BLAPO_PROFILE", "0").strip().lower() not in {
            "0", "false", "no", "off"}
        _EXT.set_profile(prof)
    return _EXT


class NativeBlapoPlan:
    def __init__(self, opt):
        self.opt = opt
        groups = opt.param_groups
        G = len(groups)
        self.G = G
        device = None
        entries = []
        for gid, g in enumerate(groups):
            block_min = int(g["block_min"])
            ratio = float(g["block_ratio"])
            for p in g["params"]:
                if not p.requires_grad:
                    continue
                # SRUA: 被注册的小标量参数交给 Python SRUA 路径处理，
                # native kernel 完全不碰（避免 BF16 亚 ULP 写回丢失）。
                if id(p) in getattr(opt, "_srua_ids", set()):
                    continue
                if device is None:
                    device = p.device
                k = self._block_count(p, block_min, ratio)
                n = p.numel()
                pnames = getattr(opt, "_param_names", {}) or {}
                entries.append(dict(p=p, gid=gid, k=k, n=n,
                                    nblocks=(n + k - 1) // k,
                                    name=str(pnames.get(id(p),
                                                        f"g{gid}_e{len(entries)}")),
                                    dtype=_dtype_code(p.dtype)))
        if not entries:
            raise RuntimeError("[blapo-native] no trainable parameters")
        self.device = device
        self.entries = entries
        self.count = len(entries)
        self.names = [str(e.get("name", f"g{e['gid']}_e{i}"))
                      for i, e in enumerate(entries)]
        self.nblocks_list = [int(e["nblocks"]) for e in entries]

        block_off = 0
        for e in entries:
            e["block_off"] = block_off
            block_off += e["nblocks"]
        self.total_blocks = block_off

        # ---- GPU Memory Arena: two contiguous allocations instead of 11 ----
        # FP32 arena: v_opt[N] | T[N] | coef[2N] | d_opt[G] | d_raw[G] |
        #             hyper[G*24] | rsum[G] | rcount[G] | rgroup[G]
        # BF16 arena: v_raw[N] | diag[2N] (diag may alias v_raw when off)
        NB = self.total_blocks
        # INE partial buffer: G * W where W = bounded grid worker count.
        # Sized by worker count (not model size) -> layered reduction stays small.
        workers_ini = default_workers()
        self.ine_W = max(1, min(max(1, workers_ini), NB))
        self.ine_enabled = os.environ.get("SNOR_INE", "1").strip().lower() not in {
            "0", "false", "no", "off"}
        # low-LDS default ON: A/B measured 0.0363 -> 0.0211s on URSA (-41.9%).
        self.s_lowlds = os.environ.get("SNOR_S_LOWLDS", "1").strip().lower() not in {
            "0", "false", "no", "off"}
        self._ine_ready = False
        fp32_layout = [
            ("v_opt", NB), ("T", NB), ("coef", 2 * NB),
            ("d_opt", G), ("d_raw", G), ("d_opt_next", G), ("d_raw_next", G),
            ("hyper", G * _H_STRIDE),
            ("rsum", G), ("rcount", G), ("rgroup", G),
            ("S_group", G), ("S_partial", G * self.ine_W),
        ]
        fp32_off = 0
        fp32_offsets = {}
        for name, n in fp32_layout:
            fp32_offsets[name] = fp32_off
            fp32_off += n
        fp32_off = (fp32_off + 255) // 256 * 256   # 256-element alignment
        self._fp32_arena = torch.zeros(fp32_off, dtype=torch.float32, device=device)
        for name, n in fp32_layout:
            setattr(self, name, self._fp32_arena[fp32_offsets[name]:fp32_offsets[name] + n])
        srua_ids = getattr(opt, "_srua_ids", set()) or set()
        for gid, g in enumerate(groups):
            self.rcount[gid] = sum(
                p.numel() for p in g["params"]
                if p.requires_grad and id(p) not in srua_ids)

        # ---- v6 Tiled Group RMS descriptor (one-shot init only) ----
        # Split each parameter tensor into bounded tiles so init no longer
        # assigns a single CTA to a 220M-element embedding. int32-safe:
        # elem_start is WITHIN one tensor, never a global prefix.
        self.tiled_init = os.environ.get("SNOR_TILED_INIT", "1").strip().lower() not in {
            "0", "false", "no", "off"}
        tile_size = int(os.environ.get("SNOR_TILE_SIZE", "65536"))
        td = []
        for ei, e in enumerate(entries):
            n = e["n"]
            for s in range(0, n, tile_size):
                tl = min(tile_size, n - s)
                td.extend((ei, s, tl, e["gid"]))
        if td:
            self.tile_desc_t = torch.tensor(td, dtype=torch.int32, device=device)
            self.total_tiles = len(td) // 4
        else:
            self.tile_desc_t = torch.zeros(4, dtype=torch.int32, device=device)
            self.total_tiles = 0

        self.diag_on = os.environ.get("BLAPO_DIAG", "0").strip().lower() not in {
            "0", "false", "no", "off"}
        bf16_n = NB + (2 * NB if self.diag_on else 0)
        self._bf16_arena = torch.zeros(bf16_n, dtype=torch.bfloat16, device=device)
        self.v_raw = self._bf16_arena[0:NB]
        self.diag = self._bf16_arena[NB:NB + 2 * NB] if self.diag_on else self.v_raw

        ptrs, idxs = [], []
        for e in entries:
            p = e["p"]
            ptrs.extend([p.data_ptr(), 0, self.v_opt.data_ptr(),
                         self.v_raw.data_ptr(), self.T.data_ptr(),
                         self.coef.data_ptr()])
            idxs.extend([e["n"], e["dtype"], e["k"], e["nblocks"],
                         e["block_off"], e["gid"]])
        self.ptrs_t = torch.tensor(ptrs, dtype=torch.int64, device=device)
        self.idxs_t = torch.tensor(idxs, dtype=torch.int32, device=device)
        self.floats_t = torch.zeros(1, dtype=torch.float32, device=device)  # unused FFI F

        # ---- BLAPO Adaptive Execution: workload-driven path selection ----
        workers = default_workers()
        self.grid_count = min(max(1, workers), self.count)
        try:
            cu = int(torch.cuda.get_device_properties(device).multi_processor_count)
        except Exception:
            cu = 42
        report = analyze_groups("runtime-plan", groups, cu_count=cu,
                                worker_cap=max(1, workers))
        self.workload = report.to_dict()
        path_env = os.environ.get("SNOR_R4_PATH", "auto").strip().lower()
        if path_env not in {"auto", "large", "small"}:
            raise RuntimeError(f"[blapo-native] invalid SNOR_R4_PATH={path_env}")
        self.small_eligible = bool(small_workload(report))
        if path_env == "small" and not self.small_eligible:
            raise RuntimeError(
                "[blapo-native] SNOR_R4_PATH=small is invalid for this plan: "
                f"params={report.total_params} blocks={report.total_blocks} "
                f"max_block={report.block_size_max}; the fused kernel only "
                "supports <=4096 elements per block.")
        self.path = ("small" if (path_env == "small" or
                                 (path_env == "auto" and self.small_eligible))
                     else "large")
        self.small_supported = False  # set true if the loaded DLL exports step_s
        self.active_path = self.path

        # gfirst: one block per group owns the group-d double-buffer write.
        self.gfirst_t = torch.zeros(G, dtype=torch.int32, device=device)
        first = {}
        for e in entries:
            gid = e["gid"]
            if gid not in first:
                first[gid] = e["block_off"]
        for gid, v in first.items():
            self.gfirst_t[gid] = int(v)
        # Number of CTAs that touch each group in the one-pass group-RMS kernel.
        self.group_cta_t = torch.zeros(G, dtype=torch.int32, device=device)
        touched = [set() for _ in range(G)]
        for ti, e in enumerate(entries):
            touched[e["gid"]].add(ti % self.grid_count)
        for gid, s in enumerate(touched):
            self.group_cta_t[gid] = max(1, len(s))
        self.counter_t = torch.zeros(G, dtype=torch.int32, device=device)
        # For params with grad=None, point their grad ptr at a zero buffer so
        # the kernel sees g=0 (no false update) instead of reading weights as
        # gradients. Size covers the largest single param in this plan.
        max_n = max(e["n"] for e in entries)
        self._zero_grad_buf = torch.zeros(max_n, dtype=torch.float32, device=device)
        self._init_hyper()

    def _noop_double_buffer_swap(self):
        """R1 Abort: make the pending d-buffer swap a semantic no-op.

        Without this, an aborted step would swap a stale `d_opt_next` into the
        live `d_opt`, corrupting the bias-correction recurrence even though no
        kernel wrote new state.
        """
        with torch.no_grad():
            self.d_opt_next.copy_(self.d_opt)
            self.d_raw_next.copy_(self.d_raw)
        self.d_opt, self.d_opt_next = self.d_opt_next, self.d_opt
        self.d_raw, self.d_raw_next = self.d_raw_next, self.d_raw
        self.active_path = "aborted(no-op)"

    @staticmethod
    def _block_count(p, block_min: int, ratio: float) -> int:
        n = p.numel()
        if p.dim() >= 2:
            m, r = p.shape[-2], p.shape[-1]
            return max(block_min, int(math.ceil(ratio * (m * r) / max(1, m + r))))
        return max(block_min, n)

    def _init_hyper(self):
        h = self.hyper.cpu()
        for gid, g in enumerate(self.opt.param_groups):
            lr = float(g["lr"])
            wd = float(g["weight_decay"])
            a_g = max(0.0, min(1.0, 1.0 - lr * wd))
            vals = [
                lr, float(g["beta_o"]), float(g["beta_r"]),
                float(g["eps"]), float(g["eps_c"]), float(g["d_safe"]),
                a_g, float(g["rho"]), float(g["cap_max"]), float(g["t_min"]),
                float(g["kappa"]), float(g["tau_s"]), float(g["tau_h"]),
                float(g["delta_rate"]), float(g["threshold_max"]),
                float(g["c_g"]), float(g["c_r"]), 1.0, float(g["eps_w"]),
                # slot 19: wd == 0 的精确标志（供 kernel 跳过 a_g 乘法）。
                # 只认严格等于 0，绝不把"很小的 wd"当零。
                1.0 if wd == 0.0 else 0.0,
                # slot 20: eps_c == eps 的精确标志（供 MFO-1 合并 c*inv）。
                # MFO-1 的等价性只在 B == E 即 eps_c == eps 时成立；不等时
                # 一般式仍含除法，没有收益，kernel 自动回落到原路径。
                # eps 不随 lr 变化，所以只在 _init_hyper 写一次，不进 refresh_hyper。
                1.0 if float(g["eps_c"]) == float(g["eps"]) else 0.0,
                # slot 21/22: BLAPO-CX QAP (lambda_max, ramp r_t).
                # 默认 0 => kernel 侧恒等，严格等价旧 BLAPO。
                float(self.opt.cx_lambda_max) if getattr(self.opt, "cx_enabled", False) else 0.0,
                0.0,  # ramp 每步由 refresh_hyper 按 cx_age 更新
                # slot 23/24/25: zero_init_abs_step (native parity with Python ref)
                float(g.get("zero_init_abs_lr", 1.0)),
                float(g.get("zero_init_rms", 1e-3)),
                1.0 if bool(g.get("zero_init_abs_step", False)) else 0.0,
                # slot 26: min_delta_cap (2026-12-21). trust cap 绝对下限，
                # 解决小/新参数 rw≈0 -> dcap≈0 -> 步长锁死。0 = 逐位等价旧行为。
                float(g.get("min_delta_cap", 0.0)),
            ]
            for j, v in enumerate(vals):
                h[gid * _H_STRIDE + j] = v
        self.hyper.copy_(h)

    def refresh_hyper(self):
        lr_vals = []
        wd0_vals = []
        cx_ramps = []
        opt = self.opt
        ages = getattr(opt, "cx_age", [0] * self.G)
        cx_on = bool(getattr(opt, "cx_enabled", False))
        cx_ramp_n = max(1, int(getattr(opt, "cx_ramp", 512)))
        lmax = float(getattr(opt, "cx_lambda_max", 0.0)) if cx_on else 0.0
        for gid, g in enumerate(self.opt.param_groups):
            lr = float(g["lr"])
            wd = float(g["weight_decay"])
            lr_vals.extend([lr, max(0.0, min(1.0, 1.0 - lr * wd))])
            wd0_vals.append(1.0 if wd == 0.0 else 0.0)
            # r_t = min(1, cx_age/N_ramp); age=0 -> ramp=0 -> QAP no-op.
            cx_ramps.append(min(1.0, ages[gid] / cx_ramp_n) if lmax > 0.0 else 0.0)
        t = torch.tensor(lr_vals, dtype=torch.float32, device=self.device)
        idx = torch.arange(self.G, device=self.device) * _H_STRIDE
        self.hyper.index_copy_(0, idx, t[0::2])
        self.hyper.index_copy_(0, idx + 6, t[1::2])
        self.hyper.index_copy_(0, idx + 19,
                               torch.tensor(wd0_vals, dtype=torch.float32,
                                            device=self.device))
        self.hyper.index_copy_(0, idx + 21,
                               torch.full((self.G,), lmax, dtype=torch.float32,
                                          device=self.device))
        self.hyper.index_copy_(0, idx + 22,
                               torch.tensor(cx_ramps, dtype=torch.float32,
                                            device=self.device))

    def recalib(self, ext):
        """Full re-calibration of the cached group norm S_g from live weights.

        Required when weights are modified externally (checkpoint load, EMA
        swap, weight interpolation) or when the parameter-group composition
        changes. During the normal step path the norm is maintained exactly
        by the update stream, so this is only needed on explicit external edits.
        """
        if self.tiled_init and ext.has_tiled_init and self.total_tiles > 0:
            ext.ine_init_tiled(self.ptrs_t.data_ptr(), self.idxs_t.data_ptr(),
                               self.tile_desc_t.data_ptr(), self.hyper.data_ptr(),
                               self.S_group.data_ptr(), self.rcount.data_ptr(),
                               self.rgroup.data_ptr(), self.total_tiles, self.G)
        else:
            ext.ine_init(self.ptrs_t.data_ptr(), self.idxs_t.data_ptr(),
                         self.hyper.data_ptr(), self.S_group.data_ptr(),
                         self.rcount.data_ptr(), self.rgroup.data_ptr(),
                         self.count, self.G)
        self._ine_ready = True

    # ---------------------------------------------------------------- 状态序列化
    def signature(self) -> list:
        """块布局签名：加载时必须完全一致，否则状态会错位到别的参数上。"""
        return [(int(e["n"]), int(e["k"]), int(e["gid"])) for e in self.entries]

    def native_state_dict(self) -> dict:
        """把 native 侧状态导出为 CPU 张量（可进 torch.save / ckpt）。

        契约此前记录"native 状态在 NativeBlapoPlan 内部、不进 state_dict"，
        导致续训/迁移会静默丢失 EMA 与 INE 范数。这里补齐。
        """
        def c(t):
            return t.detach().to("cpu").clone()
        return dict(
            signature=self.signature(),
            v_opt=c(self.v_opt),
            bf16_arena=c(self._bf16_arena),
            T=c(self.T),
            coef=c(self.coef),
            d_opt=c(self.d_opt),
            d_raw=c(self.d_raw),
            d_opt_next=c(self.d_opt_next),
            d_raw_next=c(self.d_raw_next),
            S_group=c(self.S_group),
            rcount=c(self.rcount),
            rgroup=c(self.rgroup),
            S_partial=c(self.S_partial),
            hyper=c(self.hyper),
            diag_on=bool(self.diag_on),
            applied_steps=int(getattr(self.opt, "applied_steps", 0)),
        )

    def load_native_state(self, sd: dict) -> None:
        """恢复 native 状态；签名/形状不符直接报错，绝不静默错位。"""
        sig = sd.get("signature")
        if sig is not None and list(sig) != self.signature():
            raise RuntimeError(
                "[blapo-native] 状态签名不匹配：ckpt 的块布局与当前参数不同。"
                f"ckpt={list(sig)[:4]}... current={self.signature()[:4]}... "
                "拒绝加载（静默错位会让训练从错误状态继续）。")
        if bool(sd.get("diag_on", False)) != bool(self.diag_on):
            raise RuntimeError(
                f"[blapo-native] diag_on 不一致：ckpt={sd.get('diag_on')} "
                f"current={self.diag_on}。请用同一 BLAPO_DIAG 设置恢复。")
        with torch.no_grad():
            for key, buf in (("v_opt", self.v_opt), ("bf16_arena", self._bf16_arena),
                             ("T", self.T), ("coef", self.coef),
                             ("d_opt", self.d_opt), ("d_raw", self.d_raw),
                             ("d_opt_next", self.d_opt_next),
                             ("d_raw_next", self.d_raw_next),
                             ("S_group", self.S_group), ("rcount", self.rcount),
                             ("rgroup", self.rgroup), ("S_partial", self.S_partial),
                             ("hyper", self.hyper)):
                src = sd.get(key)
                if src is None:
                    continue
                if tuple(src.shape) != tuple(buf.shape):
                    raise RuntimeError(
                        f"[blapo-native] {key} 形状不符：ckpt={tuple(src.shape)} "
                        f"current={tuple(buf.shape)}")
                buf.copy_(src.to(device=buf.device, dtype=buf.dtype))
        self.opt.applied_steps = int(sd.get("applied_steps", self.opt.applied_steps))

    # ---- optimizer state persistence (2026-12-15 cross-repo port) ----
    # export by parameter NAME; when the parameter set matches exactly restore
    # S_group directly (INE ready), otherwise recalibrate on the first step.
    def export_state(self):
        nb = self.total_blocks
        return {
            "version": 1,
            "names": list(self.names),
            "nblocks": list(self.nblocks_list),
            "G": int(self.G),
            "v_opt": self.v_opt[:nb].detach().to("cpu").clone(),
            "T": self.T[:nb].detach().to("cpu").clone(),
            "coef": self.coef[:2 * nb].detach().to("cpu").clone(),
            "v_raw": self.v_raw[:nb].detach().to("cpu").clone(),
            "d_opt": self.d_opt.detach().to("cpu").clone(),
            "d_raw": self.d_raw.detach().to("cpu").clone(),
            "S_group": self.S_group.detach().to("cpu").clone(),
        }

    def import_state(self, sd):
        if not isinstance(sd, dict) or "names" not in sd:
            return 0
        old_names = list(sd.get("names") or [])
        old_nb = [int(x) for x in (sd.get("nblocks") or [])]
        if len(old_names) != len(old_nb):
            return 0
        v_opt = sd.get("v_opt"); T = sd.get("T")
        coef = sd.get("coef"); v_raw = sd.get("v_raw")
        if not (torch.is_tensor(v_opt) and torch.is_tensor(T)
                and torch.is_tensor(coef) and torch.is_tensor(v_raw)):
            return 0
        old_off = {}
        off = 0
        for nm, nb in zip(old_names, old_nb):
            old_off[nm] = (off, nb)
            off += nb
        exact = (old_names == self.names and old_nb == self.nblocks_list
                 and v_opt.numel() == self.total_blocks)
        restored = 0
        if exact:
            nb = self.total_blocks
            self.v_opt[:nb].copy_(v_opt.to(self.device, self.v_opt.dtype))
            self.T[:nb].copy_(T.to(self.device, self.T.dtype))
            self.coef[:2 * nb].copy_(coef.to(self.device, self.coef.dtype))
            self.v_raw[:nb].copy_(v_raw.to(self.device, self.v_raw.dtype))
            restored = len(self.entries)
        else:
            for e in self.entries:
                hit = old_off.get(e["name"])
                if hit is None:
                    continue
                o, nb = hit
                if nb != e["nblocks"]:
                    continue
                d0 = e["block_off"]; d1 = d0 + nb
                self.v_opt[d0:d1].copy_(
                    v_opt[o:o + nb].to(self.device, self.v_opt.dtype))
                self.T[d0:d1].copy_(T[o:o + nb].to(self.device, self.T.dtype))
                self.coef[2 * d0:2 * d1].copy_(
                    coef[2 * o:2 * o + 2 * nb].to(self.device, self.coef.dtype))
                self.v_raw[d0:d1].copy_(
                    v_raw[o:o + nb].to(self.device, self.v_raw.dtype))
                restored += 1
        d_opt = sd.get("d_opt"); d_raw = sd.get("d_raw")
        if (torch.is_tensor(d_opt) and torch.is_tensor(d_raw)
                and d_opt.numel() == self.G and d_raw.numel() == self.G):
            self.d_opt.copy_(d_opt.to(self.device, self.d_opt.dtype))
            self.d_raw.copy_(d_raw.to(self.device, self.d_raw.dtype))
            self.d_opt_next.copy_(self.d_opt)
            self.d_raw_next.copy_(self.d_raw)
        s_group = sd.get("S_group")
        if exact and torch.is_tensor(s_group) and s_group.numel() == self.G:
            self.S_group.copy_(s_group.to(self.device, self.S_group.dtype))
            self._ine_ready = True
        else:
            self._ine_ready = False
        return restored

    def step(self, ext, commit: bool = True):
        """Issue the fused kernel(s).

        R1: `commit=False` means the transaction was aborted before any state
        mutation. We never call a kernel in that case from BLAPO.step(); the
        parameter is kept so the double-buffer contract is explicit: when a
        device-side gate skips a kernel, the Python swap must be a semantic
        no-op, achieved by copying d -> d_next before swapping.
        """
        if not commit:
            self._noop_double_buffer_swap()
            return
        grads = []
        for e in self.entries:
            gp = e["p"].grad
            # Zero buffer for missing grads: kernel reads g=0, no false update,
            # and no NaN/weight-as-gradient contamination.
            grads.append(gp.data_ptr() if gp is not None
                         else self._zero_grad_buf.data_ptr())
        gp_t = torch.tensor(grads, dtype=torch.int64, device=self.device)
        self.ptrs_t[1::_I_STRIDE].copy_(gp_t)
        self.refresh_hyper()

        # ---- INE path: shared incremental norm engine (default) ----
        use_ine = self.ine_enabled and ext.has_ine
        if use_ine:
            if not self._ine_ready:
                self.recalib(ext)
            use_small = (self.path == "small" and self.small_supported
                         and ext.has_small)
            if use_small:
                ext.step_s_ine(self.ptrs_t.data_ptr(), self.idxs_t.data_ptr(),
                               self.hyper.data_ptr(), self.S_partial.data_ptr(),
                               self.rcount.data_ptr(), self.rgroup.data_ptr(),
                               self.S_group.data_ptr(), self.d_opt.data_ptr(),
                               self.d_raw.data_ptr(), self.d_opt_next.data_ptr(),
                               self.d_raw_next.data_ptr(), self.gfirst_t.data_ptr(),
                               self.diag.data_ptr(), self.count, self.G,
                               self.total_blocks, self.ine_W, int(self.diag_on),
                               lowlds=self.s_lowlds)
                self.d_opt, self.d_opt_next = self.d_opt_next, self.d_opt
                self.d_raw, self.d_raw_next = self.d_raw_next, self.d_raw
                self.active_path = "small+ine" + ("_lowlds" if self.s_lowlds else "")
            else:
                ext.step_ine(self.ptrs_t.data_ptr(), self.idxs_t.data_ptr(),
                             self.hyper.data_ptr(), self.S_partial.data_ptr(),
                             self.rcount.data_ptr(), self.rgroup.data_ptr(),
                             self.S_group.data_ptr(), self.d_opt.data_ptr(),
                             self.d_raw.data_ptr(), self.diag.data_ptr(),
                             self.count, self.G, self.total_blocks,
                             self.ine_W, int(self.diag_on))
                self.active_path = "large+ine"
            return

        # ---- v4 rollback path (SNOR_INE=0) ----
        use_small = self.path == "small" and self.small_supported and ext.has_small
        if use_small:
            ext.step_s(self.ptrs_t.data_ptr(), self.idxs_t.data_ptr(),
                       self.floats_t.data_ptr(), self.hyper.data_ptr(),
                       self.rsum.data_ptr(), self.rcount.data_ptr(),
                       self.rgroup.data_ptr(), self.d_opt.data_ptr(),
                       self.d_raw.data_ptr(), self.d_opt_next.data_ptr(),
                       self.d_raw_next.data_ptr(), self.gfirst_t.data_ptr(),
                       self.diag.data_ptr(), self.counter_t.data_ptr(),
                       self.group_cta_t.data_ptr(), self.count, self.G,
                       self.total_blocks, int(self.diag_on))
            # Commit double-buffered recurrence: next step reads the new d.
            self.d_opt, self.d_opt_next = self.d_opt_next, self.d_opt
            self.d_raw, self.d_raw_next = self.d_raw_next, self.d_raw
            self.active_path = "small"
        else:
            ext.step(self.ptrs_t.data_ptr(), self.idxs_t.data_ptr(),
                     self.floats_t.data_ptr(), self.hyper.data_ptr(),
                     self.rsum.data_ptr(), self.rcount.data_ptr(),
                     self.rgroup.data_ptr(), self.d_opt.data_ptr(),
                     self.d_raw.data_ptr(), self.diag.data_ptr(), self.count,
                     self.G, self.total_blocks, int(self.diag_on))
            self.active_path = "large"
