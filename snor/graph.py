"""HIP Graph / CUDA Graph static replay for optimizer step (guide #337).

This module captures a fixed optimizer step graph once, then replays it with
persistent gradient buffers. It does NOT capture the Python training loop and
does NOT rely on unconfirmed device-side dynamic kernel launch. If capture is
unsupported (e.g. CPU tensors or an op that synchronizes), it falls back to
ordinary optimizer.step().
"""
from __future__ import annotations

import torch


class GraphReplayOptimizer:
    def __init__(self, optimizer, warmup: int = 2):
        self.opt = optimizer
        self.graph = None
        self.ready = False
        self.fallback_reason = ""
        self.warmup = int(warmup)
        self.replay_count = 0

    def capture(self) -> bool:
        params = [p for g in self.opt.param_groups for p in g["params"]]
        if not params or not params[0].is_cuda:
            self.fallback_reason = "no CUDA/HIP tensors"
            return False
        try:
            for _ in range(self.warmup):
                self.opt.step()
            torch.cuda.synchronize(params[0].device)
            g = torch.cuda.CUDAGraph()
            with torch.cuda.graph(g):
                self.opt.step()
            self.graph = g
            self.ready = True
            return True
        except Exception as exc:  # pragma: no cover - backend dependent
            self.fallback_reason = f"{type(exc).__name__}: {exc}"
            self.graph = None
            self.ready = False
            return False

    def step(self):
        if self.ready and self.graph is not None:
            self.graph.replay()
            self.replay_count += 1
            return None
        return self.opt.step()

    def status(self) -> dict:
        return {
            "ready": self.ready,
            "replay_count": self.replay_count,
            "fallback_reason": self.fallback_reason,
        }
