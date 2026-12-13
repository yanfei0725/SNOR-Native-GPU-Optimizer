#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X tuning — measurement protocol.

Per the spec the tuner must: run correctness before timing, warm up
independently, use repeated measurements, and reject configs with spills or
numerical mismatches.  This module implements that protocol as pure Python so
it is testable on CPU; the actual kernel timing callable is injected by the
caller (on a GPU box it wraps the real launch; on CPU it can be a stub).
"""
from __future__ import annotations

import statistics
import time
from dataclasses import dataclass, field
from typing import Callable, Dict, List, Optional, Sequence


@dataclass
class BenchResult:
    config_key: str
    median_ms: float
    p10_ms: float
    p90_ms: float
    samples: int
    parity_ok: bool
    spill: int
    state_invariant_ok: bool
    memory_mb: float
    rejected_reason: Optional[str] = None

    @property
    def accepted(self) -> bool:
        return (self.rejected_reason is None and self.parity_ok
                and self.spill == 0 and self.state_invariant_ok)


@dataclass
class BenchProtocol:
    warmup: int = 3
    repeats: int = 10
    # A config must beat the baseline by this fraction to be preferred, to
    # avoid selecting on measurement noise.
    min_improvement: float = 0.02


def measure(fn: Callable[[], None], warmup: int, repeats: int) -> List[float]:
    """Warm up, then time `repeats` runs; return per-run milliseconds."""
    for _ in range(max(0, warmup)):
        fn()
    out: List[float] = []
    for _ in range(max(1, repeats)):
        t0 = time.perf_counter()
        fn()
        out.append((time.perf_counter() - t0) * 1e3)
    return out


def summarize(samples: Sequence[float]) -> tuple:
    s = sorted(samples)
    n = len(s)
    p10 = s[max(0, int(0.10 * (n - 1)))]
    p90 = s[min(n - 1, int(0.90 * (n - 1)))]
    return statistics.median(s), p10, p90


def bench_one(config_key: str,
              run: Callable[[], None],
              correctness: Callable[[], bool],
              spill: int,
              state_invariant: Callable[[], bool],
              memory_mb: float,
              proto: BenchProtocol) -> BenchResult:
    """Full protocol for a single candidate."""
    parity_ok = bool(correctness())
    inv_ok = bool(state_invariant())
    reason = None
    if not parity_ok:
        reason = "parity_fail"
    elif spill != 0:
        reason = "spill"
    elif not inv_ok:
        reason = "state_invariant_fail"
    if reason is not None:
        return BenchResult(config_key=config_key, median_ms=float("inf"),
                           p10_ms=float("inf"), p90_ms=float("inf"),
                           samples=0, parity_ok=parity_ok, spill=spill,
                           state_invariant_ok=inv_ok, memory_mb=memory_mb,
                           rejected_reason=reason)
    samples = measure(run, proto.warmup, proto.repeats)
    med, p10, p90 = summarize(samples)
    return BenchResult(config_key=config_key, median_ms=med, p10_ms=p10,
                       p90_ms=p90, samples=len(samples), parity_ok=parity_ok,
                       spill=spill, state_invariant_ok=inv_ok,
                       memory_mb=memory_mb)
