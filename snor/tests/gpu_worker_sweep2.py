#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""Worker-count sweep, measurement-clean (§R2-B).

Previous version rebuilt the 344M-param model and called empty_cache() inside
the loop, which polluted timings (spurious 80-180ms at workers>=512).  This
version builds the model ONCE per worker setting, keeps it resident, and
interleaves the sweep order so drift cannot be mistaken for a worker effect.

    python gpu_worker_sweep2.py <outjson>
"""
import json
import os
import statistics
import sys
import time

import torch

sys.path.insert(0, r"K:/ai/_engines/_bridge/_pushrepo")
torch.cuda.set_device(0)

SHAPES = [(4096, 4096)] * 4 + [(4096, 16384)] * 2 + [(16384, 4096)] * 2 \
         + [(4096,)] * 16 + [(1024, 1024)] * 8
WARMUP = 5
REPEATS = 20
WORKERS = [64, 128, 256, 384, 512, 768]


def measure(w):
    os.environ["BLAPO_WORKERS"] = str(w)
    os.environ.pop("SNOR_R4_NATIVE", None)
    import importlib
    import snor.r4_blapo as r4
    import snor.blapo_native as bn
    importlib.reload(bn)
    importlib.reload(r4)

    torch.manual_seed(0)
    ps = [torch.nn.Parameter(torch.randn(*s, device="cuda") * 0.05)
          for s in SHAPES]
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
    med = statistics.median(ts)
    del ps, o, gs
    # MUST release: 344M params x 2 (weight+grad) ~ 2.8GB per round. Without
    # this the card fills up over the sweep and later rounds page, which
    # produced 10x spurious slowdowns that looked like a worker-count effect.
    import gc
    gc.collect()
    torch.cuda.empty_cache()
    torch.cuda.synchronize()
    return med


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "K:/ai/tmp/worker_sweep2.json"
    # two passes, different order: drift would show up as order dependence
    acc = {w: [] for w in WORKERS}
    for order in (WORKERS, list(reversed(WORKERS))):
        for w in order:
            m = measure(w)
            acc[w].append(m)
            print(f"workers={w:>5} {m:7.3f}ms", flush=True)
    rows = [dict(workers=w, median_ms=statistics.median(v), runs=v)
            for w, v in acc.items()]
    best = min(rows, key=lambda r: r["median_ms"])
    print("\n=== summary (median of 2 passes) ===")
    for r in sorted(rows, key=lambda r: r["workers"]):
        print(f"  workers={r['workers']:>5} {r['median_ms']:7.3f}ms")
    print(f"BEST workers={best['workers']} {best['median_ms']:.3f}ms")
    with open(out, "w", encoding="utf-8") as f:
        json.dump(dict(device=torch.cuda.get_device_name(0), rows=rows,
                       best=best), f, indent=2)
    print("saved", out)


if __name__ == "__main__":
    main()
