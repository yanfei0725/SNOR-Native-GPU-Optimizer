#!/usr/bin/env python
"""BLAPO Linux .so 真实 GPU 冒烟：构造 BLAPO 优化器跑 3 步，验证 kernel 可执行。"""
import os, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
os.environ.setdefault("ROCR_VISIBLE_DEVICES", "0")
os.environ.setdefault("PYRAGATE_NG_R4_BLAPO", "1")

import torch
from nextgen.config import NextGenConfig
from nextgen.train import make_optimizer

# 小但有足够 block 触发 fused kernel 的 workload
cfg = NextGenConfig()
cfg.r4_blapo = True
cfg.r4_blapo_small_fallback = False   # 强制走 BLAPO，不许 fallback
cfg.snor_adafactor = False
cfg.a8bit = False

params = [torch.nn.Parameter(torch.randn(4096, 4096, device="cuda", dtype=torch.bfloat16))
          for _ in range(8)]
opt = make_optimizer(params, cfg, lr=1e-5)
print("OPT", type(opt).__name__, flush=True)

for i in range(3):
    loss = sum((p * p).mean() for p in params)
    opt.zero_grad(set_to_none=True)
    loss.backward()
    opt.step()
    torch.cuda.synchronize()
    finite = all(torch.isfinite(p).all().item() for p in params)
    print(f"step {i} loss={float(loss):.5f} finite={finite} "
          f"p0_rms={float(params[0].float().pow(2).mean().sqrt()):.5f}", flush=True)
print("BLAPO_WSL_SMOKE_OK", flush=True)
