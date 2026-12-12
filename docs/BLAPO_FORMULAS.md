# SNOR / BLAPO — complete formula reference (bilingual)

> Source of truth is `docs/SHARED_NUMERICAL_CONTRACT.md` (extracted from code).
> This document is the **mathematical** companion: every formula the optimizer
> actually evaluates, the algebraic identities used to rewrite it, and the
> measured error of each rewrite. Where a rewrite was measured to give **no**
> speedup, it says so.
>
> 本文是**数学**层面的完整说明：优化器真正计算的每一个公式、改写所依据的
> 代数恒等式、以及每个改写的实测误差。凡实测**没有**提速的，都直说。

---

# Part A — English

## A.0 Scope and honest boundary

Everything below is implemented in three places that must agree:

| Layer | File | Role |
|---|---|---|
| Python reference | `snor/r4_blapo.py` | ground truth, used by parity tests |
| HIP kernel (native C++) | `snor/native/blapo_ffi.cpp` | what actually runs on GPU |
| CUDA kernel (native C++) | `snor/native/blapo_cuda.cu` | adapted for NVIDIA, **never compiled or run** |

The CUDA column exists at source level only. This machine is AMD ROCm with no
`nvcc`. Do not read anything here as an NVIDIA performance claim.

## A.1 Notation

| Symbol | Meaning | Default |
|---|---|---|
| `η` (lr) | learning rate | 1e-3 |
| `β_o`, `β_r` | EMA decay for clipped / raw statistics | 0.95 |
| `ε` | additive epsilon inside the preconditioner | 1e-8 |
| `ε_c` | epsilon inside `m_u` | 1e-8 |
| `ε_w` | epsilon for the norm estimate | 1e-8 |
| `d_safe` | floor on the bias-correction denominator | 1e-8 |
| `ρ` | trust-radius coefficient | 1.0 |
| `cap_max` | hard cap on the clip scale | 1.0 |
| `κ` | floor coefficient of the trust radius | 0.05 |
| `c_g`, `c_r` | threshold coefficients | 1.2 / 1.0 |
| `δ_rate` | max relative change of `T` per step | 0.05 |
| `T_max` | threshold ceiling | 1e3 |
| `t_min` | threshold floor | 1e-8 |
| `τ_s`, `τ_h` | saturation / ratio alert thresholds | 0.2 / 1.5 |
| `α` | alert multiplier base | 1.0 |
| `B` | set of blocks of one parameter | — |
| `N_g` | element count of group `g` | — |

Index conventions: `b` is a block, `g` its group, `i` an element inside `b`.
`w` is the master weight (FP32), `g_i` the gradient element, `T_b` the block
threshold.

## A.2 Block decomposition

A parameter of `n` elements is cut into blocks of `k` elements:

- 1-D tensor: `k = max(block_min, n)`, so a small vector is one block.
- ≥2-D tensor: `k = max(block_min, ceil(block_ratio · m·r / (m + r)))` where
  `m, r` are the last two extents — i.e. the harmonic mean, not `max(block_min, n)`
  (which would collapse a large matrix into a single block).

Every block carries its own statistics. This is the "block-local" in BLAPO.

## A.3 Step 1 — block statistics (one pass over the block)

With the block's current threshold `T_b` and its `n_b = min(k, n - start)` live
elements:

```
q_c   = (1/n_b) · Σ_i  min(|g_i|, T_b)²          clipped second moment
q_r   = (1/n_b) · Σ_i  g_i²                       raw second moment
rw2   = (1/n_b) · Σ_i  w_i²                       weight second moment
sat   = (1/n_b) · Σ_i  1{ |g_i| > T_b }           saturation fraction
bad   = (1/n_b) · Σ_i  1{ ¬finite(g_i) ∨ ¬finite(w_i) }
```

`q_c` and `q_r` come out of **one** read of the gradient: the clipped value is
formed in a register, squared, and accumulated, and the raw square is
accumulated from the same register. There is no second pass and no temporary
full-size tensor.

Finite gating: if `bad ≥ 0.5` the block is marked invalid (`c = -1` sentinel) and
its weights are left untouched for that step. Per-element gating additionally
excludes invalid positions from all statistics.

## A.4 Step 2 — dual EMA and shared bias correction

```
v_opt' = β_o · v_opt + (1 - β_o) · q_c
v_raw' = β_r · v_raw + (1 - β_r) · q_r
d_opt' = β_o · d_opt + (1 - β_o)
d_raw' = β_r · d_raw + (1 - β_r)
```

`d` is the bias-correction denominator of a zero-initialised EMA. The key
structural choice: **`d` is stored per group, not per block**, which is exact
because `β` is identical for every block inside a group. That turns `G`
scalars into the whole correction instead of `#blocks` scalars.

```
v̂_o = v_opt' / max(d_opt', d_safe)
v̂_r = v_raw' / max(d_raw', d_safe)
```

`v_opt'` is FP32. `v_raw'` is computed in FP32 and **stored in BF16** — it only
feeds threshold and telemetry, never the update arithmetic.

## A.5 Step 3 — adaptive threshold with rate limiting

```
T_init   = max(t_min, κ · r_g)
T_target = max( c_g · sqrt(max(v̂_o + ε, 0)),
                c_r · sqrt(max(v̂_r + ε, 0)),
                T_init )
T_target = min(T_target, T_max)

T_b' = T_target                              if T_target ≤ T_0
     = min(T_target, T_0 · (1 + δ_rate))     if T_target > T_0
T_b' = max(T_b', t_min)          where T_0 = max(T_b, t_min)
```

So the threshold may rise at most `δ_rate` per step but may fall freely. This is
what keeps a single bad block from instantly clipping everything.

## A.6 Step 4 — trust radius and clip scale

```
m_u    = q_c / ( (v̂_o + ε) + ε_c )
r_w    = sqrt( max(rw2 + ε_w, 0) )
Δ_cap  = ρ · max( r_w , κ · r_g )

c = 1                                                if m_u ≤ Δ_cap²
  = Δ_cap · rsqrt( max(m_u + ε_c, 0) )               if m_u > Δ_cap²
c = min(c, cap_max)
```

**But `c` is never used alone.** Step 6 multiplies it by the preconditioner
`inv = rsqrt(v̂_o + 2ε)`, and the pair only ever appears as the product
`s = c·inv`. Writing `B = v̂_o + ε + ε_c` (the trust denominator) and
`E = v̂_o + 2ε` (the preconditioner denominator), the active branch is

```
s_active = Δ_cap · rsqrt(m_u + ε_c) · rsqrt(E)
         = Δ_cap · rsqrt( E · (q_c/B + ε_c) )
         = Δ_cap · sqrt( B / (E · (q_c + ε_c·B)) )        ← general, still has a division
```

and when **`ε_c == ε`** (so `B == E` and the `B/E` cancels) it collapses to a
single reciprocal square root:

```
s_active = Δ_cap · rsqrt( q_c + ε_c·B )        with cap:  min(s_active, cap_max·rsqrt(B))
s_inactive = rsqrt(B)
```

This is MFO-1 below. The cancellation requires `ε_c == ε`, which is a
per-group runtime property, not a global assumption — see A.11.

Reading: `m_u` is the normalised magnitude of the proposed update. `Δ_cap` is
how large an update this block is allowed to take, measured against the block's
own weight scale and against the group norm. If the proposal is inside the
trust radius the scale is exactly 1 (no damping); outside, the update is scaled
down by `Δ_cap / sqrt(m_u)`.

## A.7 Step 5 — saturation / energy alert

```
h     = (v_raw' + ε) / max(v̂_o + ε, ε)
alert = 1{ sat > τ_s  ∧  h > τ_h }
c    ← c · α · (1 - ½ · alert)
```

The alert fires when a block is simultaneously saturating (many elements being
clipped) and has raw energy far above its clipped energy — the signature of a
gradient spike. It halves the step for that block for one step.

## A.8 Step 6 — parameter update

```
inv    = rsqrt( (v̂_o + ε) + ε )
u      = g_c · inv                     where g_c = clip(g, -T_b', T_b')
a_g    = clamp(1 - η · wd, 0, 1)
w'     = a_g · w - η · c · u
```

with `g_c = min(max(g_i, -T_b'), T_b')` formed element-wise in a register.
Invalid positions keep their old weight. For BF16/FP16 parameters the value
written back is the rounded one; the INE accumulator tracks the **rounded**
value, not the FP32 one, otherwise the cached norm drifts.

## A.9 Step 7 — INE (Incremental Norm Engine)

The group RMS `r_g` is **never** recomputed by scanning the weights. While the
update kernel writes `w'` it also accumulates

```
S_g ← Σ_{i ∈ g} stored(w_i')²
```

where `stored(·)` applies the actual storage dtype rounding. The reduction is
two-level and bounded:

```
level 1:  S_partial[g, wid] = Σ_{CTA wid} (register accumulator)      (per group)
level 2:  S_g      = Σ_wid S_partial[g, wid]
          r_g      = sqrt( S_g / N_g + ε_w )
```

Recalibration happens at exactly two points: the first step, and an explicit
`plan.recalib()` after any external weight change (checkpoint load, EMA swap,
interpolation, parameter-group change). There is no periodic refresh — that is
the whole point: the dominant kernel of the naive implementation is deleted.

## A.10 Group presets

| Group | Trigger | Overrides |
|---|---|---|
| embedding | `block_min ≥ 4096` | `c_g × 1.2`, `τ_s = 0.5`, `τ_h = 2` |
| norm | `block_min ≥ 1024` | `κ × 2`, `β_o = 0.95`, `β_r = 0.9` |
| attention | name match | `τ_s = 0.2`, `τ_h = 1.5` |
| ffn | name match | `block_min ≥ 2048`, `chunk_size ≥ 4096` |
| output / aux / generic | fallback | defaults |

Parameter groups are fixed at construction; there is no per-step repartitioning.

## A.11 Equivalent rewrites — every one, with its measured error

These are algebraic identities. Each sits behind a compile-time switch so the
original path is one flag away. "Measured error" is native vs the Python
reference, not a hand argument.

| Switch | Rewrite | Identity | Measured error | Speed |
|---|---|---|---|---|
| `SNOR_SQRT_THRESHOLD` | threshold in the squared domain: `T = sqrt(max(c_g²x, c_r²y, T_init²))` instead of two `sqrt` + two `max` | `max(a√x, b√y) = √max(a²x, b²y)` for `a,b,x,y ≥ 0` | `max_rel = 0.000e+00` (bit-identical) | none |
| `SNOR_FUSED_LAMBDA` | fold `λ = η·c·inv` out of the inner loop | distributivity: `η·c·(g_c·inv) = (η·c·inv)·g_c` | `max_rel = 1.18e-07` (rounding) | none |
| `SNOR_ALERT_XMUL` | `alert` test by cross-multiplication: `v_raw+ε > τ_h·max(v̂_o+ε, ε)` instead of `h > τ_h` | `a/b > t ⇔ a > t·b` for `b > 0` (here `b ≥ ε > 0`) | `max_abs = 0.000e+00` over 10 steps | none |
| `SNOR_WD0` | for `weight_decay == 0` groups: `w' = fma(-λ, g_c, w)` instead of `fma(-λ, g_c, a_g·w)` | `a_g = 1 - η·0 = 1` exactly, and `x·1.0f = x` exactly in IEEE-754 | `max_abs = 0.000e+00`, 10 steps, fp32 + bf16, wd=0 **and** wd=0.05 | none |
| `SNOR_TRUST_SQ` | trust radius in the squared domain: `A = max(rw2+ε_w, κ²r_g²)`, compare `m_u ≤ ρ²A`, activate with `ρ·√A·rsqrt(m_u+ε_c)` | `Δ_cap = ρ·√A` for `A ≥ 0`, so `Δ_cap² = ρ²A`; the inactive branch then needs no `sqrt` at all | `max_abs = 0.000e+00` over 10 steps | none |
| `SNOR_INE_EXCL` | `atomicAdd` → exclusive `store` into `S_partial[g, wid]`, and the reduce kernel no longer clears it | when `gridDim.x == W` each slot has exactly one writer and is overwritten every valid step | INE exactness identical to the pre-change binary (7.812e-03 / 2.234e-07 fp32, same digits) | none |
| `SNOR_INE_TOUCHED` | reduce only the groups a CTA actually wrote, instead of all 8 | untouched groups contribute exactly `0` | same as above | none |
| `SNOR_MFO2` | trust activation judged as `q_c > Δ_cap²·B` instead of `m_u > Δ_cap²` | `m_u = q_c/B`, so `m_u ≤ Δ_cap² ⇔ q_c ≤ Δ_cap²·B` for `B > 0` (`B ≥ ε > 0` holds) | `max_abs = 0.000e+00`, 12 configs, plus a forced-active run (`ρ=1e-6`) | none |
| `SNOR_MFO1` | merge `c` and `inv` into one `s = c·inv`: active branch becomes `Δ_cap·rsqrt(q_c + ε_c·B)` with `min(·, cap_max·rsqrt(B))`, inactive `rsqrt(B)` | `Δ_cap·rsqrt(m_u+ε_c)·rsqrt(B) = Δ_cap·rsqrt(q_c+ε_c·B)` **iff** `B == E`, i.e. `ε_c == ε`. Host checks equality per group into `hyper[20]`; on mismatch the kernel falls back to the two-rsqrt path (the general form still contains a division) | `max_abs = 0.000e+00`, 12 configs incl. `ε_c≠ε` fallback, plus forced-active | none |

**On the speed column:** a 20-step double-order A/B on URSA-0.6B put the
optimizer step at 0.0208–0.0212 s for every variant, against a run-to-run noise
floor of 1.4–6.9% and one thermal outlier at 0.039 s. That is larger than any
effect these rewrites could produce. **None of them is a speedup.** They are
kept because they are strictly simpler or strictly more exact, and they are
documented here so nobody later mistakes them for an optimisation result.

## A.12 One rewrite that is NOT equivalent — rejected

Removing the branch from the clip scale looks attractive:

```
c = min(1, Δ_cap · rsqrt(m_u + ε_c))        ← WRONG
```

It is not equivalent. The original returns exactly `1` whenever
`m_u ≤ Δ_cap²`. The branch-free form can return a value below 1 in that region,
because `Δ_cap/√(m_u+ε_c) < 1` is possible while `m_u ≤ Δ_cap²` still holds
once `ε_c > 0` participates. That silently shrinks updates in exactly the
well-behaved region the trust radius is supposed to leave alone. It is rejected
and must not be reintroduced for the sake of one branch.

## A.13 Precision and numerical contract

| Data | Precision |
|---|---|
| compute weights, telemetry | BF16 |
| master weights, gradients, accumulation, bias correction, reduction partials, norm accumulators, update arithmetic | FP32 |
| `v_raw`, `update_rms`, `raw_energy` | BF16 storage, EMA accumulated in FP32 |
| descriptor indices / pointers | INT32 / INT64 |

Two hard rules learned the expensive way:

1. **Every epsilon that gets squared or square-rooted must be checked for
   BF16 underflow.** With `eps1 = 1e-30`, `eps1² = 1e-60` underflows to 0 in
   BF16, `rsqrt(0) = inf`, and the first step is all-NaN — invisible in FP32 CPU
   tests. The code uses `eps=(None, 1e-3)` so the epsilon is dtype-adaptive.
2. **`inv = rsqrt(v̂ + 2ε)`, not `rsqrt(v̂ + ε)`.** `denom` already contains one
   `ε`; the reciprocal square root adds the second. The HIP kernel had this
   wrong in three places until 2026-12-13; the Python reference was right. Fixing
   it made fp32 and bf16 parity exactly `0.000e+00`, which is itself the proof.

## A.14 Verification map

| Claim | Test |
|---|---|
| native == Python, single step | `snor/tests/test_blapo_native_parity.py` |
| native == Python, 12 multi-step checks | `snor/tests/audit_blapo_native.py` |
| INE cache == full rescan | `snor/tests/test_ine_parity.py` |
| each rewrite above is equivalent | `snor/tests/test_wd0_trustsq_20261213.py` |
| state serialises exactly | `snor/tests/test_state_trust_20261213.py` |
| variant timing A/B | `snor/tests/ab_variants_20261213.py` |

---

# Part B — 中文

## B.0 范围与诚实边界

下面每个公式都在三处实现，必须彼此一致：

| 层 | 文件 | 角色 |
|---|---|---|
| Python 参考 | `snor/r4_blapo.py` | 真值，parity 测试的基准 |
| HIP kernel（原生 C++） | `snor/native/blapo_ffi.cpp` | GPU 上真正跑的代码 |
| CUDA kernel（原生 C++） | `snor/native/blapo_cuda.cu` | 已适配 NVIDIA，**从未编译、从未运行** |

CUDA 那一列只存在于源码层。本机是 AMD ROCm，没有 `nvcc`。本文任何内容都不能
被读成 NVIDIA 上的性能声明。

## B.1 符号

| 符号 | 含义 | 默认值 |
|---|---|---|
| `η`（lr） | 学习率 | 1e-3 |
| `β_o`、`β_r` | 裁剪统计量 / 原始统计量的 EMA 衰减 | 0.95 |
| `ε` | 预条件器内的加性 epsilon | 1e-8 |
| `ε_c` | `m_u` 内的 epsilon | 1e-8 |
| `ε_w` | 范数估计的 epsilon | 1e-8 |
| `d_safe` | 偏差修正分母的下限 | 1e-8 |
| `ρ` | trust radius 系数 | 1.0 |
| `cap_max` | clip scale 硬上限 | 1.0 |
| `κ` | trust radius 的下限系数 | 0.05 |
| `c_g`、`c_r` | 阈值系数 | 1.2 / 1.0 |
| `δ_rate` | `T` 每步最大相对变化 | 0.05 |
| `T_max` | 阈值上限 | 1e3 |
| `t_min` | 阈值下限 | 1e-8 |
| `τ_s`、`τ_h` | 饱和 / 能量比告警阈值 | 0.2 / 1.5 |
| `α` | 告警乘子基数 | 1.0 |
| `N_g` | 组 `g` 的元素数 | — |

索引约定：`b` 是 block，`g` 是它所属的组，`i` 是 block 内元素。`w` 是主权重
（FP32），`g_i` 是梯度元素，`T_b` 是该 block 的阈值。

## B.2 Block 划分

`n` 个元素的参数被切成每块 `k` 个元素：

- 1 维张量：`k = max(block_min, n)`，小向量就是一块。
- ≥2 维张量：`k = max(block_min, ceil(block_ratio · m·r / (m + r)))`，`m, r` 是
  最后两维——即**调和平均**，而不是 `max(block_min, n)`（那会把大矩阵塌成一块）。

每块自带统计量。这就是 BLAPO 里的 "block-local"。

## B.3 第一步 —— block 统计量（对 block 扫一遍）

设该 block 当前阈值为 `T_b`，活跃元素数 `n_b = min(k, n - start)`：

```
q_c   = (1/n_b) · Σ_i  min(|g_i|, T_b)²          裁剪后二阶矩
q_r   = (1/n_b) · Σ_i  g_i²                       原始二阶矩
rw2   = (1/n_b) · Σ_i  w_i²                       权重二阶矩
sat   = (1/n_b) · Σ_i  1{ |g_i| > T_b }           饱和比例
bad   = (1/n_b) · Σ_i  1{ ¬finite(g_i) ∨ ¬finite(w_i) }
```

`q_c` 与 `q_r` 来自对梯度的**同一次**读取：裁剪值在寄存器里算出、平方、累加，
原始平方从同一个寄存器累加。没有第二遍扫描，也没有全尺寸临时张量。

有限性门控：若 `bad ≥ 0.5`，该 block 本步标记无效（`c = -1` 哨兵），权重原样保留。
逐元素门控另外把无效位置从所有统计量里剔除。

## B.4 第二步 —— 双 EMA 与共享偏差修正

```
v_opt' = β_o · v_opt + (1 - β_o) · q_c
v_raw' = β_r · v_raw + (1 - β_r) · q_r
d_opt' = β_o · d_opt + (1 - β_o)
d_raw' = β_r · d_raw + (1 - β_r)
```

`d` 是零初始化 EMA 的偏差修正分母。关键结构选择：**`d` 按组存储，不按 block 存**。
这是精确的，因为同一组内 `β` 完全相同。于是 `G` 个标量就代替了 `#blocks` 个标量。

```
v̂_o = v_opt' / max(d_opt', d_safe)
v̂_r = v_raw' / max(d_raw', d_safe)
```

`v_opt'` 是 FP32。`v_raw'` 在 FP32 中算出、**以 BF16 存储**——它只喂阈值和遥测，
从不参与更新算术。

## B.5 第三步 —— 带速率限制的自适应阈值

```
T_init   = max(t_min, κ · r_g)
T_target = max( c_g · sqrt(max(v̂_o + ε, 0)),
                c_r · sqrt(max(v̂_r + ε, 0)),
                T_init )
T_target = min(T_target, T_max)

T_b' = T_target                             若 T_target ≤ T_0
     = min(T_target, T_0 · (1 + δ_rate))    若 T_target > T_0
T_b' = max(T_b', t_min)          其中 T_0 = max(T_b, t_min)
```

即阈值每步最多上升 `δ_rate`，但可以自由下降。这保证单个坏 block 不会瞬间把所有
元素都裁掉。

## B.6 第四步 —— trust radius 与 clip scale

```
m_u    = q_c / ( (v̂_o + ε) + ε_c )
r_w    = sqrt( max(rw2 + ε_w, 0) )
Δ_cap  = ρ · max( r_w , κ · r_g )

c = 1                                               若 m_u ≤ Δ_cap²
  = Δ_cap · rsqrt( max(m_u + ε_c, 0) )              若 m_u > Δ_cap²
c = min(c, cap_max)
```

读法：`m_u` 是"本次想走的更新量"的归一化幅度；`Δ_cap` 是这个 block 被允许走的
幅度，参照它自身的权重尺度与组范数。想走的在 trust radius 内则缩放恰为 1
（不衰减）；超出则按 `Δ_cap / sqrt(m_u)` 缩下来。

**但 `c` 从来不单独使用。** 第六步会把它乘上预条件 `inv = rsqrt(v̂_o + 2ε)`，
两者只以乘积 `s = c·inv` 的形式出现。记 `B = v̂_o + ε + ε_c`（trust 分母）、
`E = v̂_o + 2ε`（预条件分母），激活分支为

```
s_active = Δ_cap · rsqrt(m_u + ε_c) · rsqrt(E)
         = Δ_cap · rsqrt( E · (q_c/B + ε_c) )
         = Δ_cap · sqrt( B / (E · (q_c + ε_c·B)) )        ← 一般式，仍含除法
```

而当 **`ε_c == ε`**（此时 `B == E`，`B/E` 约掉）时，它塌缩成单个平方根倒数：

```
s_active   = Δ_cap · rsqrt( q_c + ε_c·B )      带上限：  min(s_active, cap_max·rsqrt(B))
s_inactive = rsqrt(B)
```

这就是下面的 MFO-1。约分的前提是 `ε_c == ε`，而这是**按参数组的运行时属性**，
不是全局假设——见 B.11。

## B.7 第五步 —— 饱和 / 能量告警

```
h     = (v_raw' + ε) / max(v̂_o + ε, ε)
alert = 1{ sat > τ_s  ∧  h > τ_h }
c    ← c · α · (1 - ½ · alert)
```

当一个 block 同时满足"大量元素被裁剪"与"原始能量远高于裁剪后能量"——正是梯度
尖峰的签名——告警触发，该 block 本步步长减半。

## B.8 第六步 —— 参数更新

```
inv    = rsqrt( (v̂_o + ε) + ε )
u      = g_c · inv                     其中 g_c = clip(g, -T_b', T_b')
a_g    = clamp(1 - η · wd, 0, 1)
w'     = a_g · w - η · c · u
```

`g_c = min(max(g_i, -T_b'), T_b')` 逐元素在寄存器中生成。无效位置保留旧权重。
BF16/FP16 参数写回的是舍入后的值；INE 累加器跟踪的是**舍入后**的值，否则缓存范数
会漂移。

## B.9 第七步 —— INE（增量范数引擎）

组 RMS `r_g` **从不**靠扫描权重重算。更新 kernel 在写 `w'` 的同时累加

```
S_g ← Σ_{i ∈ g} stored(w_i')²
```

`stored(·)` 施加实际存储 dtype 的舍入。归约分两级且有界：

```
第 1 级：S_partial[g, wid] = Σ_{CTA wid} (寄存器累加器)        （按组）
第 2 级：S_g      = Σ_wid S_partial[g, wid]
        r_g      = sqrt( S_g / N_g + ε_w )
```

重校准只发生在两个点：首步，以及任何外部改动权重之后的显式 `plan.recalib()`
（ckpt 加载、EMA 交换、插值、参数组变化）。**没有周期性刷新**——这正是重点：
朴素实现里那个主导 kernel 被删掉了。

## B.10 参数组预设

| 组 | 触发条件 | 覆盖项 |
|---|---|---|
| embedding | `block_min ≥ 4096` | `c_g × 1.2`、`τ_s = 0.5`、`τ_h = 2` |
| norm | `block_min ≥ 1024` | `κ × 2`、`β_o = 0.95`、`β_r = 0.9` |
| attention | 名称匹配 | `τ_s = 0.2`、`τ_h = 1.5` |
| ffn | 名称匹配 | `block_min ≥ 2048`、`chunk_size ≥ 4096` |
| output / aux / generic | 兜底 | 默认值 |

参数组在构造时固定，没有逐步重分区。

## B.11 等价改写 —— 逐条列出，附实测误差

下面全是代数恒等式。每条都在编译期开关后面，原写法只差一个 flag。所谓"实测误差"
是 native 对 Python 参考的误差，不是口头论证。

| 开关 | 改写内容 | 恒等式依据 | 实测误差 | 速度 |
|---|---|---|---|---|
| `SNOR_SQRT_THRESHOLD` | 阈值平方域化：`T = sqrt(max(c_g²x, c_r²y, T_init²))` 取代两次 `sqrt` + 两次 `max` | `a,b,x,y ≥ 0` 时 `max(a√x, b√y) = √max(a²x, b²y)` | `max_rel = 0.000e+00`（逐位相同） | 无 |
| `SNOR_FUSED_LAMBDA` | 把 `λ = η·c·inv` 提出内层循环 | 乘法结合律：`η·c·(g_c·inv) = (η·c·inv)·g_c` | `max_rel = 1.18e-07`（舍入级） | 无 |
| `SNOR_ALERT_XMUL` | 告警判据交叉相乘：`v_raw+ε > τ_h·max(v̂_o+ε, ε)` 取代 `h > τ_h` | `b > 0` 时 `a/b > t ⇔ a > t·b`（此处 `b ≥ ε > 0`） | 10 步 `max_abs = 0.000e+00` | 无 |
| `SNOR_WD0` | `weight_decay == 0` 的组：`w' = fma(-λ, g_c, w)` 取代 `fma(-λ, g_c, a_g·w)` | `a_g = 1 - η·0 = 1` 精确成立，且 IEEE-754 下 `x·1.0f = x` 精确 | `max_abs = 0.000e+00`，10 步，fp32 + bf16，wd=0 **与** wd=0.05 | 无 |
| `SNOR_TRUST_SQ` | trust radius 平方域化：`A = max(rw2+ε_w, κ²r_g²)`，比较 `m_u ≤ ρ²A`，激活分支用 `ρ·√A·rsqrt(m_u+ε_c)` | `A ≥ 0` 时 `Δ_cap = ρ·√A`，故 `Δ_cap² = ρ²A`；非激活分支因此完全不需要 `sqrt` | 10 步 `max_abs = 0.000e+00` | 无 |
| `SNOR_INE_EXCL` | `atomicAdd` → 对 `S_partial[g, wid]` 独占 `store`，且 reduce kernel 不再清零 | `gridDim.x == W` 时每个槽位唯一写入者，且每个有效步都被覆盖 | INE 精确性与改动前二进制**逐位相同**（fp32 7.812e-03 / 2.234e-07，数字完全一致） | 无 |
| `SNOR_INE_TOUCHED` | 只归约 CTA 真正写过的组，不再无脑跑 8 组 | 未触及的组贡献恰为 `0` | 同上 | 无 |
| `SNOR_MFO2` | trust 激活判据改为 `q_c > Δ_cap²·B`，不再算 `m_u > Δ_cap²` | `m_u = q_c/B`，故 `B > 0` 时 `m_u ≤ Δ_cap² ⇔ q_c ≤ Δ_cap²·B`（`B ≥ ε > 0` 恒成立） | `max_abs = 0.000e+00`，12 组配置 + 一次强制激活（`ρ=1e-6`） | 无 |
| `SNOR_MFO1` | 把 `c` 与 `inv` 合成单个 `s = c·inv`：激活分支变成 `Δ_cap·rsqrt(q_c + ε_c·B)` 再 `min(·, cap_max·rsqrt(B))`，非激活为 `rsqrt(B)` | `Δ_cap·rsqrt(m_u+ε_c)·rsqrt(B) = Δ_cap·rsqrt(q_c+ε_c·B)` **当且仅当** `B == E` 即 `ε_c == ε`。host 按组判等写入 `hyper[20]`；不等时 kernel 回落到双 rsqrt 原路径（一般式仍含除法，无收益） | `max_abs = 0.000e+00`，12 组含 `ε_c≠ε` 回落 + 强制激活 | 无 |

**关于"速度"这一列**：URSA-0.6B 上 20 步双序 A/B，所有变体的优化器步时都落在
0.0208–0.0212 s，而运行间噪声底是 1.4–6.9%，还出现过一个 0.039 s 的热漂移离群点。
噪声大于这些改写可能产生的任何效应。**没有一条是提速。** 保留它们的理由只有
"更简单"或"更精确"，并在此明确记录，避免以后有人把它们当成优化成果。

## B.12 一条**不等价**的改写 —— 已否决

去掉 clip scale 的分支看起来很美：

```
c = min(1, Δ_cap · rsqrt(m_u + ε_c))        ← 错的
```

它并不等价。原式在 `m_u ≤ Δ_cap²` 时精确返回 `1`；而一旦 `ε_c > 0` 参与进来，
无分支式在 `m_u ≤ Δ_cap²` 的区域内也可能给出小于 1 的值，因为
`Δ_cap/√(m_u+ε_c) < 1` 与 `m_u ≤ Δ_cap²` 可以同时成立。这会恰好在 trust radius
本应"不管"的良好区域里悄悄缩小更新。已否决，且不得为了省一个分支重新引入。

## B.13 精度与数值契约

| 数据 | 精度 |
|---|---|
| 计算权重、遥测 | BF16 |
| 主权重、梯度、梯度累积、偏差修正、归约 partial、范数累加器、更新算术 | FP32 |
| `v_raw`、`update_rms`、`raw_energy` | BF16 存储，EMA 在 FP32 中累加 |
| descriptor 索引 / 指针 | INT32 / INT64 |

两条用代价换来的硬规则：

1. **凡被平方或开方的 epsilon 都必须查 BF16 下溢。** 若写 `eps1 = 1e-30`，则
   `eps1² = 1e-60` 在 BF16 下溢为 0，`rsqrt(0) = inf`，首步全 NaN——而 FP32 CPU
   测试测不出来。代码用 `eps=(None, 1e-3)` 让 epsilon 随 dtype 自适应。
2. **`inv = rsqrt(v̂ + 2ε)`，不是 `rsqrt(v̂ + ε)`。** `denom` 里已经含一个 `ε`，
   倒数平方根再加第二个。HIP kernel 在 2026-12-13 之前三处都写错了，Python 参考是
   对的。修完之后 fp32 与 bf16 的 parity 都精确等于 `0.000e+00`——这本身就是证据。

## B.14 验证对照表

| 结论 | 测试 |
|---|---|
| native == Python，单步 | `snor/tests/test_blapo_native_parity.py` |
| native == Python，12 项多步检查 | `snor/tests/audit_blapo_native.py` |
| INE 缓存 == 全量重扫 | `snor/tests/test_ine_parity.py` |
| 上面每条改写都等价 | `snor/tests/test_wd0_trustsq_20261213.py` |
| 状态可精确序列化 | `snor/tests/test_state_trust_20261213.py` |
| 变体计时 A/B | `snor/tests/ab_variants_20261213.py` |
