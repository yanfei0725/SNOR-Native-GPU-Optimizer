#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X tuning — selector.

    min_phi  T_step(phi)
    s.t.     Parity(phi) = PASS
             Spill(phi)  = 0
             StateInvariant(phi) = PASS
             Memory(phi) <= M_max

Selects the fastest *accepted* candidate, but only switches away from the
baseline when the improvement exceeds the protocol's noise margin.  If nothing
beats the baseline, the baseline wins -- "no regression" is a valid outcome.
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import List, Optional, Sequence

from .benchmark import BenchResult, BenchProtocol
from .candidates import KernelConfig


@dataclass
class Selection:
    best: Optional[KernelConfig]
    baseline_ms: float
    best_ms: float
    improved: bool
    reason: str
    considered: int
    accepted: int


def select(results: Sequence[BenchResult],
           configs: Sequence[KernelConfig],
           baseline_key: str,
           baseline_ms: float,
           max_memory_mb: float = float("inf"),
           proto: Optional[BenchProtocol] = None) -> Selection:
    proto = proto or BenchProtocol()
    by_key = {c.key(): c for c in configs}
    accepted: List[BenchResult] = [
        r for r in results
        if r.accepted and r.memory_mb <= max_memory_mb
    ]
    if not accepted:
        return Selection(best=by_key.get(baseline_key), baseline_ms=baseline_ms,
                         best_ms=baseline_ms, improved=False,
                         reason="no_accepted_candidate", considered=len(results),
                         accepted=0)
    accepted.sort(key=lambda r: r.median_ms)
    top = accepted[0]
    thr = baseline_ms * (1.0 - proto.min_improvement)
    if top.median_ms <= thr and top.median_ms < baseline_ms:
        return Selection(best=by_key.get(top.config_key),
                         baseline_ms=baseline_ms, best_ms=top.median_ms,
                         improved=True, reason="beats_baseline",
                         considered=len(results), accepted=len(accepted))
    return Selection(best=by_key.get(baseline_key), baseline_ms=baseline_ms,
                     best_ms=baseline_ms, improved=False,
                     reason="within_noise", considered=len(results),
                     accepted=len(accepted))
