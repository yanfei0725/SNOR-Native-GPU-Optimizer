#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X transition — block-local commit / abort.

The SVO default is *block-local* transactional commit, not a full-model
all-or-nothing scan:

    commit(block)  iff the block's participating values are finite AND its
                   local invariants hold.
    abort(block)   -> parameters, adaptive state, INE contribution and counters
                   for that block stay byte-identical to the pre-step state.

The strict global all-or-nothing mode is preserved as an *optional diagnostic*
(``strict_global=True``) and must never become the default silently.

This module is the reference semantics; the HIP kernel implements the same
rule with the per-block ``bad`` sentinel and a no-op double-buffer swap.
"""
from __future__ import annotations

from dataclasses import dataclass, field
from typing import List, Optional

import torch


@dataclass
class BlockLedger:
    """Block-local counters, mirroring transaction.Ledger at block granularity."""
    committed: int = 0
    aborted: int = 0

    def as_dict(self) -> dict:
        return dict(committed=self.committed, aborted=self.aborted)


@dataclass
class BlockTransition:
    """Result of committing a subset of blocks.

    ``mask`` is length nblocks; True where the block committed.  The caller
    applies ``torch.where(mask, candidate, previous)`` so an aborted block is a
    no-op, never a partial write.
    """
    mask: torch.Tensor
    ledger: BlockLedger = field(default_factory=BlockLedger)

    @property
    def n_committed(self) -> int:
        return int(self.mask.sum().item())

    @property
    def n_aborted(self) -> int:
        return int(self.mask.numel() - self.n_committed)


def select_committable(ok: torch.Tensor,
                       strict_global: bool = False) -> torch.Tensor:
    """Turn per-block verdicts into a commit mask.

    * block-local (default): each block commits iff ``ok[block]``.
    * strict global (diagnostic): every block commits iff *all* are ok; any
      single bad block aborts the whole step.  This is the old all-or-nothing
      behaviour and is opt-in only.
    """
    if strict_global:
        all_ok = bool(ok.all())
        return torch.full_like(ok, all_ok)
    return ok


def apply_transition(previous: torch.Tensor, candidate: torch.Tensor,
                     mask: torch.Tensor) -> torch.Tensor:
    """Per-block select: committed blocks take candidate, aborted keep previous.

    ``previous`` / ``candidate`` are (nblocks, ...) or (nblocks,) tensors.
    A 0-dim ``mask`` is broadcast to every element (the per-parameter gate the
    Python reference path uses, which is stricter than block-local).  Aborted
    entries are returned bit-identical to ``previous``.
    """
    if mask.ndim == 0:
        return torch.where(mask, candidate, previous)
    shape = [mask.numel()] + [1] * (previous.ndim - 1)
    m = mask.reshape(shape)
    return torch.where(m, candidate, previous)


def commit_blocks(ok: torch.Tensor, strict_global: bool = False) -> BlockTransition:
    """Build the commit mask and update the block ledger."""
    mask = select_committable(ok, strict_global=strict_global)
    led = BlockLedger(committed=int(mask.sum().item()),
                      aborted=int(mask.numel() - int(mask.sum().item())))
    return BlockTransition(mask=mask, ledger=led)


def abort_all(nblocks: int) -> BlockTransition:
    """Explicit all-abort (used by the strict global gate on a bad step)."""
    mask = torch.zeros(nblocks, dtype=torch.bool)
    return BlockTransition(mask=mask, ledger=BlockLedger(committed=0,
                                                         aborted=int(nblocks)))
