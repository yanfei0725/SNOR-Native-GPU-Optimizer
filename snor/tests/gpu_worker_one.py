#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""Single worker-count measurement, one process per config.

Called by gpu_worker_sweep3.py.  Running each config in its own process is the
only way to keep the measurement clean: the native plan binds BLAPO_WORKERS at
construction and the 344M-param model leaves 2.8GB resident per round, so
in-process reuse either leaks or pages and fakes a worker-count effect.

    python gpu_worker_one.py <workers> <outjson>
"""
import gc
import json
import os
import statistics
import sys
import time

import torch

sys.path.insert(0, r"K:/ai/_engines/_bridge/_pushrepo")

workers = int(sys.argv[1])
out = sys.argv[2]

os.environ["BLAPO_WORKERS"] = str(workers)
os.environ.pop("SNOR_R4_NATIVE", None)

torch.cuda.set_device(0)

import snor.r4_blapo as r4

SHAPES = [(4096, 4096)] * 4 + [(4096, 16384)] * 2 + [(16384, 4096)] * 2 \
         + [(4096,)] * 16 + [(1024, 1024)] * 8
WARMUP = 5
REPEATS = 20

torch.manual_seed(0)
ps = [torch.nn.Parameter(torch.randn(*s, device="cuda") * 0.05) for s in SHAPES]
o = r4.BLAPO([{"params": ps, "lr": 1e-3}])
gs = [torch.randn_like(p) * 1e-2 for p in ps]

for _ in range(WARMUP):
    for p, g in zip(ps, gs):
        p.grad = g
    o.step()
torch.cuda.synchronize()

ts = []
for _ in range(REPEATS):
    torch.cuda.synchronize()
    t0 = time.perf_counter()
    for p, g in zip(ps, gs):
        p.grad = g
    o.step()
    torch.cuda.synchronize()
    ts.append((time.perf_counter() - t0) * 1e3)
ts.sort()

plan = o._native_plan
res = dict(workers=workers, median_ms=statistics.median(ts),
           p10_ms=ts[int(0.1 * (len(ts) - 1))],
           p90_ms=ts[int(0.9 * (len(ts) - 1))],
           grid_count=plan.grid_count, ine_W=plan.ine_W,
           total_blocks=plan.total_blocks,
           peak_mb=torch.cuda.max_memory_allocated() / 1024 ** 2)
with open(out, "w", encoding="utf-8") as f:
    json.dump(res, f, indent=2)
print(f"workers={workers} {res['median_ms']:.3f}ms grid={res['grid_count']} "
      f"ine_W={res['ine_W']} peak={res['peak_mb']:.0f}MB")
