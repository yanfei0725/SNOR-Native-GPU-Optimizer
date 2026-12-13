#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X tuning — candidate search space.

The spec fixes the initial candidate grid; these are *starting points*, not
pre-blessed optima.  A configuration is only accepted after parity, zero-spill,
state-invariant and memory gates pass (see selector.py).

No online tuning: this whole package runs at init / offline benchmark time.
"""
from __future__ import annotations

from dataclasses import dataclass, asdict, field
from itertools import product
from typing import Iterable, List, Optional


@dataclass(frozen=True)
class KernelConfig:
    """One point in the launch-configuration space."""
    cta_threads: int = 256
    workers: int = 256
    tile_size: int = 4096
    lds_budget: int = 0
    vector_width: int = 1
    scheduling: str = "persistent"   # "persistent" | "grid"

    def key(self) -> str:
        return (f"cta{self.cta_threads}_w{self.workers}_t{self.tile_size}"
                f"_lds{self.lds_budget}_v{self.vector_width}_s{self.scheduling}")

    def as_dict(self) -> dict:
        return asdict(self)


# Spec §R3 initial candidate sets (not optima).
CTA_THREADS = (128, 256, 512)
WORKERS = (64, 128, 256, 384, 512)
TILE_SIZE = (1024, 2048, 4096, 8192)
LDS_BUDGET = (0, 2048, 4096, 8192, 16384)
VECTOR_WIDTH = (1, 2, 4)
SCHEDULING = ("persistent", "grid")


def grid(cta: Iterable[int] = CTA_THREADS,
         workers: Iterable[int] = WORKERS,
         tile: Iterable[int] = TILE_SIZE,
         lds: Iterable[int] = LDS_BUDGET,
         vec: Iterable[int] = (1,),
         sched: Iterable[str] = ("persistent",)) -> List[KernelConfig]:
    """Full cartesian product of the given axes.

    Default vec/sched are single-valued to keep the grid ~300 points; pass the
    full sets explicitly for the exhaustive sweep.
    """
    out: List[KernelConfig] = []
    for c, w, t, l, v, s in product(cta, workers, tile, lds, vec, sched):
        out.append(KernelConfig(cta_threads=int(c), workers=int(w),
                                tile_size=int(t), lds_budget=int(l),
                                vector_width=int(v), scheduling=str(s)))
    return out


def prune_invalid(configs: Iterable[KernelConfig],
                  max_threads: int = 1024,
                  lds_limit: int = 65536) -> List[KernelConfig]:
    """Drop configs that cannot be legal on any supported target.

    Cheap structural filters only; real occupancy/spill rejection happens after
    a compile+run in selector.py.
    """
    out = []
    for c in configs:
        if c.cta_threads > max_threads or c.cta_threads <= 0:
            continue
        if c.workers <= 0 or c.tile_size <= 0:
            continue
        if c.lds_budget > lds_limit or c.lds_budget < 0:
            continue
        if c.vector_width not in (1, 2, 4, 8):
            continue
        out.append(c)
    return out


def default_candidates() -> List[KernelConfig]:
    return prune_invalid(grid())
