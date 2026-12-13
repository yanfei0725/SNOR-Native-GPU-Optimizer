#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""BLAPO-CX CPU validation — no GPU, no DLL.

Tests the docx claims:
  * lambda=0 -> initial update BITWISE identical to legacy BLAPO
  * D* > 0 stability; Trust both branches
  * cx_age ramp: r_t = min(1, age/N_ramp)
  * checkpoint round-trip preserves cx_age; mismatches raise
Run: python snor/tests/test_cx_cpu.py
"""
from __future__ import annotations

import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

os.environ["SNOR_R4_NATIVE"] = "0"
os.environ.pop("SNOR_GLOBAL_FINITE", None)

import torch  # noqa: E402
from snor.r4_blapo import BLAPO, cx_lambda, cx_preconditioner  # noqa: E402


def _mk(lmax=0.0, ramp=8, seed=7, n=256):
    torch.manual_seed(seed)
    p = torch.nn.Parameter(torch.randn(n))
    o = BLAPO([p], lr=1e-3, weight_decay=0.01,
              cx_lambda_max=lmax, cx_ramp=ramp)
    return p, o


def _grads(p, seed=100, step=0):
    torch.manual_seed(seed + step)
    p.grad = torch.randn_like(p) * 0.01


def test_bitwise_equivalence_lambda0():
    """CX with lambda_max=0 must be bitwise identical to legacy BLAPO."""
    torch.manual_seed(5)
    w = torch.randn(512)
    p_leg = torch.nn.Parameter(w.clone())
    p_cx = torch.nn.Parameter(w.clone())
    o_leg = BLAPO([p_leg], lr=1e-3, weight_decay=0.01)
    o_cx = BLAPO([p_cx], lr=1e-3, weight_decay=0.01,
                 cx_enabled=True, cx_lambda_max=0.0, cx_ramp=8)
    for i in range(12):
        g = torch.randn_like(w) * 0.01
        p_leg.grad = g.clone()
        p_cx.grad = g.clone()
        o_leg.step()
        o_cx.step()
        assert torch.equal(p_leg.detach(), p_cx.detach()), f"step {i} weight differs"
        assert o_leg.applied_steps == o_cx.applied_steps
        assert o_cx.cx_age == [i + 1]
    print("[CX] lambda_max=0: 12 steps bitwise identical to legacy BLAPO")


def test_initial_step_equivalence_lambda_nonzero():
    """Even with lambda_max>0, age=0 step 1 is bitwise identical."""
    torch.manual_seed(9)
    w = torch.randn(512)
    p0 = torch.nn.Parameter(w.clone())
    p1 = torch.nn.Parameter(w.clone())
    o0 = BLAPO([p0], lr=1e-3)
    o1 = BLAPO([p1], lr=1e-3, cx_lambda_max=0.25, cx_ramp=16)
    g = torch.randn_like(w) * 0.01
    p0.grad = g.clone()
    p1.grad = g.clone()
    o0.step()
    o1.step()
    assert torch.equal(p0.detach(), p1.detach()), "step 1 must be identical (age=0)"
    print("[CX] step 1 identical even at lambda_max=0.25 (cold start)")


def test_stability_and_trust():
    """D*>0 for all finite inputs; both Trust branches behave."""
    q = torch.tensor([0.0, 1e-8, 1.0, 100.0])
    D = torch.tensor([1e-8, 1.0, 2.0, 0.5])
    eps = 1e-8
    for ramp in (0.0, 0.1, 0.5, 1.0):
        lam = cx_lambda(q, D, eps, ramp, 0.25)
        assert bool(((lam >= 0) & (lam <= 0.25)).all())
        Ds = cx_preconditioner(q, D, eps, ramp, 0.25)
        assert bool((Ds > 0).all()), f"D* not positive at ramp={ramp}"
    # Trust branch condition with m*=q/(D*+eps_c)
    Ds = cx_preconditioner(q, D, eps, 1.0, 0.25)
    m = q / (Ds + eps)
    cap2 = torch.tensor([1.0, 1.0, 1.0, 1.0])
    active = m > cap2
    assert bool(active[3]) and not bool(active[0])
    print("[CX] D*>0 stability + Trust branch split OK")


def test_ramp_curve():
    """r_t rises linearly to 1; lambda bounded by lambda_max."""
    q, D, eps = torch.tensor(1.0), torch.tensor(1.0), 1e-8
    vals = []
    for age in (0, 2, 4, 8, 16, 1000):
        rt = min(1.0, age / 8)
        vals.append(float(cx_lambda(q, D, eps, rt, 0.25)))
    assert vals[0] == 0.0
    assert all(vals[i] <= vals[i + 1] + 1e-12 for i in range(len(vals) - 1))
    assert vals[-1] <= 0.25 + 1e-12
    print(f"[CX] ramp curve: {[round(v, 5) for v in vals]}")


def test_migration_512_steps():
    """Full ramp: after N_ramp steps the effective lambda reaches lambda_max."""
    p, o = _mk(lmax=0.25, ramp=8, n=512)
    for i in range(20):
        _grads(p, step=i)
        o.step()
    assert o.cx_age[0] == 20
    assert o.cx_ramp_of(0) == 1.0
    cfg = o.enabled_report()["cx"]
    assert cfg["age"] == [20] and cfg["lambda_max"] == 0.25
    print("[CX] 20-step migration: age=20, ramp saturated, config reported")


def test_checkpoint_roundtrip():
    p, o = _mk(lmax=0.25, ramp=8)
    for i in range(5):
        _grads(p, step=i)
        o.step()
    sd = o.state_dict()
    assert sd["_cx"]["age"] == [5]
    p2 = torch.nn.Parameter(p.detach().clone())
    o2 = BLAPO([p2], lr=1e-3, weight_decay=0.01,
               cx_lambda_max=0.25, cx_ramp=8)
    o2.load_state_dict(sd)
    assert o2.cx_age == [5], "cx_age not restored"
    assert o2.cx_lambda_max == 0.25 and o2.cx_ramp == 8
    print("[CX] checkpoint round-trip preserves cx_age/config")


def test_legacy_ckpt_coldstart():
    p, o = _mk(lmax=0.25, ramp=8)
    _grads(p)
    o.step()
    sd = o.state_dict()
    sd.pop("_cx")  # simulate old BLAPO checkpoint
    p2 = torch.nn.Parameter(p.detach().clone())
    o2 = BLAPO([p2], lr=1e-3, weight_decay=0.01,
               cx_lambda_max=0.25, cx_ramp=8)
    o2.load_state_dict(sd)
    assert o2.cx_age == [0], "legacy ckpt must cold-start CX at age 0"
    print("[CX] legacy checkpoint cold-starts cx_age=0")


def test_signature_mismatch_raises():
    p, o = _mk(lmax=0.25, ramp=8)
    _grads(p)
    o.step()
    sd = o.state_dict()
    # corrupt signature: shape mismatch
    sd["_cx"]["signature"]["params"][0] = (0, (999,), "torch.float32", True)
    p2 = torch.nn.Parameter(p.detach().clone())
    o2 = BLAPO([p2], lr=1e-3, weight_decay=0.01,
               cx_lambda_max=0.25, cx_ramp=8)
    try:
        o2.load_state_dict(sd)
        raise AssertionError("shape mismatch should raise")
    except RuntimeError as e:
        assert "块签名" in str(e) or "签名" in str(e)
    print("[CX] block signature mismatch raises explicitly")


def test_config_mismatch_raises():
    p, o = _mk(lmax=0.25, ramp=8)
    _grads(p)
    o.step()
    sd = o.state_dict()
    sd["_cx"]["lambda_max"] = 0.1
    p2 = torch.nn.Parameter(p.detach().clone())
    o2 = BLAPO([p2], lr=1e-3, weight_decay=0.01,
               cx_lambda_max=0.25, cx_ramp=8)
    try:
        o2.load_state_dict(sd)
        raise AssertionError("config mismatch should raise")
    except RuntimeError as e:
        assert "公式配置" in str(e)
    print("[CX] formula config mismatch raises explicitly")


if __name__ == "__main__":
    test_bitwise_equivalence_lambda0()
    test_initial_step_equivalence_lambda_nonzero()
    test_stability_and_trust()
    test_ramp_curve()
    test_migration_512_steps()
    test_checkpoint_roundtrip()
    test_legacy_ckpt_coldstart()
    test_signature_mismatch_raises()
    test_config_mismatch_raises()
    print("ALL_CX_CPU_OK")
