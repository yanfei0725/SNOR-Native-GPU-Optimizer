"""SNOR — Native GPU Optimizer Runtime.

An independent, portable native optimizer project. Not tied to any model
framework or training loop; depends only on PyTorch and a compiled HIP/CUDA
backend.

    from snor import SNORAdafactor
    opt = SNORAdafactor(model.parameters(), lr=1e-4, ...)  # drops in for Adafactor

Compatibility levels (honest status, see README.md):
  L1  Standard single-GPU PyTorch model, drop-in Adafactor replacement   [OK]
  L2  Param groups / mixed precision / dynamic params / LR scheduler     [OK]
  L3  DDP / FSDP distributed training                                    [DESIGN]
  L4  HIP + CUDA backends, algorithm decoupled from hardware             [HIP OK / CUDA DESIGN]

Geometry / registry (R0 metadata layer) stays importable from .geometry.
"""
from __future__ import annotations

from .native_adafactor import SNORAdafactor
from .backends import backend_status, detect_backend
from .r4_blapo import BLAPO
from .deferred import DeferredLayerwise
from .graph import GraphReplayOptimizer

__version__ = "0.2.0"

__all__ = [
    "SNORAdafactor", "BLAPO", "DeferredLayerwise", "GraphReplayOptimizer",
    "backend_status", "detect_backend", "__version__",
]
