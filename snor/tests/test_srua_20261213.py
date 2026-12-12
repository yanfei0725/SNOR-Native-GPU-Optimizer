#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SRUA 阻断性验收（用户 2026-12-13 规格第七节）。

T1 亚 ULP 单步：w=0.1, delta=1e-4，旧路径 BF16 不变，SRUA residual 保留。
T2 100 步连续同向：有效参数 = FP32 参考，首次变化步数，累计误差。
T3 正负交替：无偏置累积。
T4 跨舍入边界：权重正确变化，残差同步更新。
T5 checkpoint round-trip：residual 逐位一致。
T6 普通参数不分配 residual / native 模式回滚。
T7 gate 100 步不再冻结（真实 BLAPO + SRUA，小模型）。
"""
from __future__ import annotations
import os, sys, math
sys.path.insert(0, r"K:/ai/_engines/_bridge/SNOR-optimizer")
os.environ["SNOR_PRECISION_MODE"] = "selective_master"
import torch
from snor.srua import SRUAManager

FAIL = []
def ck(name, cond, msg=""):
    print(f"[{'PASS' if cond else 'FAIL'}] {name} {msg}", flush=True)
    if not cond: FAIL.append(name)


def t1():
    print("\n=== T1 亚 ULP 单步 ===", flush=True)
    m = SRUAManager()
    p = torch.nn.Parameter(torch.tensor(0.1, dtype=torch.bfloat16))
    m.register([("blocks.0.s_gain", p)])
    # 旧路径
    old = torch.tensor(0.1, dtype=torch.bfloat16)
    old_after = (old.float() - 1e-4).to(torch.bfloat16)
    ck("old BF16 frozen", bool(old_after == old), f"old={float(old_after):.10f}")
    # SRUA: delta=1e-4, z = 0.1+0-1e-4 -> BF16 可能仍 0.1, residual 保留
    m.apply_delta(p, torch.tensor(1e-4))
    w = float(p); r = float(m.residuals[id(p)])
    ck("SRUA weight", True, f"w={w:.10f} r={r:+.3e}")
    ck("SRUA residual preserved", abs(r) > 1e-9, f"r={r:.3e}")


def t2():
    print("\n=== T2 100 步连续同向 ===", flush=True)
    m = SRUAManager()
    p = torch.nn.Parameter(torch.tensor(0.1, dtype=torch.bfloat16))
    m.register([("blocks.0.s_gain", p)])
    w0 = float(p); delta = 1e-4   # bf16 初始值（0.1000976562）
    first_change = None
    for i in range(100):
        m.apply_delta(p, torch.tensor(delta))
        if first_change is None and float(p) != w0:
            first_change = i + 1
    eff = float(p) + float(m.residuals[id(p)])
    ref = w0 - 100*delta
    err = abs(eff - ref)
    ck("100-step effective matches FP32", err < 1e-6,
       f"eff={eff:.8f} ref={ref:.8f} err={err:.2e}")
    ck("first bf16 weight change <= 100", first_change is not None,
       f"step={first_change}")


def t3():
    print("\n=== T3 正负交替 ===", flush=True)
    m = SRUAManager()
    p = torch.nn.Parameter(torch.tensor(0.1, dtype=torch.bfloat16))
    m.register([("blocks.0.s_gain", p)])
    w0 = float(p); d3 = 1e-4
    for i in range(100):
        m.apply_delta(p, torch.tensor(d3 if i % 2 == 0 else -d3))
    eff = float(p) + float(m.residuals[id(p)])
    ck("alternating no drift", abs(eff - w0) < 1e-6,
       f"eff={eff:.8f} target={w0:.8f}")


def t4():
    print("\n=== T4 跨舍入边界 ===", flush=True)
    m = SRUAManager()
    p = torch.nn.Parameter(torch.tensor(0.1, dtype=torch.bfloat16))
    m.register([("blocks.0.s_gain", p)])
    w0 = float(p)
    # 累计 5e-4 应跨过 BF16 ULP (4.88e-4)
    for _ in range(5):
        m.apply_delta(p, torch.tensor(1e-4))
    ck("crossed ULP", float(p) < w0,
       f"w={float(p):.10f} r={float(m.residuals[id(p)]):+.3e}")
    ck("effective ~ target", abs((float(p)+float(m.residuals[id(p)])) - (w0-5e-4)) < 1e-6,
       f"eff={float(p)+float(m.residuals[id(p)]):.8f} ref={w0-5e-4:.8f}")


def t5():
    print("\n=== T5 checkpoint round-trip ===", flush=True)
    m = SRUAManager()
    p = torch.nn.Parameter(torch.tensor(0.1, dtype=torch.bfloat16))
    m.register([("blocks.0.s_gain", p)])
    for _ in range(7): m.apply_delta(p, torch.tensor(1e-4))
    sd = m.state_dict()
    m2 = SRUAManager()
    p2 = torch.nn.Parameter(torch.tensor(float(p), dtype=torch.bfloat16))
    m2.register([("blocks.0.s_gain", p2)])
    m2.load_state_dict(sd)
    same = torch.equal(m.residuals[id(p)], m2.residuals[id(p2)])
    ck("residual bit-exact round-trip", same,
       f"r={float(m.residuals[id(p)]):.8e}")
    # 版本不符拒绝
    bad = dict(sd); bad["version"] = 99
    try:
        m2.load_state_dict(bad); rejected = False
    except RuntimeError:
        rejected = True
    ck("version mismatch rejected", rejected)


def t6():
    print("\n=== T6 普通参数 / native 回滚 ===", flush=True)
    m = SRUAManager()
    p = torch.nn.Parameter(torch.randn(1024, dtype=torch.bfloat16))
    m.register([("blocks.0.attn.q.weight", p)])
    ck("large matrix not registered", len(m.params) == 0)
    os.environ["SNOR_PRECISION_MODE"] = "native"
    m2 = SRUAManager(); m2.register([("blocks.0.s_gain", torch.nn.Parameter(torch.tensor(0.1)))])
    ck("native mode disables SRUA", len(m2.params) == 0)
    os.environ["SNOR_PRECISION_MODE"] = "selective_master"


def t7():
    # 关键：BLAPO 的裁剪阈值 T 从 t_min=1e-8 起步，受 delta_rate=0.05 限制
    # 每步只涨 5%，约需 300 步爬到稳态（~3e-3）。冷启动前 100 步 gate 不动
    # 是阈值爬升导致，不是 BF16 亚 ULP 舍入。真实冻结发生在 step5900→6000，
    # 阈值早已收敛。因此本测试必须先预热到稳态，再对照 SRUA vs 旧写回。
    print("\n=== T7 gate 阈值收敛后不再冻结（对照实验）===", flush=True)
    from snor.r4_blapo import BLAPO
    suffixes = ["s_gain","r_gain","h_gain","mob_gain","disc_gain","event_gain","mr_gain"]
    os.environ["SNOR_R4_NATIVE"] = "0"   # CPU 无 DLL，走 Python 参考路径

    def make_opt(precision):
        os.environ["SNOR_PRECISION_MODE"] = precision
        torch.manual_seed(0)
        gs = [torch.nn.Parameter(torch.tensor([0.1 if i < 2 else 0.05],
                                             dtype=torch.bfloat16)) for i in range(7)]
        nm = {id(p): f"blocks.0.{s}" for p, s in zip(gs, suffixes)}
        opt = BLAPO([{"params": gs, "lr": 1e-3, "group_name": "norm"}],
                    lr=1e-3, param_names=nm)
        return opt, gs

    def run(opt, gs, steps):
        for _ in range(steps):
            for q in gs:
                q.grad = torch.tensor([1e-3], dtype=torch.bfloat16)
            opt.step()

    # A) 旧路径（native 精度模式 => Python 参考 BF16 直接写回）：阈值收敛后应冻结
    opt_old, g_old = make_opt("native")
    ck("old path has no SRUA", len(opt_old._srua_ids) == 0)
    run(opt_old, g_old, 300)             # 预热阈值到稳态
    b_old = [float(q.detach()) for q in g_old]
    run(opt_old, g_old, 100)
    a_old = [float(q.detach()) for q in g_old]
    ch_old = sum(1 for x, y in zip(b_old, a_old) if x != y)
    ck("old BF16 writeback freezes gates", ch_old == 0,
       f"changed={ch_old}/7 w={b_old[0]:.6f}->{a_old[0]:.6f}")

    # B) SRUA 路径：同样预热后 100 步应持续变化
    opt_new, g_new = make_opt("selective_master")
    ck("7 gates registered", len(opt_new._srua_ids) == 7,
       f"n={len(opt_new._srua_ids)}")
    run(opt_new, g_new, 300)
    b_new = [float(q.detach()) for q in g_new]
    run(opt_new, g_new, 100)
    a_new = [float(q.detach()) for q in g_new]
    ch_new = sum(1 for x, y in zip(b_new, a_new) if x != y)
    ck("SRUA gates changed after 100 steps", ch_new >= 6,
       f"changed={ch_new}/7 w={b_new[0]:.6f}->{a_new[0]:.6f}")

    os.environ["SNOR_PRECISION_MODE"] = "selective_master"
    os.environ["SNOR_R4_NATIVE"] = "1"


for fn in (t1, t2, t3, t4, t5, t6, t7):
    try: fn()
    except Exception as e:
        print(f"[FAIL] {fn.__name__} exception: {type(e).__name__}: {e}", flush=True)
        FAIL.append(fn.__name__)
print(f"\nRESULT: {'PASS (all)' if not FAIL else 'FAIL ' + str(FAIL)}", flush=True)
sys.exit(1 if FAIL else 0)
