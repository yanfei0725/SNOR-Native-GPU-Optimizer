"""Deferred layerwise optimizer execution (guide #338).

Gradients may be marked Ready independently; the optimizer only updates marked
parameters. Global finite/clip decisions remain outside this wrapper, so the
training loop semantics (finite guard / skip-update / applied-step) are intact.
"""
from __future__ import annotations

from typing import Iterable

import torch


class DeferredLayerwise:
    """Thin scheduler around any torch Optimizer.

    Usage:
        d = DeferredLayerwise(opt)
        d.mark_ready([layer1.parameters(), layer2.parameters()])
        d.step()  # updates only ready params
    """

    def __init__(self, optimizer):
        self.opt = optimizer
        self._ready = set()
        self.applied_steps = 0

    def mark_ready(self, params: Iterable[torch.nn.Parameter]) -> None:
        for p in params:
            if p.grad is not None:
                self._ready.add(p)

    def clear(self) -> None:
        self._ready.clear()

    def step(self, clear: bool = True):
        saved = []
        try:
            for g in self.opt.param_groups:
                old = list(g["params"])
                saved.append((g, old))
                g["params"] = [p for p in old if p in self._ready]
            if any(g["params"] for g in self.opt.param_groups):
                out = self.opt.step()
                self.applied_steps += 1
            else:
                out = None
        finally:
            for g, old in saved:
                g["params"] = old
            if clear:
                self.clear()
        return out

    def status(self) -> dict:
        return {"ready": len(self._ready), "applied_steps": self.applied_steps}
