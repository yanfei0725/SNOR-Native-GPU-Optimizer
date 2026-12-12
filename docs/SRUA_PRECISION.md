# SRUA — Selective Residual Update Accumulator / 选择性残差更新累加器

日期 2026-12-13。解决的具体问题：BF16 小标量 gate 的亚 ULP 更新被量化舍入吞掉，
阈值收敛后权重精确不变（实测 nextgen 训练 step5900→6000，7 个 gate 全部 delta=0）。

## 0. 设计边界（用户规格）

- **不使用全量 FP32 master**。普通大矩阵（主干权重）继续走原 BLAPO native kernel，零改动。
- 只为极少数敏感小标量（名字以 `s_gain/r_gain/h_gain/mob_gain/disc_gain/event_gain/mr_gain`
  结尾且 `numel<=4`）保存一个 FP32 残差。真实 nextgen 模型实测注册 **252 个 gate**
  （36 blocks × 7），residual 共 1008 B；测试用的 7-gate 小模型是缩小对照。
- SNOR 原有公式（双 EMA、bias correction、阈值、trust radius、预条件、alert、INE）**完全不变**；
  只改最终写回精度。weight_decay / trust 权重范数仍用实际 BF16 权重，不悄悄改成 w_eff。

## 1. 数学 / Math

```
w_0  = BF16(w_init),   r_0 = 0
z_t  = FP32(w_t) + r_t - Δ_t          # Δ_t = 本步 BLAPO 更新量（FP32 语义，w' = w - Δ）
w_{t+1} = BF16(z_t)                   # 前向仍读 BF16
r_{t+1} = z_t - FP32(w_{t+1})         # 持久残差，绝不每步清零
```

有效参数 `w_eff = FP32(w) + r` 在 FP32 域连续累积；BF16 权重只在跨过 ULP 时跳变。
残差把被 BF16 舍入吞掉的亚 ULP 更新保存下来，后续步继续累加，直到跨越一个 ULP。

为什么 gate 会被吞：BF16 在 0.1 附近的 ULP ≈ 4.88e-4。实测单步 `Δ ≈ 4e-5`（远小于 ULP），
BF16 直写 `(w.float()-Δ).to(bf16)` 每步都舍回原值 → 永久冻结。SRUA 把它们存进 `r`，
累计约 12 步跨一个 ULP，`w` 才开始变化。

## 2. 与全量 Master / PPPU 的区别

| 方案 | 高精度状态 | 覆盖范围 | 每参数额外字节 | 前向读 |
|---|---|---|---|---|
| 全量 FP32 master | 完整 FP32 参数 | 全部参数 | 4 B | FP32→BF16 cast |
| PPPU（选择性 master） | 完整 FP32 参数 | 仅敏感参数 | 4 B | cast |
| **SRUA（本方案）** | **仅量化残差 r** | 仅敏感小标量 gate | 4 B | 直接 BF16 |

对被选中的参数两者状态都是 4 B/参数；SRUA 的优势是**只覆盖已实测冻结的 gate**（7 个），
不给普通大矩阵增加任何状态或 cast 开销。

## 3. 实现结构 / Implementation

- `snor/srua.py`：`SRUAManager`（注册、写回、state_dict/load_state_dict）、
  `srua_scalar_delta`（单标量 BLAPO 更新量，公式与 Python 参考路径一致）、
  `precision_mode()` / `is_srua_param()`。
- `snor/r4_blapo.py`：`__init__` 注册 SRUA 参数（需外部传 `param_names={id(p): name}`）；
  `step()` 在 native / Python 两条路径**之前统一调用** `_srua_step()`；Python 参考主循环
  两处参数循环跳过 `_srua_ids`，避免重复更新；`state_dict()/load_state_dict()` 带 `_srua`。
- `snor/blapo_native.py`：native plan 构建时排除 `_srua_ids`，kernel 完全不碰 gate。
- `nextgen/train.py`：`make_optimizer` 给 BLAPO 传 `param_names`（来自 `model.named_parameters()`）。

**热路径同步纪律**：252 个 gate 若每个每步触发一次 `.item()` 就是 252 次 GPU→CPU 同步。
已消除：`srua_scalar_delta` 的阈值 clamp 改为张量广播（`gf.clamp(min=-T, max=T)`），
`_srua_step` 的 `r_group` 改为整组拼一张量后一次归约（同步次数 = 每组 1 次）。

开关（默认开、可回滚）：
```
SNOR_PRECISION_MODE=selective_master   # 默认：SRUA 生效
SNOR_PRECISION_MODE=native             # 回滚：gate 走旧 BF16 直写
```
`SNOR_PRECISION_MODE=native` 时 `_srua.enabled=False`，不注册、不分配任何 residual。

## 4. Checkpoint 语义

`state_dict()["_srua"]` 保存 `version / mode / suffixes / names / residuals`（FP32 CPU 副本）。
`load_state_dict()` 校验：version 匹配、`names` 顺序与当前注册一致、shape 一致。
旧 ckpt 无 `_srua` 字段时从 `r=0` 迁移（无法找回历史上已被吞掉的更新，如实标注）。

## 5. 验收 / Verification

阻断性脚本 `snor/tests/test_srua_20261213.py`，17 项全 PASS：

| 测试 | 内容 | 结果 |
|---|---|---|
| T1 | 亚 ULP 单步：旧路径冻结、SRUA 残差保留 | PASS |
| T2 | 100 步连续同向：有效参数 = FP32 参考（err 1.69e-7） | PASS |
| T3 | 正负交替无漂移 | PASS |
| T4 | 跨舍入边界权重正确变化 | PASS |
| T5 | checkpoint residual 逐位 round-trip + 版本拒绝 | PASS |
| T6 | 普通大矩阵不注册 / native 模式禁用 SRUA | PASS |
| T7 | 阈值收敛后对照：旧 BF16 写回 gate 冻结 0/7，SRUA 变化 7/7 | PASS |

T7 关键：必须先预热约 300 步让 BLAPO 阈值 `T` 从 `t_min=1e-8` 爬到稳态（~3e-3）。
冷启动前 100 步 gate 不动是**阈值爬升**（梯度被裁到 1e-8）导致，不是 BF16 舍入；
真实冻结发生在 step5900→6000（阈值早已收敛）。测试若不加预热会得到假阴性。

## 6. 性能口径（诚实）

`snor/tests/ab_srua_20261213.py`：同 seed/shape/双序/预热 320 步/20 步中位。
正确性锚点有效（SRUA gate 7/7 变化、native 0/7）；但**性能差异不可信**：
单步耗时散布 47–61%，远大于臂间差，脚本报的 δ=-17% 完全落在噪声内。
SRUA 每步只多做 7 个标量的 FP32 加/减/cast，理论开销可忽略；
不得据此宣称加速或减速。真实开销须在端到端训练（含 GPU kernel）中测。

## 7. English Summary

SRUA fixes BF16 sub-ULP update loss for small scalar gates **without a full FP32 master**.
Only registered gates keep a 4-byte FP32 quantization residual `r`; the effective parameter
`w_eff = FP32(w) + r` accumulates in FP32 while forward still reads BF16. The BLAPO math is
untouched; only the final write-back precision changes. Native kernels skip SRUA parameters
entirely (excluded at plan build), and `_srua_step()` runs once per step on both native and
Python-reference paths. Precision mode is default-on (`selective_master`), with `native` as
explicit rollback. Checkpoint carries residuals with version/shape/name validation. All 17
blocking tests pass, including a controlled gate-freeze comparison (old: 0/7 changed,
SRUA: 7/7 changed after threshold warm-up). Performance delta is below microbenchmark noise
and is **not** claimed as a speedup.
