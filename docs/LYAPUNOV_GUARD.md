# Lyapunov Descent Guard — BLAPO 下降半空间保护

## 结论先说

BLAPO 的梯度步**天然就在下降半空间**，不需要计算内积、不需要额外归约。
保护只是一次**块级标量 `abs`**，每 block 一条指令，零 per-element 开销，
默认配置（`lr>0`、`alpha>=0`）逐位等价旧 BLAPO。

它同时杜绝两件事：
1. **学反了**（update 与 gradient 内积为正 → 上升）；
2. **原地打转**（用 `abs` 而非 clamp-to-0，保留步长幅度）。

## 数学依据（零开销的关键）

BLAPO 更新：

```
gc_b,i = clip(g_i, -T_b, T_b)              # 逐元素裁剪
v_b,i  = -lr * c_b * inv_b * gc_b,i        # 梯度步
inv_b  = rsqrt(D_b + eps) > 0              # 分母已证 > 0（见 CX_MATH_VALIDATION）
```

`clip` 保号：`gc_i` 与 `g_i` 同号（或其一为 0），所以逐元素：`gc_i · g_i = |gc_i|·|g_i| ≥ 0`。求和得**恒等式**：

```
⟨gc, g⟩ = Σ |gc_i| · |g_i| ≥ 0
```

于是更新方向与梯度的内积：

```
⟨v, g⟩ = -lr · c · inv · ⟨gc, g⟩
```

因为 `⟨gc,g⟩ ≥ 0`、`inv > 0`，所以 `⟨v,g⟩ ≤ 0 ⟺ lr·c ≥ 0`。

**要让更新不"学反"，唯一条件是 `lr·c ≥ 0`——不需要算内积。** 这就是零开销的全部原因：符号由 clip 的保号性免费给出，不用扫描、不用归约。

## 翻正的唯一入口与投影

`lr>0`、`c>=0` 是正常配置。`lr*c<0` 只来自：
- `branch_alpha < 0`（lion 分支的负 alpha，Python/HIP 有此路径）；
- `lr < 0`（异常配置）。

二者都会把更新翻转成**上升**（实测 `⟨v,g⟩` 从 `-0.03` 变 `+0.03`）。

投影方式：`c ← |c|`、`lr ← |lr|`。相比 `clamp(x,0)` 归零，`|x|` **保留步长幅度**，所以在杜绝"学反"的同时杜绝"原地打转"。CPU 实测：`alpha=-1.5` 下 loss 从 `7.1250` 严格降到 `7.1248`，既没上升也没冻结。

## 零开销论证

| 项 | 是否增加 |
|---|---|
| 梯度扫描次数 | 否，仍单次 |
| 内积归约 | 否，`⟨gc,g⟩≥0` 是代数恒等式 |
| 全尺寸张量 | 否，只在 block 级标量上做一次 `abs` |
| per-element 运算 | 否，`abs` 在循环外、每 block 一次 |
| 访存 | 否，复用已在寄存器的 `c`/`lr` |
| 默认路径逐位等价 | 是（`c≥0, lr>0` 时 `abs` 恒等） |

HIP 标量 `fabsf(c)` / `fabsf(lr)`，CUDA 标量 `fabsf(c)` / `fabsf(lr)`，Python block 级 `c.abs()` / Python 标量 `abs(lr)`。

## 边界与未验证项

- `inv=rsqrt(denom+eps)` 的正性由 R1 全局 finite gate 保证；`denom<0` 的 NaN 路径在 R1 已被 Abort 拦截，Lyapunov guard 不重复检查（避免双重开销）。
- weight decay 项 `a_g·w` 不是梯度方向，不纳入下降保护；`a_g` 有既有 clamp。
- 未验证：HIP/CUDA 真实编译后的 ISA 指令数（无 GPU/编译器，按源码论证），以及视频训练中的实际下降收益。
- 验证方式：`snor/tests/test_lyapunov_cpu.py`，6 项全过，`ALL_LYAPUNOV_CPU_OK`。

## 验收命令（CPU-only，不占 GPU）

```bash
PYTHONPATH=<repo> SNOR_R4_NATIVE=0 python snor/tests/test_lyapunov_cpu.py
```
