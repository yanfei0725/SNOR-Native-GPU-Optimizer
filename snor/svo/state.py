#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X state — one view over the existing BLAPO block state.

This module does NOT introduce a new optimizer state.  It is a *view* over the
state BLAPO already maintains per parameter block:

    v_opt / v_raw     clipped / raw second-moment EMA (block scalar)
    d_opt / d_raw     bias-correction denominators
    threshold         adaptive clip T
    coef              last committed Trust coefficient c
    norm_state        INE cache (S_group / rgroup) or None
    ledger            transaction.Ledger (commit/abort counters)

The point of the view is to give feasibility / transition / invariants a single
typed handle instead of passing six loose tensors around.  It allocates
nothing: every field aliases the tensors already owned by the optimizer state
dict, so mutating through the view is the same object mutation as before.

Kept deliberately free of any full-size momentum tensor and of any global
gradient scan: the SVO spec forbids both on the default path.
"""
from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any, Optional

import torch


@dataclass
class SVOState:
    """Block-level state view.  All tensors are length ``nblocks``."""

    v_opt: torch.Tensor
    v_raw: torch.Tensor
    d_opt: torch.Tensor
    d_raw: torch.Tensor
    threshold: torch.Tensor
    coef: torch.Tensor
    norm_state: Any = None
    ledger: Any = None
    block_size: int = 0
    n: int = 0
    nblocks: int = 0

    # ---- construction -------------------------------------------------
    @classmethod
    def from_dict(cls, st: dict, block_size: int, n: int,
                  norm_state: Any = None, ledger: Any = None) -> "SVOState":
        """Wrap an existing BLAPO per-param state dict (no copy)."""
        nblocks = int(st["v_opt"].numel())
        return cls(
            v_opt=st["v_opt"],
            v_raw=st["v_raw"],
            d_opt=st["d_opt"],
            d_raw=st["d_raw"],
            threshold=st["T"],
            coef=st.get("coef", torch.zeros_like(st["T"])),
            norm_state=norm_state,
            ledger=ledger,
            block_size=int(block_size),
            n=int(n),
            nblocks=nblocks,
        )

    # ---- serialisation -------------------------------------------------
    def to_dict(self) -> dict:
        """Project back to the BLAPO state-dict keys (aliases, not copies)."""
        return {
            "v_opt": self.v_opt,
            "v_raw": self.v_raw,
            "d_opt": self.d_opt,
            "d_raw": self.d_raw,
            "T": self.threshold,
            "coef": self.coef,
        }

    def snapshot(self) -> dict:
        """Detached clone for transaction rollback (block-local only)."""
        return {k: v.detach().clone() for k, v in self.to_dict().items()}

    def restore(self, snap: dict) -> None:
        """In-place restore from a snapshot taken by :meth:`snapshot`."""
        for k, v in snap.items():
            tgt = self.to_dict()[k]
            tgt.copy_(v)

    # ---- cheap invariants ---------------------------------------------
    def state_nonneg(self) -> bool:
        """Every adaptive statistic must stay >= 0 (T >= 0 as well).

        ``d_opt``/``d_raw`` are bias-correction denominators in (0, 1] and
        ``v_opt``/``v_raw`` are EMA of non-negative energies, so any negative
        entry is a real invariant violation, not a numerical curiosity.
        """
        for t in (self.v_opt, self.v_raw, self.d_opt, self.d_raw,
                  self.threshold):
            if bool((t < 0).any()):
                return False
        return True
