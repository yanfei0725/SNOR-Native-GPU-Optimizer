#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X feasibility — the four gates a candidate update must pass.

Per the SVO spec the candidate update is accepted block-locally only when:

    finite     every participating value is finite (g, w, candidate w')
    descent    <g, dw_grad> <= 0  (Lyapunov descent half-space)
    trust      |dw_grad| <= trust radius (Trust coefficient already enforces
               this elementwise, so the check is a cheap scalar bound)
    invariant  the post-commit state stays non-negative and q_step > 0

All functions are pure torch, no device sync, and are written so the GPU path
can mirror them with the same scalar arithmetic.  Nothing here allocates a
full-size temporary: every reduction is block-local (length nblocks).
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Optional

import torch

from ..r4_blapo import cx_step_gain, cx_step_energy


@dataclass
class BlockFeasibility:
    """Per-block verdicts, all length ``nblocks`` (bool tensors)."""
    finite: torch.Tensor
    descent: torch.Tensor
    trust: torch.Tensor
    invariant: torch.Tensor

    def ok(self) -> torch.Tensor:
        return self.finite & self.descent & self.trust & self.invariant

    def all_ok(self) -> bool:
        return bool(self.ok().all())


def check_finite(*tensors: torch.Tensor) -> torch.Tensor:
    """Per-tensor finite predicate.  Returns a 0-dim bool for one tensor.

    For block verdicts the caller passes already-block-reduced tensors (q_clip,
    rw2, ...); this helper just ANDs their finiteness, so it stays O(1) per
    block rather than O(n) per element.
    """
    out: Optional[torch.Tensor] = None
    for t in tensors:
        f = torch.isfinite(t)
        f = f.all() if f.ndim == 0 else f.reshape(f.shape[0], -1).all(dim=1) \
            if f.ndim > 1 else f
        out = f if out is None else (out & f)
    if out is None:
        return torch.ones((), dtype=torch.bool)
    return out


def check_descent(grad: torch.Tensor, delta: torch.Tensor,
                  tol: float = 0.0) -> torch.Tensor:
    """Block-local Lyapunov check: <g_block, dw_block> <= tol.

    ``grad`` / ``delta`` are (nblocks, k) blocks (padded).  The inner product
    is reduced per block, so this is O(nblocks) memory, not a full-size
    gradient copy.  The analytic guarantee (clip preserves sign ->
    <gc,g> >= 0 -> <dw_grad,g> = -lr*c*inv*<gc,g> <= 0 for lr*c >= 0) means
    this check normally passes trivially; it is here to catch the case where a
    caller feeds a non-projected coefficient.
    """
    prod = (grad * delta).reshape(grad.shape[0], -1).sum(dim=1)
    return prod <= tol


def check_trust(delta_grad: torch.Tensor, radius: torch.Tensor,
                tol: float = 1e-6) -> torch.Tensor:
    """Per-block |dw_grad| <= radius*(1+tol).

    ``radius`` is the block Trust bound (delta_cap * inv scale).  The update is
    already coefficient-scaled, so a violation means the coefficient escaped
    the Trust branch, not that the math is wrong.
    """
    norm = delta_grad.reshape(delta_grad.shape[0], -1).abs().amax(dim=1)
    return norm <= radius * (1.0 + tol)


def check_invariant(state_nonneg: bool, q_step: torch.Tensor,
                    eps: float = 0.0) -> torch.Tensor:
    """Post-commit state stays non-negative and q_step stays strictly positive."""
    ok = torch.ones_like(q_step, dtype=torch.bool)
    if not state_nonneg:
        ok = ok & False
    ok = ok & (q_step > eps)
    return ok


def cx_gain_bounded(q_clip: torch.Tensor, denom: torch.Tensor, eps: float,
                    ramp: float, lambda_max: float,
                    lo: float = 0.8, hi: float = 1.25) -> bool:
    """Assert the CX gain stays inside its documented bound for lambda<=0.25."""
    if lambda_max <= 0.0 or ramp <= 0.0:
        return True
    q_step = cx_step_energy(q_clip, denom, eps, ramp, lambda_max)
    gain = cx_step_gain(q_clip, q_step)
    return bool((gain >= lo).all() and (gain <= hi).all())


def evaluate_blocks(q_clip: torch.Tensor, q_raw: torch.Tensor,
                    rw2: torch.Tensor, denom: torch.Tensor,
                    grad_blocks: torch.Tensor, delta_blocks: torch.Tensor,
                    radius: torch.Tensor, q_step: torch.Tensor,
                    state_nonneg: bool, eps: float) -> BlockFeasibility:
    """Bundle the four gates into one call for the reference step.

    ``grad_blocks`` / ``delta_blocks`` are (nblocks, k) padded blocks; the
    finite gate uses the block-reduced stats (q_clip/q_raw/rw2) so it never
    touches the full gradient twice.
    """
    finite = check_finite(q_clip, q_raw, rw2, denom)
    descent = check_descent(grad_blocks, delta_blocks)
    trust = check_trust(delta_blocks, radius)
    invariant = check_invariant(state_nonneg, q_step, eps)
    return BlockFeasibility(finite=finite, descent=descent,
                            trust=trust, invariant=invariant)
