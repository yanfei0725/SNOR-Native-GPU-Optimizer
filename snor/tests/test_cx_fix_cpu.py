#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""BLAPO-CX FIX — QAP no-op root cause + dual-form repair, CPU only.

Root cause (user-reported, reproduced here):
    old QAP modified denom: D* = D + lambda*(q_c - D)
    In the trust-active branch, c*inv = Delta/sqrt(q_c + eps_c*D):
    denom cancels except inside eps_c*D (~1e-8), below float32 ULP.
    MFO-1 (_s_raw = dcap*rsqrt(q_clip + eps_c*B)) cancels it bit-exactly.
    -> native max|d| = 0.000e+00 for lmax 0 vs 0.25.

Repair (dual form):
    q_step = q_c + lambda*(D - q_c),  lambda = min(lmax, r_t*q_c/(q_c+D+eps))
    q_step is the DOMINANT surviving term in c*inv, so lambda now moves the
    step in BOTH trust branches. EMA state keeps the original q_c.
    lambda=0 -> q_step == q_c bit-exactly (hot-start equivalence).
"""
from __future__ import annotations

import math
import os
import random

import torch

os.environ.setdefault("SNOR_R4_NATIVE", "0")

EPS = EPS_C = 1e-8
DCAP = 0.02
F32 = lambda x: torch.tensor(x, dtype=torch.float32).item()


def lam(qc: float, D: float, lmax: float, rt: float) -> float:
    if lmax <= 0 or rt <= 0:
        return 0.0
    return min(lmax, rt * qc / (qc + D + EPS))


def old_step(qc: float, D: float, lmax: float, rt: float) -> float:
    """Old QAP on denom, through the MFO-1 fused step path."""
    l = lam(qc, D, lmax, rt)
    Ds = D + l * (qc - D)
    return DCAP / math.sqrt(qc + EPS_C * (Ds + EPS_C))


def new_step(qc: float, D: float, lmax: float, rt: float,
             dcap: float = DCAP) -> float:
    """Repaired QAP: bounded gain on final inv; c uses original q_c."""
    l = lam(qc, D, lmax, rt)
    qs = qc + l * (D - qc)
    gain = math.sqrt(qc / qs)
    inv = math.sqrt(1.0 / (D + EPS)) * gain
    active = (qc / D) > dcap * dcap
    c = dcap / math.sqrt(qc / (D + EPS_C) + EPS_C) if active else 1.0
    return c * inv


def test_1_root_cause_mfo_cancellation():
    """Old denom-QAP is bit-exact no-op in float32 for lmax 0 vs 0.25."""
    for r in (0.5, 0.9, 0.99, 1.0, 1.01, 1.5, 4.0):
        D, qc = 1.0, r * 1.0
        assert F32(old_step(qc, D, 0.0, 1.0)) == F32(old_step(qc, D, 0.25, 1.0))
    print("[CXFIX] root cause reproduced: old QAP bit-exact no-op in MFO-1")


def test_2_repair_visible():
    """Repaired QAP produces visible step change when q/D != 1."""
    diffs = []
    for r in (0.5, 0.9, 0.99, 1.01, 1.5, 2.0, 4.0):
        D, qc = 1.0, r * 1.0
        base = F32(new_step(qc, D, 0.0, 1.0))
        repaired = F32(new_step(qc, D, 0.25, 1.0))
        diffs.append(abs(repaired - base))
        assert diffs[-1] > 1e-6, (r, diffs[-1])
    print(f"[CXFIX] repair visible: diff {min(diffs):.2e}..{max(diffs):.2e}")


def test_3_lambda_zero_bitwise():
    """lambda=0 / ramp=0 -> q_step == q_c, bitwise identical."""
    from snor.r4_blapo import cx_step_energy

    torch.manual_seed(5)
    q = torch.rand(256, dtype=torch.float32) * 2.0
    D = torch.rand(256, dtype=torch.float32) + 0.5
    for lmax, ramp in ((0.0, 1.0), (0.25, 0.0)):
        assert torch.equal(cx_step_energy(q, D, EPS, ramp, lmax), q)
    print("[CXFIX] lambda=0 / ramp=0 bitwise identical to q_c")


def test_4_qstep_positive_bounded():
    """q_step > 0 and bounded between q_c and D."""
    from snor.r4_blapo import cx_step_energy

    random.seed(6)
    for _ in range(300):
        scale = 10 ** random.uniform(-6, 6)
        q = torch.tensor([scale * random.uniform(0.01, 10)])
        D = torch.tensor([scale * random.uniform(0.01, 10)])
        out = cx_step_energy(q, D, EPS, 1.0, 0.25).item()
        assert out > 0 and math.isfinite(out)
        lo, hi = min(q.item(), D.item()), max(q.item(), D.item())
        assert lo - 1e-6 * hi <= out <= hi + 1e-6 * hi
    print("[CXFIX] q_step > 0 and bounded between q_c and D")


def test_5_real_step_visible():
    """Real r4_blapo.step with steady gradient: lmax 0 vs 0.25 differs.

    Fixed random gradient each step keeps q_c ~ O(1) and D (EMA of q_c) in the
    same range -> lambda = q/(q+D) ~ 0.25, the regime the gain is designed for.
    A collapsing quadratic made q~1e-16 << D~1e-8 so lambda~0 (CX correctly
    inert); that is not the regime under test here.
    """
    import snor.r4_blapo as r4

    torch.manual_seed(11)
    n = 256
    g_fixed = torch.randn(n)
    p0 = torch.nn.Parameter(torch.randn(n) * 0.5)
    p1 = torch.nn.Parameter(p0.detach().clone())
    o0 = r4.BLAPO([{"params": [p0], "lr": 0.01}])
    o1 = r4.BLAPO([{"params": [p1], "lr": 0.01}], cx_lambda_max=0.25,
                  cx_ramp=1)
    o1.cx_age = [1]
    for _ in range(6):
        p0.grad = g_fixed.clone(); p1.grad = g_fixed.clone()
        o0.step(); o1.step()
    maxd = float((p1.detach() - p0.detach()).abs().max())
    # gain is bounded ~[0.894,1.155]; with lr=0.01 the resulting weight diff
    # is ~1e-7, far above exact 0 (old form) and well above float32 noise.
    assert maxd > 1e-7, f"repair still no-op: max|d|={maxd}"
    print(f"[CXFIX] real step lmax 0 vs 0.25 max|d|={maxd:.3e} "
          "(was exactly 0.000e+00)")


def test_6_hot_start_first_step_bitwise():
    """Fresh checkpoint (cx_age=0) first step is bitwise old BLAPO, even lmax=0.25."""
    import snor.r4_blapo as r4

    torch.manual_seed(21)
    p0 = torch.nn.Parameter(torch.randn(32))
    p1 = torch.nn.Parameter(p0.detach().clone())
    o0 = r4.BLAPO([{"params": [p0], "lr": 0.01}])
    o1 = r4.BLAPO([{"params": [p1], "lr": 0.01}], cx_lambda_max=0.25)
    assert o1.cx_age == [0]
    g = torch.randn(32)
    p0.grad = g.clone(); p1.grad = g.clone()
    o0.step(); o1.step()
    assert torch.equal(p0.detach(), p1.detach()), "hot-start step must be bitwise equal"
    print("[CXFIX] hot-start first step bitwise equal (cx_age=0, lmax=0.25)")


if __name__ == "__main__":
    test_1_root_cause_mfo_cancellation()
    test_2_repair_visible()
    test_3_lambda_zero_bitwise()
    test_4_qstep_positive_bounded()
    test_5_real_step_visible()
    test_6_hot_start_first_step_bitwise()
    print("ALL_CX_FIX_CPU_OK")
