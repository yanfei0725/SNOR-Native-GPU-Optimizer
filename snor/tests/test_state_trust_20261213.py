"""验证 2026-12-13 两个正确性门槛：
  1. use_trust_ratio=True 走 native 必须显式报错，不能静默忽略。
  2. native 状态必须能进 state_dict 并原样恢复（续训/迁移不丢 EMA 与 INE 范数）。

CPU 也能跑（BLAPO 允许 CPU device）；有 GPU 时会自动用 GPU。
"""
from __future__ import annotations

import sys
from pathlib import Path

import torch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
from snor.r4_blapo import BLAPO, build_blapo_groups  # noqa: E402

DEV = torch.device("cuda", 0) if torch.cuda.is_available() else torch.device("cpu")
DEFAULTS = dict(beta=0.95, eps=1e-8, eps_w=1e-8, weight_decay=0.0, rho=1.0,
                cap_max=1.0, block_min=1024)


def make_model(seed=0):
    torch.manual_seed(seed)
    m = torch.nn.Sequential(
        torch.nn.Linear(32, 32), torch.nn.Linear(32, 16),
        torch.nn.LayerNorm(16), torch.nn.Linear(16, 4))
    return m.to(DEV)


def make_opt(model, lr=1e-4):
    groups = build_blapo_groups(model, (), dict(DEFAULTS, lr=lr))
    return BLAPO(groups, lr=lr, **DEFAULTS)


def step(opt, model, seed):
    g = torch.Generator(device="cpu").manual_seed(seed)
    x = torch.randn(8, 32, generator=g).to(DEV)
    y = model(x)
    loss = y.pow(2).mean()
    opt.zero_grad(set_to_none=True)
    loss.backward()
    opt.step()
    return float(loss.detach())


def main():
    ok = True

    # ---------------- 1. use_trust_ratio 显式拒绝
    model = make_model()
    groups = build_blapo_groups(model, (), dict(DEFAULTS, lr=1e-4))
    groups[0]["use_trust_ratio"] = True
    groups[0]["group_name"] = "probe"
    raised = None
    try:
        BLAPO(groups, lr=1e-4, **DEFAULTS)
    except RuntimeError as e:
        raised = str(e)
    if raised and "use_trust_ratio" in raised:
        print(f"[T1] PASS  显式拒绝: {raised[:72]}...")
    else:
        print(f"[T1] FAIL  未拒绝 (raised={raised})")
        ok = False

    # ---------------- 2. state_dict round-trip
    m1 = make_model(seed=1)
    o1 = make_opt(m1)
    losses_a = [step(o1, m1, i) for i in range(5)]

    sd = o1.state_dict()
    if "_native" not in sd or not sd["_native"]:
        print("[T2] FAIL  state_dict 未包含 native 状态")
        return 1
    nat = sd["_native"]
    print(f"[T2] native keys={sorted(k for k in nat if k != 'signature')}")
    print(f"[T2] signature_len={len(nat['signature'])} applied_steps={nat['applied_steps']}")

    # 新模型 + 新优化器，加载状态后必须复现同一轨迹
    m2 = make_model(seed=1)
    o2 = make_opt(m2)
    o2.load_state_dict(sd)

    # 状态张量要在 load 之后、任何 step 之前比较
    sd2 = o2.state_dict()["_native"]
    mism = [k for k in nat if k not in ("signature", "diag_on", "applied_steps")
            and not torch.equal(nat[k].float(), sd2[k].float())]
    if mism:
        print(f"[T2] FAIL  状态张量不一致: {mism}")
        ok = False
    else:
        print("[T2] PASS  所有状态张量逐位一致")

    m2.load_state_dict(m1.state_dict())
    losses_b = [step(o2, m2, i) for i in range(5, 10)]

    m1b = make_model(seed=1)
    m1b.load_state_dict(m1.state_dict())
    # o1 优化的是 m1 自己的参数，所以参考臂必须继续用 m1（不是 m1b）
    losses_ref = [step(o1, m1, i) for i in range(5, 10)]

    d = max(abs(a - b) for a, b in zip(losses_b, losses_ref))
    if d == 0.0:
        print(f"[T2] PASS  round-trip 轨迹逐位一致 (max_abs={d:.2e})")
    else:
        print(f"[T2] FAIL  轨迹不一致 max_abs={d:.3e}")
        ok = False

    # ---------------- 3. 签名不符必须报错
    m3 = make_model(seed=1)
    o3 = make_opt(m3)
    bad = dict(sd)
    bad["_native"] = dict(nat, signature=[(999, 999, 0)])
    raised = None
    try:
        o3.load_state_dict(bad)
    except RuntimeError as e:
        raised = str(e)
    if raised and "签名" in raised:
        print(f"[T3] PASS  签名不符被拒: {raised[:60]}...")
    else:
        print(f"[T3] FAIL  签名不符未拒绝 (raised={raised})")
        ok = False

    print("RESULT:", "PASS (all)" if ok else "FAIL")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
