#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""BLAPO-CX §5 低成本状态压缩研究：R_b 诊断量。

R_b = q_r,b / (q_c,b + eps)

反映"原始梯度能量 / 裁剪后能量"。若 R_b 长期接近 1，说明裁剪几乎不生效，
v_raw 携带的信息与 v_opt 高度重叠 —— 这是研究"能否用一个状态重建另一个"
的入口。**本模块只诊断，不删除、不修改任何状态**：
docx §5 明确要求"不能证明统计信息可恢复就不能删除旧状态"。
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Dict, List, Optional

import torch


def state_ratio(q_raw: torch.Tensor, q_clip: torch.Tensor,
                eps: float = 1e-8) -> torch.Tensor:
    """R_b = q_r / (q_c + eps)。q_r >= q_c 恒成立（裁剪只降能量）。"""
    return q_raw / (q_clip + eps)


@dataclass
class RatioStats:
    mean: float
    p50: float
    p95: float
    p99: float
    max: float
    frac_near_one: float   # R_b < 1.01 的 block 占比
    n_blocks: int

    def as_dict(self) -> dict:
        return dict(mean=round(self.mean, 6), p50=round(self.p50, 6),
                    p95=round(self.p95, 6), p99=round(self.p99, 6),
                    max=round(self.max, 6),
                    frac_near_one=round(self.frac_near_one, 4),
                    n_blocks=self.n_blocks)


def summarize(r: torch.Tensor, near: float = 1.01) -> RatioStats:
    x = r.detach().float().reshape(-1)
    if x.numel() == 0:
        return RatioStats(0., 0., 0., 0., 0., 0., 0)
    q = torch.quantile(x, torch.tensor([0.5, 0.95, 0.99], device=x.device))
    return RatioStats(
        mean=float(x.mean()), p50=float(q[0]), p95=float(q[1]),
        p99=float(q[2]), max=float(x.max()),
        frac_near_one=float((x < near).float().mean()), n_blocks=x.numel(),
    )


class RatioTracker:
    """跨步累计 R_b 统计；只观察，不改变训练状态。"""

    def __init__(self, near: float = 1.01):
        self.near = near
        self.history: List[RatioStats] = []

    def observe(self, q_raw: torch.Tensor, q_clip: torch.Tensor,
                eps: float = 1e-8) -> RatioStats:
        s = summarize(state_ratio(q_raw, q_clip, eps), self.near)
        self.history.append(s)
        return s

    def verdict(self) -> Dict[str, object]:
        """保守结论：只有压倒性证据才值得继续研究压缩；否则维持原状态。"""
        if not self.history:
            return dict(decision="insufficient_data", keep_all_states=True)
        tail = self.history[-min(50, len(self.history)):]
        frac = sum(s.frac_near_one for s in tail) / len(tail)
        p99 = sum(s.p99 for s in tail) / len(tail)
        if frac > 0.95 and p99 < 1.05:
            return dict(decision="candidate_for_further_study",
                        keep_all_states=True,
                        note="R_b≈1 压倒性；仍需证明可恢复，禁止现在删除 v_raw")
        return dict(decision="no_compression_signal", keep_all_states=True,
                    note="R_b 分布分散，v_raw 携带独立信息")
