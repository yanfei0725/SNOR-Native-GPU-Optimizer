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
- CUDA backend: not implemented (interface reserved).
- Kernel binary identity is version-checked on load (`snor_blapo_version`, v5 + ABI 20261214) to refuse stale/incompatible DLLs; v4 binaries are accepted only for explicit rollback.

### Validation

- `snor/tests/test_blapo_native_parity.py` — fp32/bf16 parity vs Python reference.
- `snor/tests/audit_blapo_native.py` — 12 checks: multi-step trajectory parity, NaN finite-gate, grad=None, int32 range, lr refresh, arena pointer stability, etc. Result in `data/audit_blapo.log`.
- `snor/tests/test_ine_parity.py` — v5 INE exactness: 20-step `S_g` vs full rescan across fp32/bf16/fp16, NaN/Inf skip, grad=None, external-edit recalib. Result in `data/ine_parity_rounded.log`.
- `data/*.json` — raw A/B reports (including `ab_ine_fullwidth_20261212.json` and `ab_ursa_ine_20261212.json`).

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

**SNOR 是优化器名字，BLAPO 是公式名**（来自 SGAO-R4 文档）。SNOR 同一个原生 GPU 运行时可以走两条公式路径：标准 Adafactor（SNORAdafactor）或 BLAPO。

满宽真模型（3.49B 参数）16 步双序 A/B：SNOR（BLAPO 公式）**1.63–1.74 s/step**，原生 Adafactor **3.25–3.34 s/step**，快约 **48–50%**，峰值显存从 18.4GB 降到 12.9GB；loss 轨迹最大差 0.0002，训练行为对齐。

原生 HIP kernel 承担全部优化器计算，Python 只做胶水；状态布局削减 + BF16 低敏感数据 + 冷启动消除共同带来收益。

**v5 增量范数引擎（INE）**：group RMS 不再每步全权重重扫。更新 kernel 写回新权重时顺带累加舍入后的 `w_new²`，分层归约得到精确的下一步 `S_g`，彻底删掉占 URSA 单步 87% 的全扫描 kernel。S/L 两条路径共用。`SNOR_INE=0` 回滚 v4。满宽 1.6995→1.6075s（-5.41%，loss 差 0，回归门槛通过）；URSA-0.6B 0.2886→0.0361s（-67.5%，比原生 Adafactor 快 3.08×）。详见 `docs/INCREMENTAL_NORM_ENGINE.md`。

v6 三项改造（均实测、可回滚）：①BLAPO-S 低 LDS（默认开，`SNOR_S_LOWLDS=0` 回滚）：ISA LDS 37.9KB→5.1KB，URSA 步时 0.0363→0.0211s（-41.9%）；②Tiled 初始化（默认开，`SNOR_TILED_INIT=0` 回滚）：init 0.87→0.19ms（-78.4%）；③全局 finite gate（`SNOR_GLOBAL_FINITE=1` 开，**默认关**）：实现了规格 §7 的 all-or-nothing + 跨 rank OR hook，测试证明 NaN 时参数/v/d/T/范数全不变，但额外全量扫描使步时 +2497%（约 26×），故默认保持 per-block，仅在严格要求全局语义时开启。

限制：双序 16/20 步证据仍偏短，正式切默认需 ≥24 步长稳 + 真实训练 loss 曲线 + 看图；CUDA 后端、完整 DDP/FSDP、无状态阈值、HIP Graph 均未实现或未启用。动态 worker 调度、Tile-Native 数据流、最小访存模型仍是研究方向。单步 loss 差不作为收敛优劣证据，需按 `docs/CONVERGENCE_PROTOCOL.md` 的同 token 验证 loss / 达目标时间比较。
