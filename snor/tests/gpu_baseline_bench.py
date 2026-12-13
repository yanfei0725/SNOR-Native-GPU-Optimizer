#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""§10.1 GPU baseline measurement — optimizer step latency vs size.

Measures native BLAPO step time across parameter scales, warmup + repeats,
records median/p10/p90 and peak memory.  CPU-side reference timing is included
for comparison but is NOT the deliverable number.

    python gpu_baseline_bench.py <outjson>
"""
import json
import os
import statistics
import sys
import time

import torch

sys.path.insert(0, r"K:/ai/_engines/_bridge/_pushrepo")
os.environ.pop("SNOR_R4_NATIVE", None)  # native path

import snor.r4_blapo as r4

torch.cuda.set_device(0)
torch.cuda.empty_cache()

SIZES = [1 << 16, 1 << 20, 1 << 22, 1 << 24]
WARMUP = 5
REPEATS = 30


def bench(n, lmax=0.0):
    torch.manual_seed(0)
    p = torch.nn.Parameter(torch.randn(n, device="cuda") * 0.05)
    o = r4.BLAPO([{"params": [p], "lr": 1e-3}], cx_lambda_max=lmax)
    g = torch.randn(n, device="cuda") * 1e-2

    def one():
        p.grad = g
        o.step()

    for _ in range(WARMUP):
        one()
    torch.cuda.synchronize()
    torch.cuda.reset_peak_memory_stats()

    ts = []
    for _ in range(REPEATS):
        torch.cuda.synchronize()
        t0 = time.perf_counter()
        one()
        torch.cuda.synchronize()
        ts.append((time.perf_counter() - t0) * 1e3)

    ts.sort()
    peak = torch.cuda.max_memory_allocated() / 1024 ** 2
    st = o.state[p]
    nblocks = int(st["v_opt"].numel()) if "v_opt" in st else -1
    if nblocks < 0:
        plan = getattr(o, "_native_plan", None)
        nblocks = int(getattr(plan, "nblocks", -1)) if plan is not None else -1
    res = dict(n=int(n), lmax=float(lmax), median_ms=statistics.median(ts),
               p10_ms=ts[int(0.1 * (len(ts) - 1))],
               p90_ms=ts[int(0.9 * (len(ts) - 1))],
               peak_mb=peak, blocks=nblocks)
    del p, o, g
    torch.cuda.empty_cache()
    return res


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "K:/ai/tmp/gpu_baseline.json"
    rows = []
    for n in SIZES:
        r = bench(n, 0.0)
        rows.append(r)
        print(f"n={n:>10} blocks={r['blocks']:>6} "
              f"median={r['median_ms']:7.3f}ms p10={r['p10_ms']:7.3f} "
              f"p90={r['p90_ms']:7.3f} peak={r['peak_mb']:7.1f}MB", flush=True)
    # CX cost: same size, lmax=0 vs 0.25
    cx = []
    for lmax in (0.0, 0.25):
        r = bench(1 << 22, lmax)
        cx.append(r)
        print(f"CX cost n={1<<22} lmax={lmax}: {r['median_ms']:.3f}ms", flush=True)
    payload = dict(device=torch.cuda.get_device_name(0),
                   torch=torch.__version__,
                   hip=getattr(torch.version, "hip", None),
                   sizes=rows, cx_cmp=cx)
    with open(out, "w", encoding="utf-8") as f:
        json.dump(payload, f, indent=2)
    print("saved", out)


if __name__ == "__main__":
    main()
