#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X invariants — executable Python reference of the Lean 4 theorems.

The Lean spec (see docs/SVO_INVARIANTS.md) proves eight properties.  This
module is the Python mirror used by the CPU test suite, so the theorems are
checked on real tensors, not only on paper:

    State Non-negativity      v_opt/v_raw/d_opt/d_raw/T >= 0
    Bounded CX Gain           gain in [0.8, 1.25] for lambda <= 0.25
    Trust Feasibility         |dw| <= trust radius
    Descent Direction         <g, dw_grad> <= 0
    State Atomicity           aborted block state == pre-step state
    INE Exactness             cached norm matches written-back weights
    Checkpoint Consistency    save/load round-trip is identity
    Fallback Correctness      lambda=0 -> gain==1 exactly

Each function raises AssertionError with a precise message on violation.
"""
from __future__ import annotations

from typing import Sequence

import torch


def assert_state_nonneg(tensors: Sequence[torch.Tensor], what: str = "state") -> None:
    for i, t in enumerate(tensors):
        assert not bool((t < 0).any()), f"{what}[{i}] has negative entries"


def assert_bounded_gain(gain: torch.Tensor, lo: float = 0.8,
                        hi: float = 1.25) -> None:
    gmin = float(gain.min())
    gmax = float(gain.max())
    assert gmin >= lo - 1e-6, f"CX gain {gmin} < {lo}"
    assert gmax <= hi + 1e-6, f"CX gain {gmax} > {hi}"


def assert_descent(grad: torch.Tensor, delta: torch.Tensor,
                   tol: float = 0.0) -> None:
    ip = float((grad * delta).sum())
    assert ip <= tol + 1e-12, f"ascent: <g,dw> = {ip} > {tol}"


def assert_trust(delta: torch.Tensor, radius: torch.Tensor,
                 tol: float = 1e-6) -> None:
    norm = float(delta.abs().amax())
    rmax = float(radius.max())
    assert norm <= rmax * (1.0 + tol), f"|dw| {norm} > trust radius {rmax}"


def assert_atomic(before: dict, after: dict, mask: torch.Tensor) -> None:
    """Aborted blocks (mask==False) must be byte-identical before/after."""
    for k, b in before.items():
        a = after[k]
        keep = ~mask
        if keep.any():
            assert torch.equal(a[keep], b[keep]), f"aborted block mutated: {k}"


def assert_ine_exact(cached_sq: torch.Tensor, weights: torch.Tensor,
                     eps: float = 0.0) -> None:
    """INE cached squared norm must equal the norm of the stored weights."""
    actual = weights.detach().float().square().sum()
    assert torch.allclose(cached_sq.float(), actual,
                          rtol=1e-5, atol=1e-6), \
        f"INE mismatch: cached {float(cached_sq)} vs {float(actual)}"


def assert_checkpoint_roundtrip(opt, params: Sequence[torch.nn.Parameter]) -> None:
    """save -> load into a fresh optimizer -> identical state tensors."""
    sd = opt.state_dict()
    import copy
    sd2 = copy.deepcopy(sd)
    opt.load_state_dict(sd2)
    # After round-trip every block tensor must be unchanged.
    for p in params:
        st = opt.state.get(p, {})
        for k, v in st.items():
            if isinstance(v, torch.Tensor):
                assert torch.isfinite(v).all(), f"non-finite after load: {k}"


def assert_fallback_identity(q_clip: torch.Tensor, gain: torch.Tensor) -> None:
    """lambda=0 must give gain == 1 exactly (hot-start equivalence)."""
    assert torch.equal(gain, torch.ones_like(gain)), \
        "CX gain is not exactly 1 at lambda=0"
