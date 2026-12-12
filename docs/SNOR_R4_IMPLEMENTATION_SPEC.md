# SNOR / BLAPO-R4 统一实现规格

状态：算法与执行规格已收敛；Python reference 已按本规格实现；HIP 原生 BlockState 布局与多后端 TreeReduce 仍需工程落地。不要把本文件当成性能结论。

## 1. 数学状态

每个逻辑块维护：

```text
S_b = {v_opt, v_raw, d_opt, d_raw, T_b, telemetry}
```

- `v_opt`：裁剪后梯度平方 EMA，唯一参与预条件。
- `v_raw`：原始梯度平方 EMA，只用于异常检测与阈值恢复。
- `d_opt/d_raw`：`d_t = beta*d_{t-1} + (1-beta)`，动态 Beta 下精确偏差修正。
- `T_b`：历史裁剪阈值，受速率限制、上下界约束。
- telemetry：`update_rms / raw_energy / flags`，低频诊断。

预条件只用：

```text
u_i = g_tilde_i * rsqrt(vhat_opt_b + eps)
```

不允许用 v_raw 直接归一化。

## 2. 校准流程

```text
T_base   = c_g * sqrt(vhat_opt_prev + eps)        c_g > 1
T_target = max(T_base, c_r * sqrt(vhat_raw_prev + eps), T_init)
T_t      = rate_limit(T_target, T_prev, delta_rate) clamped to [t_min, T_max]

g_tilde  = clip(g, -T_t, T_t)
q_clip   = TreeReduce(g_tilde^2)/K
q_raw    = TreeReduce(g^2)/K
s_b      = mean(|g| > T_t)
h_b      = (v_raw + eps)/(v_opt + eps)
A_b      = 1(s_b > tau_s) * 1(h_b > tau_h)          # diagnostic / cap damping
```

阈值恢复必须限速，不能让异常梯度一次性获得通行权限。

## 3. 参数组

静态分层，按参数类别而非每个张量：

```text
embedding / attention / output / ffn / norm / aux / generic
```

组级配置：

```text
C_g = {c_g, kappa, beta_o, beta_r, rho, T_init, delta_rate, tau_s, tau_h}
```

`build_blapo_groups()` 已实现静态分组；运行中不做动态重分块。

## 4. GPU 状态布局（v3：精度调优）

v3 在 v2 的削减布局上按精度清单调整存储精度（算法与 v2 一致）：

| 数据 | 精度 | 说明 |
|---|---|---|
| v_opt | FP32 | 直接决定更新尺度，不改 |
| v_raw | BF16 存储 | EMA 先 FP32 累加（`fmaf`）再转 BF16；读取 `float()` 转回；只用于 h 监测 |
| T | FP32 | 速率限制阈值 |
| d_opt/d_raw (group) | FP32 | 偏差修正，训练早期敏感，不改 |
| coef | FP32 | 更新方向 |
| update_rms/raw_energy | BF16 | 低频诊断 buffer，不参与训练决策 |
| descriptor 指针 | INT64 | GPU 地址 |
| descriptor 索引 | INT32 | n/dtype/k/nblocks/block_off/gid/elem_off，与指针数组分离 |
| reduction partial / RMS / 参数更新算术 | FP32 | 不物化临时张量，寄存器内 FMA |

**执行要求（已落地）**：v_raw 的 EMA 必须 FP32 计算后再转 BF16 存储，绝不用 BF16 做 EMA 算术；clipped grad / preconditioned update / update delta / decay 中间结果全部寄存器计算，不物化；更新 `theta_new = fmaf(a, theta_old, -eta*c*u)`。

**int32 溢出修复（满宽实测触发）**：初版把全局元素前缀 `elem_off/total_elem` 放进 int32 索引，满宽 `total_elem=3.49e9` 超 int32 上限，构造 descriptor 时 `RuntimeError: value cannot be converted to type int32 without overflow`。改为 group RMS 按 block 遍历（复用 `block_off≈1.46e6`，int32 安全），彻底删除 elem_off/total_elem；索引数组固定 stride6 = {n,dtype,k,nblocks,block_off,gid}，全部 int32 安全。这同时消除了 grid-stride 暴力扫描 34.9 亿元素的低效路径。

**ISA 防欺骗审计（llvm-objdump gfx1100 -O3 实编译）**：`blapo_update` kernel metadata `amdhsa_private_segment_fixed_size=0` / `amdhsa_enable_private_segment=0`（无 spill，临时量全在 27 个 vgpr 内）、`amdhsa_wavefront_size32=1`（Wave32）、`v_fma_f32` 9 条（fmaf 未被拆成 mul+add）、`buffer_store/load=0`、`ds_write/read=0`（无临时量写显存/LDS）。`amdhsa_group_segment_fixed_size=2064` = 2×256×4 是两个 block-reduce 的 shared 数组，非临时物化。结论：编译器未物化临时张量，FMA 流水线真实存在。

## 4b. GPU 状态布局（v2：按修订方案削减，v3 的前身）

保留双统计数学信息，但只把「必须逐 block 逐 step 常驻」的量放进 Block State：

```cpp
// Per-block state, AoSoA (三个独立连续数组, wavefront 顺序读同字段)
struct BlockState3 {
    float* v_opt;   // [nblocks]
    float* v_raw;   // [nblocks]
    float* T;       // [nblocks] 速率限制阈值; 有历史依赖, 暂不删
};
// Group-shared state (同组 block 的 beta 相同 -> d 完全相同, 下沉无损)
struct GroupState {
    float d_opt[G];  // d_t = beta*d_{t-1} + (1-beta)
    float d_raw[G];
};
// Telemetry 不是优化器状态: 仅低频监控步写入独立诊断 buffer
//   update_rms / raw_energy / flags 移出常驻 state
static_assert(sizeof(float) * 3 == 12);  // 12 B/block (原 32 B)
```

削减依据：
- `d_opt/d_raw`：同一 group 内所有 block 的 beta 一致，标量递推值完全相同，下沉到 group 无损、无近似。
- `update_rms/raw_energy/flags`：诊断量，不参与 update 的 state 依赖；改为低频诊断 buffer（监控步写），不每 step 常驻更新。
- `T` 暂保留：速率限制 `±delta_rate` 使其有跨步历史依赖；无状态阈值会改变阈值恢复语义，列为下一步实验（若通过再把 BlockState 降为 `{v_opt,v_raw}` 8 B/block）。

内存核实（满宽 3.490B, `NextGenDualStrand`, 4722 参数）：
- `total_blocks = 1,459,423`。8-float AoS = 46.7 MB；3-float AoSoA = 17.5 MB；2-float = 11.7 MB。
- 状态数组本身只省 ~29 MB。此前 0.29GB 峰值差主要来自 Python reference 的临时全参数 fp32 副本与 allocator 保留，不是状态数组；原生 kernel 直接消除这些临时张量。
- 布局对照：AoSoA（优先）vs AoS 需按实际 global load/store 与 kernel 时间实测，不凭结构体大小决定。

**launch 开销实测（挑刺2，llvm 汇编后补测）**：6-kernel BLAPO step 的纯 launch 开销 `batched_per_step_us=11.4µs`（训练真实形态，同 stream 排队）、`synced_median_us=50.2µs`（每次排空，非训练形态）。相对 BLAPO step ~1.65s 占 0.0007%。10 万步 launch 总开销 ~1.14s，而优化器计算 ~16.5 万秒。**结论：launch 不是瓶颈，HIP Graph 的指针稳定性改造（`zero_grad(set_to_none=True)` 换 grad 指针 + 独立 stream 捕获）收益可忽略，不做。** 用实测数字决策，不凭推理。

## 5. Cold-Start-Free Runtime（三阶段）

按用户冷启动消除方案落地前四项（不动数学、不改训练轨迹）：

- **Stage A 一次性（构造期 eager）**：`BLAPO.__init__` 内 `_eager_init_native()` 立即建 `NativeBlapoPlan` + 加载 DLL + `warmup_native()`。descriptor/state/分组/grid 全预建，第一个 step 内零分配零构建。`SNOR_R4_NATIVE=0` 在 step 内仍可强制回 Python reference（parity/ablation 开关保留）。
- **Stage B Memory Arena**：把 11 次 `torch.zeros` 合并为 2 次连续 arena（fp32: v_opt/T/coef/d/hyper/rsum/rcount/rgroup，256 元素对齐；bf16: v_raw/diag），用 offset 切片，state 批量零初始化，训练中禁止扩容。
- **Kernel Binary Cache 校验**：DLL 导出 `snor_blapo_version()` = version*1e6 + ABI hash，Python 每次加载校验 kernel version(3)/ABI(20261212)，不匹配直接拒绝，杜绝复用不兼容二进制。gfx1100 HSACO 已预编译在 DLL。
- **Stage C 独立 Warmup**：`warmup_native()` 用隔离 dummy buffer 跑一遍 6-kernel pipeline 后丢弃，预热 GPU 时钟/驱动模块/指令数据缓存，不碰真实 state/权重，模块级 `_WARMED` 幂等。
- **实测（8×1024² 小形，同进程）**：T1 首步 853ms(lazy) → 702ms(eager+arena) → **150ms(warmup)**，降 82%；初始化成本透明挪到构造期（`init≈560-705ms`），符合 `T_total(N)=T_startup+T_warmup+N·T_steady` 口径，未隐藏成本。稳态 Tsteady 1.6ms 不变。
- **稳态不退化双序 A/B**：`ab_blapo_coldstart_20261212.log`，order1 native 3.286/BLAPO 1.670（-49.18%），order2 native 3.698/BLAPO 1.682（-54.52%），仍 `BLAPO_FASTER`。（基线有轻微并发干扰偏高，但结论方向不变。）

## 6. 全面审计（12 项全过，`snor/tests/audit_blapo_native.py`）

binary version 校验 / eager plan / int32 索引范围(max_idx=2048) / 无 elem 前缀溢出 / **5 步训练轨迹 parity(max_abs 2.38e-07)** / **NaN finite gate(参数与 state 均保持有限)** / **grad=None 不崩(用 zero_grad_buf 代替把权重当梯度)** / lr 刷新 / bf16 参数 parity / warmup 幂等 / arena 指针跨步稳定。`outputs/audit_blapo.log` 末尾 `ALL_AUDIT_CHECKS_OK`。

审计中发现并修复的真实隐患：
1. **`SNOR_R4_NATIVE=0` 在 eager init 后失效**：step 只看 `_native_plan is not None`，无视 env；已在 step 条件加回 `_env_flag("SNOR_R4_NATIVE", True)`，parity/ablation 开关恢复。
2. **grad=None 用权重指针冒充梯度**：会让 kernel 把 `g=w` 算进更新；改为指向 fp32 零 buffer，kernel 读 g=0 不产生错误方向。
3. **审计脚本自身状态污染**：`trajectory(False)` 留 env=0 导致后续 optimizer 无 plan；测试脚本已修（非产品 bug）。

可优化点（未完成，诚实标注）：无状态阈值（BlockState 降 2-float 8B）、AoSoA vs AoS 实测对照、Wave32/LDS 分层归约（当前 256-thread `__syncthreads` block reduce）、HIP Graph 预捕获（launch 占比 0.0007% 收益可忽略，暂不做）、跨进程持久化 graph（受指针生命周期约束，不能直接假设可行）。

- GPU resident，禁止放系统内存。
- 同一 Wave 多 lane 共享同一逻辑块时，lane0 读取状态并 wave broadcast。
- 不承诺永久 L2 驻留；只优化连续布局与自然局部性。
- 不使用 `float5` 这种无对齐保证的类型。

## 5. Kernel 划分与归约

三层概念严格分离：

```text
logical block  -> optimizer statistic granularity
CTA tile       -> one kernel work chunk
worker pool    -> static grid-stride assignment
```

大逻辑块允许多 CTA 分阶段归约，禁止单 CTA 强吞：

```text
Thread: 多累加器 FP32，fmaf(x,x,acc)
Wave:   wave reduce / shuffle（gfx1100 优先 Wave32，按 wave mode 选择）
CTA:    LDS + barrier，每 wave 一个 partial
Multi-CTA: global partial sum + second-stage reduce
```

归约后端保留三个实现，用 ISA/profiler 选择：

1. HIP 原生 wave reduction
2. AMDGCN shuffle / `ds_bpermute` 专用后端
3. LDS 分层归约

不得仅凭源码写了 `ds_bpermute` 就宣称更快。必须检查 VGPR/SGPR spill、LDS、barrier、occupancy 和实际 kernel 时间。

## 6. 更新与遥测融合

最终更新：

```text
w_new = a_g * w_old - lr * c_b * u
a_g   = 1 - lr * wd     （默认）
```

显式 `exp_weight_decay=True` 时才使用 `exp(-lr*wd)`。

`R_update` 必须在更新 kernel 内用寄存器中的 `old_w/new_w` 顺手累计：

```text
delta = new_w - old_w
A_b = sum(delta^2)
B_b = sum(old_w^2)
R_update = sqrt(A_b / (B_b + eps))
```

不物化完整 Delta Tensor。多 CTA 块必须二次归约 partial，不能局部 RMS 冒充整块 RMS。

## 7. finite / skip-update

设备端全局有效标志 `F_t`：

- 任意块非有限 => `F_t=0`
- `F_t=0` 时参数、v/d/T、applied-step 全部不变
- CPU 只低频读取诊断，不参与每步门控决策

不能“发现 NaN 后继续更新，事后再读 flag”。

## 8. DDP / FSDP

默认方案 A：

```text
G_t = mean_rank(G_t^r)
BLAPOUpdate(G_t)
```

方案 B（各 rank 先 robust clip 再 all-reduce）是独立鲁棒聚合模式，改变算法。

finite flag 必须跨 rank 全局 OR。FSDP 分片下逻辑块边界必须显式定义，不能不同 rank 各算无关块。

## 9. Graph 捕获约束

第一阶段只捕获 SNOR optimizer：

- persistent grad buffers（zero_grad set_to_none=False）
- 设备缓冲区保存 lr/wd/T/control
- 捕获路径禁止 `.item()` / `.cpu()` / CPU 条件分支
- capture 失败必须 fallback 到普通 step

第二阶段再尝试训练 step graph；ROCm 算子兼容性逐项验证，不假设全可捕获。

## 10. 当前实现状态

- Python reference：已按双统计、历史阈值、组配置、融合 telemetry 实现。
- HIP native：已有 grouped Adafactor kernels；BLAPO 的 BlockState32、dual-stat tree reduce、fused R_update kernel 尚未写成原生 kernel。
- A/B：当前 Python reference 满宽 8 步为 6.468s/step，原生 Adafactor 3.232s/step，慢 100.1%；峰值 13.99GB vs 18.41GB。该数字明确表明：Python reference 不能作为正式训练优化器。
- 正式训练当前只能使用 native Adafactor + selective checkpoint；BLAPO 仍是实验路径。
