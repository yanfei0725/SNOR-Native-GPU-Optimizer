#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SRUA — Selective Residual Update Accumulator (2026-12-13).

正确性修复：BF16 小标量参数（gate）的亚 ULP 更新被舍入吞掉。
不覆盖全量 FP32 Master；只为注册的小参数保留 FP32 residual。

数学（用户规格）：
    w_0 = BF16(w_init),  r_0 = 0
    z_t = FP32(w_t) + r_t - delta_t
    w_{t+1} = BF16(z_t)
    r_{t+1} = z_t - FP32(w_{t+1})
有效参数 w_eff = FP32(w) + r 在 FP32 下连续累积更新；前向仍读 BF16。

关键边界（用户规格第四节）：
- SNOR 原有公式（EMA/裁剪/Trust/预条件/alert）不变；只改最终写回精度。
- weight_decay / trust 权重范数仍用实际 BF16 权重（不悄悄改成 w_eff）。
- 本模块只处理注册的小参数；普通大矩阵走原 native kernel，零改动。

默认开启：SNOR_PRECISION_MODE=selective_master
回滚：    SNOR_PRECISION_MODE=native
"""
from __future__ import annotations

import os
from typing import Dict, List

import torch

# 只有名字以这些后缀结尾的参数进入 SRUA。第一版只覆盖已实测冻结的 gate。
DEFAULT_SUFFIXES = (
    "s_gain", "r_gain", "h_gain", "mob_gain", "disc_gain",
    "event_gain", "mr_gain",
    # R1 恒等残差系数（2026-12-13）：同样是亚 ULP 敏感标量，
    # 必须与 gate 走同一条 FP32 残差累积写回，否则 alpha 会被 BF16 吞掉。
    "alpha_a",
)
PRECISION_VERSION = 1


def precision_mode() -> str:
    return os.environ.get("SNOR_PRECISION_MODE", "selective_master").strip().lower()


def is_srua_enabled() -> bool:
    return precision_mode() == "selective_master"


def is_srua_param(name: str, param: torch.Tensor) -> bool:
    """静态分类：小标量 gate（numel<=4 且名字匹配）。不做动态切换。"""
    if not is_srua_enabled():
        return False
    if param.numel() > 4:
        return False
    # 2026-12-15 audit: FLC gates and disc/strang/opbasis gates are named
    # "xxx.gain" (dot) not "_gain"; without this rule they stay BF16 and their
    # sub-ULP updates are rounded away forever (|w|=0.1 -> ULP 7.8e-4 >> 7e-5).
    if name.endswith(".gain"):
        return True
    return any(name.endswith(s) for s in DEFAULT_SUFFIXES)


class SRUAManager:
    """持有被注册参数的 FP32 residual，提供 SRUA 写回。

    生命周期与 BLAPO optimizer 绑定。residual 进 state_dict。
    """

    def __init__(self):
        self.enabled = is_srua_enabled()
        self.residuals: Dict[int, torch.Tensor] = {}     # id(param) -> fp32 residual
        self.names: Dict[int, str] = {}
        self.params: List[torch.nn.Parameter] = []
        self.version = PRECISION_VERSION

    def register(self, named_params) -> int:
        """扫描参数，注册 SRUA 目标。返回注册数量。"""
        if not self.enabled:
            return 0
        for name, p in named_params:
            if p.requires_grad and is_srua_param(name, p):
                self.params.append(p)
                self.residuals[id(p)] = torch.zeros_like(p, dtype=torch.float32)
                self.names[id(p)] = name
        return len(self.params)

    def apply_delta(self, p: torch.nn.Parameter, delta: torch.Tensor,
                    commit: bool = True):
        """SRUA 写回（用户规格核心公式）+ R1 事务提交守护。

        delta = 本步 SNOR 更新量（w' = w - delta，FP32 语义）。
            z = FP32(w) + r - delta
            w_new = BF16(z)
            r_new = z - FP32(w_new)      # 持久残差，绝不每步清零

        R1: commit=False（全局 finite gate 判 Abort）或 delta 非有限时，
        权重与残差都保持逐位不变。杜绝"半提交"——残差更新了但权重没更新
        （或反之）会污染后续每一步的 w_eff=FP32(w)+r。
        """
        if not commit:
            return
        r = self.residuals.get(id(p))
        if r is None:
            with torch.no_grad():
                nw = p.detach().float() - delta.float()
                if bool(torch.isfinite(nw).all()):
                    p.copy_(nw)
            return
        with torch.no_grad():
            w32 = p.detach().float()
            z = w32 + r - delta.float()
            # Abort this gate if the update itself is non-finite. Other SRUA
            # params still commit (per-gate sentinel), matching the native
            # per-block semantics when the global gate is off.
            if not bool(torch.isfinite(z).all()):
                return
            new_w = z.to(p.dtype)
            p.copy_(new_w)
            r.copy_(z - new_w.float())

    def state_dict(self) -> dict:
        if not self.enabled:
            return {}
        return dict(
            version=self.version,
            mode=precision_mode(),
            suffixes=list(DEFAULT_SUFFIXES),
            names=[self.names[id(p)] for p in self.params],
            residuals=[self.residuals[id(p)].detach().to("cpu").clone()
                       for p in self.params],
        )

    def load_state_dict(self, sd: dict):
        """从 ckpt 恢复残差。旧 ckpt 注册集合更短时可扩展：按名恢复，新门从 0 起步。"""
        if not sd:
            return
        if int(sd.get("version", PRECISION_VERSION)) != PRECISION_VERSION:
            raise RuntimeError(
                f"[srua] unsupported state version: {sd.get('version')}")
        names = list(sd.get("names", []))
        ress = list(sd.get("residuals", []))
        if len(names) != len(ress):
            raise RuntimeError(
                f"[srua] state corrupted: names={len(names)} residuals={len(ress)}")
        cur_names = [self.names[id(p)] for p in self.params]
        if cur_names == names:
            for p, name, r in zip(self.params, names, ress):
                if tuple(r.shape) != tuple(p.shape):
                    raise RuntimeError(f"[srua] shape mismatch for {name}: {tuple(r.shape)}")
                self.residuals[id(p)].copy_(r.to(self.residuals[id(p)].device))
            return
        # 2026-12-15: the registered set can grow (e.g. ".gain" suffix added in
        # this revision). Restore intersecting residuals by NAME; new gates start
        # at r=0 (their previously rounded sub-ULP updates cannot be recovered).
        by_name = dict(zip(names, ress))
        restored = 0
        for p in self.params:
            nm = self.names[id(p)]
            r = by_name.get(nm)
            if r is None:
                continue
            if tuple(r.shape) != tuple(p.shape):
                raise RuntimeError(f"[srua] shape mismatch for {nm}: {tuple(r.shape)}")
            self.residuals[id(p)].copy_(r.to(self.residuals[id(p)].device))
            restored += 1
        print(f"[srua] restored {restored}/{len(self.params)} residuals by name "
              f"(new gates start at 0)", flush=True)

    def summary(self) -> dict:
        return dict(enabled=self.enabled, mode=precision_mode(),
                    registered=len(self.params),
                    residual_bytes=sum(r.numel()*4 for r in self.residuals.values()))


def srua_scalar_delta(p: torch.nn.Parameter, group: dict, opt_state: dict,
                      r_group: float, applied_steps: int) -> torch.Tensor:
    """对单个标量 gate 计算 BLAPO 更新量 delta（FP32），公式与 Python 参考一致。

    单元素：k>=block_min>n -> nblocks=1，无分块/索引，公式退化为标量。
    状态 v_opt/v_raw/d_opt/d_raw/T 存在 opt_state[p]（与 Python 参考同布局）。
    返回 delta = w*a_g - new_w （即 w' = w - delta 的更新量；通常 w*a_g≈w）。
    """
    g = p.grad
    if g is None or not p.requires_grad:
        return torch.zeros_like(p, dtype=torch.float32)
    gf = g.detach().float().reshape(-1)
    # 有效参数 = BF16 权重 + 残差（用于 trust 权重范数以外的所有量）
    # 注意：weight_decay / trust rw 用 BF16 权重（精度语义不变，见规格第四节）
    wf = p.detach().float().reshape(-1)
    dev = wf.device
    n = gf.numel()

    st = opt_state
    if "v_opt" not in st or st["v_opt"].numel() != 1:
        z = torch.zeros(1, dtype=torch.float32, device=dev)
        st.update(v_opt=z.clone(), v_raw=z.clone(), d_opt=z.clone(),
                  d_raw=z.clone(), T=z.clone() + float(group.get("t_min", 1e-8)))
    v_opt, v_raw, d_opt, d_raw, T_prev = (
        st["v_opt"], st["v_raw"], st["d_opt"], st["d_raw"], st["T"])

    eps = float(group.get("eps", 1e-8)); eps_w = float(group.get("eps_w", 1e-8))
    eps_c = float(group.get("eps_c", 1e-8)); d_safe = float(group.get("d_safe", 1e-8))
    beta_o = float(group.get("beta_o", 0.95)); beta_r = float(group.get("beta_r", 0.95))
    c_g = float(group.get("c_g", 1.2)); c_r = float(group.get("c_r", 1.0))
    kappa = float(group.get("kappa", 0.05)); rho = float(group.get("rho", 1.0))
    cap_max = float(group.get("cap_max", 1.0)); t_min = float(group.get("t_min", 1e-8))
    threshold_max = float(group.get("threshold_max", 1e3))
    delta_rate = float(group.get("delta_rate", 0.05))
    lr = float(group.get("lr", 1e-3)); wd = float(group.get("weight_decay", 0.0))
    a_g = 1.0 - lr * wd
    a_g = min(1.0, max(0.0, a_g))

    q_clip = gf.square().sum(); q_raw = gf.square().sum()  # 未裁剪=裁剪（gate 无大梯度尖峰差异时）
    vhat_o_prev = v_opt / d_opt.clamp_min(d_safe)
    vhat_r_prev = v_raw / d_raw.clamp_min(d_safe)
    T_init = torch.maximum(torch.full_like(T_prev, t_min),
                           torch.tensor(kappa * r_group, device=dev, dtype=torch.float32))
    T_base = c_g * torch.sqrt(vhat_o_prev + eps)
    T_target = torch.maximum(torch.maximum(T_base, c_r * torch.sqrt(vhat_r_prev + eps)),
                             T_init).clamp(max=threshold_max)
    T = torch.where(T_target > T_prev,
                    torch.minimum(T_target, T_prev * (1.0 + delta_rate)),
                    torch.maximum(T_target, T_prev * (1.0 - delta_rate))).clamp(
                        min=t_min, max=threshold_max)

    # 避免 .item()：T 与 gf 同为 shape (1,)，张量广播 clamp，零 GPU→CPU 同步。
    # 每个 gate 每步原本会触发一次同步，真实模型 252 个 gate = 252 次/步。
    gc = gf.clamp(min=-T, max=T)
    v_opt_n = v_opt * beta_o + q_clip * (1.0 - beta_o)
    v_raw_n = v_raw * beta_r + q_raw * (1.0 - beta_r)
    d_opt_n = d_opt * beta_o + (1.0 - beta_o)
    d_raw_n = d_raw * beta_r + (1.0 - beta_r)
    st.update(v_opt=v_opt_n, v_raw=v_raw_n, d_opt=d_opt_n, d_raw=d_raw_n, T=T)

    vhat_opt = v_opt_n / d_opt_n.clamp_min(d_safe)
    denom = vhat_opt + eps
    m_u = q_clip / (denom + eps_c)
    rw = torch.sqrt((wf.square().sum() + eps_w).clamp_min(0.0))
    dcap = rho * torch.maximum(rw, torch.tensor(kappa * r_group, device=dev))
    c = torch.where(m_u <= dcap*dcap, torch.ones_like(m_u),
                    dcap * torch.rsqrt((m_u + eps_c).clamp_min(0.0))).clamp(max=cap_max)
    inv = torch.rsqrt(denom.clamp_min(0.0) + eps)
    u = gc * inv
    new_w_fp32 = wf * a_g - lr * u * c
    delta = wf - new_w_fp32
    return delta.reshape_as(p)


@torch.no_grad()
def srua_update_scalar_gates(params, group, opt_state, residuals, r_group,
                             applied_steps):
    """向量化版本：对一组 numel==1 的 SRUA 门一次算完 BLAPO delta + FP32 残差写回。

    2026-12-15：逐门 Python 调用每个门约 1ms（655 门 = 0.89s/步，opt.step 从
    0.21s 涨到 0.89s）。这里把同组所有标量门 stack 成 [G] 向量，按 srua_scalar_delta
    的同一公式一次算完，再写回参数/残差/状态。公式逐项对应，单测与逐门版对照。
    """
    if not params:
        return
    dev = params[0].device
    for p in params:
        st = opt_state[p]
        if "v_opt" not in st or st["v_opt"].numel() != 1:
            z = torch.zeros(1, dtype=torch.float32, device=dev)
            st.update(v_opt=z.clone(), v_raw=z.clone(), d_opt=z.clone(),
                      d_raw=z.clone(), T=z.clone() + float(group.get("t_min", 1e-8)))
    eps = float(group.get("eps", 1e-8)); eps_w = float(group.get("eps_w", 1e-8))
    eps_c = float(group.get("eps_c", 1e-8)); d_safe = float(group.get("d_safe", 1e-8))
    beta_o = float(group.get("beta_o", 0.95)); beta_r = float(group.get("beta_r", 0.95))
    c_g = float(group.get("c_g", 1.2)); c_r = float(group.get("c_r", 1.0))
    kappa = float(group.get("kappa", 0.05)); rho = float(group.get("rho", 1.0))
    cap_max = float(group.get("cap_max", 1.0)); t_min = float(group.get("t_min", 1e-8))
    threshold_max = float(group.get("threshold_max", 1e3))
    delta_rate = float(group.get("delta_rate", 0.05))
    lr = float(group.get("lr", 1e-3)); wd = float(group.get("weight_decay", 0.0))
    a_g = min(1.0, max(0.0, 1.0 - lr * wd))

    gf = torch.cat([p.grad.detach().float().reshape(-1) for p in params])
    wf = torch.cat([p.detach().float().reshape(-1) for p in params])
    v_opt = torch.cat([opt_state[p]["v_opt"].reshape(-1) for p in params])
    v_raw = torch.cat([opt_state[p]["v_raw"].reshape(-1) for p in params])
    d_opt = torch.cat([opt_state[p]["d_opt"].reshape(-1) for p in params])
    d_raw = torch.cat([opt_state[p]["d_raw"].reshape(-1) for p in params])
    T_prev = torch.cat([opt_state[p]["T"].reshape(-1) for p in params])

    q_clip = gf.square()
    q_raw = q_clip
    vhat_o_prev = v_opt / d_opt.clamp_min(d_safe)
    vhat_r_prev = v_raw / d_raw.clamp_min(d_safe)
    T_init = torch.full_like(T_prev, max(t_min, kappa * r_group))
    T_base = c_g * torch.sqrt(vhat_o_prev + eps)
    T_target = torch.maximum(
        torch.maximum(T_base, c_r * torch.sqrt(vhat_r_prev + eps)),
        T_init).clamp(max=threshold_max)
    T = torch.where(
        T_target > T_prev,
        torch.minimum(T_target, T_prev * (1.0 + delta_rate)),
        torch.maximum(T_target, T_prev * (1.0 - delta_rate))).clamp(
            min=t_min, max=threshold_max)
    gc = gf.clamp(min=-T, max=T)
    v_opt_n = v_opt * beta_o + q_clip * (1.0 - beta_o)
    v_raw_n = v_raw * beta_r + q_raw * (1.0 - beta_r)
    d_opt_n = d_opt * beta_o + (1.0 - beta_o)
    d_raw_n = d_raw * beta_r + (1.0 - beta_r)
    vhat_opt = v_opt_n / d_opt_n.clamp_min(d_safe)
    denom = vhat_opt + eps
    m_u = q_clip / (denom + eps_c)
    rw = torch.sqrt((wf.square() + eps_w).clamp_min(0.0))
    dcap = rho * torch.maximum(rw, torch.tensor(kappa * r_group, device=dev))
    c = torch.where(m_u <= dcap * dcap, torch.ones_like(m_u),
                    dcap * torch.rsqrt((m_u + eps_c).clamp_min(0.0))).clamp(max=cap_max)
    inv = torch.rsqrt(denom.clamp_min(0.0) + eps)
    u = gc * inv
    new_w_fp32 = wf * a_g - lr * u * c
    delta = wf - new_w_fp32

    r_flat = torch.cat([residuals[id(p)].reshape(-1) for p in params]) \
        if residuals is not None else None
    if r_flat is not None:
        z = wf + r_flat - delta
        new_w = z.to(params[0].dtype)
        r_new = z - new_w.float()
    else:
        new_w = (wf - delta).to(params[0].dtype)
        r_new = None

    # 写回：参数 / 残差 / 状态（逐门视图切片，无新大张量）
    for i, p in enumerate(params):
        p.copy_(new_w[i].reshape_as(p))
        if r_flat is not None:
            residuals[id(p)].copy_(r_new[i].reshape_as(residuals[id(p)]))
        st = opt_state[p]
        st["v_opt"] = v_opt_n[i].view(1)
        st["v_raw"] = v_raw_n[i].view(1)
        st["d_opt"] = d_opt_n[i].view(1)
        st["d_raw"] = d_raw_n[i].view(1)
        st["T"] = T[i].view(1)
