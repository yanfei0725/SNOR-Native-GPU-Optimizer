"""Locate native vs reference discrepancy: per-param errors + buffer dump."""
import os
import sys
from pathlib import Path
import torch

HERE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(HERE.parent))
from snor.r4_blapo import BLAPO  # noqa: E402

SHAPES = [(1024,), (64, 512), (256, 128)]


def run(native):
    torch.manual_seed(7)
    ps = [torch.nn.Parameter(torch.randn(sh, device="cuda")) for sh in SHAPES]
    torch.manual_seed(11)
    for i, p in enumerate(ps):
        p.grad = torch.randn(p.shape, device="cuda") * (0.1 * (i + 1))
    opt = BLAPO([{"params": ps, "lr": 1e-3, "group_name": "generic"}],
                lr=1e-3, weight_decay=0.01, c_g=1.2)
    os.environ["SNOR_R4_NATIVE"] = "1" if native else "0"
    opt.step()
    return ps, opt


pa, oa = run(True)
pb, ob = run(False)
for i, (a, b) in enumerate(zip(pa, pb)):
    d = (a.detach() - b.detach()).abs()
    rel = (d / b.detach().abs().clamp_min(1e-6)).max().item()
    print(f"param{i} shape={tuple(a.shape)} max_abs={d.max().item():.3e} "
          f"max_rel={rel:.3e} mean_abs={d.mean().item():.3e}")

plan = oa._native_plan
print("rgroup", plan.rgroup.cpu().tolist())
print("d_opt", plan.d_opt.cpu().tolist(), "d_raw", plan.d_raw.cpu().tolist())
print("v_opt[0:4]", plan.v_opt[:4].cpu().tolist())
print("v_raw(bf16)[0:4]", plan.v_raw[:4].float().cpu().tolist())
print("T[0:4]", plan.T[:4].cpu().tolist())
print("coef[0:8]", plan.coef[:8].cpu().tolist())
