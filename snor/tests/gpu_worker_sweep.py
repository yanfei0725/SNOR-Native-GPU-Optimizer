#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""Worker-count sweep — find the best persistent-CTA grid size (§R2-B).

The kernel already uses a grid-stride persistent loop:
    for (int b = blockIdx.x; b < total_blocks; b += gridDim.x)
with gridDim.x = min(workers, total_blocks), workers default 512.
This script measures whether 512 is actually optimal on gfx1100.

    python gpu_worker_sweep.py <outjson>
"""
import json
import os
import statistics
import sys
import time

import torch

sys.path.insert(0, r"K:/ai/_engines/_bridge/_pushrepo")
os.environ.pop("SNOR_R4_NATIVE", None)

import snor.r4_blapo as r4
from snor.blapo_native import _get_ext

torch.cuda.set_device(0)
torch.cuda.empty_cache()

# Realistic model: big 2D matrices produce many blocks (8192 + 20479 + ...)
SHAPES = [(4096, 4096)] * 4 + [(4096, 16384)] * 2 + [(16384, 4096)] * 2 \
         + [(4096,)] * 16 + [(1024, 1024)] * 8
WARMUP = 5
REPEATS = 20
WORKERS = [0, 64, 128, 256, 384, 512, 768, 1024, 1536, 2048]


def build():
    torch.manual_seed(0)
    return [torch.nn.Parameter(torch.randn(*s, device="cuda") * 0.05)
            for s in SHAPES]


def bench(workers):
    # Worker count must be set BEFORE plan construction: the plan pre-allocates
    # the INE partial buffer as G*W and fixes grid_count/worker_cap from it.
    # Calling snor_blapo_set_workers() after the plan exists changes only the
    # global launch cap -> grid/buffer mismatch -> out-of-bounds writes.
    os.environ["BLAPO_WORKERS"] = str(workers if workers > 0 else 512)
    ps = build()
    o = r4.BLAPO([{"params": ps, "lr": 1e-3}])
    grads = [torch.randn_like(p) * 1e-2 for p in ps]

    def one():
        for p, g in zip(ps, grads):
            p.grad = g
        o.step()

    for _ in range(WARMUP):
        one()
    torch.cuda.synchronize()

    ts = []
    for _ in range(REPEATS):
        torch.cuda.synchronize()
        t0 = time.perf_counter()
        one()
        torch.cuda.synchronize()
        ts.append((time.perf_counter() - t0) * 1e3)
    ts.sort()
    res = dict(workers=int(workers), median_ms=statistics.median(ts),
               p10_ms=ts[int(0.1 * (len(ts) - 1))],
               p90_ms=ts[int(0.9 * (len(ts) - 1))])
    del ps, o, grads
    torch.cuda.empty_cache()
    return res


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "K:/ai/tmp/worker_sweep.json"
    rows = []
    for w in WORKERS:
        r = bench(w)
        rows.append(r)
        print(f"workers={w:>5} median={r['median_ms']:7.3f}ms "
              f"p10={r['p10_ms']:7.3f} p90={r['p90_ms']:7.3f}", flush=True)
    best = min(rows, key=lambda r: r["median_ms"])
    print(f"\nBEST workers={best['workers']} {best['median_ms']:.3f}ms")
    payload = dict(device=torch.cuda.get_device_name(0), rows=rows,
                   best=best, shapes=[list(s) for s in SHAPES])
    with open(out, "w", encoding="utf-8") as f:
        json.dump(payload, f, indent=2)
    print("saved", out)


if __name__ == "__main__":
    main()
