#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X tuning — workload + hardware fingerprint.

The cache key must NOT be just the GPU name.  Two runs on the same card with a
different HIP version, compiler, dtype, parameter-size distribution or block
layout can pick different optima.  This module builds the full fingerprint the
spec asks for.
"""
from __future__ import annotations

import hashlib
import json
import platform
import subprocess
from dataclasses import dataclass, asdict, field
from typing import List, Optional, Sequence

import torch


def _try(cmd: Sequence[str]) -> Optional[str]:
    try:
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=5)
        if out.returncode == 0:
            return (out.stdout or "").strip().splitlines()[0]
    except Exception:
        pass
    return None


def _gpu_arch() -> str:
    """Best-effort architecture string; never raises on a CPU-only box."""
    if torch.cuda.is_available():
        try:
            return torch.cuda.get_device_name(0)
        except Exception:
            pass
    for cmd in (["rocminfo"], ["rocm-smi", "--showproductname"]):
        v = _try(cmd)
        if v:
            return v
    return "cpu"


def _toolkit_version() -> str:
    v = _try(["hipcc", "--version"])
    if v:
        return v
    if torch.version.cuda:
        return f"cuda {torch.version.cuda}"
    if getattr(torch.version, "hip", None):
        return f"hip {torch.version.hip}"
    return "none"


def _compiler_version() -> str:
    v = _try(["gcc", "--version"]) or _try(["clang", "--version"])
    return v or "unknown"


@dataclass(frozen=True)
class WorkloadFingerprint:
    """Everything that can change the optimal launch config."""
    gpu_arch: str
    toolkit: str
    compiler: str
    dtype: str
    total_params: int
    n_tensors: int
    block_count: int
    block_size: int
    abi_version: int = 1

    def digest(self) -> str:
        payload = json.dumps(asdict(self), sort_keys=True).encode()
        return hashlib.sha256(payload).hexdigest()[:16]

    def as_dict(self) -> dict:
        return asdict(self)


def fingerprint(param_groups, block_size: int, dtype: str = "float32",
                abi_version: int = 1) -> WorkloadFingerprint:
    """Build the fingerprint from live param groups."""
    total = 0
    n = 0
    for g in param_groups:
        for p in g["params"]:
            total += int(p.numel())
            n += 1
    nblocks = (total + max(1, block_size) - 1) // max(1, block_size)
    return WorkloadFingerprint(
        gpu_arch=_gpu_arch(),
        toolkit=_toolkit_version(),
        compiler=_compiler_version(),
        dtype=dtype,
        total_params=total,
        n_tensors=n,
        block_count=nblocks,
        block_size=int(block_size),
        abi_version=int(abi_version),
    )
