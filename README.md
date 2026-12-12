# SNOR — Native GPU Optimizer Runtime

> **SNOR** is the optimizer. **BLAPO** is the formula it implements (from the SGAO-R4 document). SNOR can run either the native-Adafactor formula or the BLAPO formula through the same native GPU runtime.

[English](#english) · [中文](#中文)

---

<a name="english"></a>
## English

SNOR is a standalone, portable native GPU optimizer runtime. It is **not** an internal component of Sαkiko — it depends only on PyTorch plus a compiled HIP/CUDA backend and can be imported by any PyTorch training script. The whole project is <1 MB including prebuilt kernels.

### Names (important)

| Term | Meaning |
|---|---|
| **SNOR** | The optimizer / runtime name. Short for *Native GPU Optimizer Runtime*. |
| **BLAPO** | The **formula** name (Block-Local Adaptive Preconditioned Optimizer), from the user's `SGAO-R4: Block-Local Online Trust...` document. Implemented as class `BLAPO` in `snor/r4_blapo.py`. |
| SNORAdafactor | SNOR running the standard `torch.optim.Adafactor` formula with device-resident scalars (no per-parameter GPU→CPU sync). |

Do **not** call it "SNOR-BLAPO" as a separate product name. The correct phrasing: *"SNOR with the BLAPO formula"* or *"SNOR (BLAPO path)"*.

### What is measured (full-width real model)

Model: `NextGenDualStrand` full width, **3,490,451,583 params**, shape `(2,16,9,16,16)`. GPU: RX 7900 XT, ROCm 7.1, Windows. Only variable = optimizer; same seed/shape/accum; interior-step median; two orders.

| Order | Native Adafactor | SNOR (BLAPO formula) | Speedup | Peak memory |
|---|---|---|---|---|
| 1 | 3.251 s/step | 1.632 s/step | **-49.8%** | 18.41 → 12.89 GB |
| 2 (clean) | 3.343 s/step | 1.741 s/step | **-47.9%** | 18.41 → 12.86 GB |

**Loss trajectory aligned**: max abs difference 0.0002 over 18 logged points — the speedup does not change training behavior.

![Step time comparison](figures/fig1_step_time.svg)
![Loss trajectory](figures/fig2_loss_trajectory.svg)
![Cold start and memory](figures/fig3_coldstart_and_memory.svg)
![Small workload](figures/fig4_small_workload.svg)
![Kernel profile](figures/fig5_kernel_profile.svg)

### WAN2.2 TI2V-5B teacher (real video backbone)

Weight: the champion lowpass-hybrid teacher `Wan5B_fastwan_m85.safetensors` (**5,000B params**, 825 tensors). Built with the exact `Wan22Model` class and TI2V-5B config used by the training stack; real forward + backward on real weights. ROCm has no Conv3d/MIOpen kernel and no flash-attn, so the test swaps in mathematically equivalent `unfold+Linear` patch embedding (verified vs Conv3d, diff ~1.5e-6) and the upstream SDPA attention fallback — optimizer is the only variable between arms.

| Order | Native Adafactor | SNOR (BLAPO formula) | Speedup | Peak memory |
|---|---|---|---|---|
| 1 | 4.605 s/step | 0.861 s/step | **-81.3%** | 21.55 → 21.82 GB |
| 2 | 2.839 s/step | 0.574 s/step | **-79.8%** | 22.10 → 22.09 GB |

24 steps, double order, same seed/shape; interior median. Both arms are deterministic across orders; losses stay finite (max abs difference between the two different formulas 0.0902 — single-step differences are not convergence evidence). At 5B full finetune the box is near its VRAM ceiling (~22 GB of 21.5 GB device memory, handled by allocator reuse).

![WAN2.2 5B teacher A/B](figures/fig10_wan22_5b_teacher.svg)

### Why it is faster

- All optimizer math runs in native HIP kernels; Python is glue only (builds static descriptors once, issues one FFI call per step).
- Dual block statistics (`v_opt` from clipped grads, `v_raw` from raw grads) computed in one pass; group-shared bias correction (lossless, beta is identical within a group).
- No temporary full-size FP32 tensors; clipped gradient, preconditioned update, update delta and decay intermediates are all computed in registers (verified by GCN ISA audit: `private_segment_fixed_size=0`, 9× `v_fma_f32`, no scratch spill).
- Reduced state layout: AoSoA `v_opt/v_raw/T` (12 B/block), group `d_opt/d_raw`, BF16 for low-sensitivity data (`v_raw`, telemetry), FP32 for the numeric core.
- Cold-start elimination: eager plan + memory arena + isolated warmup cut T1 from 853 ms to 150 ms.
- **v5 Incremental Norm Engine (INE)**: group RMS is no longer recomputed by scanning all weights each step. The update kernel accumulates `w_new^2` (after dtype rounding) while writing weights; a bounded layered reduction produces the exact `S_g` for the next step. This deletes the dominant kernel (253 ms of a 291 ms URSA step). Shared by BLAPO-S and BLAPO-L. `SNOR_INE=0` rolls back to v4. See `docs/INCREMENTAL_NORM_ENGINE.md`.

![INE step time (URSA + full width)](figures/fig6_ine_step_time.svg)
![URSA three arms](figures/fig7_ursa_three_arms.svg)
![Full-width regression gate](figures/fig8_fullwidth_ine_regression_gate.svg)
![v6 features measured](figures/fig9_v6_features.svg)

### Precision policy

| Data | Precision |
|---|---|
| Compute weights, diagnostics | BF16 |
| Master weights, gradients, grad accumulation, bias correction, reduction partials, norm/RMS accumulators, update arithmetic | FP32 |
| `v_raw`, `update_rms`, `raw_energy` | BF16 storage (EMA still accumulated in FP32) |
| Descriptor indices / pointers | INT32 / INT64 |

### Quick start

```python
import torch
from snor import BLAPO  # SNOR with the BLAPO formula

groups = [{"params": model.parameters(), "group_name": "ffn"}]
opt = BLAPO(groups, lr=1e-3, beta=0.95, c_g=1.2, weight_decay=0.01)
opt.step()
```

In the NextGen trainer: `PYRAGATE_NG_R4_BLAPO=1 python -m nextgen.train ...` (native path auto-enables when the DLL is present). `SNOR_R4_NATIVE=0` forces the Python reference for parity.

### Backend / platform

- Windows ROCm: prebuilt `snor/native/*.dll`, raw HIP + ctypes FFI (no pybind).
- WSL/Linux ROCm: build with `build_snor_native.py`.
- CUDA backend: source implemented (`snor/native/blapo_cuda.cu` + `snor/cuda_backend.py`) with three launch profiles (SM 8.6 / 8.9 / 12.0), fused BLAPO+INE, hierarchical reduction, and native state in `state_dict`. **This machine is AMD ROCm with no NV GPU / CUDA Toolkit, so the kernels have never been compiled or benchmarked** — see `docs/CUDA_BACKEND_STATUS.md`. Build: `python snor/native/build_blapo_cuda.py`; `--ci-check` verifies all three architectures with cuobjdump.
- Kernel binary identity is version-checked on load (`snor_blapo_version`, v5 + ABI 20261214) to refuse stale/incompatible DLLs; v4 binaries are accepted only for explicit rollback.

### Validation

- `snor/tests/test_blapo_native_parity.py` — fp32/bf16 parity vs Python reference.
- `snor/tests/audit_blapo_native.py` — 12 checks: multi-step trajectory parity, NaN finite-gate, grad=None, int32 range, lr refresh, arena pointer stability, etc. Result in `data/audit_blapo.log`.
- `snor/tests/test_ine_parity.py` — v5 INE exactness: 20-step `S_g` vs full rescan across fp32/bf16/fp16, NaN/Inf skip, grad=None, external-edit recalib. Result in `data/ine_parity_rounded.log`.
- `snor/tests/ab_wan22_5b_teacher_20261212.py` — 5B teacher real fwd+bwd A/B, 24 steps double order (`--probe` for a one-step memory check). Results in `data/ab_wan22_5b_teacher_20261212.{json,log}` and `figures/fig10_wan22_5b_teacher.svg`.
- `data/*.json` — raw A/B reports (including `ab_ine_fullwidth_20261212.json`, `ab_ursa_ine_20261212.json` and `ab_wan22_5b_teacher_20261212.json`).

### Honest limitations

- Two-order 16-step A/B is strong evidence but short; production switch still needs ≥24-step stability, longer training loss curves and visual QA.
- CUDAGraph/HIP Graph replay is not enabled: launch overhead is only 0.0007% of step time, so the pointer-stability requirement is not worth it.
- ~~Small/fragmented workloads are routed to native Adafactor by default~~ **superseded by v5 INE**: on URSA-0.6B the INE-S path is 0.0361 s/step vs Adafactor 0.1112 s/step (-67.5%, 3.08x faster); the old v4 full-scan paths (0.289–0.293 s) are retained only for rollback via `SNOR_INE=0`. The v4 adaptive fallback reasoning still applies to v4 binaries. See `docs/ADAPTIVE_EXECUTION.md` and `docs/INCREMENTAL_NORM_ENGINE.md`.
- Single-step loss differences (URSA max abs 0.08) are not convergence evidence; use held-out validation loss at matched token budget and time-to-target (`docs/CONVERGENCE_PROTOCOL.md`).
- Stateless threshold (8 B/block state), AoSoA-vs-AoS measurement, Wave32/LDS hierarchical reduction and DDP/FSDP are future work.
- **Global finite gate (spec §7)** is implemented but **default OFF**: `SNOR_GLOBAL_FINITE=1` enables device-global all-or-nothing `F_t` (no GPU->CPU sync, `snor_blapo_finite_or()` cross-rank hook). Measured cost +2497% (~26x) on URSA — the extra finite scan reintroduces the full-weight pass INE removed. Default stays per-block skip; enable only when strict semantics outweigh speed.
- v6 low-LDS BLAPO-S is default ON (`SNOR_S_LOWLDS=0` rolls back): ISA LDS 37.9 KB -> 5.1 KB, URSA step -41.9%. Tiled init default ON (`SNOR_TILED_INIT=0` rolls back): init -78.4%.
- BF16 master weights are intentionally not enabled.

---

<a name="中文"></a>
## 中文

SNOR 是一个独立、可移植的原生 GPU 优化器运行时。它**不是** Sαkiko 的内部组件——只依赖 PyTorch 加一个编译好的 HIP/CUDA 后端，可以被任何 PyTorch 训练脚本导入。整个项目含预编译 kernel 不到 1 MB。

### 命名（重要）

| 术语 | 含义 |
|---|---|
| **SNOR** | 优化器 / 运行时的名字，全称 *Native GPU Optimizer Runtime*。 |
| **BLAPO** | **公式**名（Block-Local Adaptive Preconditioned Optimizer），来自用户的 `SGAO-R4: Block-Local Online Trust...` 文档，实现为 `snor/r4_blapo.py` 中的 `BLAPO` 类。 |
| SNORAdafactor | SNOR 运行标准 `torch.optim.Adafactor` 公式，标量驻留设备端（无逐参数 GPU→CPU 同步）。 |

**不要**把它称作独立产品名"SNOR-BLAPO"。正确说法是：*"SNOR with the BLAPO formula"*（采用 BLAPO 公式的 SNOR）或 *"SNOR (BLAPO path)"*（SNOR 的 BLAPO 路径）。

### 实测内容（满宽真实模型）

模型：`NextGenDualStrand` 满宽，**3,490,451,583 参数**，shape `(2,16,9,16,16)`。GPU：RX 7900 XT，ROCm 7.1，Windows。唯一变量 = 优化器；同 seed/shape/accum；取内部步的中位数；双序。

| 顺序 | 原生 Adafactor | SNOR（BLAPO 公式） | 加速 | 峰值显存 |
|---|---|---|---|---|
| 1 | 3.251 s/step | 1.632 s/step | **-49.8%** | 18.41 → 12.89 GB |
| 2（干净） | 3.343 s/step | 1.741 s/step | **-47.9%** | 18.41 → 12.86 GB |

**Loss 轨迹对齐**：18 个记录点最大绝对差 0.0002——加速不改变训练行为。

![步时对比](figures/fig1_step_time.svg)
![Loss 轨迹](figures/fig2_loss_trajectory.svg)
![冷启动与显存](figures/fig3_coldstart_and_memory.svg)
![小 workload](figures/fig4_small_workload.svg)
![Kernel profile](figures/fig5_kernel_profile.svg)

### WAN2.2 TI2V-5B 教师（真实视频主干）

权重：冠军低通混血教师 `Wan5B_fastwan_m85.safetensors`（**5.000B 参数**，825 个张量）。用训练栈实际使用的 `Wan22Model` 类和 TI2V-5B 配置构建；在真实权重上跑真实的 forward + backward。ROCm 没有 Conv3d/MIOpen kernel，也没有 flash-attn，因此测试换用数学等价的 `unfold+Linear` patch embedding（对比 Conv3d 验证，差 ~1.5e-6）和上游自带的 SDPA attention fallback——两臂之间唯一变量就是优化器。

| 顺序 | 原生 Adafactor | SNOR（BLAPO 公式） | 加速 | 峰值显存 |
|---|---|---|---|---|
| 1 | 4.605 s/step | 0.861 s/step | **-81.3%** | 21.55 → 21.82 GB |
| 2 | 2.839 s/step | 0.574 s/step | **-79.8%** | 22.10 → 22.09 GB |

24 步，双序，同 seed/shape；取内部步中位数。两臂跨序均确定性；loss 保持有限（两种不同公式间最大绝对差 0.0902——单步差不作为收敛证据）。在 5B 全量微调下机器已接近显存上限（约 22 GB / 21.5 GB 设备显存，靠 allocator 复用承载）。

![WAN2.2 5B 教师 A/B](figures/fig10_wan22_5b_teacher.svg)

### 为什么更快

- 全部优化器数学在原生 HIP kernel 内运行；Python 只做胶水（只构建一次静态 descriptor，每步发一次 FFI 调用）。
- 双 block 统计量（`v_opt` 来自裁剪后梯度，`v_raw` 来自原始梯度）一遍算出；组内共享偏差修正（无损，因为同一组内 beta 相同）。
- 不产生全尺寸临时 FP32 张量；裁剪梯度、预条件更新、更新增量与衰减中间量全部在寄存器中计算（GCN ISA 审计验证：`private_segment_fixed_size=0`，9× `v_fma_f32`，无 scratch spill）。
- 精简状态布局：AoSoA `v_opt/v_raw/T`（每 block 12 B），组级 `d_opt/d_raw`，低敏感数据用 BF16（`v_raw`、遥测），数值核心用 FP32。
- 冷启动消除：eager 计划 + 显存 arena + 隔离 warmup，把 T1 从 853 ms 降到 150 ms。
- **v5 增量范数引擎（INE）**：group RMS 不再每步扫描全部权重重算。更新 kernel 在写回权重时（按 dtype 舍入后）累加 `w_new²`，有界分层归约得到下一步精确的 `S_g`。这删掉了 URSA 单步的主导 kernel（291 ms 中的 253 ms）。BLAPO-S 与 BLAPO-L 共用。`SNOR_INE=0` 回滚到 v4。详见 `docs/INCREMENTAL_NORM_ENGINE.md`。

![INE 步时（URSA + 满宽）](figures/fig6_ine_step_time.svg)
![URSA 三臂](figures/fig7_ursa_three_arms.svg)
![满宽回归门槛](figures/fig8_fullwidth_ine_regression_gate.svg)
![v6 特性实测](figures/fig9_v6_features.svg)

### 精度策略

| 数据 | 精度 |
|---|---|
| 计算权重、诊断量 | BF16 |
| 主权重、梯度、梯度累积、偏差修正、归约 partial、范数/RMS 累加器、更新算术 | FP32 |
| `v_raw`、`update_rms`、`raw_energy` | BF16 存储（EMA 仍在 FP32 中累加） |
| Descriptor 索引 / 指针 | INT32 / INT64 |

### 快速开始

```python
import torch
from snor import BLAPO  # 采用 BLAPO 公式的 SNOR

groups = [{"params": model.parameters(), "group_name": "ffn"}]
opt = BLAPO(groups, lr=1e-3, beta=0.95, c_g=1.2, weight_decay=0.01)
opt.step()
```

在 NextGen 训练器中：`PYRAGATE_NG_R4_BLAPO=1 python -m nextgen.train ...`（检测到 DLL 时原生路径自动启用）。`SNOR_R4_NATIVE=0` 强制走 Python 参考实现做 parity 对照。

### 后端 / 平台

- Windows ROCm：预编译 `snor/native/*.dll`，原生 HIP + ctypes FFI（不用 pybind）。
- WSL/Linux ROCm：用 `build_snor_native.py` 编译。
- CUDA 后端：源码已实现（`snor/native/blapo_cuda.cu` + `snor/cuda_backend.py`），三档 launch profile（SM 8.6 / 8.9 / 12.0）、fused BLAPO+INE、分层归约、native 状态进 `state_dict`。**本机是 AMD ROCm，无 NV GPU / CUDA Toolkit，kernel 从未编译或实测**——见 `docs/CUDA_BACKEND_STATUS.md`。构建：`python snor/native/build_blapo_cuda.py`，`--ci-check` 用 cuobjdump 校验三架构。
- kernel 二进制在加载时校验版本身份（`snor_blapo_version`，v5 + ABI 20261214），拒绝过期/不兼容的 DLL；v4 二进制仅在显式回滚时接受。

### 验证

- `snor/tests/test_blapo_native_parity.py` —— fp32/bf16 与 Python 参考实现的 parity。
- `snor/tests/audit_blapo_native.py` —— 12 项检查：多步轨迹 parity、NaN finite-gate、grad=None、int32 范围、lr 刷新、arena 指针稳定性等。结果见 `data/audit_blapo.log`。
- `snor/tests/test_ine_parity.py` —— v5 INE 精确性：fp32/bf16/fp16 下 20 步 `S_g` 对比全量重扫、NaN/Inf 跳过、grad=None、外部改动后重新校准。结果见 `data/ine_parity_rounded.log`。
- `snor/tests/ab_wan22_5b_teacher_20261212.py` —— 5B 教师真实 fwd+bwd A/B，24 步双序（`--probe` 做单步显存探测）。结果见 `data/ab_wan22_5b_teacher_20261212.{json,log}` 与 `figures/fig10_wan22_5b_teacher.svg`。
- `data/*.json` —— 原始 A/B 报告（含 `ab_ine_fullwidth_20261212.json`、`ab_ursa_ine_20261212.json` 与 `ab_wan22_5b_teacher_20261212.json`）。

### 诚实的局限

- 双序 16 步 A/B 是有力证据但偏短；正式切默认仍需 ≥24 步长稳、更长的训练 loss 曲线和看图验收。
- CUDAGraph/HIP Graph replay 未启用：launch 开销只占步时的 0.0007%，不值得为它引入指针稳定性约束。
- ~~小/碎片 workload 默认回退原生 Adafactor~~ **已被 v5 INE 取代**：在 URSA-0.6B 上 INE-S 路径 0.0361 s/step，对比 Adafactor 0.1112 s/step（-67.5%，快 3.08×）；旧 v4 全扫描路径（0.289–0.293 s）仅通过 `SNOR_INE=0` 保留作回滚。v4 的自适应回退逻辑仍适用于 v4 二进制。见 `docs/ADAPTIVE_EXECUTION.md` 与 `docs/INCREMENTAL_NORM_ENGINE.md`。
- 单步 loss 差（URSA 最大绝对差 0.08）不是收敛证据；要用同 token 预算下的 held-out 验证 loss 和达目标时间（`docs/CONVERGENCE_PROTOCOL.md`）。
- 无状态阈值（每 block 8 B 状态）、AoSoA-vs-AoS 实测、Wave32/LDS 分层归约以及 DDP/FSDP 属未来工作。
- **全局 finite gate（规格 §7）** 已实现但**默认关闭**：`SNOR_GLOBAL_FINITE=1` 启用设备级 all-or-nothing `F_t`（无 GPU→CPU 同步，`snor_blapo_finite_or()` 跨 rank hook）。实测代价 +2497%（约 26×）于 URSA——额外的有限性扫描重新引入了 INE 删掉的全权重遍历。默认保持 per-block 跳过；仅在严格语义重于速度时开启。
- v6 低 LDS BLAPO-S 默认开（`SNOR_S_LOWLDS=0` 回滚）：ISA LDS 37.9 KB → 5.1 KB，URSA 步时 -41.9%。Tiled 初始化默认开（`SNOR_TILED_INIT=0` 回滚）：init -78.4%。
- BF16 主权重有意不启用。
