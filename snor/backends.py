"""Backend registry — decouples the optimizer algorithm from GPU hardware.

Level 4 goal: algorithm (native_adafactor.py) talks only to an Ext object with
a fixed kernel interface. Hardware-specific loading lives here.

Status (honest):
  hip     ✅ implemented (Windows ctypes DLL + Linux/WSL cpp_extension)
  cuda    ⚪ interface reserved, kernel NOT implemented
"""
from __future__ import annotations

import os
from pathlib import Path
from typing import Optional

BACKEND_ORDER = ("hip", "cuda")


def detect_backend() -> str:
    """Pick the native backend for the current torch build."""
    if os.environ.get("SNOR_BACKEND", "").strip():
        return os.environ["SNOR_BACKEND"].strip().lower()
    import torch
    if torch.version.hip:
        return "hip"
    if torch.version.cuda:
        return "cuda"          # reserved: loader will raise a clear error
    return "hip"               # default; failure surfaces in loader


def load_backend(backend: Optional[str] = None):
    """Load the native extension for the requested backend.

    HIP: delegates to native_adafactor._get_ext (existing implementation).
    CUDA: not implemented — raises with an explicit, actionable message.
    """
    b = (backend or detect_backend()).lower()
    if b == "hip":
        from .native_adafactor import _get_ext
        return _get_ext()
    if b == "cuda":
        raise NotImplementedError(
            "[snor] CUDA backend is NOT implemented (Level 4 design target). "
            "The optimizer algorithm is hardware-agnostic; a CUDA kernel "
            "implementing the same Ext interface as snor/native/ is required. "
            "Use native=False for a pure-PyTorch fallback on CUDA.")
    raise ValueError(f"[snor] unknown backend: {b}; choose from {BACKEND_ORDER}")


def backend_status() -> dict:
    """Machine-readable capability report (no GPU work, safe to call anytime)."""
    import torch
    hip = bool(torch.version.hip)
    cuda = bool(torch.version.cuda)
    return dict(
        detected=detect_backend(),
        hip_available=hip,
        hip_kernel="implemented",
        cuda_available=cuda,
        cuda_kernel="not_implemented",
        distributed_level3="design_only",
    )
