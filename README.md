# SNOR — Native GPU Optimizer Runtime

> **SNOR** is the optimizer. **BLAPO** is the formula it implements (from the SGAO-R4 document). SNOR can run either the native-Adafactor formula or the BLAPO formula through the same native GPU runtime.

[English](#english) · [中文](#中文)

---

## v1.0.0 (2026-12-22) — first tagged release

This release consolidates **every fix landed since 2026-12-14**: SRUA (bf16 sub-ULP gate
rescue), zero-init absolute step, WSL/Linux native `.so`, v6 Tiled Group RMS init,
low-LDS BLAPO-S, and the cold-start lock fix (`t_min=1e-3` + `min_delta_cap=0.01`,
small-param σ=0.001 moved 0.001→2.44 in 40 steps). Native BLAPO step is ~1.8 ms on 55M
params — the old "15.75 s/step" was an async-timing artifact, not an optimizer problem.
**Full details, measurements and honest boundaries: [`CHANGELOG.md`](CHANGELOG.md).** Native
HIP DLL verified on RX 7900 XT/ROCm; CUDA backend is source-adapted but not NV-compiled.

## v1.0.0（2026-12-22）— 首个正式版本

本版本整合 **2026-12-14 以来的全部修复**：SRUA（bf16 亚 ULP 门控救援）、零初值绝对步长、
WSL/Linux 原生 `.so`、v6 Tiled Group RMS 初始化、低 LDS BLAPO-S、冷启动死锁修复
（`t_min=1e-3` + `min_delta_cap=0.01`，小参数 σ=0.001 40 步 0.001→2.44）。55M 参数上原生
BLAPO step 约 1.8 ms —— 旧记录的"15.75 s/step"是异步计时假象，不是优化器问题。
**完整细节、数据与诚实边界见 [`CHANGELOG.md`](CHANGELOG.md)。** 原生 HIP DLL 已在 RX 7900 XT/ROCm
实测；CUDA 后端仅源码适配，未在 NV 编译验证。

---

<a name="english"></a>
## English

SNOR is a standalone, portable native GPU optimizer runtime. It is **not** an internal component of Sαkiko — it depends only on PyTorch plus a compiled HIP/CUDA backend and can be imported by any PyTorch training script. The whole project is <1 MB including prebuilt kernels.

**Every formula this optimizer evaluates is written out in [`docs/BLAPO_FORMULAS.md`](docs/BLAPO_FORMULAS.md)** — bilingual, with the algebraic identity behind each rewrite and its measured error. If you want to know exactly what the kernel computes, read that file.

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

### SRUA — no full FP32 master / 不使用全量 FP32 master

BF16 small-scalar gates (e.g. `s_gain`, `r_gain`, `h_gain`, …) lose sub-ULP updates to rounding:
after threshold warm-up they freeze exactly (measured 0/7 gates changing over 100 steps).
SRUA keeps only a 4-byte FP32 quantization residual per registered gate — **not** a full master —
so `w_eff = FP32(w) + r` accumulates continuously while forward still reads BF16:
`z = FP32(w) + r - Δ; w_new = BF16(z); r_new = z - FP32(w_new)`.
Main matrices keep the unmodified native kernel (zero state, zero cast). BLAPO math is unchanged;
only the final write-back precision differs. Default on (`SNOR_PRECISION_MODE=selective_master`),
explicit rollback `SNOR_PRECISION_MODE=native`. Checkpoint carries residuals with version/shape/name
validation. 17 blocking tests PASS, including a controlled comparison (old 0/7 changed vs SRUA 7/7).
Performance delta is below microbenchmark noise and is **not** claimed as a speedup.
Full spec: `docs/SRUA_PRECISION.md`.

BF16 小标量 gate 的亚 ULP 更新会被舍入吞掉（实测阈值收敛后 100 步 0/7 冻结）。SRUA 只为每个
注册的 gate 保存 4 字节 FP32 量化残差——**不是全量 master**——使有效参数在 FP32 域连续累积、
前向仍读 BF16。主干矩阵走未改动的 native kernel（零额外状态、零 cast），BLAPO 公式不变，仅
改最终写回精度。默认开启，可显式回滚；checkpoint 带残差并校验版本/形状/名字。17 项阻断测试
全 PASS，含 gate 冻结对照（旧 0/7 vs SRUA 7/7）。性能差异低于噪声，不宣称加速。详见文档。

### Quick start

```python
import torch
from snor import BLAPO  # SNOR with the BLAPO formula

groups = [{"params": model.parameters(), "group_name": "ffn"}]
opt = BLAPO(groups, lr=1e-3, beta=0.95, c_g=1.2, weight_decay=0.01)
opt.step()
```

In the NextGen trainer: `PYRAGATE_NG_R4_BLAPO=1 python -m nextgen.train ...` (native path auto-enables when the DLL is present). `SNOR_R4_NATIVE=0` forces the Python reference for parity.

### Native CUDA backend — v2 correctness rewrite (source-level)

The first CUDA port was not slow — it was **wrong**, in six independent ways. All six are fixed in `snor/native/blapo_cuda.{cu,cpp}` + `snor/cuda_backend.py`:

| # | Bug (v1) | Consequence | Fix (v2) |
|---|---|---|---|
| 1 | `grid = dim3(nblocks, workers)` and each CTA ran the *whole* update loop | every block written `workers` (256/512) times per step; EMA advanced the same number of times | `grid = (nblocks, 1)`; `workers` demoted to an INE bucket count with `bucket = b % workers` |
| 2 | element offset used the **global** block id `b * k` | every parameter after the first read/wrote out of bounds | explicit `boff[b]` / `blen[b]` arrays decouple global id from the offset inside the owning parameter |
| 3 | state pointers read from `self.state[p].get("v_opt")`, which is `None` on step 1 | null `.data_ptr()` | per-block state buffers `v_opt[b]` / `v_raw[b]` / …; `self.state[p]` no longer participates |
| 4 | `cuda_recalib` zeroed `S_group`, then called `ine_final` with an all-zero partial buffer | recalibration overwrote itself: `S_group[g] = 0`, `rgroup[g] = sqrt(eps_w)` | dedicated `blapo_cuda_recalib_final` computes `rgroup = sqrt(S_group/rcount + eps_w)` |
| 5 | kernel took `float*` for grad and weight | bf16 parameters reinterpreted as float garbage | templated dispatch `float` / `__nv_bfloat16` / `__half`, compute in FP32, store back in native dtype, unsupported dtypes raise |
| 6 | weight decay absent from the signature | the contract's `a_g` factor never existed | per-group `a_g = exp(-lr·wd)` or `1-lr·wd`, clamped to [0,1], passed as `agg[ngroups]` |

Also in v2: `use_trust_ratio` is actually implemented (v1 silently ignored it); per-element valid gating `isfinite(g) & isfinite(w)` excludes invalid positions from stats and keeps their old weight, matching the Python reference; reduction syncs cut from 16+ to 4 (four statistics packed into one `block_sum4`, warp shuffle + 2 `__syncthreads`); the finite scan is now one CTA per block with threads over elements instead of one thread serially scanning everything; `ptrs` is passed as an int64 device tensor rather than rebuilt into a 2.27M-entry host vector every step; block sizing matches `r4_blapo._block_count` (harmonic mean for 2D+, not `max(block_min, n)` which collapsed large matrices to a single block); `state_dict` records the block signature and refuses a mismatched checkpoint.

**Honest boundary:** this machine is AMD ROCm and has no `nvcc`. v2 is a source-level correctness fix cross-checked against `docs/SHARED_NUMERICAL_CONTRACT.md`, **not a compiled-and-tested binary**. NV-side still needs `build_blapo_cuda.py --ci-check` (sm_86/89/120), numeric parity against `r4_blapo.py`, Compute Sanitizer, and Nsight Compute. See `docs/CUDA_BACKEND_STATUS.md`.

### 2026-12-13 — correctness gates closed, and what is actually distinctive

Three real defects were found by auditing the HIP kernel against the contract, and all three are fixed and verified on hardware:

| Defect | What was wrong | Fix | Verification |
|---|---|---|---|
| **ε applied once, not twice** | HIP wrote `rsqrtf(fmaxf(denom,0))` = `1/√(v̂+ε)`; the contract defines `inv = rsqrt(denom+eps)` = `1/√(v̂+2ε)` since `denom` already carries one `eps`. The Python reference was right, the kernel was wrong — in 3 places. | `rsqrtf(fmaxf(denom + eps, 0.0f))` | fp32 **and** bf16 parity `max_abs = 0.000e+00` — the fix is self-proving |
| **native state not serializable** | The native plan holds `v_opt/T/coef/d_opt/d_raw/...` outside `Optimizer.state`, so `state_dict()` silently dropped all optimizer state. Double-buffered `d_opt_next/d_raw_next` made it worse: they swap every step, so a restore would pull zeros into `d_opt` on the first step. | `BLAPO.state_dict()` appends a `"_native"` entry; `load_state_dict()` validates block signature `(n,k,gid)`, `diag_on` and per-tensor shape, raising on mismatch | 5-step round-trip trajectory `max_abs = 0.00e+00`, all state tensors bit-identical |
| **`use_trust_ratio` silently ignored** | Python had a forced-trust-ratio branch; the native kernel did not, and did not exclude the flag either — so turning it on produced no error and no effect. | `_eager_init_native` raises `RuntimeError` naming the offending groups | explicit rejection test passes; the CUDA v2 backend implements the branch for real |

Two algebraic rearrangements were also landed behind compile-time switches (`SNOR_FUSED_LAMBDA`, `SNOR_SQRT_THRESHOLD`): folding `λ = η·c·inv` out of the inner loop (`max_rel 1.18e-07`, rounding level) and moving the threshold comparison into the squared domain (`max_rel 0.000e+00`, bit-identical). **Measured speed: none.** Old DLL `0.02114 s` vs new `0.02118 s` on a 20-step median — `+0.19%`, i.e. below the run-to-run noise (0.523% / 1.439%). They are kept for code simplification and exactness of the threshold, **not** as a performance claim.

**What is genuinely distinctive** (stated without inflation):

- **The optimizer's math is native C++**, not a Python loop over tensors. The HIP kernel is compiled from `snor/native/blapo_ffi.cpp` by hipcc; Python builds a static descriptor once and issues **one FFI call per step**. `torch.optim.Adafactor` by contrast does 5–6 GPU→CPU `.item()` syncs *per parameter*, which is what makes it 2.3 s/step on the same model.
- **Incremental Norm Engine (INE)**: group RMS is never recomputed by scanning the weights. The update kernel accumulates `w_new²` *after dtype rounding* while writing weights, and a bounded two-level reduction hands the exact `S_g` to the next step. This deletes the single dominant kernel (253 of 291 ms on URSA). No mainstream optimizer does this.
- **Block-local adaptivity**: the clip threshold `T`, trust radius `delta_cap` and clip scale `c` are per-block, not per-tensor or global scalars — each block carries its own statistics (`v_opt` from clipped grads, `v_raw` from raw grads, both in one pass), while bias correction is shared losslessly within a group because `beta` is identical there.
- **Compact state**: AoSoA `v_opt/v_raw/T` at 12 B/block, BF16 for low-sensitivity telemetry, FP32 for the numeric core. No full-size FP32 temporaries exist at any point — verified by GCN ISA audit (`private_segment_fixed_size=0`, no scratch spill).

**NVIDIA status, stated plainly:** the language-level port exists — `snor/native/blapo_cuda.{cu,cpp}` + `snor/cuda_backend.py` carry the same C++ formulation with three launch profiles (SM 8.6 / 8.9 / 12.0), templated `float`/`__nv_bfloat16`/`__half` dispatch, and native state in `state_dict`. **It has not been compiled or measured on real NVIDIA hardware.** This machine is AMD ROCm with no `nvcc`. So: *adapted for NVIDIA, not yet validated on NVIDIA.*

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
- `snor/tests/test_state_trust_20261213.py` — the two engineering gates: T1 `use_trust_ratio` explicit rejection, T2 `state_dict` round-trip (trajectory + every state tensor), T3 mismatched-signature rejection. Result: `RESULT: PASS (all)`, `max_abs=0.00e+00`.
- `snor/tests/ab_p0p1_dll_20261213.py` — old-vs-new DLL timing A/B for the P0/P1 change set. Result: `+0.19%`, below noise (no speed gain, reported as such). Data in `data/ab_p0p1_dll_20261213_{old,new}.json`.

### Honest limitations

- Two-order 16-step A/B is strong evidence but short; production switch still needs ≥24-step stability, longer training loss curves and visual QA.
- CUDAGraph/HIP Graph replay is not enabled: launch overhead is only 0.0007% of step time, so the pointer-stability requirement is not worth it.
- ~~Small/fragmented workloads are routed to native Adafactor by default~~ **superseded by v5 INE**: on URSA-0.6B the INE-S path is 0.0361 s/step vs Adafactor 0.1112 s/step (-67.5%, 3.08x faster); the old v4 full-scan paths (0.289–0.293 s) are retained only for rollback via `SNOR_INE=0`. The v4 adaptive fallback reasoning still applies to v4 binaries. See `docs/ADAPTIVE_EXECUTION.md` and `docs/INCREMENTAL_NORM_ENGINE.md`.
- Single-step loss differences (URSA max abs 0.08) are not convergence evidence; use held-out validation loss at matched token budget and time-to-target (`docs/CONVERGENCE_PROTOCOL.md`).
- Stateless threshold (8 B/block state), AoSoA-vs-AoS measurement, Wave32/LDS hierarchical reduction and DDP/FSDP are future work.
- **Global finite gate (spec §7)** is implemented but **default OFF**: `SNOR_GLOBAL_FINITE=1` enables device-global all-or-nothing `F_t` (no GPU->CPU sync, `snor_blapo_finite_or()` cross-rank hook). Measured cost +2497% (~26x) on URSA — the extra finite scan reintroduces the full-weight pass INE removed. Default stays per-block skip; enable only when strict semantics outweigh speed.
- v6 low-LDS BLAPO-S is default ON (`SNOR_S_LOWLDS=0` rolls back): ISA LDS 37.9 KB -> 5.1 KB, URSA step -41.9%. Tiled init default ON (`SNOR_TILED_INIT=0` rolls back): init -78.4%.
- BF16 master weights are intentionally not enabled.
- The two algebraic rearrangements (`SNOR_FUSED_LAMBDA`, `SNOR_SQRT_THRESHOLD`) are **not** a speedup: measured `+0.19%` against a 0.5–1.4% noise floor. Reported here as a null result on purpose.
- Backward pass is 70.5% of a nextgen step (1900 ms of 2696 ms); forward-side work is already saturated. Further gains must come from the backward graph, not the optimizer.

---

<a name="中文"></a>
## 中文

SNOR 是一个独立、可移植的原生 GPU 优化器运行时。它**不是** Sαkiko 的内部组件——只依赖 PyTorch 加一个编译好的 HIP/CUDA 后端，可以被任何 PyTorch 训练脚本导入。整个项目含预编译 kernel 不到 1 MB。

**这个优化器计算的每一条公式都写在 [`docs/BLAPO_FORMULAS.md`](docs/BLAPO_FORMULAS.md) 里**——中英双语，附每条改写背后的代数恒等式与实测误差。想知道 kernel 到底算了什么，看那份文件。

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

### 原生 CUDA 后端 —— v2 正确性重写（源码层）

第一版 CUDA 移植不是慢，是**算错**，六处独立错误。全部在 `snor/native/blapo_cuda.{cu,cpp}` + `snor/cuda_backend.py` 中修复：

| # | v1 的 bug | 后果 | v2 修法 |
|---|---|---|---|
| 1 | `grid = dim3(nblocks, workers)`，每个 CTA 都跑完整更新循环 | 每块每步被写 `workers`（256/512）次，EMA 状态被推进同样次数 | `grid = (nblocks, 1)`；`workers` 降级为 INE 桶数，`bucket = b % workers`，每块只写一个桶 |
| 2 | 元素偏移用**全局**块号 `b * k` | 第 2 个及以后的所有参数全部越界读写 | 显式 `boff[b]` / `blen[b]` 数组，把全局块号与参数内偏移解耦 |
| 3 | 状态指针取 `self.state[p].get("v_opt")`，首步是 `None` | 对空指针调 `.data_ptr()` | 按块寻址 `v_opt[b]` / `v_raw[b]` / …，`self.state[p]` 不再参与 |
| 4 | `cuda_recalib` 先清零 `S_group`，再用全零 partial 调 `ine_final` | 重校准自我覆盖：`S_group[g] = 0`、`rgroup[g] = sqrt(eps_w)` | 独立 `blapo_cuda_recalib_final`，直接算 `rgroup = sqrt(S_group/rcount + eps_w)` |
| 5 | kernel 形参是 `float*` | bf16 参数被当 float 乱读 | 模板分派 `float` / `__nv_bfloat16` / `__half`，FP32 计算、按原生 dtype 写回，不支持的 dtype 直接报错 |
| 6 | 权重衰减完全不在签名里 | 契约里的 `a_g` 因子根本不存在 | 每组 `a_g = exp(-lr·wd)` 或 `1-lr·wd`，钳到 [0,1]，经 `agg[ngroups]` 传入 |

v2 另外修正：`use_trust_ratio` 真正实现（v1 静默忽略）；逐元素 valid 门控 `isfinite(g) & isfinite(w)`，无效位置不进统计且保留旧权重，与 Python 参考一致；归约同步从 16+ 次降到 4 次（四个统计量打包成一次 `block_sum4`，warp shuffle + 2 次 `__syncthreads`）；有限性扫描改成每块一个 CTA、线程铺到元素，不再是单线程串扫；`ptrs` 用 int64 设备张量直传，不再每步重建 227 万条 host 指针表；块尺寸对齐 `r4_blapo._block_count`（2D+ 用调和平均，而不是 `max(block_min, n)` 把大矩阵塌成一块）；`state_dict` 记录块签名，签名不匹配直接拒绝加载。

**诚实的边界**：本机是 AMD ROCm，没有 `nvcc`。v2 是源码级正确性修复，对照 `docs/SHARED_NUMERICAL_CONTRACT.md` 交叉核对过，**不是编译并实测过的二进制**。NV 侧仍需 `build_blapo_cuda.py --ci-check`（sm_86/89/120）、对 `r4_blapo.py` 的数值 parity、Compute Sanitizer、Nsight Compute。详见 `docs/CUDA_BACKEND_STATUS.md`。

### 2026-12-13 —— 正确性门槛补齐，以及真正独有在哪

拿契约逐行审 HIP kernel，查出三个真缺陷，全部已修并在真机验证：

| 缺陷 | 错在哪 | 修法 | 验证 |
|---|---|---|---|
| **ε 只加了一次，不是两次** | HIP 写 `rsqrtf(fmaxf(denom,0))` = `1/√(v̂+ε)`；契约定义 `inv = rsqrt(denom+eps)` = `1/√(v̂+2ε)`（`denom` 里已含一次 `eps`）。**Python 参考是对的，kernel 是错的**，共 3 处。 | `rsqrtf(fmaxf(denom + eps, 0.0f))` | fp32 **与** bf16 parity 均为 `max_abs = 0.000e+00`——修对了本身即证明 |
| **native 状态无法序列化** | native plan 把 `v_opt/T/coef/d_opt/d_raw/...` 存在 `Optimizer.state` 之外，`state_dict()` 把它们全静默丢掉。双缓冲 `d_opt_next/d_raw_next` 更糟：每步交换，漏存则恢复后首次 step 会把零值换进 `d_opt`。 | `BLAPO.state_dict()` 追加 `"_native"` 键；`load_state_dict()` 先校验块签名 `(n,k,gid)`、`diag_on`、逐张量 shape，不符即 raise | 5 步 round-trip 轨迹 `max_abs = 0.00e+00`，状态张量逐位一致 |
| **`use_trust_ratio` 被静默忽略** | Python 有强制 trust-ratio 分支，native kernel 没有，也没把它列进排除项——**打开既不报错也不生效**。 | `_eager_init_native` 检测到即 `raise RuntimeError` 并点名分组 | 显式拒绝测试通过；CUDA v2 后端是真实现 |

另落地两项代数等价改写，走编译期开关（`SNOR_FUSED_LAMBDA`、`SNOR_SQRT_THRESHOLD`）：把 `λ = η·c·inv` 提出内层循环（`max_rel 1.18e-07`，舍入级），把阈值比较搬到平方域（`max_rel 0.000e+00`，逐位相同）。**实测速度：没有收益。** 旧 DLL `0.02114 s` vs 新 DLL `0.02118 s`（20 步中位）——`+0.19%`，低于自身噪声（0.523% / 1.439%）。保留理由只有代码简化和阈值零误差，**不作为性能成果宣称**。

**真正独有的地方**（不夸大地说）：

- **优化器数学是原生 C++，不是 Python 张量循环**。HIP kernel 由 hipcc 从 `snor/native/blapo_ffi.cpp` 编译；Python 只构建一次静态 descriptor，**每步发一次 FFI 调用**。对照之下 `torch.optim.Adafactor` 是**每参数** 5–6 次 GPU→CPU `.item()` 同步，这才是它在同一模型上 2.3 s/step 的真凶。
- **增量范数引擎（INE）**：group RMS 从不靠扫描全部权重重算。更新 kernel 在写回权重时（**按 dtype 舍入之后**）累加 `w_new²`，再由有界两级归约把精确的 `S_g` 交给下一步。这删掉了单步的主导 kernel（URSA 291 ms 中的 253 ms）。主流优化器里没有这个做法。
- **块级自适应**：裁剪阈值 `T`、trust radius `delta_cap`、clip scale `c` 都是**按 block** 而非按张量或全局标量——每块自带统计量（`v_opt` 来自裁剪后梯度、`v_raw` 来自原始梯度，一遍算出），而偏差修正在组内共享（无损，因为同组 `beta` 相同）。
- **紧凑状态**：AoSoA `v_opt/v_raw/T` 每 block 12 B，低敏感遥测用 BF16，数值核心用 FP32。全程不存在全尺寸 FP32 临时张量——GCN ISA 审计验证（`private_segment_fixed_size=0`，无 scratch spill）。

**NVIDIA 现状，直说**：语言层面的适配已经做了——`snor/native/blapo_cuda.{cu,cpp}` + `snor/cuda_backend.py` 用的是同一套 C++ 公式，带三档 launch profile（SM 8.6 / 8.9 / 12.0）、`float`/`__nv_bfloat16`/`__half` 模板分派、native 状态进 `state_dict`。**但它没有在真实 NVIDIA 硬件上编译过、也没有实测过。** 本机是 AMD ROCm，没有 `nvcc`。所以准确说法是：*已适配 NV，尚未在 NV 上验证。*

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
- `snor/tests/test_state_trust_20261213.py` —— 两条工程门槛：T1 `use_trust_ratio` 显式拒绝、T2 `state_dict` round-trip（轨迹 + 每个状态张量）、T3 签名不符拒绝。结果 `RESULT: PASS (all)`、`max_abs=0.00e+00`。
- `snor/tests/ab_p0p1_dll_20261213.py` —— P0/P1 改动集的新旧 DLL 计时 A/B。结果 `+0.19%`，低于噪声（无提速，按无提速报）。数据见 `data/ab_p0p1_dll_20261213_{old,new}.json`。

### 诚实的局限

- 双序 16 步 A/B 是有力证据但偏短；正式切默认仍需 ≥24 步长稳、更长的训练 loss 曲线和看图验收。
- CUDAGraph/HIP Graph replay 未启用：launch 开销只占步时的 0.0007%，不值得为它引入指针稳定性约束。
- ~~小/碎片 workload 默认回退原生 Adafactor~~ **已被 v5 INE 取代**：在 URSA-0.6B 上 INE-S 路径 0.0361 s/step，对比 Adafactor 0.1112 s/step（-67.5%，快 3.08×）；旧 v4 全扫描路径（0.289–0.293 s）仅通过 `SNOR_INE=0` 保留作回滚。v4 的自适应回退逻辑仍适用于 v4 二进制。见 `docs/ADAPTIVE_EXECUTION.md` 与 `docs/INCREMENTAL_NORM_ENGINE.md`。
- 单步 loss 差（URSA 最大绝对差 0.08）不是收敛证据；要用同 token 预算下的 held-out 验证 loss 和达目标时间（`docs/CONVERGENCE_PROTOCOL.md`）。
- 无状态阈值（每 block 8 B 状态）、AoSoA-vs-AoS 实测、Wave32/LDS 分层归约以及 DDP/FSDP 属未来工作。
- **全局 finite gate（规格 §7）** 已实现但**默认关闭**：`SNOR_GLOBAL_FINITE=1` 启用设备级 all-or-nothing `F_t`（无 GPU→CPU 同步，`snor_blapo_finite_or()` 跨 rank hook）。实测代价 +2497%（约 26×）于 URSA——额外的有限性扫描重新引入了 INE 删掉的全权重遍历。默认保持 per-block 跳过；仅在严格语义重于速度时开启。
- v6 低 LDS BLAPO-S 默认开（`SNOR_S_LOWLDS=0` 回滚）：ISA LDS 37.9 KB → 5.1 KB，URSA 步时 -41.9%。Tiled 初始化默认开（`SNOR_TILED_INIT=0` 回滚）：init -78.4%。
- BF16 主权重有意不启用。
- 两项代数等价改写（`SNOR_FUSED_LAMBDA`、`SNOR_SQRT_THRESHOLD`）**不是提速**：实测 `+0.19%`，而噪声底 0.5–1.4%。此处按空结果如实记录。
- backward 占 nextgen 单步的 70.5%（2696 ms 中的 1900 ms），forward 侧已经榨干。后续收益必须从 backward 图里找，不在优化器。
