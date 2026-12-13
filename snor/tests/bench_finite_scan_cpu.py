#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""R2 finite-scan scheme comparison (CPU only, no GPU).

Measures scheme A (native full scan), B (tiled scan + reduction) and C (fused
reuse of block stats) on CPU tensors. This is a LOGICAL cost study only — it
does NOT predict GPU latency, which requires a real HIP/CUDA A/B (explicitly
out of scope here: user forbade GPU use).

Run: python snor/tests/bench_finite_scan_cpu.py
"""
from __future__ import annotations

import os
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

import torch  # noqa: E402
from snor.transaction import (  # noqa: E402
    SCAN_NATIVE, SCAN_TILED, SCAN_FUSED,
    scan_native, scan_tiled, scan_fused,
)


def bench(fn, repeat=5):
    ts = []
    for _ in range(repeat):
        t0 = time.perf_counter()
        fn()
        ts.append((time.perf_counter() - t0) * 1000.0)
    ts.sort()
    return ts[len(ts) // 2]  # median ms


def block_bad_from_tensors(tensors, k=4096):
    """Emulate scheme C: per-block flags produced during the stats pass."""
    flags = []
    for t in tensors:
        f = t.reshape(-1)
        for s in range(0, f.numel(), k):
            flags.append(not bool(torch.isfinite(f[s:s + k]).all()))
    return flags


def main():
    torch.manual_seed(0)
    sizes = [10_000, 100_000, 1_000_000]
    print("scheme | elems   | A_native | B_tiled | C_fused | agrees")
    print("-------+---------+----------+---------+---------+-------")
    for n in sizes:
        ts = [torch.randn(n), torch.randn(n // 2)]
        # C's flags come from a stats pass; build them once outside timing.
        cflags = block_bad_from_tensors(ts)
        a = bench(lambda: scan_native(ts))
        b = bench(lambda: scan_tiled(ts, tile_size=65536))
        c = bench(lambda: scan_fused(cflags))
        ok = (scan_native(ts).all_finite == scan_tiled(ts).all_finite ==
              scan_fused(cflags).all_finite)
        print(f"A/B/C  | {n:7d} | {a:8.4f} | {b:7.4f} | {c:7.4f} | {ok}")
    print("\n[bench] CPU logical costs only. GPU kernel costs need on-device A/B "
          "(deferred: no GPU available).")
    print("[bench] Qualitative guide (from kernel structure):")
    print("  A native : 1 full g/w pass, no temp flags, baseline.")
    print("  B tiled   : same reads + temp tile flags + final reduce; helps "
          "occupancy on large tensors.")
    print("  C fused   : reuses stats-pass bad flags, 0 extra reads, but adds "
          "cross-block sync/coupling.")


if __name__ == "__main__":
    main()
