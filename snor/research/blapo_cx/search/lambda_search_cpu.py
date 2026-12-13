#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""docx R3 — lambda_max 六档对照（CPU 参考实现）。

  lambda_max ∈ {0, 0.025, 0.05, 0.10, 0.15, 0.25}

同 checkpoint、同数据、同种子、同配置。只比较**更新稳定性**与轨迹离散度，
不比较"视频质量"——那需要 R5 真实训练盲评，本机无 GPU，明确不做。

Run: python snor/research/blapo_cx/search/lambda_search_cpu.py
"""
from __future__ import annotations

import json
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(ROOT))

os.environ["SNOR_R4_NATIVE"] = "0"
os.environ.pop("SNOR_GLOBAL_FINITE", None)

import torch  # noqa: E402
from snor.r4_blapo import BLAPO  # noqa: E402

LAMBDAS = (0.0, 0.025, 0.05, 0.10, 0.15, 0.25)
N_STEPS = 120
SEED = 2026


def run_arm(lmax: float, w0: torch.Tensor, grads):
    torch.manual_seed(SEED)
    p = torch.nn.Parameter(w0.clone())
    opt = BLAPO([p], lr=1e-3, weight_decay=0.01,
                cx_lambda_max=lmax, cx_ramp=64)
    traj = []
    for g in grads:
        p.grad = g.clone()
        opt.step()
        traj.append(p.detach().float().clone())
    return dict(lambda_max=lmax,
                final=p.detach().float(),
                traj=torch.stack(traj),
                age=opt.cx_age[0],
                report=opt.enabled_report()["cx"])


def main():
    torch.manual_seed(SEED)
    w0 = torch.randn(512)
    grads = [torch.randn_like(w0) * 0.01 for _ in range(N_STEPS)]

    arms = [run_arm(l, w0, grads) for l in LAMBDAS]
    base = arms[0]["final"]
    print("lambda_max | final_vs_base_max_abs | traj_max_abs | cx_age")
    print("-----------+-----------------------+--------------+------")
    rows = []
    for a in arms:
        d = (a["final"] - base).abs().max().item()
        td = (a["traj"] - arms[0]["traj"]).abs().max().item()
        print(f"{a['lambda_max']:10.3f} | {d:21.6e} | {td:12.6e} | {a['age']}")
        rows.append(dict(lambda_max=a["lambda_max"],
                         final_vs_base_max_abs=d,
                         traj_max_abs=td, cx_age=a["age"]))

    # 稳定性：轨迹逐元素有限，且相邻步变化有界（无爆炸）
    stable = all(bool(torch.isfinite(a["traj"]).all()) for a in arms)
    max_jump = max(float((a["traj"][1:] - a["traj"][:-1]).abs().max())
                   for a in arms)
    out = dict(seed=SEED, steps=N_STEPS, arms=rows,
               all_trajectories_finite=stable,
               max_adjacent_step_change=max_jump,
               conclusion=("CPU reference only: trajectory spread measured; "
                           "quality/convergence claims require R5 GPU video A/B"))
    print(f"\nall_finite={stable} max_adjacent_change={max_jump:.6e}")
    dst = ROOT / "data" / "cx_lambda_search_20261213.json"
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_text(json.dumps(out, indent=2), encoding="utf-8")
    print(f"saved -> {dst}")
    print("LAMBDA_SEARCH_DONE")


if __name__ == "__main__":
    main()
