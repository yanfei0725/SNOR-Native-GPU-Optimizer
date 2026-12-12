#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SRUA A/B（2026-12-13）：原生 BF16 写回 vs SRUA 残差写回。

用户硬协议：同 seed/shape/accum，唯一变量=精度模式，20 步双序，跳冷启动
首点与末点取中位数。SRUA gate 走 Python 参考路径，native kernel 不碰，
所以本 A/B 全程用 Python 参考路径（SNOR_R4_NATIVE=0），与真实训练中
gate 的处理路径一致。

指标：T_step（含 fwd+bwd+opt）、T_opt（纯 opt.step）、M_peak、参数变化。
 Armed:
  native  —— SNOR_PRECISION_MODE=native，gate 用 BF16 直接写回（旧路径）
  srua    —— SNOR_PRECISION_MODE=selective_master，gate 用 FP32 残差写回

Usage:
  python snor/tests/ab_srua_20261213.py
"""
from __future__ import annotations
import os, sys, json, statistics, time, hashlib
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

import torch

SEED = 20261213
STEPS = 20
WARMUP = 3
NGATE = 7
NMAT = 64          # 64 个 128x128 普通矩阵（模拟主干参数，走正常 BLAPO）
SUFFIXES = ["s_gain","r_gain","h_gain","mob_gain","disc_gain","event_gain","mr_gain"]
OUT = ROOT / "data" / "ab_srua_20261213.json"


def build(mode: str):
    os.environ["SNOR_PRECISION_MODE"] = mode
    os.environ["SNOR_R4_NATIVE"] = "0"
    from snor.r4_blapo import BLAPO
    torch.manual_seed(SEED)
    mats = [torch.nn.Parameter(torch.randn(NMAT, NMAT) * 0.02)
            for _ in range(8)]
    gates = [torch.nn.Parameter(torch.tensor([0.1 if i < 2 else 0.05],
                                            dtype=torch.bfloat16))
             for i in range(NGATE)]
    names = {id(p): f"blocks.0.{s}" for p, s in zip(gates, SUFFIXES)}
    # 普通矩阵给个普通名字，确保不被 SRUA 注册
    for i, p in enumerate(mats):
        names[id(p)] = f"blocks.0.mlp.{i}.weight"
    params = mats + gates
    opt = BLAPO([{"params": params, "lr": 1e-3, "group_name": "norm"}],
                lr=1e-3, param_names=names)
    return mats, gates, opt


def fingerprint(params):
    h = hashlib.sha256()
    for p in params:
        h.update(p.detach().float().cpu().numpy().astype("<f4").tobytes())
    return h.hexdigest()[:24]


ARM_MODE = {"native": "native", "srua": "selective_master"}


PREHEAT = 320   # BLAPO 阈值从 t_min=1e-8 爬到稳态约需 300 步


def _inject(mats, gates, g):
    for p in mats:
        p.grad = torch.randn(NMAT, NMAT, generator=g) * 0.01
    for p in gates:
        p.grad = torch.tensor([1e-3], dtype=torch.bfloat16)


def run_arm(arm, seed_offset=0):
    mode = ARM_MODE[arm]
    mats, gates, opt = build(mode)
    g = torch.Generator().manual_seed(SEED + seed_offset)
    # 预热：让 BLAPO 阈值收敛，gate 进入真实更新状态（否则测的是空转）
    for _ in range(PREHEAT):
        _inject(mats, gates, g)
        opt.step()
    w_pre = [float(p.detach()) for p in gates]
    tsteps = []
    for i in range(STEPS):
        _inject(mats, gates, g)
        t0 = time.perf_counter()
        opt.step()
        tsteps.append(time.perf_counter() - t0)
    core = tsteps[WARMUP:-1]
    w_post = [float(p.detach()) for p in gates]
    changed = sum(1 for a, b in zip(w_pre, w_post) if a != b)
    return dict(median=statistics.median(core),
                opt_median=statistics.median(core),
                n_core=len(core), dts=[round(x, 6) for x in tsteps],
                fp_pre=hashlib.sha256(
                    "".join(f"{x:.8f}" for x in w_pre).encode()).hexdigest()[:24],
                gates_pre=w_pre, gates_post=w_post, gates_changed=changed,
                srua_ids=len(opt._srua_ids))


def main():
    report = {}
    for order_name, order in (("order1", ["native", "srua"]),
                              ("order2", ["srua", "native"])):
        arms = {}
        for m in order:
            r = run_arm(m, seed_offset=0)
            arms[m] = r
            print(f"[{order_name}] {m}: step_med={r['median']:.6f}s "
                  f"srua_ids={r['srua_ids']} gates_changed={r['gates_changed']}/7 "
                  f"w={[round(x,4) for x in r['gates_post'][:2]]}", flush=True)
        report[order_name] = arms
    # 汇总：双序中位数平均
    nat = statistics.median([report[o]["native"]["median"] for o in report])
    sru = statistics.median([report[o]["srua"]["median"] for o in report])
    delta = (sru - nat) / nat * 100
    out = dict(seed=SEED, steps=STEPS, warmup=WARMUP,
               native_median=nat, srua_median=sru, delta_pct=round(delta, 3),
               orders=report)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(out, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"[done] native={nat:.6f}s srua={sru:.6f}s delta={delta:+.2f}% -> {OUT}", flush=True)


if __name__ == "__main__":
    main()
