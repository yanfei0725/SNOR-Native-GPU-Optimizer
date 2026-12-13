#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X core — the three spec entry points, reference implementation.

    make_candidate_update(state, grad, params, config)  -> CandidateUpdate
    check_block_feasibility(candidate, state, config)   -> BlockFeasibility
    commit_block(candidate, state, params)              -> BlockTransition

These mirror, block for block, what ``BLAPO.step`` does in its reference path:
clip -> dual-stat EMA -> Trust coefficient -> CX gain -> Lyapunov |c| ->
per-block commit.  They exist so the contract is executable and testable on
CPU; the native kernels implement the same scalar arithmetic and are NOT
allowed to call back into Python per block.

CandidateUpdate carries only block-level tensors (length nblocks) plus the
padded (nblocks, k) gradient/update blocks.  No full-size FP32 temporary is
retained beyond what the reference step already needs.
"""
from __future__ import annotations

from dataclasses import dataclass, field

import torch

from ..r4_blapo import cx_step_energy, cx_step_gain
from .state import SVOState
from .feasibility import BlockFeasibility, evaluate_blocks
from .transition import BlockTransition, commit_blocks


@dataclass
class SVOConfig:
    """Block-local hyperparameters for the reference candidate update."""
    lr: float = 1e-3
    eps: float = 1e-8
    eps_w: float = 1e-8
    eps_c: float = 1e-8
    d_safe: float = 1e-8
    rho: float = 0.05
    cap_max: float = 1.0
    kappa: float = 0.0
    t_min: float = 1e-6
    c_g: float = 1.0
    c_r: float = 1.0
    delta_rate: float = 0.05
    threshold_max: float = 1.0
    tau_s: float = 0.5
    tau_h: float = 2.0
    lambda_max: float = 0.0
    cx_ramp: float = 1.0
    use_trust_ratio: bool = False
    weight_decay: float = 0.0
    decoupled_wd: bool = True


@dataclass
class CandidateUpdate:
    """Block-level candidate plus the padded blocks the gates need."""
    weight_new: torch.Tensor          # (n,) flat new weights
    grad_blocks: torch.Tensor         # (nblocks, k) padded gradient
    delta_blocks: torch.Tensor        # (nblocks, k) padded gradient step
    q_clip: torch.Tensor              # (nblocks,)
    q_raw: torch.Tensor               # (nblocks,)
    rw2: torch.Tensor                 # (nblocks,)
    denom: torch.Tensor               # (nblocks,)
    q_step: torch.Tensor              # (nblocks,)
    radius: torch.Tensor              # (nblocks,) trust radius
    state_next: dict = field(default_factory=dict)   # v/d/T next
    # block-reduced stats kept for the finite gate
    aux: dict = field(default_factory=dict)


def _tree_reduce_sq(x: torch.Tensor, counts: torch.Tensor, k: int) -> torch.Tensor:
    """Per-block sum of squares of a padded (nblocks*k,) tensor."""
    return (x.reshape(-1, k) ** 2).sum(dim=1)


def make_candidate_update(state: SVOState, grad: torch.Tensor,
                          weight: torch.Tensor,
                          config: SVOConfig) -> CandidateUpdate:
    """Reference candidate update for one parameter tensor.

    ``grad`` / ``weight`` are flat (n,) tensors.  The function reproduces the
    BLAPO reference path exactly so it can be parity-tested against step().
    """
    n = int(weight.numel())
    k = max(1, int(state.block_size))
    nblocks = int(state.nblocks)
    dev = weight.device

    gf = grad.float().reshape(-1)
    wf = weight.float().reshape(-1)
    pad = nblocks * k - n
    gcp = torch.nn.functional.pad(gf, (0, pad)) if pad else gf
    wp = torch.nn.functional.pad(wf, (0, pad)) if pad else wf
    counts = (torch.arange(nblocks, device=dev) * k)
    counts = (n - counts).clamp(min=0, max=k)

    q_clip = _tree_reduce_sq(gcp, counts, k)
    q_raw = _tree_reduce_sq(gcp, counts, k)
    rw2 = _tree_reduce_sq(wp, counts, k)

    # Trust coefficient (c=1 limit branch / active branch), same as BLAPO.
    vhat = state.v_opt / state.d_opt.clamp_min(config.d_safe)
    denom = vhat + config.eps
    m_u = q_clip / (denom + config.eps_c)
    rw = torch.sqrt(rw2 + config.eps_w)
    r_group = torch.sqrt(rw2.mean() + config.eps_w)
    delta_cap = config.rho * torch.maximum(rw, config.kappa * r_group)
    if config.use_trust_ratio:
        c = (delta_cap * torch.rsqrt(m_u + config.eps_c)).clamp(max=config.cap_max)
    else:
        c = torch.where(m_u <= delta_cap * delta_cap,
                        torch.ones_like(m_u),
                        delta_cap * torch.rsqrt(m_u + config.eps_c)).clamp(
                            max=config.cap_max)
    # Lyapunov: |c| keeps magnitude and guarantees lr*c >= 0.
    c = c.abs()

    # CX bounded historical gain on the final inv.
    q_step = q_clip
    if config.lambda_max > 0.0 and config.cx_ramp > 0.0:
        q_step = cx_step_energy(q_clip, denom, config.eps,
                                config.cx_ramp, config.lambda_max)
    inv = torch.rsqrt(denom + config.eps)
    if q_step is not q_clip:
        inv = inv * cx_step_gain(q_clip, q_step)

    idx = torch.arange(n, device=dev) // k
    gc = gf.clamp(min=-state.threshold[idx], max=state.threshold[idx])
    u = gc * inv[idx]
    dw = -abs(float(config.lr)) * c[idx] * u
    # Decoupled weight decay is applied by the caller before this step (BLAPO
    # folds it into a_g on the old weight).  Keeping it out of the gradient
    # step is what makes the descent proof apply to the gradient term alone.
    weight_new = wf + dw

    delta_blocks = dw.reshape(-1)
    if pad:
        delta_blocks = torch.nn.functional.pad(delta_blocks, (0, pad))
    delta_blocks = delta_blocks.reshape(nblocks, k)
    grad_blocks = gcp.reshape(nblocks, k)

    return CandidateUpdate(
        weight_new=weight_new,
        grad_blocks=grad_blocks,
        delta_blocks=delta_blocks,
        q_clip=q_clip,
        q_raw=q_raw,
        rw2=rw2,
        denom=denom,
        q_step=q_step,
        radius=delta_cap * inv,
        aux=dict(c=c, inv=inv, m_u=m_u, counts=counts, k=k, n=n),
    )


def check_block_feasibility(candidate: CandidateUpdate, state: SVOState,
                            config: SVOConfig) -> BlockFeasibility:
    """Run the four gates on a candidate."""
    return evaluate_blocks(
        candidate.q_clip, candidate.q_raw, candidate.rw2, candidate.denom,
        candidate.grad_blocks, candidate.delta_blocks, candidate.radius,
        candidate.q_step, state.state_nonneg(), config.eps,
    )


def commit_block(candidate: CandidateUpdate, state: SVOState,
                 feasibility: BlockFeasibility,
                 strict_global: bool = False) -> BlockTransition:
    """Commit feasible blocks, abort the rest (no partial writes)."""
    return commit_blocks(feasibility.ok(), strict_global=strict_global)
