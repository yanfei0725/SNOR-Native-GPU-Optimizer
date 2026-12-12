"""SNOR Adafactor: native HIP execution with GPU-resident scalar control.

This optimizer matches torch.optim.Adafactor semantics, but removes the per-step
GPU->CPU synchronizations used by the reference implementation (step.item(),
param.norm().item(), update.norm().item()). All scalar quantities are kept as
float32 device tensors and consumed directly by the HIP kernels.

Requires ROCm torch 2.15+ and the raw HIP extension in snor/native/.
"""

from __future__ import annotations

import math
import os
from pathlib import Path
from typing import Any, Dict, Iterable, Optional, Tuple

import torch
from torch.utils.cpp_extension import ROCM_HOME, load

_NATIVE_EXT = None


def _dtype_code(dtype: torch.dtype) -> int:
    if dtype == torch.float32:
        return 0
    if dtype == torch.bfloat16:
        return 1
    if dtype == torch.float16:
        return 2
    raise TypeError(f"[snor] unsupported dtype for native Adafactor: {dtype}")


class _CtypesSNORExt:
    """Windows/ROCm FFI backend backed by snor_adafactor_ffi.dll."""

    def __init__(self, dll_path: Path):
        import ctypes
        self._ctypes = ctypes
        self._dll = ctypes.CDLL(str(dll_path))
        U = ctypes.c_ulonglong
        I = ctypes.c_int
        F = ctypes.c_float
        names = {
            "set_workers": [I],
            "group_param_norm": [U, U, I, I],
            "group_scalar_pre1": [U, U, I],
            "group_scalar_coef": [U, U, I],
            "group_row_col": [U, U, I, I, I],
            "group_row_var_mean": [U, U, I, I],
            "group_update_norm": [U, U, I, I],
            "group_factored_final": [U, U, I, I],
            "group_vector_var_update": [U, U, I, I],
            "group_vector_update_norm": [U, U, I, I],
            "group_vector_final": [U, U, I, I],
            "scalar_pre1": [U, U, U, U, U, F, F, F, F],
            "scalar_coef": [U, U, U, F],
            "param_norm_sq": [U, I, I, U],
            "row_col_update": [U, U, U, I, I, I, I, U, I, F],
            "row_var_mean": [U, I, I, I, U],
            "factored_update_norm": [U, U, U, U, I, I, I, I, F, F, F, U],
            "factored_final": [U, U, U, U, U, I, I, I, I, F, F, F, U, F],
            "vector_var_update": [U, U, I, I, U, F],
            "vector_update_norm": [U, U, I, I, F, F, U],
            "vector_final": [U, U, U, I, I, F, F, U, F],
        }
        self._fn = {}
        for name, argtypes in names.items():
            fn = getattr(self._dll, "snor_" + name)
            fn.argtypes = argtypes
            fn.restype = None
            self._fn[name] = fn

    @staticmethod
    def _stream(_stream):
        # The FFI DLL launches on HIP default stream; PyTorch uses default stream here.
        return None

    def set_workers(self, workers):
        self._fn["set_workers"](int(workers))

    def group_param_norm(self, ints, floats, count, total_tiles, _stream):
        self._fn["group_param_norm"](ints, floats, count, total_tiles)

    def group_scalar_pre1(self, ints, floats, count, _stream):
        self._fn["group_scalar_pre1"](ints, floats, count)

    def group_scalar_coef(self, ints, floats, count, _stream):
        self._fn["group_scalar_coef"](ints, floats, count)

    def group_row_col(self, ints, floats, count, total_work, phase, _stream):
        self._fn["group_row_col"](ints, floats, count, total_work, phase)

    def group_row_var_mean(self, ints, floats, count, total_work, _stream):
        self._fn["group_row_var_mean"](ints, floats, count, total_work)

    def group_update_norm(self, ints, floats, count, total_tiles, _stream):
        self._fn["group_update_norm"](ints, floats, count, total_tiles)

    def group_factored_final(self, ints, floats, count, total_tiles, _stream):
        self._fn["group_factored_final"](ints, floats, count, total_tiles)

    def group_vector_var_update(self, ints, floats, count, total_tiles, _stream):
        self._fn["group_vector_var_update"](ints, floats, count, total_tiles)

    def group_vector_update_norm(self, ints, floats, count, total_tiles, _stream):
        self._fn["group_vector_update_norm"](ints, floats, count, total_tiles)

    def group_vector_final(self, ints, floats, count, total_tiles, _stream):
        self._fn["group_vector_final"](ints, floats, count, total_tiles)

    def scalar_pre1(self, step, p_norm_sq, beta, rho, alpha,
                    lr, beta2_decay, eps2, inv_sqrt_n, _stream):
        self._fn["scalar_pre1"](
            step, p_norm_sq, beta, rho, alpha,
            lr, beta2_decay, eps2, inv_sqrt_n)

    def scalar_coef(self, alpha, u_norm_sq, coef, denom_scale, _stream):
        self._fn["scalar_coef"](alpha, u_norm_sq, coef, denom_scale)

    def param_norm_sq(self, p, n, dtype, out, _stream):
        self._fn["param_norm_sq"](p, n, dtype, out)

    def row_col_update(self, grad, row, col, dtype, M, R, C, beta, phase, sign, _stream):
        self._fn["row_col_update"](grad, row, col, dtype, M, R, C, beta, phase, sign)

    def row_var_mean(self, row, dtype, M, R, out, _stream):
        self._fn["row_var_mean"](row, dtype, M, R, out)

    def factored_update_norm(self, grad, row, col, row_mean, dtype, M, R, C,
                             eps1, eps1sq, sign, out, _stream):
        self._fn["factored_update_norm"](
            grad, row, col, row_mean, dtype, M, R, C, eps1, eps1sq, sign, out)

    def factored_final(self, param, grad, row, col, row_mean, dtype, M, R, C,
                       eps1, eps1sq, sign, coef, wd_factor, _stream):
        self._fn["factored_final"](
            param, grad, row, col, row_mean, dtype, M, R, C,
            eps1, eps1sq, sign, coef, wd_factor)

    def vector_var_update(self, grad, var, dtype, n, beta, sign, _stream):
        self._fn["vector_var_update"](grad, var, dtype, n, beta, sign)

    def vector_update_norm(self, grad, var, dtype, n, eps1sq, sign, out, _stream):
        self._fn["vector_update_norm"](grad, var, dtype, n, eps1sq, sign, out)

    def vector_final(self, param, grad, var, dtype, n, eps1sq, sign, coef,
                     wd_factor, _stream):
        self._fn["vector_final"](param, grad, var, dtype, n, eps1sq, sign, coef, wd_factor)


def _get_ext():
    global _NATIVE_EXT
    if _NATIVE_EXT is not None:
        return _NATIVE_EXT
    if not torch.version.hip:
        raise RuntimeError("[snor] SNORAdafactor requires ROCm/HIP torch")

    here = Path(__file__).resolve().parent / "native"

    # Windows: use the prebuilt FFI DLL. torch 2.9 Windows cpp_extension with
    # pybind pulls MSVC <cmath>, which conflicts with ROCm clang HIP wrapper.
    if os.name == "nt":
        dll_path = here / "snor_adafactor_ffi.dll"
        if not dll_path.exists():
            raise FileNotFoundError(
                f"[snor] missing Windows SNOR DLL: {dll_path} "
                "(build with native/build_snor_adafactor_ffi_win.bat)"
            )
        _NATIVE_EXT = _CtypesSNORExt(dll_path)
        return _NATIVE_EXT

    src = here / "snor_adafactor_kernels.cu"
    if not src.exists():
        raise FileNotFoundError(src)

    ninja_dir = str(Path(torch.__file__).resolve().parent.parent / "bin")
    os.environ["PATH"] = ninja_dir + os.pathsep + os.environ.get("PATH", "")

    device_lib = Path(ROCM_HOME) / "lib" / "llvm" / "amdgcn" / "bitcode"
    real_hip_lib = Path(ROCM_HOME) / "lib" / "libamdhip64.so.7"
    if not device_lib.is_dir() or not real_hip_lib.exists():
        raise RuntimeError(f"[snor] incomplete ROCm SDK: {ROCM_HOME}")

    link_dir = here / "_link"
    link_dir.mkdir(exist_ok=True)
    soname_link = link_dir / "libamdhip64.so"
    if not soname_link.exists():
        soname_link.symlink_to(real_hip_lib)

    build_dir = os.environ.get("SNOR_NATIVE_BUILD_DIR") or str(here / "_build")
    _NATIVE_EXT = load(
        name="snor_adafactor_native",
        sources=[str(src)],
        extra_cflags=["-O3"],
        extra_cuda_cflags=["-O3", f"--rocm-device-lib-path={device_lib}"],
        extra_ldflags=[f"-L{link_dir}", f"-Wl,-rpath,{real_hip_lib.parent}"],
        build_directory=build_dir,
        verbose=False,
    )
    return _NATIVE_EXT


def _scalar(value: float, device: torch.device) -> torch.Tensor:
    return torch.tensor(float(value), dtype=torch.float32, device=device)


def _leading_product(shape: torch.Size) -> int:
    if len(shape) <= 2:
        return 1
    n = 1
    for s in shape[:-2]:
        n *= int(s)
    return max(n, 1)


class SNORAdafactor(torch.optim.Optimizer):
    """GPU-resident native Adafactor.

    Args mirror torch.optim.Adafactor. `native=True` enables HIP kernels;
    `native=False` delegates to torch.optim.Adafactor for A/B rollback.
    """

    def __init__(
        self,
        params: Iterable,
        lr: float = 1e-2,
        beta2_decay: float = -0.8,
        eps: Tuple[Optional[float], float] = (None, 1e-3),
        weight_decay: float = 0.0,
        d: float = 1.0,
        foreach: Optional[bool] = None,
        maximize: bool = False,
        native: bool = True,
    ):
        if lr < 0.0:
            raise ValueError(f"[snor] invalid lr: {lr}")
        if d <= 0.0:
            raise ValueError(f"[snor] invalid d: {d}")
        if not isinstance(eps, (tuple, list)) or len(eps) != 2:
            raise ValueError("[snor] eps must be a 2-tuple (eps1, eps2)")
        defaults = dict(
            lr=lr,
            beta2_decay=beta2_decay,
            eps=eps,
            weight_decay=weight_decay,
            d=d,
            foreach=foreach,
            maximize=maximize,
        )
        super().__init__(params, defaults)
        self.native = bool(native)
        # Sum-State algebra: R_i=EMA(sum_j X), C_j=EMA(sum_i X), T=EMA(sum_ij X).
        # Strictly equivalent to mean-state when eps/floor scaling is kept.
        def _env_flag(name, default=True):
            return os.environ.get(name, "1" if default else "0").strip().lower() not in {
                "0", "false", "no", "off"
            }
        self._sum_state = _env_flag("SNOR_SUM_STATE")
        # Strictly equivalent separable rsqrt scaling: inv_v = sqrt(T)*rsqrt(R)*rsqrt(C).
        self._separable = _env_flag("SNOR_SEPARABLE")
        self._fallback = None
        if not self.native:
            self._fallback = torch.optim.Adafactor(
                params,
                lr=lr,
                beta2_decay=beta2_decay,
                eps=eps,
                weight_decay=weight_decay,
                d=d,
                foreach=foreach,
                maximize=maximize,
            )

    def __setstate__(self, state: Dict[str, Any]) -> None:
        super().__setstate__(state)
        self.native = bool(state.get("native", getattr(self, "native", True)))
        self._sum_state = bool(state.get("sum_state", getattr(self, "_sum_state", True)))
        self._separable = bool(state.get("separable", getattr(self, "_separable", True)))
        for group in self.param_groups:
            for p in group["params"]:
                st = self.state.get(p, None)
                if not st:
                    continue
                step = st.get("step", None)
                if step is not None and not torch.is_tensor(step):
                    st["step"] = _scalar(float(step), p.device)
                elif step is not None and step.device != p.device:
                    st["step"] = step.to(device=p.device, dtype=torch.float32)

    def _init_state(self, p: torch.Tensor, st: Dict[str, Any]) -> None:
        if len(st) == 0:
            st["step"] = _scalar(0.0, p.device)
            if p.ndim > 1:
                row_shape = list(p.shape)
                row_shape[-1] = 1
                col_shape = list(p.shape)
                col_shape[-2] = 1
                st["row_var"] = torch.zeros(row_shape, dtype=p.dtype, device=p.device)
                st["col_var"] = torch.zeros(col_shape, dtype=p.dtype, device=p.device)
            else:
                st["variance"] = torch.zeros_like(p)
        st.setdefault("step", _scalar(0.0, p.device))
        if st["step"].device != p.device or st["step"].dtype != torch.float32:
            st["step"] = st["step"].to(device=p.device, dtype=torch.float32)

    def _scratch(self, p: torch.Tensor, st: Dict[str, Any]) -> Dict[str, torch.Tensor]:
        cache = st.setdefault("_snor_scratch", {})
        device = p.device
        if "beta" not in cache:
            cache["beta"] = _scalar(0.0, device)
            cache["rho"] = _scalar(0.0, device)
            cache["alpha"] = _scalar(0.0, device)
            cache["coef"] = _scalar(0.0, device)
            cache["p_norm_sq"] = _scalar(0.0, device)
            cache["u_norm_sq"] = _scalar(0.0, device)
        if p.ndim > 1:
            m = _leading_product(p.shape)
            row_mean = cache.get("row_mean")
            if row_mean is None or row_mean.numel() != m:
                cache["row_mean"] = torch.zeros(m, dtype=torch.float32, device=device)
        return cache

    @torch.no_grad()
    def _collect_grouped_entries(self):
        """Collect tensors that have grads; validate layout once per step."""
        factored, vector = [], []
        device = None
        for group in self.param_groups:
            lr = float(group["lr"])
            beta2_decay = float(group["beta2_decay"])
            eps1_cfg, eps2_cfg = group["eps"]
            weight_decay = float(group["weight_decay"])
            d = float(group["d"])
            grad_sign = -1.0 if bool(group["maximize"]) else 1.0
            eps2 = float(eps2_cfg)

            for p in group["params"]:
                if p.grad is None:
                    continue
                grad = p.grad
                if grad.is_sparse or p.is_complex():
                    raise RuntimeError("[snor] sparse/complex grads unsupported")
                if not p.is_contiguous() or not grad.is_contiguous():
                    raise RuntimeError("[snor] params/grads must be contiguous")
                if p.device.type != "cuda" or grad.device != p.device:
                    raise RuntimeError("[snor] CUDA/HIP tensors required")
                if device is None:
                    device = p.device
                elif device != p.device:
                    raise RuntimeError("[snor] multi-device grouped step unsupported")

                st = self.state[p]
                self._init_state(p, st)
                sc = self._scratch(p, st)
                code = _dtype_code(p.dtype)
                if code != _dtype_code(grad.dtype):
                    raise RuntimeError("[snor] param/grad dtype mismatch")
                eps1 = float(torch.finfo(p.dtype).eps) if eps1_cfg is None else float(eps1_cfg)
                n = p.numel()
                inv_sqrt_n = 1.0 / math.sqrt(float(n))
                entry = dict(
                    p=p, st=st, sc=sc, code=code, eps1=eps1,
                    eps1sq=eps1 * eps1, eps2=eps2, n=n, inv_sqrt_n=inv_sqrt_n,
                    lr=lr, beta2_decay=beta2_decay, grad_sign=grad_sign,
                    wd_factor=1.0 - lr * weight_decay,
                    denom_scale=inv_sqrt_n / max(d, 1e-12),
                    M=1, R=1, C=1,
                )
                if p.ndim > 1:
                    entry["factored"] = True
                    entry["R"] = int(p.shape[-2])
                    entry["C"] = int(p.shape[-1])
                    entry["M"] = _leading_product(p.shape)
                    factored.append(entry)
                else:
                    entry["factored"] = False
                    vector.append(entry)
        return factored, vector, device

    def _hyper_sig(self):
        """Immutable snapshot of all tuning knobs across param groups.

        Included in the static-plan signature so an LR scheduler (or manual
        lr/weight_decay change) invalidates cached descriptor floats instead of
        silently optimising with stale hyper-parameters. Level-2 requirement.
        """
        out = [bool(getattr(self, "_sum_state", True)),
               bool(getattr(self, "_separable", True))]
        for g in self.param_groups:
            eps = g["eps"]
            out.append((float(g["lr"]), float(g["beta2_decay"]),
                        float(eps[0]) if eps[0] is not None else None,
                        float(eps[1]), float(g["weight_decay"]),
                        float(g["d"]), bool(g["maximize"]),
                        len(g["params"])))
        return tuple(out)

    def _build_static_plan(self, factored, vector, device, ext):
        """Build GPU-resident descriptors ONCE; reuse on every later step.

        Static: state/scratch/norm pointers, geometry, offsets, all floats.
        Dynamic: only the grad pointer of each entry (grads are reallocated
        by zero_grad(set_to_none=True)), updated in-place via a strided copy.
        """
        SNOR_STRIDE = 21
        entries = factored + vector
        for i, e in enumerate(entries):
            e["idx"] = i
        n_entries = len(entries)
        # Full-coverage partial slots: one slot per 256-element tile. Every slot
        # is written every step, so no zero_() kernel and no atomic contention.
        n_norm_slots = sum((int(e["n"]) + 255) // 256 for e in entries)
        pnorm = torch.zeros(n_norm_slots, dtype=torch.float32, device=device)
        unorm = torch.zeros(n_norm_slots, dtype=torch.float32, device=device)

        def split_buckets(items):
            out = {}
            for e in items:
                out.setdefault(int(math.log2(max(e["n"], 1))), []).append(e)
            return out

        def make_bucket(items):
            elem_off = row_off = col_off = mean_off = 0
            for e in items:
                e["elem_off"] = elem_off
                elem_off += (e["n"] + 255) // 256
                if e["factored"]:
                    M, R, C = e["M"], e["R"], e["C"]
                    e["row_off"] = row_off
                    row_off += M * R
                    e["col_off"] = col_off
                    col_off += M * C
                    e["mean_off"] = mean_off
                    mean_off += M
                else:
                    e["row_off"] = e["col_off"] = e["mean_off"] = 0
            ints, floats = [], []
            for e in items:
                st, sc = e["st"], e["sc"]
                if e["factored"]:
                    state0, state1 = st["row_var"], st["col_var"]
                    row_mean = sc["row_mean"]
                else:
                    state0 = state1 = st["variance"]
                    row_mean = state0
                ints.extend([
                    e["p"].data_ptr(), e["p"].grad.data_ptr(), state0.data_ptr(),
                    state1.data_ptr(), row_mean.data_ptr(), st["step"].data_ptr(),
                    pnorm[e["elem_off"]].data_ptr(), unorm[e["elem_off"]].data_ptr(),
                    sc["beta"].data_ptr(), sc["rho"].data_ptr(),
                    sc["alpha"].data_ptr(), sc["coef"].data_ptr(),
                    e["n"], e["M"], e["R"], e["C"], e["code"],
                    e["elem_off"], e["row_off"], e["col_off"], e["mean_off"],
                ])
                floats.extend([
                    e["lr"], e["beta2_decay"], e["eps2"], e["eps1"],
                    e["eps1sq"], e["grad_sign"], e["wd_factor"],
                    e["inv_sqrt_n"], e["denom_scale"],
                    float((1 if getattr(self, "_sum_state", True) else 0)
                          | (2 if getattr(self, "_separable", True) else 0)),
                ])
            ints_t = torch.tensor(ints, dtype=torch.int64, device=device)
            floats_t = torch.tensor(floats, dtype=torch.float32, device=device)
            return dict(
                items=items, ints_t=ints_t, floats_t=floats_t,
                ints=ints_t.data_ptr(), floats=floats_t.data_ptr(),
                count=len(items), is_factored=items[0]["factored"],
                total_elem=elem_off, total_row=row_off,
                total_col=col_off, total_mean=mean_off,
            )

        buckets = [make_bucket(b) for b in split_buckets(factored).values()]
        buckets += [make_bucket(b) for b in split_buckets(vector).values()]
        sig = (n_entries, tuple(e["p"].data_ptr() for e in entries),
               device.index, self._hyper_sig())
        plan = dict(
            sig=sig, buckets=buckets, pnorm=pnorm, unorm=unorm,
            stride=SNOR_STRIDE, device=device,
        )
        self._group_static = plan
        print(f"[snor][static-plan] built buckets={len(buckets)} "
              f"entries={n_entries} buffers resident on GPU", flush=True)
        return plan

    @torch.no_grad()
    def _step_grouped(self, ext) -> None:
        skip = int(os.environ.get("SNOR_GROUP_SKIP", "0"))
        dbg = os.environ.get("SNOR_GROUP_DEBUG") == "1"
        prof = os.environ.get("SNOR_PROFILE") == "1"
        if prof:
            import time as _time

        factored, vector, device = self._collect_grouped_entries()
        if device is None:
            return

        # Static Grid-Stride Worker Pool: W = CU_count * r, fixed and never
        # scaled with task count. Query CU once; r tunable via env (1/2/4/8).
        if not hasattr(self, "_snor_workers"):
            try:
                cus = torch.cuda.get_device_properties(device).multi_processor_count
            except Exception:
                cus = 64
            ratio = max(1, min(8, int(os.environ.get("SNOR_WORKER_RATIO", "4"))))
            self._snor_workers = max(64, cus * ratio)
            print(f"[snor][worker-pool] CU={cus} r={ratio} W={self._snor_workers}",
                  flush=True)
        if hasattr(ext, "set_workers"):
            ext.set_workers(self._snor_workers)

        # Build descriptors ONCE. Rebuild only if the parameter set changes.
        entries = factored + vector
        sig = (len(entries), tuple(e["p"].data_ptr() for e in entries),
               device.index, self._hyper_sig())
        plan = getattr(self, "_group_static", None)
        if plan is None or plan.get("sig") != sig:
            plan = self._build_static_plan(factored, vector, device, ext)
        # pnorm/unorm partial slots are fully overwritten by the tile kernels;
        # no zero_() barrier is needed (guide §5A full-coverage write).

        # Only dynamic field: grad pointer. One small H2D + strided copy per
        # bucket replaces the old full descriptor rebuild (~0.9s -> ~0.02s).
        if prof:
            t_copy = _time.perf_counter()
        stride = plan["stride"]
        for b in plan["buckets"]:
            gp = torch.tensor(
                [e["p"].grad.data_ptr() for e in b["items"]],
                dtype=torch.int64, device=device)
            b["ints_t"][1::stride].copy_(gp)
        if prof:
            print(f"[snor][profile] grad_ptr_update_ms="
                  f"{(_time.perf_counter()-t_copy)*1000:.1f} "
                  f"buckets={len(plan['buckets'])}", flush=True)

        stream_obj = torch.cuda.current_stream(device)
        cuda_stream = stream_obj.cuda_stream
        stream = cuda_stream if isinstance(cuda_stream, int) else cuda_stream()

        for b in plan["buckets"]:
            ints, floats, count = b["ints"], b["floats"], b["count"]
            is_factored = b["is_factored"]
            total_elem = b["total_elem"]
            if dbg:
                print(f"[SNOR][bucket] factored={is_factored} count={count} "
                      f"tiles={total_elem} row={b['total_row']} "
                      f"col={b['total_col']} mean={b['total_mean']}", flush=True)
            ext.group_param_norm(ints, floats, count, total_elem, stream)
            ext.group_scalar_pre1(ints, floats, count, stream)
            if is_factored:
                if not (skip & 1):
                    ext.group_row_col(ints, floats, count, b["total_row"], 0, stream)
                    ext.group_row_col(ints, floats, count, b["total_col"], 1, stream)
                    ext.group_row_var_mean(ints, floats, count, b["total_mean"], stream)
                if not (skip & 2):
                    ext.group_update_norm(ints, floats, count, total_elem, stream)
                if not (skip & 8):
                    ext.group_scalar_coef(ints, floats, count, stream)
                if not (skip & 4):
                    ext.group_factored_final(ints, floats, count, total_elem, stream)
            else:
                if not (skip & 1):
                    ext.group_vector_var_update(ints, floats, count, total_elem, stream)
                if not (skip & 2):
                    ext.group_vector_update_norm(ints, floats, count, total_elem, stream)
                if not (skip & 8):
                    ext.group_scalar_coef(ints, floats, count, stream)
                if not (skip & 4):
                    ext.group_vector_final(ints, floats, count, total_elem, stream)


    @torch.no_grad()
    def step(self, closure=None):
        loss = None
        if closure is not None:
            with torch.enable_grad():
                loss = closure()

        if not self.native:
            assert self._fallback is not None
            return self._fallback.step()

        ext = _get_ext()
        # Grouped multi-tensor path is still under validation: descriptor lifetime
        # and grid/bucket scheduling were fixed, but full A/B has not passed yet.
        # Keep the proven per-tensor kernel path as the default for correctness.
        if os.environ.get("SNOR_USE_GROUPED", "0") == "1" and hasattr(ext, "group_param_norm"):
            self._step_grouped(ext)
            return loss
        for group in self.param_groups:
            lr = float(group["lr"])
            beta2_decay = float(group["beta2_decay"])
            eps1_cfg, eps2_cfg = group["eps"]
            weight_decay = float(group["weight_decay"])
            d = float(group["d"])
            maximize = bool(group["maximize"])
            grad_sign = -1.0 if maximize else 1.0

            for p in group["params"]:
                if p.grad is None:
                    continue
                grad = p.grad
                if grad.is_sparse:
                    raise RuntimeError("[snor] sparse gradients are not supported")
                if p.is_complex():
                    raise RuntimeError("[snor] complex parameters are not supported")
                if not p.is_contiguous() or not grad.is_contiguous():
                    raise RuntimeError("[snor] params/grads must be contiguous")
                if p.device.type != "cuda" or grad.device != p.device:
                    raise RuntimeError("[snor] CUDA/HIP tensors required")

                st = self.state[p]
                self._init_state(p, st)
                sc = self._scratch(p, st)

                code = _dtype_code(p.dtype)
                if code != _dtype_code(grad.dtype):
                    raise RuntimeError("[snor] param/grad dtype mismatch")
                eps1 = float(torch.finfo(p.dtype).eps) if eps1_cfg is None else float(eps1_cfg)
                eps1sq = eps1 * eps1
                eps2 = float(eps2_cfg)
                n = p.numel()
                inv_sqrt_n = 1.0 / math.sqrt(float(n))
                stream_obj = torch.cuda.current_stream(p.device)
                cuda_stream = stream_obj.cuda_stream
                stream = cuda_stream if isinstance(cuda_stream, int) else cuda_stream()

                step_t = st["step"]
                beta = sc["beta"]
                alpha = sc["alpha"]

                sc["p_norm_sq"].zero_()
                ext.param_norm_sq(p.data_ptr(), n, code, sc["p_norm_sq"].data_ptr(), stream)
                ext.scalar_pre1(
                    step_t.data_ptr(), sc["p_norm_sq"].data_ptr(),
                    beta.data_ptr(), sc["rho"].data_ptr(), alpha.data_ptr(),
                    lr, beta2_decay, eps2, inv_sqrt_n, stream,
                )

                if p.ndim > 1:
                    R = int(p.shape[-2])  # rows: penultimate dim
                    C = int(p.shape[-1])  # cols: last dim
                    M = _leading_product(p.shape)
                    row_var = st["row_var"]
                    col_var = st["col_var"]
                    row_mean = sc["row_mean"]

                    for phase in (0, 1):
                        ext.row_col_update(
                            grad.data_ptr(), row_var.data_ptr(), col_var.data_ptr(),
                            code, M, R, C, beta.data_ptr(), phase, grad_sign, stream,
                        )
                    ext.row_var_mean(
                        row_var.data_ptr(), code, M, R, row_mean.data_ptr(), stream
                    )
                    sc["u_norm_sq"].zero_()
                    ext.factored_update_norm(
                        grad.data_ptr(), row_var.data_ptr(), col_var.data_ptr(),
                        row_mean.data_ptr(), code, M, R, C, eps1, eps1sq,
                        grad_sign, sc["u_norm_sq"].data_ptr(), stream,
                    )
                else:
                    variance = st["variance"]
                    ext.vector_var_update(
                        grad.data_ptr(), variance.data_ptr(), code, n,
                        beta.data_ptr(), grad_sign, stream,
                    )
                    sc["u_norm_sq"].zero_()
                    ext.vector_update_norm(
                        grad.data_ptr(), variance.data_ptr(), code, n, eps1sq,
                        grad_sign, sc["u_norm_sq"].data_ptr(), stream,
                    )

                denom_scale = inv_sqrt_n / max(d, 1e-12)
                ext.scalar_coef(
                    alpha.data_ptr(), sc["u_norm_sq"].data_ptr(),
                    sc["coef"].data_ptr(), denom_scale, stream,
                )
                coef = sc["coef"]
                wd_factor = 1.0 - lr * weight_decay

                if p.ndim > 1:
                    ext.factored_final(
                        p.data_ptr(), grad.data_ptr(), st["row_var"].data_ptr(),
                        st["col_var"].data_ptr(), row_mean.data_ptr(), code,
                        M, R, C, eps1, eps1sq, grad_sign, coef.data_ptr(),
                        wd_factor, stream,
                    )
                else:
                    ext.vector_final(
                        p.data_ptr(), grad.data_ptr(), st["variance"].data_ptr(),
                        code, n, eps1sq, grad_sign, coef.data_ptr(), wd_factor, stream,
                    )

        return loss
