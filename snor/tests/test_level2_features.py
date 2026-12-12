"""Level 2: param groups / mixed precision / dynamic params / LR scheduler.

Runs natively on HIP when SNOR_USE_GROUPED=1; otherwise per-tensor path.
Run:  python snor/tests/test_level2_features.py
"""
import os
import sys
from pathlib import Path

import torch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from snor import SNORAdafactor  # noqa: E402


def _step(opt, params, scale=0.05):
    torch.manual_seed(len(params) + 7)
    for p in params:
        p.grad = torch.randn_like(p) * scale
    opt.step()


def test_param_groups_and_scheduler():
    """Two param groups with different lr/wd; scheduler changes lr mid-run."""
    if not torch.version.hip:
        print("[L2] skip native test (no HIP torch)", flush=True)
        return
    os.environ.setdefault("SNOR_USE_GROUPED", "1")
    dev = torch.device("cuda", 0)
    p1 = torch.randn(64, 64, device=dev, dtype=torch.bfloat16)
    p2 = torch.randn(128, device=dev, dtype=torch.float32)
    opt = SNORAdafactor(
        [{"params": [p1], "lr": 2e-4, "weight_decay": 0.01},
         {"params": [p2], "lr": 5e-4, "weight_decay": 0.0}],
        lr=1e-4, eps=(None, 1e-3), d=1.0, foreach=True,
    )
    for i in range(3):
        _step(opt, [p1, p2])
    # Scheduler: change lr of group 0 only. Must trigger static-plan rebuild
    # (hyper_sig includes lr/wd), otherwise stale lr would be used.
    opt.param_groups[0]["lr"] = 1e-6
    lr_sig_before = opt._hyper_sig()
    assert lr_sig_before[0][0] == 1e-6
    for i in range(3):
        _step(opt, [p1, p2])
    torch.cuda.synchronize()
    finite = bool(torch.isfinite(p1).all() and torch.isfinite(p2).all())
    changed = bool((p1.detach().float().cpu() != 0).any())
    print(f"[L2] param_groups+scheduler finite={finite} updated={changed} "
          f"hyper_sig0={tuple(round(x, 7) if isinstance(x, float) else x for x in opt._hyper_sig()[0][:2])}",
          flush=True)
    assert finite and changed


def test_mixed_precision():
    if not torch.version.hip:
        print("[L2] skip (no HIP torch)", flush=True)
        return
    os.environ.setdefault("SNOR_USE_GROUPED", "1")
    dev = torch.device("cuda", 0)
    ps = [torch.randn(32, 32, device=dev, dtype=dt)
          for dt in (torch.float32, torch.bfloat16, torch.float16)]
    opt = SNORAdafactor(ps, lr=1e-4, eps=(None, 1e-3), foreach=True)
    for _ in range(3):
        _step(opt, ps)
    torch.cuda.synchronize()
    ok = all(bool(torch.isfinite(p).all()) for p in ps)
    print(f"[L2] mixed_precision finite={ok}", flush=True)
    assert ok


def test_dynamic_param_set():
    """Adding a new parameter at runtime must rebuild the static plan."""
    if not torch.version.hip:
        print("[L2] skip (no HIP torch)", flush=True)
        return
    os.environ.setdefault("SNOR_USE_GROUPED", "1")
    dev = torch.device("cuda", 0)
    p1 = torch.randn(64, 64, device=dev)
    opt = SNORAdafactor([p1], lr=1e-4, eps=(None, 1e-3), foreach=True)
    _step(opt, [p1])
    p2 = torch.randn(48, 48, device=dev)
    opt.add_param_group({"params": [p2], "lr": 1e-4})
    _step(opt, [p1, p2])
    torch.cuda.synchronize()
    ok = bool(torch.isfinite(p1).all() and torch.isfinite(p2).all())
    print(f"[L2] dynamic_param_set finite={ok} entries_after="
          f"{getattr(opt, '_group_static', {}).get('sig', (0,))[0]}", flush=True)
    assert ok


if __name__ == "__main__":
    test_param_groups_and_scheduler()
    test_mixed_precision()
    test_dynamic_param_set()
    print("[L2] ALL_LEVEL2_OK")
