"""Workload analyzer for BLAPO adaptive execution.

CPU-side only: it never touches optimizer state and never synchronizes GPU.
It answers the "small-workload inefficiency" questions with static facts:
tensor count / size distribution, logical block count and granularity,
fraction of tasks smaller than one CTA or one CU wave, launch grids, and
memory-traffic estimates for the current six-kernel path vs fused BLAPO-S.
"""
from __future__ import annotations

import math
from dataclasses import asdict, dataclass
from typing import Dict, Iterable, List, Sequence

import torch


@dataclass
class WorkloadReport:
    model: str
    kernel_count_baseline: int
    kernel_count_fused: int
    total_params: int
    tensor_count: int
    group_count: int
    total_blocks: int
    avg_params_per_block: float
    avg_blocks_per_tensor: float
    block_size_min: int
    block_size_p50: float
    block_size_p90: float
    block_size_max: int
    tensor_size_min: int
    tensor_size_p50: float
    tensor_size_p90: float
    tensor_size_max: int
    tensors_lt_cta_ratio: float
    tensors_lt_wave_ratio: float
    blocks_lt_cta_ratio: float
    blocks_lt_wave_ratio: float
    cu_count: int
    worker_cap: int
    grid_group_rms: int
    grid_block_stats: int
    grid_update: int
    estimated_waves_block_stats: float
    estimated_waves_update: float
    baseline_weight_reads: int
    baseline_grad_reads: int
    baseline_weight_writes: int
    baseline_state_bytes: int
    fused_weight_reads: int
    fused_grad_reads: int
    fused_weight_writes: int
    fused_state_bytes: int
    baseline_reduction_count: int
    fused_reduction_count: int
    groups: List[dict]

    def to_dict(self):
        return asdict(self)


def _pct(sorted_values: Sequence[int], q: float) -> float:
    if not sorted_values:
        return 0.0
    if len(sorted_values) == 1:
        return float(sorted_values[0])
    pos = q * (len(sorted_values) - 1)
    lo = int(math.floor(pos))
    hi = int(math.ceil(pos))
    frac = pos - lo
    return float(sorted_values[lo] * (1 - frac) + sorted_values[hi] * frac)


def _block_count(p: torch.nn.Parameter, block_min: int, block_ratio: float) -> int:
    # Must stay identical to NativeBlapoPlan._block_count.
    n = int(p.numel())
    if p.dim() >= 2:
        m, r = int(p.shape[-2]), int(p.shape[-1])
        return max(block_min, int(math.ceil(block_ratio * (m * r) / max(1, m + r))))
    return max(block_min, n)


def analyze_groups(model_name: str, groups: Iterable[dict],
                   cu_count: int = 20, worker_cap: int = 512) -> WorkloadReport:
    """Analyze already-built BLAPO parameter groups without GPU access."""
    tensor_sizes: List[int] = []
    block_sizes: List[int] = []
    blocks_per_tensor: List[int] = []
    group_rows: List[dict] = []
    total_params = 0
    total_blocks = 0
    nbytes = 0
    dtype_counts: Dict[str, int] = {}

    for gid, g in enumerate(groups):
        block_min = int(g.get("block_min", 1024))
        ratio = float(g.get("block_ratio", 1.0))
        g_tensors = 0
        g_params = 0
        g_blocks = 0
        for p in g["params"]:
            if not p.requires_grad:
                continue
            n = int(p.numel())
            if n <= 0:
                continue
            k = _block_count(p, block_min, ratio)
            nb = (n + k - 1) // k
            itemsize = 2 if p.dtype in (torch.bfloat16, torch.float16) else 4
            tensor_sizes.append(n)
            block_sizes.append(k)
            blocks_per_tensor.append(nb)
            dtype_counts[str(p.dtype).replace("torch.", "")] = dtype_counts.get(
                str(p.dtype).replace("torch.", ""), 0) + 1
            total_params += n
            total_blocks += nb
            nbytes += n * itemsize
            g_tensors += 1
            g_params += n
            g_blocks += nb
        group_rows.append(dict(
            id=gid,
            name=g.get("group_name", f"g{gid}"),
            tensors=g_tensors,
            params=g_params,
            blocks=g_blocks,
            block_min=block_min,
            block_ratio=ratio,
        ))

    ts = sorted(tensor_sizes)
    bs = sorted(block_sizes)
    cta = 256
    wave = max(1, cu_count)
    tensors_lt_cta = sum(1 for n in ts if n < cta)
    tensors_lt_wave = sum(1 for n in ts if n < wave)
    # A logical block whose element count is below one CTA's 256 lanes leaves
    # most lanes idle for that block; below CU count leaves the wave partly idle.
    blocks_lt_cta = 0
    blocks_lt_wave = 0
    for n, k, nb in zip(tensor_sizes, block_sizes, blocks_per_tensor):
        last = n - (nb - 1) * k
        if last < cta:
            blocks_lt_cta += 1
        if last < wave:
            blocks_lt_wave += 1
        # Full blocks below CTA/wave count as well (rare: block_min >= 1024).
        if k < cta:
            blocks_lt_cta += nb - 1
        if k < wave:
            blocks_lt_wave += nb - 1

    gc = max(1, cu_count)
    grid_group = min(worker_cap, max(1, len(ts)))
    grid_blocks = min(worker_cap, max(1, total_blocks))
    state_bytes_per_block_baseline = 4 + 2 + 4 + 8 + 4 + 8  # read v/T/d, write v/T, coef RW
    state_bytes_per_block_fused = 4 + 2 + 4 + 4 + 4 + 2 + 4  # read v/T/d, write v/T/dnext

    return WorkloadReport(
        model=model_name,
        kernel_count_baseline=6,
        kernel_count_fused=3,
        total_params=total_params,
        tensor_count=len(ts),
        group_count=len(group_rows),
        total_blocks=total_blocks,
        avg_params_per_block=round(total_params / max(1, total_blocks), 2),
        avg_blocks_per_tensor=round(total_blocks / max(1, len(ts)), 2),
        block_size_min=bs[0] if bs else 0,
        block_size_p50=round(_pct(bs, 0.5), 2),
        block_size_p90=round(_pct(bs, 0.9), 2),
        block_size_max=bs[-1] if bs else 0,
        tensor_size_min=ts[0] if ts else 0,
        tensor_size_p50=round(_pct(ts, 0.5), 2),
        tensor_size_p90=round(_pct(ts, 0.9), 2),
        tensor_size_max=ts[-1] if ts else 0,
        tensors_lt_cta_ratio=round(tensors_lt_cta / max(1, len(ts)), 5),
        tensors_lt_wave_ratio=round(tensors_lt_wave / max(1, len(ts)), 5),
        blocks_lt_cta_ratio=round(blocks_lt_cta / max(1, total_blocks), 5),
        blocks_lt_wave_ratio=round(blocks_lt_wave / max(1, total_blocks), 5),
        cu_count=cu_count,
        worker_cap=worker_cap,
        grid_group_rms=grid_group,
        grid_block_stats=grid_blocks,
        grid_update=grid_blocks,
        estimated_waves_block_stats=round(grid_blocks / gc, 2),
        estimated_waves_update=round(grid_blocks / gc, 2),
        baseline_weight_reads=3 * nbytes,
        baseline_grad_reads=2 * nbytes,
        baseline_weight_writes=nbytes,
        baseline_state_bytes=state_bytes_per_block_baseline * total_blocks,
        fused_weight_reads=2 * nbytes,
        fused_grad_reads=nbytes,
        fused_weight_writes=nbytes,
        fused_state_bytes=state_bytes_per_block_fused * total_blocks,
        baseline_reduction_count=len(ts) + 5 * total_blocks,
        fused_reduction_count=len(ts) + 5 * total_blocks,
        groups=group_rows,
    )


def small_workload(report: WorkloadReport) -> bool:
    """Adaptive routing rule; conservative, overridable by env."""
    return (report.total_params <= 1_200_000_000
            and report.total_blocks <= 600_000
            and report.block_size_max <= 4096
            and report.tensor_count >= 1)
