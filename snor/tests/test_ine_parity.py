"""INE (v5) exactness audit.

P0 requirement: group norm S_g must be maintained EXACTLY by the update stream.
This test checks, step by step, that the GPU-cached S_group equals a full
weight rescan reference -- max_abs drift, cumulative drift, NaN/Inf skip
consistency, grad=None consistency, and recalibration after external edits.

Run on Windows ROCm with HIP_VISIBLE_DEVICES=1 (RX 7900 XT).
"""
import os
import sys
from pathlib import Path

import torch

HERE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(HERE.parent))

from snor.r4_blapo import BLAPO  # noqa: E402
from snor.blapo_native import native_available, _get_ext  # noqa: E402

SHAPES = [(2048,), (64, 512), (256, 128)]


def full_scan_S(plan):
    """Reference: sum of squares over CURRENT weights, per group (GPU)."""
    out = torch.zeros(plan.G, dtype=torch.float32, device=plan.device)
    for e in plan.entries:
        w = e["p"].detach().float()
        out[e["gid"]] += (w * w).sum()
    return out


def build_opt(n_groups=2, dtype=torch.float32):
    torch.manual_seed(7)
    ps = [torch.nn.Parameter(torch.randn(sh, device="cuda", dtype=dtype))
          for sh in SHAPES]
    # split into n_groups param groups to exercise multi-group INE
    groups = []
    for gi in range(n_groups):
        gps = [ps[i] for i in range(len(ps)) if i % n_groups == gi]
        groups.append({"params": gps, "lr": 1e-3, "group_name": "ffn"})
    opt = BLAPO(groups, lr=1e-3, weight_decay=0.01, c_g=1.2)
    return opt, ps


def set_grads(ps, scale=1.0):
    torch.manual_seed(11)
    for i, p in enumerate(ps):
        p.grad = torch.randn(p.shape, device="cuda", dtype=p.dtype) * (scale * 0.01 * (i + 1))


def main():
    assert torch.version.hip, "requires ROCm"
    assert native_available(), "blapo_ffi.dll missing"
    os.environ["SNOR_R4_NATIVE"] = "1"
    os.environ["SNOR_INE"] = "1"

    # Parametrised over dtype: bf16/fp16 need the norm cache to track the
    # ROUNDED STORED weight, else drift accumulates vs full-rescan reference.
    for dtype in (torch.float32, torch.bfloat16, torch.float16):
        run_exactness(dtype)
    run_skip_and_recalib()
    print("ALL_INE_PARITY_OK")


def run_exactness(dtype):
    opt, ps = build_opt(n_groups=2, dtype=dtype)
    plan = opt._native_plan
    ext = _get_ext()
    assert ext.has_ine, "DLL lacks INE entries (v5 required)"
    assert plan.ine_enabled, "INE disabled by env"

    max_abs = 0.0
    max_rel = 0.0
    for step in range(20):
        set_grads(ps)
        opt.step()
        S_inc = plan.S_group.detach()          # cached by INE after this step
        S_ref = full_scan_S(plan)              # full rescan of CURRENT weights
        d = (S_inc - S_ref).abs()
        rel = d / S_ref.abs().clamp_min(1.0)
        max_abs = max(max_abs, d.max().item())
        max_rel = max(max_rel, rel.max().item())
    tag = str(dtype).replace("torch.", "")
    print(f"[ine] EXACTNESS dtype={tag:11s} path={plan.active_path} "
          f"G={plan.G} blocks={plan.total_blocks} "
          f"max_abs={max_abs:.3e} max_rel={max_rel:.3e}")
    # bf16/fp16 stores are rounded; full scan reads them back -> both rounded,
    # so rel drift must stay at fp32-accumulation level. If the kernel tracked
    # the pre-round FP32 nw, this would grow visibly for bf16/fp16.
    assert max_rel < 1e-5, f"INE drift too large dtype={dtype}: rel={max_rel:.3e}"


def run_skip_and_recalib():
    # Fixed fp32 so NaN semantics are unambiguous; skip/recalib logic is
    # dtype-independent (weight unchanged / explicit rescan).
    opt, ps = build_opt(n_groups=2, dtype=torch.float32)
    plan = opt._native_plan
    ext = _get_ext()

    # ---- NaN/Inf per-block skip consistency ----
    set_grads(ps)
    ps[0].grad[0] = float("nan")
    before_w = [p.detach().clone() for p in ps]
    opt.step()
    after_w = [p.detach() for p in ps]
    S_inc = plan.S_group.detach()
    S_ref = full_scan_S(plan)
    drift = ((S_inc - S_ref).abs() / S_ref.abs().clamp_min(1.0)).max().item()
    poisoned_skipped = torch.equal(before_w[0], after_w[0])
    others_updated = all(
        not torch.equal(before_w[i], after_w[i]) for i in range(1, len(ps)))
    finite_cache = bool(torch.isfinite(S_inc).all())
    print(f"[ine] NaN-skip rel_drift={drift:.3e} poisoned_block_skipped={poisoned_skipped} "
          f"others_updated={others_updated} cache_finite={finite_cache}")
    assert drift < 1e-5 and finite_cache, "NaN skip desynchronised norm cache"
    assert poisoned_skipped, "NaN block was not skipped"
    assert others_updated, "healthy blocks stalled after a NaN elsewhere"

    # ---- grad=None consistency ----
    opt2, ps2 = build_opt(n_groups=2, dtype=torch.float32)
    plan2 = opt2._native_plan
    for p in ps2:
        p.grad = None
    opt2.step()
    S_inc2 = plan2.S_group.detach()
    S_ref2 = full_scan_S(plan2)
    drift2 = ((S_inc2 - S_ref2).abs() / S_ref2.abs().clamp_min(1.0)).max().item()
    print(f"[ine] grad=None rel_drift={drift2:.3e}")
    assert drift2 < 1e-5, "grad=None desynchronised norm cache"

    # ---- recalibration after external weight edit ----
    with torch.no_grad():
        ps[1].mul_(1.7)  # external modification
    opt._native_plan.recalib(ext)
    S_inc = plan.S_group.detach()
    S_ref = full_scan_S(plan)
    drift3 = ((S_inc - S_ref).abs() / S_ref.abs().clamp_min(1.0)).max().item()
    print(f"[ine] recalib rel_drift={drift3:.3e}")
    assert drift3 < 1e-5, "recalib failed to resync norm cache"


if __name__ == "__main__":
    main()
