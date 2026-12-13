#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""GPU CX effectiveness + parity check (single config per process).

Run twice from the shell with different args, compare JSON output:
    python gpu_cx_check.py <lmax> <native> <steps> <outfile>
"""
import json
import os
import sys

import torch

sys.path.insert(0, r"K:/ai/_engines/_bridge/_pushrepo")

lmax = float(sys.argv[1])
native = sys.argv[2] == "1"
steps = int(sys.argv[3])
outfile = sys.argv[4]

if not native:
    os.environ["SNOR_R4_NATIVE"] = "0"
else:
    os.environ.pop("SNOR_R4_NATIVE", None)

import snor.r4_blapo as r4

torch.cuda.set_device(0)
n = 65536
torch.manual_seed(7)
p = torch.nn.Parameter(torch.randn(n, device="cuda") * 0.05)
o = r4.BLAPO([{"params": [p], "lr": 1e-3}], cx_lambda_max=lmax, cx_ramp=5)
g = torch.randn(n, device="cuda") * 1e-2
for _ in range(steps):
    p.grad = g.clone()
    o.step()
torch.cuda.synchronize()
w = p.detach().cpu()
st = o.state[p]
T = float(st["T"].mean()) if "T" in st else float("nan")
torch.save({"w": w, "T": T, "lmax": lmax, "native": native}, outfile)
print(f"saved {outfile} lmax={lmax} native={native} T={T:.4e}")
