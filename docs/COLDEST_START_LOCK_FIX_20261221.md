# BLAPO 冷启动死锁根因与修复（2026-12-21）

## 症状
小参数 / 零初值参数（门控、新建层、低通头）用自研 BLAPO C++ 优化器「死活学不动」：
- 512×3072, std=0.001, lr=1e-3, 40 步：`||Δw|| = 0.001`（AdamW 同条件 = 24.7）
- 连正常初值 std=0.05 的大参数 40 步也只动 0.001

## 根因（分层插桩实证，推翻此前所有 cap 补丁）
BLAPO 是 trust-ratio 类优化器，单元素更新 `step = lr · c · u`：
- `u = gc / sqrt(denom)`，`gc = grad.clamp(-T, T)`
- `c = delta_cap / sqrt(m_u)`，`delta_cap = rho · max(rw, κ·r_group)`
- `T = max(t_min, κ·r_group, c_g·sqrt(vhat))`，`vhat = v_opt/d_opt`

存在**两把串联死锁**：

1. **T 冷启动死锁（主锁）**：首步 `v_opt=0 → vhat≈0 → T=c_g·sqrt(eps)≈1e-8`，
   梯度被 `gc=grad.clamp(-T,T)` 砍到 1e-8（原始 0.1）。`q_clip≈1e-16`，
   `v_opt` 永远起不来 → 自举死锁。

2. **尺度不变性陷阱（次锁）**：仅抬高 `t_min`（如 0.1）虽让 T=0.1、u 涨 500×，
   但 `c ∝ delta_cap/√m_u` 自动降 ~100×（因 `delta_cap ∝ rw`，小参数 rw≈0），
   `c·u` 净不变 → step 恒定 ~8e-8。**所以单独调 t_min 或单独调 cap 都无效**。

真实插桩数据（Python 参考路径，lr=1e-3）：
| 配置 | c | step/元素 |
|---|---|---|
| 默认 (t_min=1e-8, mincap=0) | 1.0 | 7.4e-8 |
| 仅 t_min=0.1 | 0.009 | 8.0e-8（不变）|
| t_min=1e-3 + mincap=0.1 | 1.0 | 8.6e-6（100×）|

## 修复（C++ core + 默认值）
1. **C++ core**（`snor/native/blapo_ffi.cpp`，3 处 trust cap 计算点）：
   新增 hyper slot 26 = `min_delta_cap`，对 `delta_cap` 施加绝对下限。
   大参数 `rw >> mincap` 时 `max` 不变 → 逐位等价不破坏 parity。
   - TRUST_SQ 路径：`_A = max(_A, (mincap/rho)^2)`
   - 非 TRUST_SQ 路径：`dcap = max(dcap, mincap)`
2. **默认值**（`snor/r4_blapo.py`）：
   - `t_min: 1e-8 → 1e-3`（打破 T 冷启动死锁；正常训练 T 本就 >1e-3，不改稳态）
   - `min_delta_cap: 0 → 0.01`（只救 `rw < 0.01` 的小参数，大参数 parity 不变）
3. **胶水层**（`snor/blapo_native.py`）：`_init_hyper` 末尾追加 slot 26 传参。

## 验证（native C++ DLL，默认配置，40 步）
- 小参数 std=0.001：moved `0.001 → 2.44`（~2000×）
- 大参数 std=0.05：moved `0.001 → 2.44`（正常学动，此前同样锁死）
- 精确拆解：`big_tmonly == big_FIX`（mincap 对大参数逐位无影响，parity 保持）

## 纪律
- 标量 / 1 元素参数块仍禁用 BLAPO，走 AdamW + FP32 主副本（见 ZEROINIT_ABS_STEP）
- 本修复解决「块矩阵冷启动」；门控标量仍需 AdamW（BLAPO 块归一化对标量无意义）
- BF16 亚 ULP 更新丢失仍由 SRUA 处理，与本修复正交
