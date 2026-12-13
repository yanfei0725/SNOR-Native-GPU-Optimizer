#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X tuning — offline launch-configuration search.

This package NEVER runs during training.  It is invoked at init or in a
dedicated benchmark job, produces a validated KernelConfig, and caches it by
workload fingerprint.  See docs/SVO_X.md §R3.

    candidates.py  search space (CTA/workers/tile/LDS/vector/scheduling)
    workload.py    hardware + workload fingerprint
    benchmark.py   warmup / repeat / correctness-first protocol
    selector.py    min T_step s.t. parity/spill/state/memory gates
    cache.py       fingerprint-keyed result cache
"""
from __future__ import annotations

from .candidates import (KernelConfig, CTA_THREADS, WORKERS, TILE_SIZE,
                         LDS_BUDGET, VECTOR_WIDTH, SCHEDULING, grid,
                         prune_invalid, default_candidates)
from .workload import WorkloadFingerprint, fingerprint
from .benchmark import BenchResult, BenchProtocol, bench_one, measure
from .selector import Selection, select
from .cache import ConfigCache

__all__ = [
    "KernelConfig", "CTA_THREADS", "WORKERS", "TILE_SIZE", "LDS_BUDGET",
    "VECTOR_WIDTH", "SCHEDULING", "grid", "prune_invalid", "default_candidates",
    "WorkloadFingerprint", "fingerprint",
    "BenchResult", "BenchProtocol", "bench_one", "measure",
    "Selection", "select", "ConfigCache",
]
