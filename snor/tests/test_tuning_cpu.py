#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X tuning CPU tests — search space, fingerprint, selector, cache.

CPU-only.  Prints ``ALL_TUNING_CPU_OK`` on success.
"""
import os
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__)))))

import torch

from snor.tuning import (KernelConfig, grid, prune_invalid, default_candidates,
                         fingerprint, WorkloadFingerprint, BenchProtocol,
                         BenchResult, select, ConfigCache, measure)


def test_1_grid_and_prune():
    g = grid(cta=(128, 256), workers=(64, 128), tile=(1024,), lds=(0, 2048),
             vec=(1,), sched=("persistent",))
    assert len(g) == 2 * 2 * 1 * 2 * 1 * 1 == 8
    bad = [KernelConfig(cta_threads=4096), KernelConfig(lds_budget=10 ** 9),
           KernelConfig(workers=0)]
    pruned = prune_invalid(bad)
    assert pruned == [], "invalid configs not pruned"
    d = default_candidates()
    assert len(d) > 0
    print(f"[TUNE] grid ok, default candidates={len(d)}")


def test_2_fingerprint_keys():
    p = torch.nn.Parameter(torch.randn(4096))
    fp = fingerprint([{"params": [p]}], block_size=1024, dtype="float32")
    assert fp.total_params == 4096 and fp.n_tensors == 1
    assert fp.block_count == 4
    d1 = fp.digest()
    # same inputs -> same digest
    fp2 = fingerprint([{"params": [p]}], block_size=1024, dtype="float32")
    assert d1 == fp2.digest()
    # different block size -> different digest
    fp3 = fingerprint([{"params": [p]}], block_size=2048, dtype="float32")
    assert fp3.digest() != d1, "fingerprint not sensitive to block size"
    print(f"[TUNE] fingerprint digest={d1} (size/block sensitive)")


def test_3_selector_gates():
    cfgs = [KernelConfig(cta_threads=128), KernelConfig(cta_threads=256),
            KernelConfig(cta_threads=512)]
    base = cfgs[0].key()
    results = [
        # baseline
        BenchResult(base, 10.0, 9.9, 10.1, 10, True, 0, True, 100),
        # faster but spills -> must be rejected
        BenchResult(cfgs[1].key(), 8.0, 7.9, 8.1, 10, True, 3, True, 100),
        # faster and clean -> should win
        BenchResult(cfgs[2].key(), 8.5, 8.4, 8.6, 10, True, 0, True, 100),
    ]
    sel = select(results, cfgs, baseline_key=base, baseline_ms=10.0)
    assert sel.improved, "clean faster config not selected"
    assert sel.best.cta_threads == 512, f"wrong winner: {sel.best}"
    assert sel.accepted == 2, f"spill config not filtered: {sel.accepted}"
    print("[TUNE] selector rejects spill, picks clean faster config")


def test_4_selector_noise_margin():
    cfgs = [KernelConfig(cta_threads=128), KernelConfig(cta_threads=256)]
    base = cfgs[0].key()
    # 1% faster is inside the 2% noise margin -> keep baseline
    results = [BenchResult(base, 10.0, 9.9, 10.1, 10, True, 0, True, 100),
               BenchResult(cfgs[1].key(), 9.9, 9.8, 10.0, 10, True, 0, True, 100)]
    sel = select(results, cfgs, baseline_key=base, baseline_ms=10.0)
    assert not sel.improved and sel.reason == "within_noise"
    print("[TUNE] selector keeps baseline inside noise margin")


def test_5_selector_all_rejected():
    cfgs = [KernelConfig(cta_threads=128), KernelConfig(cta_threads=256)]
    base = cfgs[0].key()
    results = [BenchResult(base, 10.0, 9.9, 10.1, 10, False, 0, True, 100),
               BenchResult(cfgs[1].key(), 9.0, 8.9, 9.1, 10, True, 5, True, 100)]
    sel = select(results, cfgs, baseline_key=base, baseline_ms=10.0)
    assert not sel.improved and sel.reason == "no_accepted_candidate"
    print("[TUNE] all-rejected -> fall back to baseline (no silent switch)")


def test_6_memory_cap():
    cfgs = [KernelConfig(cta_threads=128), KernelConfig(cta_threads=256)]
    base = cfgs[0].key()
    results = [BenchResult(base, 10.0, 9.9, 10.1, 10, True, 0, True, 100),
               BenchResult(cfgs[1].key(), 8.0, 7.9, 8.1, 10, True, 0, True, 500)]
    sel = select(results, cfgs, baseline_key=base, baseline_ms=10.0,
                 max_memory_mb=200)
    assert not sel.improved, "over-memory config selected"
    print("[TUNE] memory cap excludes over-budget config")


def test_7_cache_roundtrip():
    with tempfile.TemporaryDirectory() as td:
        cache = ConfigCache(os.path.join(td, "c.json"))
        p = torch.nn.Parameter(torch.randn(2048))
        fp = fingerprint([{"params": [p]}], block_size=1024)
        assert cache.get(fp) is None
        cfg = KernelConfig(cta_threads=256, workers=128)
        cache.put(fp, cfg, step_ms=1.23)
        got = cache.get(fp)
        assert got == cfg, f"cache roundtrip mismatch: {got}"
        # different fingerprint -> miss
        fp2 = fingerprint([{"params": [p]}], block_size=512)
        assert cache.get(fp2) is None, "cache not keyed on fingerprint"
        cache.invalidate(fp)
        assert cache.get(fp) is None
        print("[TUNE] cache keyed on full fingerprint, roundtrip ok")


def test_8_measure_protocol():
    calls = {"n": 0}

    def fn():
        calls["n"] += 1
    s = measure(fn, warmup=3, repeats=5)
    assert calls["n"] == 8, f"warmup+repeats wrong: {calls['n']}"
    assert len(s) == 5 and all(v >= 0 for v in s)
    print("[TUNE] measure does independent warmup then repeats")


def main():
    test_1_grid_and_prune()
    test_2_fingerprint_keys()
    test_3_selector_gates()
    test_4_selector_noise_margin()
    test_5_selector_all_rejected()
    test_6_memory_cap()
    test_7_cache_roundtrip()
    test_8_measure_protocol()
    print("ALL_TUNING_CPU_OK")


if __name__ == "__main__":
    main()
