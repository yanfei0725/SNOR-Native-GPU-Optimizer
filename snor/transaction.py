#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""R1/R2 — unified transactional finite gate for SNOR/BLAPO.

R1 (Transactional State Integrity)
----------------------------------
One decision, computed once per step, governs every mutable component:

    BLAPO   v_opt / v_raw / d_opt / d_raw / T / coef
    INE     S_group / rgroup / S_partial
    SRUA    weights / FP32 residuals / per-param v,d,T
    double  d_opt_next / d_raw_next (swap must be a no-op on Abort)
    counter applied_steps / n_skipped / aborted_steps

    Commit  <=> all participating tensors are finite  -> advance everything.
    Abort   <=> any participating tensor is non-finite -> mutate NOTHING.

The native HIP kernel historically did this device-side with a single global
flag (g_blapo_gfinite).  This module supplies the *host-side* reference of the
same contract so that SRUA (which lives in Python and is excluded from the
native descriptor) and the counters obey the identical rule.

R2 — three finite-scan schemes, same mathematical result
--------------------------------------------------------
    A  native   one pass over every tensor, OR of all non-finite flags.
                Cost: one logical pass; baseline (current HIP gf_scan).
    B  tiled    build logical tiles -> per-tile finite flag -> final reduce.
                Cost: temporary tile flags + reduction, extra descriptor.
    C  fused    reuse the per-block `bad` accumulator already produced by the
                block-stat pass; no new memory traffic, but couples the gate
                to the update kernel and adds a cross-block sync.

All three are pure functions over torch tensors and run on CPU.  They never
touch a GPU device, so they can be validated with a CPU-only torch build.
"""
from __future__ import annotations

import os
from dataclasses import dataclass, field
from typing import Iterable, List, Optional, Sequence, Union

import torch

SCAN_NATIVE = "A_native"
SCAN_TILED = "B_tiled"
SCAN_FUSED = "C_fused"
SCAN_MODES = (SCAN_NATIVE, SCAN_TILED, SCAN_FUSED)


def scan_mode_from_env(default: str = SCAN_NATIVE) -> str:
    raw = os.environ.get("SNOR_TXN_SCAN", default).strip().lower()
    return {
        "a": SCAN_NATIVE, "native": SCAN_NATIVE, SCAN_NATIVE: SCAN_NATIVE,
        "b": SCAN_TILED, "tiled": SCAN_TILED, SCAN_TILED: SCAN_TILED,
        "c": SCAN_FUSED, "fused": SCAN_FUSED, SCAN_FUSED: SCAN_FUSED,
    }.get(raw, default)


def finite_flag(t: torch.Tensor) -> torch.Tensor:
    """0-dim bool tensor, True when every element of t is finite.

    Device-agnostic: the HIP/CUDA kernels implement the same predicate with
    isfinite(); keeping it as a tensor (not .item()) avoids a premature sync.
    """
    if t.numel() == 0:
        return torch.ones((), dtype=torch.bool, device=t.device)
    return torch.isfinite(t).all()


@dataclass
class FiniteSignals:
    """Result of a finite scan; per_block is optional (scheme B/C only)."""
    all_finite: bool
    bad_count: int = 0
    per_block: List[bool] = field(default_factory=list)
    mode: str = SCAN_NATIVE

    def __bool__(self) -> bool:
        return self.all_finite


def _as_bool(v: Union[torch.Tensor, bool]) -> bool:
    return bool(v.item() if isinstance(v, torch.Tensor) else v)


def scan_native(tensors: Sequence[torch.Tensor]) -> FiniteSignals:
    """Scheme A — full tensor scan, OR of non-finite flags (HIP gf_scan model)."""
    bad = 0
    for t in tensors:
        if not _as_bool(finite_flag(t)):
            bad += 1
    return FiniteSignals(all_finite=(bad == 0), bad_count=bad, mode=SCAN_NATIVE)


def scan_tiled(tensors: Sequence[torch.Tensor], tile_size: int = 65536) -> FiniteSignals:
    """Scheme B — tiled parallel scan with per-tile flags + final reduction.

    Mirrors the tiled-init descriptor idea: no logical address may cross a
    tensor boundary; each tile produces one finite flag, then a single reduce.
    """
    tile_size = max(1, int(tile_size))
    per_block: List[bool] = []
    bad = 0
    for t in tensors:
        flat = t.reshape(-1)
        for start in range(0, flat.numel(), tile_size):
            ok = _as_bool(finite_flag(flat[start:start + tile_size]))
            per_block.append(ok)
            if not ok:
                bad += 1
    return FiniteSignals(all_finite=(bad == 0), bad_count=bad,
                         per_block=per_block, mode=SCAN_TILED)


def scan_fused(block_bad: Iterable[Union[torch.Tensor, bool]]) -> FiniteSignals:
    """Scheme C — reuse per-block bad flags from the block-stat pass.

    `block_bad[i]` is True when block i saw a non-finite g or w.  No tensor is
    read twice; the cost is a cross-block reduction/sync in the kernel.
    """
    per_block = [_as_bool(v) for v in block_bad]
    bad = sum(1 for v in per_block if v)
    return FiniteSignals(all_finite=(bad == 0), bad_count=bad,
                         per_block=per_block, mode=SCAN_FUSED)


def scan(tensors: Sequence[torch.Tensor], mode: str = SCAN_NATIVE,
         tile_size: int = 65536,
         block_bad: Optional[Sequence[Union[torch.Tensor, bool]]] = None) -> FiniteSignals:
    """Dispatch to A/B/C; all modes must return the same `all_finite`."""
    if mode == SCAN_TILED:
        return scan_tiled(tensors, tile_size)
    if mode == SCAN_FUSED:
        if block_bad is None:
            raise ValueError("scheme C requires block_bad flags from the stats pass")
        return scan_fused(block_bad)
    return scan_native(tensors)


@dataclass
class Ledger:
    """Counter block governed by the same commit/abort decision."""
    applied_steps: int = 0
    n_skipped: int = 0
    aborted_steps: int = 0

    def commit(self) -> None:
        self.applied_steps += 1

    def abort(self, bad_count: int = 0) -> None:
        self.aborted_steps += 1
        self.n_skipped += max(0, int(bad_count))

    def as_dict(self) -> dict:
        return dict(applied_steps=self.applied_steps,
                    n_skipped=self.n_skipped,
                    aborted_steps=self.aborted_steps)


def participating_tensors(param_groups, srua_residuals=None,
                          include_weights: bool = True) -> List[torch.Tensor]:
    """Every tensor a step may mutate or read for its finite decision.

    Gradients of params with grad=None are omitted (native uses a zero buffer).
    SRUA residuals are included because the SRUA write-back is part of the
    transaction and must not commit on an aborted step.
    """
    out: List[torch.Tensor] = []
    for group in param_groups:
        for p in group["params"]:
            g = getattr(p, "grad", None)
            if g is not None:
                out.append(g)
            if include_weights:
                out.append(p.detach())
    if srua_residuals:
        for r in srua_residuals:
            out.append(r.detach())
    return out
