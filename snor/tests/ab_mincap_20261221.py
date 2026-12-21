#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""A/B for native BLAPO slot-26 min_delta_cap (2026-12-21).

Single-variable subprocess test. Usage:
  python ab_mincap_20261221.py --dll <path> --mincap <float> --init-std <float>

Reports ||w - w0|| after 40 steps and sha256 of the final bf16 buffer,
so parity can be checked bit-for-bit.
"""
import argparse
import hashlib
import os
import sys
from pathlib import Path

SNOR = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(SNOR))

import torch
from torch import nn
from snor.r4_blapo import BLAPO, build_blapo_groups


class P(nn.Module):
    def __init__(self, std):
        super().__init__()
        self.w = nn.Parameter(torch.randn(512, 3072, dtype=torch.bfloat16) * std)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dll", required=True)
    ap.add_argument("--mincap", type=float, default=0.0)
    ap.add_argument("--init-std", type=float, default=0.001)
    ap.add_argument("--steps", type=int, default=40)
    a = ap.parse_args()

    os.environ["SNOR_BLAPO_DLL"] = str(Path(a.dll).resolve())
    os.environ["SNOR_R4_NATIVE"] = "1"

    torch.manual_seed(12345)
    dev = torch.device("cuda", 0)
    m = P(a.init_std).to(dev)
    w0 = m.w.detach().clone()
    g = torch.Generator(device="cpu").manual_seed(777)
    fixed = (torch.randn(m.w.shape, generator=g) * 0.01).to(torch.bfloat16).to(dev)

    extra = dict(lr=1e-3, min_delta_cap=a.mincap)
    opt = BLAPO(build_blapo_groups(m, (), {}), **extra)
    assert opt._native_plan is not None, "native path not active"

    for _ in range(a.steps):
        m.w.grad = fixed.clone()
        opt.step()

    dw = (m.w.detach().float() - w0.float()).norm().item()
    raw = bytes(m.w.detach().contiguous().cpu().view(torch.uint8).numpy())
    h = hashlib.sha256(raw).hexdigest()[:16]
    print(f"RESULT mincap={a.mincap:g} std={a.init_std:g} "
          f"moved={dw:.6f} sha={h} native={opt._native_plan.active_path}", flush=True)


if __name__ == "__main__":
    main()
