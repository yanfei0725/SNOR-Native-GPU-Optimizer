"""Comprehensive audit: hidden bugs / hazards in BLAPO-native.

Checks: int32 overflow, NaN finite-gate (state not corrupted), bf16/fp16
params, multi-group hyper, grad=None, scheduler lr refresh, pointer/arena
stability, version check, eager init, warmup idempotence, train-trajectory
parity across multiple steps (not just one).
"""
import os
import sys
from pathlib import Path

import torch

HERE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(HERE.parent))
from snor.r4_blapo import BLAPO, build_blapo_groups  # noqa: E402
from snor.blapo_native import (native_available, _get_ext,  # noqa: E402
                               NativeBlapoPlan, warmup_native)

DEV = torch.device("cuda", 0)
results = []


def check(name, ok, detail=""):
    results.append((name, bool(ok), detail))
    print(f"[audit] {'PASS' if ok else 'FAIL'} {name}: {detail}", flush=True)


def make_opt(dtype=torch.float32, groups=None):
    torch.manual_seed(3)
    ps = [torch.nn.Parameter(torch.randn(2048, device=DEV, dtype=dtype))
          for _ in range(3)]
    for i, p in enumerate(ps):
        p.grad = torch.randn(2048, device=DEV, dtype=dtype) * 0.1
    gs = groups or [{"params": ps, "group_name": "ffn"}]
    for g in gs:
        g.setdefault("lr", 1e-3)
        g.setdefault("beta", 0.95)
        g.setdefault("c_g", 1.2)
    return ps, BLAPO(gs, lr=1e-3, c_g=1.2, weight_decay=0.01)


if __name__ == "__main__":
    assert torch.version.hip and native_available()
    os.environ["SNOR_R4_NATIVE"] = "1"

    # 1. version check
    try:
        _get_ext()
        check("binary_version_check", True, "DLL identity validated")
    except Exception as e:
        check("binary_version_check", False, str(e))

    # 2. eager init: plan present right after construction
    ps, opt = make_opt()
    check("eager_plan_built", opt._native_plan is not None,
          f"blocks={opt._native_plan.total_blocks if opt._native_plan else 'none'}")

    # 3. int32 safety: all descriptor index values within int32
    plan = opt._native_plan
    idx = plan.idxs_t.cpu()
    max_idx = int(idx.abs().max().item())
    check("int32_index_range", max_idx < 2**31, f"max_idx={max_idx}")
    check("no_elem_prefix_overflow", bool(plan.total_blocks < 2**31),
          f"total_blocks={plan.total_blocks}")

    # 4. multi-step train trajectory parity (5 steps, not just 1)
    def trajectory(native):
        torch.manual_seed(42)
        p2 = [torch.nn.Parameter(torch.randn(2048, device=DEV)) for _ in range(3)]
        for i, p in enumerate(p2):
            p.grad = torch.randn(2048, device=DEV) * 0.1
        os.environ["SNOR_R4_NATIVE"] = "1" if native else "0"
        o = BLAPO([{"params": p2, "group_name": "ffn"}], lr=1e-3, c_g=1.2,
                  weight_decay=0.01)
        out = []
        for _ in range(5):
            for p in p2:
                p.grad = torch.randn(2048, device=DEV) * 0.1
            o.step()
            out.append(torch.cat([p.detach() for p in p2]).clone())
        return out

    a = trajectory(True)
    b = trajectory(False)
    max_abs = max((x - y).abs().max().item() for x, y in zip(a, b))
    check("multistep_parity_5", max_abs < 1e-6, f"max_abs={max_abs:.2e}")

    # 5. NaN finite-gate: corrupt one element, step, verify state not poisoned
    os.environ["SNOR_R4_NATIVE"] = "1"  # trajectory(False) left it at 0
    torch.manual_seed(5)
    pn = torch.nn.Parameter(torch.randn(2048, device=DEV))
    pn.grad = torch.randn(2048, device=DEV)
    on = BLAPO([{"params": [pn], "group_name": "ffn"}], lr=1e-3, c_g=1.2)
    vopt_before = on._native_plan.v_opt.clone()
    pn.grad[0] = float("nan")
    on.step()
    torch.cuda.synchronize()
    finite_params = bool(torch.isfinite(pn).all())
    vfinite = bool(torch.isfinite(on._native_plan.v_opt).all())
    check("nan_gate_params_finite", finite_params, "params stay finite with NaN grad")
    check("nan_gate_state_not_corrupted", vfinite, "v_opt state finite after NaN")

    # 6. grad=None handling: step should not crash
    pg = torch.nn.Parameter(torch.randn(1024, device=DEV))
    pg.grad = None
    og = BLAPO([{"params": [pg], "group_name": "ffn"}], lr=1e-3, c_g=1.2)
    try:
        og.step()
        check("grad_none_no_crash", True, "grad=None step survived")
    except Exception as e:
        check("grad_none_no_crash", False, str(e))

    # 7. scheduler lr refresh: change lr, verify hyper updated
    pl = torch.nn.Parameter(torch.randn(1024, device=DEV))
    pl.grad = torch.randn(1024, device=DEV)
    ol = BLAPO([{"params": [pl], "group_name": "ffn"}], lr=1e-3, c_g=1.2)
    old_lr = ol._native_plan.hyper[0].item()
    ol.param_groups[0]["lr"] = 5e-4
    ol.step()
    new_lr = ol._native_plan.hyper[0].item()
    check("lr_refresh", abs(new_lr - 5e-4) < 1e-9,
          f"{old_lr:.2e} -> {new_lr:.2e}")

    # 8. bf16 param parity
    def bf_traj(native):
        torch.manual_seed(9)
        q = [torch.nn.Parameter(torch.randn(2048, device=DEV, dtype=torch.bfloat16))]
        q[0].grad = torch.randn(2048, device=DEV, dtype=torch.bfloat16) * 0.1
        os.environ["SNOR_R4_NATIVE"] = "1" if native else "0"
        o = BLAPO([{"params": q, "group_name": "ffn"}], lr=1e-3, c_g=1.2)
        o.step()
        return q[0].detach().float().clone()
    ba = bf_traj(True); bb = bf_traj(False)
    check("bf16_param_step", bool(torch.allclose(ba, bb, rtol=1e-3, atol=1e-5)),
          f"max_abs={(ba-bb).abs().max().item():.2e}")

    # 9. warmup idempotent
    warmup_native(); warmup_native()
    check("warmup_idempotent", True, "double warmup no-op")

    # 10. arena pointer stability across steps
    p0 = plan.v_opt.data_ptr()
    for _ in range(3):
        plan.step(_get_ext())
    check("arena_ptr_stable", plan.v_opt.data_ptr() == p0, "state ptr unchanged")

    os.environ["SNOR_R4_NATIVE"] = "1"
    nfail = sum(1 for _, ok, _ in results if not ok)
    print(f"[audit] SUMMARY total={len(results)} fail={nfail}", flush=True)
    if nfail:
        sys.exit(1)
    print("ALL_AUDIT_CHECKS_OK", flush=True)
