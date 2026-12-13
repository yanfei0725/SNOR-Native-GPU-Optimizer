# SNOR / BLAPO / INE 共享数值契约（source of truth）

> 生成日期 2026-12-12。本文件从**实际源码**提取，不是从文档回忆。
> 来源：`snor/r4_blapo.py`（Python 参考）、`snor/blapo_native.py`（native plan）、
> `snor/native/blapo_ffi.cpp`（HIP kernel）、`snor/tests/test_*_parity.py`（容差）。
> 规则：任何后端（HIP / CUDA / Python）改动都不得改变本文件的公式定义；
> 要改公式必须先改本文件并给出双序 A/B 证据。

## 1. 符号与默认值

| 符号 | 默认 | 含义 |
|---|---|---|
| lr | 1e-3 | 学习率 |
| beta | 0.95 | β_o0 = β_r0 = beta |
| eps / eps_w / eps_c / d_safe | 1e-8 | 数值下限 |
| wd | 0 | 权重衰减 |
| rho | 1 | trust radius 系数 |
| cap_max | 1 | clip scale 上限 |
| block_min | 1024 | block 最小元素数 |
| block_ratio | 1 | 2D block  harmonic 比例 |
| chunk_size | 4096 | ffn 组 chunk |
| c_g / c_r | 1.2 / 1.0 | 阈值系数 |
| delta_rate | 0.05 | 阈值变化速率上限 |
| threshold_max | 1e3 | T 上限 |
| t_min | 1e-8 | T 下限 |
| kappa | 0.05 | delta_cap floor |
| beta_min / beta_max | 1e-4 / 0.9999 | 动态 β clamp |
| tau_s / tau_h | 0.2 / 1.5 | saturation / h 告警阈值 |
| alpha | 1 | native 分支系数 |

衰减因子：`a_g = exp(-lr*wd)`（exp_weight_decay）否则 `1-lr*wd`，并 `clamp(a_g,0,1)`。

Group RMS：`r_g = sqrt(mean_{i in g}(w_i^2) + eps_w)`。
Block 尺寸：2D `k = max(block_min, ceil(ratio*(m*r)/(m+r)))`；1D `k = max(block_min, n)`；`nblocks=ceil(n/k)`。

## 2. BLAPO 单步更新（Python 参考，r4_blapo.py L316-460）

1. 旧 d 门控阈值：
   `vhat_o = v_opt / max(d_opt, d_safe)`, `vhat_r = v_raw / max(d_raw, d_safe)`
   `T_init = max(t_min, kappa*r_g)`
   `T_base = c_g*sqrt(vhat_o + eps)`
   `T_target = min(threshold_max, max(T_base, c_r*sqrt(vhat_r+eps), T_init))`
   rate-limit：`T = T_target>T_prev ? min(T_target, T_prev*(1+delta_rate)) : max(T_target, T_prev*(1-delta_rate))`，再 `clamp(T,t_min,threshold_max)`。

2. per-block 统计（FP32 tree reduction，按 `valid = isfinite(g) & isfinite(w)` 门控）：
   `g_c = clamp(g, -T[idx], T[idx])`
   `q_clip = mean(g_c^2)`, `q_raw = mean(g^2)`, `rw2 = mean(w^2)`, `sat = mean(|g|>T)`。

3. 动态 β（adaptive_beta；native 当前不启用该候选）：
   `rb = |ln(max(q_clip,eps)/max(v_opt,eps))|`
   `beta_o = clamp((beta_o0-beta_min)*exp(-2*rb)+beta_min, beta_min, beta_max)`，β_r 同式。

4. 状态更新（顺序不可变，全部 valid 门控）：
   `v_opt <- beta_o*v_opt + (1-beta_o)*q_clip`
   `v_raw <- beta_r*v_raw + (1-beta_r)*q_raw`   （**存储 dtype：Python fp32 / native bf16**）
   `d_opt <- beta_o*d_opt + (1-beta_o)`
   `d_raw <- beta_r*d_raw + (1-beta_r)`

5. clip scale：
   `vhat = v_opt / max(d_opt_new, d_safe)`, `denom = vhat + eps`
   `m_u = q_clip/(denom+eps_c)`, `rw = sqrt(rw2+eps_w)`
   `delta_cap = rho*max(rw, kappa*r_g)`
   `c = where(m_u <= delta_cap^2, 1, delta_cap*rsqrt(m_u+eps_c))`，clamp 上限 cap_max
   `use_trust_ratio=True` 时强制 `c = clamp(delta_cap*rsqrt(m_u+eps_c), max=cap_max)`
   （**2026-12-13 更新**：HIP native 不再静默忽略——`_eager_init_native` 检测到任一参数组
   `use_trust_ratio=True` 即 `raise RuntimeError`，要求 `SNOR_R4_NATIVE=0` 或显式关闭该组。
   CUDA v2 后端已真正实现该分支。**禁止再出现"静默忽略"**。）
   `h=(v_raw+eps)/(v_opt+eps)`, `alert = 1{sat>tau_s and h>tau_h}`
   `c *= alpha*(1-0.5*alert)`

6. 权重更新：
   `inv = rsqrt(denom+eps)`, `u = g_c*inv[idx]`
   （**2026-12-13 修正**：HIP kernel 原写 `rsqrtf(denom)`，即 `1/√(v̂+ε)`，与本节 `1/√(v̂+2ε)`
   不一致（`denom` 本身已含一次 `eps`）。已统一为 `rsqrtf(fmaxf(denom + eps, 0.0f))`，
   与本文件一致；修后 fp32/bf16 parity 均为 `max_abs=0.000e+00`。CUDA v2 同步按此式。）
   `smooth_bound` 候选：`u /= sqrt(1+(u/(smooth_k*sqrt(m_u)+eps))^2)`
   `w_new = a_g*w - lr*c[idx]*u`；invalid 位置保留旧 w。

候选（Python-only，打开即禁用 native，无 parity 保证）：`relative_eps`、`hybrid_rank1`、`beta_schedule`、`lion_branches`、`smooth_bound`、`exp_weight_decay`。

参数组语义（`build_blapo_groups`，构造时固定，无逐步重分区）：embedding(block_min>=4096, c_g*1.2, tau_s=.5, tau_h=2)、norm(block_min>=1024, kappa*2, beta_o=.95, beta_r=.9)、attention(tau_s=.2, tau_h=1.5)、ffn(block_min>=2048, chunk_size>=4096)、output / aux / generic。

## 3. INE（Incremental Norm Engine）

真实实现：`blapo_ffi.cpp` L770-1135 + `blapo_native.recalib`。

* 初始化：`S_g <- sum_{i in g} w_i^2`（一次全扫描 `blapo_rg_reset` + tile + final，或 tiled 变体），`r_g <- sqrt(S_g/N_g + eps_w)`。
* 每步：读上一步缓存 `r_g` 做 trust bound；写回 `w_{t+1}` 时，CTA 内寄存器累加 `tacc[g] += stored(w_{t+1})^2`（**stored 指施加实际存储 dtype 的舍入，否则漂移**）；level-1 每 CTA block-sum 后 `atomicAdd(S_partial[g*W+wid], ...)`, W=worker 数<=512；level-2 `blapo_ine_reduce` 求和得 `S_group[g]`、`rgroup[g]=sqrt(S_g/N_g+eps_w)`，并清零 `S_partial`。
* finite-skip：per-block 跳过时 `nw=wv`，partial 仍为 `stored(w)^2`，缓存一致；global gate 开启时 reduce/update 直接 return，保留缓存。
* 重校准仅两个触发点：首步 `_ine_ready=False` 自动 `recalib()`；外部修改权重（ckpt load / EMA swap / 插值 / 参数组变化）显式 `plan.recalib(ext)`。**无周期性刷新。**

## 4. 状态布局（native plan）

FP32 arena（单连续 tensor，256 元素对齐，切片视图):
`v_opt[NB]`, `T[NB]`, `coef[2NB](c,inv)`, `d_opt[G]`, `d_raw[G]`, `d_opt_next[G]`, `d_raw_next[G]`, `hyper[G*24]`, `rsum[G]`, `rcount[G]`, `rgroup[G]`, `S_group[G]`, `S_partial[G*W]`.
BF16 arena: `v_raw[NB]`, `diag[2NB]`（diag_on 时；`diag[b]=update_rms`, `diag[NB+b]=raw_energy`；否则 diag 别名 v_raw）。
其他 device 张量：`ptrs_t int64[NB*6]`, `idxs_t int32[count*6]`, `gfirst_t/group_cta_t/counter_t int32[G]`, `tile_desc_t int32[tiles*4]`, `_zero_grad_buf fp32[max_n]`, `floats_t fp32[1]`（unused）。

**状态序列化（2026-12-13 补齐）**：`BLAPO.state_dict()` 现覆写为在原结果上追加 `"_native"` 键，内容由 `NativeBlapoPlan.native_state_dict()` 生成——`v_opt / bf16_arena / T / coef / d_opt / d_raw / d_opt_next / d_raw_next / S_group / rcount / rgroup / S_partial / hyper / diag_on / applied_steps` 全部拷到 CPU。`load_state_dict()` 弹出该键交给 `load_native_state()`，**先校验块签名 `(n,k,gid)` 三元组列表、`diag_on` 与逐张量 shape，任何不符直接 raise**（不做静默部分恢复）。双缓冲 `d_opt_next/d_raw_next` 必须一并序列化——它们每步交换，漏存则恢复后首次 step 会把零值换进 `d_opt`。验收：`snor/tests/test_state_trust_20261213.py` 的 T2，5 步 round-trip 轨迹 `max_abs=0.00e+00`，状态张量逐位一致。

## 5. dispatch 与 launch（HIP 现状）

后端 `backends.py`：`hip -> native_adafactor._get_ext`（cpp_extension）；`cuda -> NotImplementedError`。BLAPO 不走 registry，`blapo_native._get_ext()` 用 ctypes 加载 `SNOR_BLAPO_DLL` 或 `snor/native/blapo_ffi.dll`，DLL 版本 `5*1e6+20261214`。
开关：`SNOR_R4_NATIVE` 默认开 + DLL 存在 + 无 exotic 标志 -> eager plan；`SNOR_INE` 默认开 & `ext.has_ine` -> INE；`SNOR_R4_PATH=auto/small/large`，small 由 `workload.small_workload` 判定（total_params<=1.2e9 & blocks<=6e5 & block_max<=4096 & tensors>=1）且 k<=4096；`SNOR_S_LOWLDS` 默认开；`SNOR_TILED_INIT` 默认开；`SNOR_TILE_SIZE=65536`；`SNOR_GLOBAL_FINITE` 默认关；`BLAPO_WORKERS=512`；`BLAPO_DIAG=0`；`BLAPO_PROFILE=0`。
launch：`blapo_grid(work)=min(workers|512, work)>=1`；绝大多数 256 线程/CTA。`rg_reset/rg_final/group_d/gf_reset <<<1,64/1>>>`；`rg_tile/s_group_rms/gf_scan <<<grid(count),256>>>`；`block_stats/update/update_ine/s_fused(_ine)/s_fused_ine <<<grid(total_blocks),256>>>`；`rg_tiled <<<grid(tiles),256>>>`；`ine_reduce <<<G,256>>>`。block-sum 用 smem[256] 从 s=128 二叉归约。

## 6. 正确性容差（现有测试契约）

* `test_blapo_native_parity.py`: `torch.allclose(rtol=1e-4, atol=1e-6 bf16 / 1e-7 fp32)`；另报 max_abs/max_rel（clamp_min 1e-6）。dtype fp32+bf16，shape (1024,)/(64,512)/(256,128)，单步 seed 7/11。
* `test_ine_parity.py`: 对全权重重扫 `max_rel<1e-5`（20 步，fp32/bf16/fp16）；NaN-skip / grad=None / recalib 均 `rel_drift<1e-5`，并校验被污染 block 跳过、健康 block 继续、缓存有限。
* `test_global_finite_gate.py`: `torch.equal` 逐字节一致（w/S/rg/dopt/draw），无 rtol/atol；ON=全局跳过，OFF=per-block。DDP hook 仅验证 callable。
* `test_r4_blapo.py`: 功能性 smoke，无容差。

## 7. 不可臆造的未实现项

CUDA kernel 源码已实现（v2 正确性重写），但**从未编译、从未运行**——本机无 nvcc/NV GPU，`load_backend` 在 NV 环境外仍抛错。
`use_trust_ratio`：Python 有分支；**HIP native 现已显式拒绝**（`raise RuntimeError`，不再静默忽略）；CUDA v2 已真正实现。
DDP/FSDP 全集成仅 design_only；global finite 的 DDP hook 测试未验证真实跳过语义。
dynamic grid/worker 调优、tile-native、RDNA3 ISA 调优均 deferred。
`build_snor_native.py`/`_win.py` 编译的是 `snor_adafactor_native`（来自 `snor_adafactor_kernels.cu`），不是 BLAPO；BLAPO DLL 由 `build_blapo_ffi_win.bat` 用 hipcc `--offload-arch=gfx1100` 直接构建。

## 8. 等价重排（编译期开关，不改变公式定义）

两项代数等价改写，默认开启，实测**无性能收益**，保留原因仅为代码简化与阈值零误差：

| 开关 | 默认 | 改写内容 | 实测误差 | 实测速度 |
|---|---|---|---|---|
| `SNOR_FUSED_LAMBDA` | 1 | `u = g_c·inv` 后再 `w -= lr·c·u` 合并为循环外 `step_scale = lr·c·inv`，循环内 `fmaf(-step_scale, gc, wv·ag)` | max_rel **1.18e-07**（舍入级） | 无收益 |
| `SNOR_SQRT_THRESHOLD` | 1 | 阈值比较 `T = max(c_g·√v̂_o, c_r·√v̂_r, T_init)` 搬到平方域 `T² = max(c_g²·v̂_o, c_r²·v̂_r, T_init²)`，省三次 `sqrtf` | max_rel **0.000e+00**（逐位相同） | 无收益 |

A/B 口径：同一 DLL 构建、同 shape `(1024,)/(64,512)/(256,128)`、同 seed、20 步中位。
old `0.02114 s`（噪声 0.523%）vs new `0.02118 s`（噪声 1.439%），差 **+0.19%，低于噪声**。
数据：`data/ab_p0p1_dll_20261213_{old,new}.json`；脚本：`snor/tests/ab_p0p1_dll_20261213.py`。
**不得把这两项当作优化成果宣称。**

## 9. SRUA 精度语义（2026-12-13，默认开）

`SNOR_PRECISION_MODE=selective_master`（默认）：对注册的小标量 gate
（`DEFAULT_SUFFIXES` 匹配且 `numel<=4`）改最终写回精度，SNOR 公式本体不变：
`z = FP32(w) + r - Δ; w_new = BF16(z); r_new = z - FP32(w_new)`。
有效参数 `w_eff = FP32(w)+r`，前向仍读 BF16。`r` 进 `state_dict()["_srua"]`，
带 version/name/shape 校验。`SNOR_PRECISION_MODE=native` 回滚为 BF16 直写、不分配 residual。
native plan 在构建时排除注册 gate，kernel 不碰；`_srua_step()` 在 native/Python 两路径
统一调用一次（Python 参考主循环跳过注册参数避免重复更新）。
注意阈值冷启动：`T` 从 `t_min=1e-8` 经 `delta_rate=0.05` 爬到稳态约需 300 步，
前 100 步 gate 不动是阈值爬升而非舍入，测试必须预热（见 `docs/SRUA_PRECISION.md` T7）。
口径：不宣称性能加速（微基准噪声 47–61% >> 臂间差）；真实开销须端到端测。

## 10. R1 事务性状态完整性（2026-12-13）

**规则（唯一）**：每步先算一次全局 finite 判定 `F_t`，再决定 Commit 或 Abort。
Commit <=> 所有参与张量（梯度、权重、SRUA residual）均有限。Abort 时**所有**可变状态
逐位不变：权重、`v_opt/v_raw/d_opt/d_raw/T/coef`、INE `S_group/rgroup/S_partial`、
SRUA 权重+残差、双缓冲 `d_opt_next/d_raw_next`、计数器。禁止半提交。

改动：
- `BLAPO.step()` 在任何写回之前调用 `_transaction_gate()` 得到唯一判定；
  SRUA `_srua_step()` 从 step 顶部移到判定之后，`apply_delta(commit=...)` 增加守护，
  非有限 delta 或 `commit=False` 时权重与残差都不动。
- 计数器统一到 `Ledger`(`applied_steps/n_skipped/aborted_steps`)，随 checkpoint 保存
  (`_txn_ledger`)，Abort 不推进 `applied_steps`。
- 双缓冲交换变成显式事务操作：native 关闭全局门时由 kernel 侧拷贝 d->d_next
  保证交换是 no-op；`NativeBlapoPlan.step(commit=False)` 提供 host 侧 no-op 交换。
- CUDA `blapo_cuda_ine_final` 增加 `skip` 参数：global gate 命中时直接返回，
  否则会把陈旧/零 partial 归约进 `S_group/rgroup`，破坏 INE 的原子性（HIP 早有此守卫）。
- 新增 `snor/transaction.py`：A 原生/B 分块/C 融合三种 finite scan 实现，输出同一判定。

开关：`SNOR_GLOBAL_FINITE=1` 启用全局事务门（host 侧对全部张量扫描一次）；
默认 `0` 时保留 per-block sentinel 语义，扫描路径被短路（无额外开销）。
`SNOR_TXN_SCAN={A,B,C}` 选择扫描方案；`SNOR_TXN_SCAN_AUDIT=1` 可在门关闭时仍做只读审计。

验证：`snor/tests/test_r1_r2_cpu.py` —— 仅 CPU，无 GPU/DLL。NaN 注入后
权重/状态/计数器逐位一致；A/B/C 判定一致；SRUA 无半提交。

**未验证**：GPU 上 A/B/C 的真实延迟、CUDA kernel 改动编译（本机无 nvcc/NV GPU）。
不宣称任何性能收益。

## 11. R2 跨后端逻辑地址审计（2026-12-13）

新增 `snor/address.py` 作为 HIP/CUDA 共用逻辑地址模型，单一真源 `logical_blocks()`。
HIP 前缀视图 `block_off` 与 CUDA `boff` 必须解析到**同一个块内偏移**；
`assert_backends_agree()` 强制两端一致。覆盖：双/多 Block、尾部 Block
（tail length + guard padding）、block offset、descriptor stride（HIP X stride 6 /
CUDA ptrs-per-block 9）、保护区（guard 元素不得读写）、int32 溢出防护。

修复的真实 bug 类别（记录以防回归）：
- CUDA v1 用全局块号 `b*k` 当元素偏移 -> 第二个参数起全部越界；
  现用块内偏移 `boff[b]=j*k`（`blapo_cuda.cu` v2 已修，本模型将其固化为契约）。
- `audit()` 原用逐元素 set 做覆盖校验，对 2.2 亿参数张量是 O(n) 内存；
  改成区间合并 O(块数)。测试 `test_r2_audit_is_o_blocks`。

验证：CPU `test_r1_r2_cpu.py` 的 R2 部分；`snor/tests/bench_finite_scan_cpu.py`
给出 A/B/C 的 CPU 逻辑成本（非 GPU 延迟）。不宣称 GPU 性能。

## 12. Lyapunov 下降半空间保护（2026-12-13）

BLAPO 梯度步 `v = -lr·c·inv·gc`，其中 `gc=clip(g,±T)` 逐元素保号，
故 `⟨gc,g⟩ = Σ|gc_i||g_i| ≥ 0` 是恒等式，**不需内积归约**。
因此 `⟨v,g⟩ ≤ 0 ⟺ lr·c ≥ 0`（`inv>0` 由 R1 finite gate 保证）。
`lr·c<0` 只来自负 `branch_alpha` 或负 `lr`，二者会把更新翻成上升。

保护：把块级标量投影到非负——`c ← |c|`、`lr ← |lr|`。
用 `abs` 而非 clamp-to-0，**保留步长幅度**，同时杜绝"学反"与"原地打转"。

零开销：每 block 循环外一次标量 `fabsf`（HIP/CUDA）或 `c.abs()`/`abs(lr)`
（Python）；无第二遍梯度扫描、无归约、无全尺寸张量、无 per-element 运算。
默认（`lr>0, alpha>=0`）逐位等价旧 BLAPO。

落点：`snor/r4_blapo.py`（Python 参考）、`snor/native/blapo_ffi.cpp`
（HIP 三处 stat kernel + 四处 step_scale + 非 fused 路径）、
`snor/native/blapo_cuda.cu`（CUDA step_scale + c）。
详见 `docs/LYAPUNOV_GUARD.md`。

验证：`snor/tests/test_lyapunov_cpu.py` 6 项全过（`ALL_LYAPUNOV_CPU_OK`）：
保号恒等式、无保护的上升复现、对抗输入下 `⟨v,g⟩≤0`、默认逐位等价、
O(1) 无分配、真实 `alpha=-1.5` 下严格下降。
未验证：GPU ISA 指令数（本机无编译器/显卡），不宣称性能收益。

## 13. BLAPO-CX QAP no-op 修复（2026-12-13）

**旧 QAP 作废**：`D*=D+λ(q_c−D)` 在 Trust 激活分支被约成恒等——
`c·inv = Δ/√(q_c+eps_c·D)`，denom 只在 `eps_c·D≈1e-8` 残留，低于
float32 ULP(1.19e-7)；MFO-1（`_s_raw=Δ·rsqrt(q_c+eps_c·B)`）精确 0。
默认限幅分支（dcap≈0.02, m_u≈1）同样几乎无效。native 实测 lmax 0 vs 0.25
逐位零差异。提交的 `blapo_ffi.dll` 是脏产物（219136B，与源码重编的
220160B 差 1.46e-6）；源码干净。

**修复**：λ 改作用在最终 inv 上的有界增益，D/c/EMA 全保持旧 BLAPO 原值：

```
q_step = q_c + λ(D − q_c)        # λ = min(λ_max, r_t·q_c/(q_c+D+eps)) 不变
gain   = sqrt(q_c / q_step)       # λ≤0.25 -> gain∈[0.894,1.155]
inv'   = inv · gain
```

只有作用在 inv 上，限幅分支（c=1, step=inv·gc）与激活分支（step=c·inv·gc）
才同时生效；作用在 c（经 m_u）在激活分支全 0，已证伪。
λ=0/ramp=0 → gain==1 精确 → 热启动逐位等价；EMA 仍用原 q_c。

落点：`snor/r4_blapo.py`（`cx_step_gain`/inv 乘 gain；`cx_preconditioner`
标 DEPRECATED 仅兼容）、`snor/native/blapo_ffi.cpp`（`b_cx_gain`，三处 stat
kernel 的 `_mfo_inv *= cx_gain`）、`snor/native/blapo_cuda.cu`（`cx_gain`）。
详见 `docs/BLAPO_CX_FIX.md`。

验证：`snor/tests/test_cx_fix_cpu.py` 6 项全过（`ALL_CX_FIX_CPU_OK`），
真实 step 的 max|d| 从 0 变 5.364e-07，热启动第一步逐位等价。
全套 7 个 CPU 套件回归通过。
未验证：GPU kernel 未编译（无编译器/显卡）；仓库 DLL 仍是旧二进制，
**必须重编替换**才能让 native 生效。gain 有界 ±11%，不宣称质量/收敛收益。

## 14. SVO-X 可行性契约与 CX gain 钳制（2026-12-13）

**CX gain 修正**：`gain=sqrt(q_c/q_step)` 在 `D≫q_c`（梯度骤降 / d_safe 主导）时
无下界，raw gain 趋于 0，等于无界缩步——不满足 "Bounded CX Gain"。现显式钳制：

```
gain = clamp(sqrt(q_c/q_step), 0.8, 1.25)
```

上界 `1.1547` 由 `q_step ≥ (1−λ)q_c` 自然成立；下界 `0.8=1/(1+λ_max)` 显式给出。
`λ=0` 走 `ones_like` 分支，仍逐位为 1。落点：`r4_blapo.cx_step_gain`、
`blapo_ffi.cpp::b_cx_gain`、`blapo_cuda.cu::cx_gain`。此前文档的 `[0.894,1.155]`
只在 `q≈D` 稳态成立，作废。

**SVO-X 视图层**：新增 `snor/svo/`，复用 BLAPO 现有状态，不新增全尺寸 momentum、
不加全局梯度扫描。四道门（finite/descent/trust/invariant）均 O(nblocks)。
默认 block-local 提交；`SNOR_SVO_TXN=strict` 为诊断用全局模式，不会静默变默认。

**接线与回滚**：`BLAPO(svo_enabled=True)` 默认开启，参考路径 9 处提交走
`svo.transition.apply_transition`；`SNOR_SVO=0` 逐位恢复内联 `torch.where`，
`test_svo_cpu.py::test_10` 验证一致。Python 参考提交粒度为每参数（严于
block-local），native 为每 block。

**调优**：新增 `snor/tuning/`，离线搜索 CTA/WORKERS/TILE/LDS，目标
`min T_step s.t. parity∧spill=0∧state_invariant∧memory≤M`。缓存键为完整
workload 指纹（arch/toolkit/compiler/dtype/规模/block/ABI），非 GPU 名。

验证：`test_svo_cpu.py` 10 项（`ALL_SVO_CPU_OK`）、`test_tuning_cpu.py` 8 项
（`ALL_TUNING_CPU_OK`）。未验证：HIP/CUDA 未重编，native 为源码级；真实训练
质量与真机调优未做。详见 `docs/SVO_X.md`、`docs/R0_BASELINE_AUDIT.md`。
