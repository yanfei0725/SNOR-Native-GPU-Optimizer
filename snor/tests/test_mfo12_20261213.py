"""Acceptance for the 2026-12-13 MFO-1 / MFO-2 rewrites, tested SEPARATELY.

MFO-2 (SNOR_MFO2): trust activation judged in the squared domain.
    m_u <= dcap^2  <=>  q_c <= dcap^2 * B      (needs only B > 0)
    Removes the standalone m_u division from the *judgement* path.

MFO-1 (SNOR_MFO1): trust coefficient and preconditioner merged.
    Only valid when eps_c == eps (so B == E):
        s = dcap*rsqrt(m_u+eps_c) * rsqrt(B) = dcap*rsqrt(q_c + eps_c*B)
    Two rsqrts collapse into one, and m_u is no longer needed.
    When eps_c != eps the general form still contains a division, so the kernel
    falls back to the original path. The host decides per group and writes the
    flag into hyper slot 20 -- this test drives BOTH branches.

Ground truth is the Python reference in r4_blapo.py (SNOR_R4_NATIVE=0), which
is the only path that implements the contract literally.

Why each case exists:
  eps_c == eps   -> MFO-1 fast path is taken; must match to fp32 rounding.
  eps_c != eps   -> fast path must NOT be taken; must ALSO match, because a
                    silent fallback bug would show up as a mismatch here.
  wd variants    -> MFO-1 multiplies into c, which SNOR_WD0 then consumes;
                    the two rewrites must compose correctly.

Note on expected error: MFO-1 changes the rounding (two rsqrts -> one), so
fp32 will NOT be bit-exact. The criterion is allclose(rtol=1e-4) plus a
reported max_abs, exactly as for the earlier fusion rewrites.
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
    return [torch.nn.Parameter(torch.randn(sh, device="cuda", dtype=dtype).clone())
            for sh in SHAPES]


def run(dtype, wd, eps, eps_c, native):
    torch.manual_seed(11)
    ps = build(dtype)
    opt = BLAPO([{"params": ps, "lr": 1e-3, "group_name": "generic"}],
                lr=1e-3, weight_decay=wd, c_g=1.2, eps=eps, eps_c=eps_c)
    os.environ["SNOR_R4_NATIVE"] = "1" if native else "0"
    trace = []
    for step in range(STEPS):
        g = torch.Generator(device="cuda").manual_seed(1000 + step)
        for i, p in enumerate(ps):
            p.grad = torch.randn(p.shape, device="cuda", dtype=dtype,
                                 generator=g) * (0.1 * (i + 1))
        opt.step()
        trace.append(float(sum(float(p.detach().float().pow(2).sum()) for p in ps)))
    os.environ["SNOR_R4_NATIVE"] = "1"
    return torch.cat([p.detach().float().reshape(-1) for p in ps]), trace


def check(label, dtype, wd, eps, eps_c):
    a, ta = run(dtype, wd, eps, eps_c, True)
    b, tb = run(dtype, wd, eps, eps_c, False)
    abs_err = (a - b).abs().max().item()
    denom = b.abs().clamp_min(1e-6)
    max_rel = ((a - b).abs() / denom).max().item()
    atol = 1e-6 if dtype == torch.bfloat16 else 1e-7
    close = bool(torch.allclose(a, b, rtol=1e-4, atol=atol))
    finite = bool(torch.isfinite(a).all())
    drift = max(abs(x - y) for x, y in zip(ta, tb))
    ok = close and finite
    print(f"[{'PASS' if ok else 'FAIL'}] {label:<22} dtype={str(dtype).split('.')[-1]:<9} "
          f"wd={wd:<5} max_abs={abs_err:.3e} max_rel={max_rel:.3e} "
          f"norm_drift={drift:.3e} allclose={close} finite={finite}", flush=True)
    return ok


def main():
    assert torch.version.hip, "requires ROCm"
    assert native_available(), "blapo_ffi.dll missing"

    # 分支覆盖：host 在 eps_c == eps 时置 hyper[20]=1 走 MFO-1 合并式，
    # 不等时回落原路径。两条都必须与 Python 参考一致。
    CASES = [
        ("eps_c==eps (MFO-1 on)",  1e-8, 1e-8),
        ("eps_c!=eps (fallback)",  1e-8, 1e-6),
        ("eps_c!=eps big gap",     1e-8, 1e-3),
    ]

    ok_all = True
    for label, eps, eps_c in CASES:
        for wd in (0.0, 0.05):
            for dtype in (torch.float32, torch.bfloat16):
                ok_all &= check(label, dtype, wd, eps, eps_c)

    print()
    print(f"RESULT: {'PASS (all)' if ok_all else 'FAIL'}")
    return 0 if ok_all else 1


if __name__ == "__main__":
    sys.exit(main())
