# SVO-X — 状态可行性驱动的优化核心（实现说明）

来源：`思考了 1m 22s这次我会把方案升级成一个真正可以交给代码.docx`。
本文只记录**已实现且 CPU 验证**的部分与**明确未验证**的边界。

## 1. 定位

SVO-X 不是第二个优化器，而是现有 BLAPO 的**可行性契约层**：

- 复用 BLAPO 已有状态（`v_opt/v_raw/d_opt/d_raw/T/coef`、INE、SRUA、ledger），
  不新增全尺寸 momentum，不增加全局梯度扫描。
- 把「候选更新 → 四道可行性门 → block-local 提交」显式化，可测、可回滚。
- GPU 热路径不调用这些 Python 函数；它们定义契约，HIP/CUDA 用同构标量算术实现。

## 2. 模块与职责

| 文件 | 职责 |
|---|---|
| `svo/state.py` | `SVOState`：BLAPO block 状态的零拷贝视图 + 非负不变量 |
| `svo/feasibility.py` | finite / descent / trust / invariant 四道门 |
| `svo/transition.py` | block-local commit / abort，严格全局仅作诊断 |
| `svo/policy.py` | 执行策略与回滚开关（`SNOR_SVO`、`SNOR_SVO_TXN`） |
| `svo/invariants.py` | Lean 定理的 Python 可执行镜像 |
| `svo/core.py` | 三个规格入口：`make_candidate_update` / `check_block_feasibility` / `commit_block` |

## 3. 候选更新

```
q_step = q_c + λ(D − q_c),   λ = min(λ_max, r_t·q_c/(q_c+D+eps))
gain   = clamp(sqrt(q_c/q_step), 0.8, 1.25)
inv'   = inv · gain
dw     = −|lr| · |c| · inv' · gc,   gc = clip(g, ±T)
```

- `λ=0` → `q_step==q_c` → `gain==1` 精确，热启动逐位等价。
- `gain` 上界自然成立（`q_step ≥ (1−λ)q_c` → `≤1.1547`）；下界在 `D≫q_c` 时无界，
  故显式钳到 `0.8`。此前文档写的 `[0.894,1.155]` 只在 `q≈D` 稳态成立，已更正。

## 4. 四道可行性门

| 门 | 判据 | 复杂度 |
|---|---|---|
| finite | `q_clip/q_raw/rw2/denom` 全有限 | O(nblocks) |
| descent | `⟨g, dw⟩ ≤ 0`（clip 保号 → 恒成立，用于兜底） | O(nblocks) |
| trust | `‖dw‖∞ ≤ radius` | O(nblocks) |
| invariant | 状态非负且 `q_step > eps` | O(nblocks) |

全部 block-local，不产生全尺寸临时张量。

## 5. 事务语义

- 默认 block-local：每 block 独立 commit/abort，abort 的 block 参数/状态/INE 逐位不变。
- `SNOR_SVO_TXN=strict`：严格全局 all-or-nothing，仅诊断用，不会静默变默认。
- Python 参考路径的提交粒度是**每参数**（比 block-local 更严），native 是每 block。

## 6. 接线与回滚

- `BLAPO(..., svo_enabled=True)` 默认开启；参考路径 9 处提交点走 `svo.transition`。
- `SNOR_SVO=0` 恢复内联 `torch.where`，`test_svo_cpu.py::test_10` 验证逐位一致。
- `enabled_report()["svo"]` 暴露当前策略，checkpoint 兼容检查读取该标志。

## 7. Lean 定理 → Python 镜像

| Lean 定理 | Python 参考 |
|---|---|
| State Non-negativity | `SVOState.state_nonneg` / `invariants.assert_state_nonneg` |
| Bounded CX Gain | `invariants.assert_bounded_gain`（[0.8,1.25]） |
| Trust Feasibility | `invariants.assert_trust` |
| Descent Direction | `invariants.assert_descent` |
| State Atomicity | `invariants.assert_atomic` |
| INE Exactness | `invariants.assert_ine_exact` |
| Checkpoint Consistency | `invariants.assert_checkpoint_roundtrip` |
| Fallback Correctness | `invariants.assert_fallback_identity` |

Lean 4 源码未产出（本机无工具链），以上为可执行语义参考，非形式化证明。

## 8. 验证

`snor/tests/test_svo_cpu.py` 10 项全过（`ALL_SVO_CPU_OK`）：

1. 状态非负不变量
2. CX gain 有界 + λ=0 精确为 1
3. 下降方向 + `|c|` 修正上升
4. block-local 原子性（abort 逐位不变）
5. 严格全局模式
6. 回滚开关
7. 候选更新构建 + 可行性
8. NaN block 拒绝、好 block 提交
9. checkpoint round-trip
10. `SNOR_SVO` 开关逐位等价

## 9. 未验证

- HIP/CUDA kernel 未重编（本机无 hipcc/GPU），native 侧 SVO 接线为源码级。
- 真实训练的 time-to-quality / 视频质量未测。
- 调优系统（`snor/tuning/`）逻辑已 CPU 验证，未在真机跑真实 kernel 搜索。
