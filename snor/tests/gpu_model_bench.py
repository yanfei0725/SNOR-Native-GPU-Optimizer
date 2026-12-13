#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""§10.1 realistic model-shape benchmark: many tensors, mixed sizes.

Compares native vs Python reference step time on a model-like parameter set,
and reports per-step latency + peak memory.  This is the number that matters
for "optimizer step" level (§10.1 layer 2).

    python gpu_model_bench.py <outjson>
"""
import json
import os
import statistics
import sys
import time

import torch

sys.path.insert(0, r"K:/ai/_engines/_bridge/_pushrepo")

torch.cuda.set_device(0)
torch.cuda.empty_cache()

# A transformer-ish shape mix: large 2D matrices + 1D norms + small gates.
SHAPES = [(4096, 4096)] * 4 + [(4096, 16384)] * 2 + [(16384, 4096)] * 2 \
         + [(4096,)] * 16 + [(1024, 1024)] * 8

WARMUP = 5
REPEATS = 20


def build():
    torch.manual_seed(0)
    ps = [torch.nn.Parameter(torch.randn(*s, device="cuda") * 0.05)
          for s in SHAPES]
    return ps


def bench(native, lmax=0.0):
    if native:
        os.environ.pop("SNOR_R4_NATIVE", None)
    else:
        os.environ["SNOR_R4_NATIVE"] = "0"
    # re-import so the env flag takes effect on a fresh optimizer
    import importlib
    import snor.r4_blapo as r4
    importlib.reload(r4)

    ps = build()
    o = r4.BLAPO([{"params": ps, "lr": 1e-3}], cx_lambda_max=lmax)
    grads = [torch.randn_like(p) * 1e-2 for p in ps]

    def one():
        for p, g in zip(ps, grads):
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
    total = sum(p.numel() for p in ps)
    del ps, o, grads
    torch.cuda.empty_cache()
    return dict(native=bool(native), lmax=float(lmax), total_params=int(total),
                n_tensors=len(SHAPES), median_ms=statistics.median(ts),
                p10_ms=ts[int(0.1 * (len(ts) - 1))],
                p90_ms=ts[int(0.9 * (len(ts) - 1))], peak_mb=peak)


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "K:/ai/tmp/gpu_model.json"
    mode = sys.argv[2] if len(sys.argv) > 2 else "native"
    r = bench(mode == "native")
    print(f"[{mode}] params={r['total_params']/1e6:.1f}M tensors={r['n_tensors']} "
          f"median={r['median_ms']:.3f}ms p10={r['p10_ms']:.3f} "
          f"p90={r['p90_ms']:.3f} peak={r['peak_mb']:.1f}MB", flush=True)
    with open(out, "w", encoding="utf-8") as f:
        json.dump(r, f, indent=2)
    print("saved", out)


if __name__ == "__main__":
    main()
