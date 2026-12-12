"""Parity: native HIP BLAPO vs Python reference, same seed/weights/grads."""
import os
import sys
from pathlib import Path

import torch

HERE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(HERE.parent))

from snor.r4_blapo import BLAPO  # noqa: E402
from snor.blapo_native import native_available  # noqa: E402

SHAPES = [(1024,), (64, 512), (256, 128)]


def make_pair(dtype):
    torch.manual_seed(7)
    ps = []
    for sh in SHAPES:
        w = torch.randn(sh, device="cuda", dtype=dtype)
        ps.append(torch.nn.Parameter(w.clone()))
    return ps


def run_one(dtype, native):
    torch.manual_seed(11)
    ps = make_pair(dtype)
    for i, p in enumerate(ps):
        g = torch.randn(p.shape, device="cuda", dtype=dtype) * (0.1 * (i + 1))
        p.grad = g
    opt = BLAPO([{"params": ps, "lr": 1e-3, "group_name": "generic"}],
                lr=1e-3, weight_decay=0.01, c_g=1.2)
    os.environ["SNOR_R4_NATIVE"] = "1" if native else "0"
    opt.step()
    return torch.cat([p.detach().float().reshape(-1) for p in ps])


if __name__ == "__main__":
    assert torch.version.hip, "requires ROCm"
    assert native_available(), "blapo_ffi.dll missing"
    for dtype in (torch.float32, torch.bfloat16):
        a = run_one(dtype, True)
        b = run_one(dtype, False)
        abs_err = (a - b).abs().max().item()
        max_rel = ((a - b).abs() / b.abs().clamp_min(1e-6)).max().item()
        # allclose-style: atol dominates near-zero elements (fp32 rounding)
        ok = bool(torch.allclose(a, b, rtol=1e-4,
                                 atol=1e-6 if dtype == torch.bfloat16 else 1e-7))
        finite = bool(torch.isfinite(a).all())
        print(f"[parity] dtype={dtype} max_abs={abs_err:.3e} "
              f"max_rel={max_rel:.3e} allclose={ok} finite={finite}")
        assert finite and ok, f"parity FAIL dtype={dtype} abs={abs_err} rel={max_rel}"
    os.environ["SNOR_R4_NATIVE"] = "1"
    print("ALL_BLAPO_NATIVE_PARITY_OK")
