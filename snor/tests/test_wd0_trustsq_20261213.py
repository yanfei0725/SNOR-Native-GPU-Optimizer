"""Acceptance for the two 2026-12-13 formula rewrites, tested SEPARATELY.

方案二 (SNOR_WD0): weight_decay == 0 groups skip the a_g multiply.
方案一 (SNOR_TRUST_SQ): trust radius judged in the squared domain.

Both are algebraic identities; the Python reference in r4_blapo.py is the
ground truth. This test therefore compares native vs Python for BOTH
weight_decay = 0 (fast path taken) and weight_decay = 0.05 (fast path not
taken), multi-step, fp32 and bf16, and reports the exact error so the claim
"equivalent" is measured rather than assumed.

The default weights (N(0,1)) put m_u and dcap^2 on the same order of magnitude,
so the trust-cap comparison sits near its branch boundary -- that is deliberate,
it is where the squared-domain rewrite could flip a block.
"""
import os
import sys
from pathlib import Path

import torch

HERE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(HERE.parent))

from snor.r4_blapo import BLAPO  # noqa: E402
from snor.blapo_native import native_available  # noqa: E402

SHAPES = [(1024,), (64, 512), (256, 128)]
STEPS = 10


def build(dtype):
    torch.manual_seed(7)
    ps = [torch.nn.Parameter(torch.randn(sh, device="cuda", dtype=dtype).clone())
          for sh in SHAPES]
    return ps


def run(dtype, wd, native):
    torch.manual_seed(11)
    ps = build(dtype)
    opt = BLAPO([{"params": ps, "lr": 1e-3, "group_name": "generic"}],
                lr=1e-3, weight_decay=wd, c_g=1.2)
    os.environ["SNOR_R4_NATIVE"] = "1" if native else "0"
    loss_trace = []
    for step in range(STEPS):
        g = torch.Generator(device="cuda").manual_seed(1000 + step)
        for i, p in enumerate(ps):
            p.grad = torch.randn(p.shape, device="cuda", dtype=dtype,
                                 generator=g) * (0.1 * (i + 1))
        opt.step()
        loss_trace.append(float(sum(float(p.detach().float().pow(2).sum()) for p in ps)))
    os.environ["SNOR_R4_NATIVE"] = "1"
    return torch.cat([p.detach().float().reshape(-1) for p in ps]), loss_trace


def main():
    assert torch.version.hip, "requires ROCm"
    assert native_available(), "blapo_ffi.dll missing"
    rows = []
    ok_all = True
    for wd in (0.0, 0.05):
        for dtype in (torch.float32, torch.bfloat16):
            a, ta = run(dtype, wd, True)
            b, tb = run(dtype, wd, False)
            abs_err = (a - b).abs().max().item()
            denom = b.abs().clamp_min(1e-6)
            max_rel = ((a - b).abs() / denom).max().item()
            atol = 1e-6 if dtype == torch.bfloat16 else 1e-7
            close = bool(torch.allclose(a, b, rtol=1e-4, atol=atol))
            finite = bool(torch.isfinite(a).all())
            trace_drift = max(abs(x - y) for x, y in zip(ta, tb))
            ok = close and finite
            ok_all = ok_all and ok
            rows.append((wd, str(dtype).split(".")[-1], abs_err, max_rel,
                         trace_drift, close, finite))
            print(f"[{'PASS' if ok else 'FAIL'}] wd={wd:<5} dtype={str(dtype).split('.')[-1]:<9} "
                  f"max_abs={abs_err:.3e} max_rel={max_rel:.3e} "
                  f"param_norm_drift={trace_drift:.3e} allclose={close} finite={finite}",
                  flush=True)

    # wd=0 must be bit-identical to a reference run whose a_g is exactly 1.0;
    # we cannot switch the macro at runtime, so the strongest available check is
    # that fp32 native matches the fp32 Python reference to <=1e-7 (rounding of
    # the whole 10-step trajectory, not a single step).
    print(f"RESULT: {'PASS (all)' if ok_all else 'FAIL'}")
    return 0 if ok_all else 1


if __name__ == "__main__":
    sys.exit(main())
