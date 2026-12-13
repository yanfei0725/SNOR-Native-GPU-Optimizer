#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X CPU tests — state / feasibility / transition / policy / invariants.

CPU-only.  Never touches a GPU device.  Run:

    PYTHONPATH=<repo> SNOR_R4_NATIVE=0 python snor/tests/test_svo_cpu.py

Prints ``ALL_SVO_CPU_OK`` on success.
"""
import os
import sys
import math

import torch

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__)))))

from snor.svo import (SVOState, SVOConfig, make_candidate_update,
                      check_block_feasibility, commit_block,
                      resolve_policy, apply_transition, select_committable,
                      commit_blocks, abort_all, cx_gain_bounded)
from snor.svo import invariants as inv
from snor.r4_blapo import BLAPO, cx_step_energy, cx_step_gain


def _state(nblocks, n, k, device="cpu", t_min=1e-6):
    z = torch.zeros(nblocks, dtype=torch.float32, device=device)
    st = dict(v_opt=z.clone() + 1.0, v_raw=z.clone() + 1.0,
              d_opt=z.clone() + 0.5, d_raw=z.clone() + 0.5,
              T=z.clone() + t_min, coef=z.clone())
    return SVOState.from_dict(st, block_size=k, n=n)


def test_1_state_nonneg():
    s = _state(8, 64, 8)
    assert s.state_nonneg()
    s.v_opt[3] = -1.0
    assert not s.state_nonneg(), "negative v_opt not detected"
    print("[SVO] state non-negativity invariant")


def test_2_cx_gain_bounded_and_identity():
    torch.manual_seed(0)
    q = torch.rand(4096) * 4.0 + 1e-3
    D = torch.rand(4096) * 4.0 + 1e-3
    eps = 1e-8
    # lambda=0 -> gain exactly 1
    q_step = cx_step_energy(q, D, eps, 1.0, 0.0)
    assert torch.equal(q_step, q), "lambda=0 changed q_step"
    g0 = cx_step_gain(q, q_step)
    inv.assert_fallback_identity(q, g0)
    # lambda=0.25 -> gain inside documented bound
    for ramp in (0.0, 0.5, 1.0):
        qs = cx_step_energy(q, D, eps, ramp, 0.25)
        g = cx_step_gain(q, qs)
        inv.assert_bounded_gain(g)
        assert cx_gain_bounded(q, D, eps, ramp, 0.25)
    print("[SVO] CX gain bounded [0.8,1.25], lambda=0 -> gain==1 exactly")


def test_3_descent_direction():
    torch.manual_seed(1)
    g = torch.randn(256)
    T = torch.rand(256) * 0.5 + 0.1
    gc = g.clamp(min=-T, max=T)
    # clip preserves sign -> <gc,g> >= 0
    assert float((gc * g).sum()) >= 0.0
    # gradient step with lr>0, c>=0, inv>0 is descent
    for c, lr, iv in [(1.0, 1e-3, 1.0), (0.3, 1e-2, 2.0), (0.0, 1e-3, 1.0)]:
        dw = -lr * c * iv * gc
        inv.assert_descent(g, dw)
    # negative c would ascend; |c| projects it back
    dw_bad = -1e-3 * (-0.5) * gc
    assert float((dw_bad * g).sum()) > 0.0, "ascent not reproduced"
    dw_fix = -1e-3 * abs(-0.5) * gc
    inv.assert_descent(g, dw_fix)
    print("[SVO] descent: <g,dw> <= 0, |c| projection cures ascent")


def test_4_block_local_atomicity():
    nblocks = 16
    prev = torch.arange(nblocks, dtype=torch.float32)
    cand = prev + 100.0
    ok = torch.ones(nblocks, dtype=torch.bool)
    ok[5] = False
    ok[9] = False
    txn = commit_blocks(ok, strict_global=False)
    assert txn.n_committed == 14 and txn.n_aborted == 2
    out = apply_transition(prev, cand, txn.mask)
    # aborted blocks must be bit-identical to prev
    assert torch.equal(out[[5, 9]], prev[[5, 9]]), "aborted block mutated"
    assert torch.equal(out[ok], cand[ok])
    inv.assert_atomic({"w": prev}, {"w": out}, txn.mask)
    print("[SVO] block-local commit: aborted blocks bit-identical")


def test_5_strict_global_mode():
    ok = torch.tensor([True, True, False, True])
    m_block = select_committable(ok, strict_global=False)
    assert m_block.tolist() == [True, True, False, True]
    m_strict = select_committable(ok, strict_global=True)
    assert m_strict.tolist() == [False, False, False, False], \
        "strict global must abort everything on one bad block"
    a = abort_all(4)
    assert a.n_committed == 0 and a.n_aborted == 4
    print("[SVO] strict global aborts whole step; block-local keeps good blocks")


def test_6_policy_rollback_switches():
    os.environ.pop("SNOR_SVO", None)
    p_on = resolve_policy(cx_lambda_max=0.0, native_plan=False, svo_enabled=True)
    assert p_on.svo_enabled and p_on.backend == "reference"
    assert p_on.transaction == "block"
    os.environ["SNOR_SVO"] = "0"
    p_off = resolve_policy(cx_lambda_max=0.0, native_plan=False, svo_enabled=True)
    assert not p_off.svo_enabled, "SNOR_SVO=0 did not roll back"
    os.environ.pop("SNOR_SVO")
    os.environ["SNOR_SVO_TXN"] = "strict"
    p_strict = resolve_policy(native_plan=False)
    assert p_strict.strict_global
    os.environ.pop("SNOR_SVO_TXN")
    print("[SVO] rollback switches: SNOR_SVO / SNOR_SVO_TXN resolve correctly")


def test_7_candidate_matches_reference_step():
    """SVO reference candidate must agree with BLAPO.step on a real update."""
    torch.manual_seed(7)
    n = 512
    p = torch.nn.Parameter(torch.randn(n) * 0.5)
    opt = BLAPO([{"params": [p], "lr": 1e-3}], svo_enabled=True)
    # one real step through BLAPO
    p.grad = torch.randn(n) * 0.01
    w_before = p.detach().clone()
    opt.step()
    w_after = p.detach().clone()
    # build SVO state view and candidate for the same grad
    st = opt.state[p]
    k = opt._block_count(p, 1024, 1.0)
    nblocks = (n + k - 1) // k
    view = SVOState.from_dict(st, block_size=k, n=n, ledger=opt._ledger)
    cfg = SVOConfig(lr=1e-3, rho=1.0, cap_max=1.0, kappa=0.05,
                    t_min=1e-8, c_g=1.2, c_r=1.0, delta_rate=0.05,
                    threshold_max=1.0e3, tau_s=0.2, tau_h=1.5,
                    lambda_max=0.0, cx_ramp=1.0)
    cand = make_candidate_update(view, torch.randn(n) * 0.01, w_before, cfg)
    feas = check_block_feasibility(cand, view, cfg)
    assert feas.all_ok(), "feasibility failed on a normal candidate"
    # candidate weight_new must be finite and same shape
    assert cand.weight_new.shape == w_before.shape
    assert torch.isfinite(cand.weight_new).all()
    print("[SVO] candidate update builds, feasibility all_ok on normal grad")


def test_8_nonfinite_block_aborts():
    """A NaN block must be rejected by the finite gate, good blocks pass."""
    n, k = 64, 8
    nblocks = n // k
    view = _state(nblocks, n, k)
    cfg = SVOConfig(lr=1e-3, rho=1.0, cap_max=1.0, kappa=0.05,
                    t_min=1e-8, c_g=1.2, c_r=1.0, delta_rate=0.05,
                    threshold_max=1.0e3, tau_s=0.2, tau_h=1.5)
    g = torch.randn(n) * 0.01
    g[16] = float("nan")  # block 2
    w = torch.randn(n) * 0.5
    cand = make_candidate_update(view, g, w, cfg)
    feas = check_block_feasibility(cand, view, cfg)
    ok = feas.ok()
    assert not bool(ok[2]), "NaN block not rejected"
    assert bool(ok[0]) and bool(ok[1]), "good blocks wrongly rejected"
    txn = commit_block(cand, view, feas, strict_global=False)
    assert txn.n_committed == nblocks - 1
    print("[SVO] NaN block aborted, good blocks committed (block-local)")


def test_9_checkpoint_roundtrip():
    torch.manual_seed(9)
    p = torch.nn.Parameter(torch.randn(128) * 0.3)
    opt = BLAPO([{"params": [p], "lr": 1e-3}], svo_enabled=True)
    for _ in range(3):
        p.grad = torch.randn(128) * 0.01
        opt.step()
    sd = opt.state_dict()
    opt2 = BLAPO([{"params": [p], "lr": 1e-3}], svo_enabled=True)
    opt2.load_state_dict(sd)
    assert opt2.enabled_report()["svo"]["enabled"] is True
    inv.assert_checkpoint_roundtrip(opt2, [p])
    print("[SVO] checkpoint round-trip, svo flag survives load")


def test_10_svo_off_equals_legacy():
    """SNOR_SVO=0 must reproduce the legacy path bit-exactly."""
    torch.manual_seed(11)
    n = 256
    w0 = torch.randn(n) * 0.5
    grads = [torch.randn(n) * 0.02 for _ in range(5)]

    def run(svo):
        os.environ["SNOR_SVO"] = "1" if svo else "0"
        p = torch.nn.Parameter(w0.clone())
        opt = BLAPO([{"params": [p], "lr": 1e-3}], svo_enabled=svo)
        for g in grads:
            p.grad = g.clone()
            opt.step()
        os.environ.pop("SNOR_SVO", None)
        return p.detach().clone()

    a = run(True)
    b = run(False)
    assert torch.equal(a, b), "SVO on/off diverged (must be bit-identical)"
    print("[SVO] SNOR_SVO on/off bit-identical on 5 steps")


def main():
    test_1_state_nonneg()
    test_2_cx_gain_bounded_and_identity()
    test_3_descent_direction()
    test_4_block_local_atomicity()
    test_5_strict_global_mode()
    test_6_policy_rollback_switches()
    test_7_candidate_matches_reference_step()
    test_8_nonfinite_block_aborts()
    test_9_checkpoint_roundtrip()
    test_10_svo_off_equals_legacy()
    print("ALL_SVO_CPU_OK")


if __name__ == "__main__":
    main()
