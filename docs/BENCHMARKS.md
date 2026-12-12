# Benchmark Report (English)

All numbers below are **end-to-end**, measured on the real full-width model, not micro-benchmarks. Rule: same seed, same shape, same accum, single variable (the optimizer), skip the first and last logged points, report the median of interior steps, and repeat in two opposite orders.

## Setup

| Item | Value |
|---|---|
| Model | `NextGenDualStrand` full width |
| Parameters | 3,490,451,583 (3.49 B) |
| Input shape | `(2, 16, 9, 16, 16)` |
| Steps | 16 (warmup 2) |
| Accumulation | 1 |
| Seed | 20261212 |
| GPU | AMD Radeon RX 7900 XT (20 GB), ROCm 7.1, Windows |
| Selective checkpoint | enabled, every 2 layers (both arms) |
| Stream | optimizer overlap ON (both arms) |

## Result: step time

| Order | Native Adafactor | SNOR (BLAPO formula) | Delta | Peak (Ada → SNOR) |
|---|---|---|---|---|
| 1 | 3.251 s | 1.632 s | **-49.8%** | 18.41 → 12.89 GB |
| 2 (clean re-run) | 3.343 s | 1.741 s | **-47.9%** | 18.41 → 12.86 GB |
| 2 (v4 clean re-run) | 3.370 s | 1.527 s | **-54.7%** | 18.41 → 12.86 GB |

The v4 DLL did not regress the large path; after killing a stale background process that had contaminated one attempt, the clean v4 reverse order reproduced the speedup with max loss difference 0.0002. Raw log: `data/ab_true_model_order2_v4_truly_clean.log`.

The first `order2` attempt in `data/ab_true_model_20261212.json` was contaminated by a concurrent GPU process (both arms slowed 2–3×, peak rose to ~20 GB); it is kept only for transparency and superseded by the clean `data/ab_true_model_order2_clean.json`.

## Result: training-trajectory alignment

| Metric | Value |
|---|---|
| Max abs loss difference (18 logged points) | 0.0002 |
| Max relative difference | 0.0008 |
| Verdict | aligned |

A faster step is only useful if it does not change training. Curves are visually indistinguishable; see `figures/fig2_loss_trajectory.svg`.

## Cold start

| Stage | First-step latency (small shape) |
|---|---|
| Lazy plan (baseline) | 853 ms |
| Eager plan + memory arena | 702 ms |
| + isolated kernel warmup | **150 ms (-82%)** |

Initialization cost is moved to a transparent startup phase, not hidden: `T_total(N) = T_startup + T_warmup + N * T_steady`.

## Kernel-launch overhead (why no HIP Graph)

| Metric | Value |
|---|---|
| 6-kernel launch, batched (training-like) | 11.4 µs/step |
| 6-kernel launch, synced per iteration | 50.2 µs |
| Fraction of a 1.65 s step | 0.0007% |

Launch overhead is not a bottleneck. HIP Graph would require stable grad pointers (`zero_grad(set_to_none=True)` changes them) and a fixed capture stream; the gain does not justify the risk.

## ISA audit (anti-cheat check)

GCN assembly generated with `hipcc -O3 -S --offload-arch=gfx1100` and inspected with `llvm-objdump` (`snor/native/blapo_isa.s` can be regenerated):

| Check | Result |
|---|---|
| `amdhsa_private_segment_fixed_size` | 0 (no spill) |
| `amdhsa_enable_private_segment` | 0 |
| `v_fma_f32` count in `blapo_update` | 9 (FMA preserved) |
| `buffer_store` / `buffer_load` / `ds_write` / `ds_read` | 0 (no temp materialisation) |
| Wavefront | Wave32 |

## Validation suite

`python snor/tests/audit_blapo_native.py` → 12/12 pass (`ALL_AUDIT_CHECKS_OK`), including 5-step trajectory parity (max_abs 2.38e-07), NaN finite-gate (params and state stay finite), grad=None handling, lr refresh, BF16 parity, arena pointer stability, INT32 range, warmup idempotence.

## Small-workload A/B (v4, 2026-12-12)

The full-width result does **not** transfer to small, fragmented models. Two real local language stacks were tested with the same seed/shape/accumulation and only the optimizer changed.

### URSA-0.6B small teacher (661M params, full finetune, 20 steps x 2 orders)

| Arm | Order 1 | Order 2 | Notes |
|---|---:|---:|---|
| Native Adafactor | 0.1135 s | 0.1141 s | fastest in this workload |
| SNOR/BLAPO six-kernel path | 0.2930 s | 0.2965 s | +158% / +160% |
| SNOR/BLAPO-S two-kernel path | 0.2889 s | 0.2900 s | +155% / +154%; only 1.4% faster than six-kernel |

Qwen3-VL-8B language tower (last two decoder layers trainable, vision excluded, 20 steps): order 1 Adafactor 0.0306 s vs BLAPO 0.0715 s; order 2 BLAPO 0.0714 s vs Adafactor 0.0877 s. The reversed order is affected by allocator/clock carry-over, so the decisive conclusion comes from the clean URSA double order: small workloads are not a win for BLAPO.

### Why: per-kernel timing, not launch gaps

HIP events inside the DLL (one profiled step, URSA):

| Path | Kernel 1 | Kernel 2 | Kernel 3 | Kernel 4 | Kernel 5 | Kernel 6 | Launch gaps | Span |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Six-kernel BLAPO | 0.021 ms | **258.594 ms** | 0.002 ms | 20.025 ms | 0.001 ms | 12.841 ms | 0.057 ms | 291.548 ms |
| BLAPO-S | **253.164 ms** | 38.209 ms | - | - | - | - | 0.003 ms | 291.386 ms |

GPU is busy for >99.9% of the measured span. Launch gaps are negligible. The bottleneck is the group-RMS weight-square reduction (88.7% / 86.9% of span); BLAPO-S fuses statistics + state update + parameter update into one CTA and cuts memory traffic from ~7.95 GB to ~5.30 GB, but the dominant weight pass remains.

Workload analyzer: URSA has 310 tensors / 484,111 logical blocks / 1,366 params per block (max 4,096); Qwen language last-two has 23 tensors / 147,465 blocks / 2,617 params per block (max 4,096). Blocks smaller than one wave are ~0%; this is not CTA under-utilization, it is reduction-bound weight streaming.

**Decision:** BLAPO Adaptive Execution now routes small/fragmented workloads to native Adafactor by default (`PYRAGATE_NG_R4_BLAPO_NO_SMALL_FALLBACK=1` disables the fallback). Large workloads (full-width 3.49B, 2,286,096 blocks) stay on the six-kernel BLAPO path. This is an execution-policy choice, not a change to the BLAPO formula.

See `ADAPTIVE_EXECUTION.md`, `CONVERGENCE_PROTOCOL.md`, `figures/fig4_small_workload.svg`, `figures/fig5_kernel_profile.svg`, and `data/*adaptive*.json`.

## P0: Incremental Norm Engine (INE, kernel version 5)

The section above describes v4, whose bottleneck is a **full-weight rescan** for group RMS each step (253 ms of a 291 ms URSA step; ~7 GB bf16 reads at full width). v5 introduces **INE**, a shared norm-maintenance subsystem used by BOTH execution paths — not a URSA-only trick:

- **init**: compute `S_g = sum_i w_i^2` once with a full pass.
- **step**: while the update kernel writes `w_{t+1}` (already in registers), accumulate the **rounded stored** `w_{t+1}^2` into a bounded per-worker partial buffer `S_partial[g*W + wid]`. No extra weight read.
- **reduce**: `ine_reduce` (G CTAs, one per group) folds the partials into `S_g` and `r_g = sqrt(S_g/N_g + eps_w)` for the next step. Exact, refreshed every step, no approximation, no stale cache.

Layered reduction keeps the partial buffer sized by worker count `W` (<=512), independent of model size — no per-block FP32 buffer. `SNOR_INE=0` rolls back to the unchanged v4 entry points.

### Result: full width 3.49 B (double order, 16 steps)

| Order | v4 (full-scan) | v5 INE | Delta |
|---|---:|---:|---:|
| 1 | 1.722 s | 1.614 s | -6.3% |
| 2 | 1.677 s | 1.601 s | -4.5% |
| **median** | **1.6995 s** | **1.6075 s** | **-5.41%** |

Max abs loss difference 0.0; peak ~12.86 GB both arms. Regression gate (`INE median <= v4 + 3%`): **PASS**. Full width keeps its ~2x advantage over native Adafactor and is not sacrificed.

Re-run on the final v6 binary (all three features compiled in, defaults applied): v4 median **1.667 s** vs INE **1.600 s** (-4.02%, double order o1 1.605/1.673, o2 1.595/1.661, loss diff 0.0, peak 12.85 GB) — no regression from the v6 additions. Raw: `data/ab_ine_fullwidth_v6_20261212.json`.

### Result: URSA-0.6B small teacher (double order, 20 steps)

| Arm | Order 1 | Order 2 | Median | vs Adafactor |
|---|---:|---:|---:|---:|
| Native Adafactor | 0.1128 s | 0.1096 s | 0.1112 s | baseline |
| v4 BLAPO-S (full-scan) | 0.2890 s | 0.2883 s | 0.2886 s | +159.6% |
| **v5 INE-S** | **0.0361 s** | **0.0361 s** | **0.0361 s** | **-67.5% (3.08x faster)** |

INE removes the 253 ms full-scan kernel entirely, leaving only the fused update (~36 ms). This is the first result where a complete URSA optimizer step is well below Adafactor. The gain is consistent across both orders and is explained by the kernel profile above, not a measurement artifact.

### Exactness audit (`data/ine_parity_rounded.log`)

| Check | Result |
|---|---|
| Step-by-step `S_g` vs full rescan (fp32 / bf16 / fp16, 20 steps) | max_rel 1.1–1.2e-07 |
| NaN/Inf block skip | cache stays finite, rel_drift 1.19e-07, healthy blocks keep updating |
| `grad=None` | rel_drift 1.19e-07 |
| External weight edit + `recalib()` | rel_drift 0 |

**bf16/fp16 correctness**: the norm cache accumulates the value after dtype rounding (`b_stored()`), not the pre-round FP32 result. Tracking the unrounded value makes the cache drift systematically from the stored weights; this was found and fixed before shipping.

### ISA audit (`native/blapo_isa_v5.s`)

- 11 kernels: `amdhsa_private_segment_fixed_size 0` and `amdhsa_enable_private_segment 0` (no scratch spill).
- 121 `v_fma_f32` instructions (FMA is really emitted).
- `blapo_s_fused_ine` LDS = 37,908 B — on gfx1100 (64 KB LDS/CU) this caps residency at 1 CTA/CU. Documented as the next occupancy Optimization (P2), not hidden.

See `data/ab_ine_fullwidth_20261212.json`, `data/ab_ursa_ine_20261212.json`, `snor/tests/test_ine_parity.py`.

### v6 features: low-LDS, tiled init, global finite gate

| Feature | Env (default) | Measured effect |
|---|---|---|
| Low-LDS BLAPO-S | `SNOR_S_LOWLDS=1` (ON) | ISA LDS 37,908 -> 5,140 B (-86%); URSA step 0.0363 -> **0.0211 s (-41.9%)** |
| Tiled group-norm init | `SNOR_TILED_INIT=1` (ON) | init 0.87 -> **0.19 ms (-78.4%)**; init/recalib only |
| Global finite gate | `SNOR_GLOBAL_FINITE=0` (OFF) | spec §7 all-or-nothing `F_t`; URSA step 0.0211 -> 0.5466 s (**+2497%**) |

The global finite gate is implemented (device-global flag, no GPU->CPU sync,
`snor_blapo_finite_or()` cross-rank hook) and passes
`snor/tests/test_global_finite_gate.py` (NaN -> params/v/d/T/S/rgroup all
byte-identical). It is **default OFF by measurement**: the extra full
finite-scan pass reintroduces the exact full-weight traversal INE removes, at a
~26x step cost. Enable only when strict all-or-nothing semantics outweigh
throughput. `SNOR_S_LOWLDS=0` / `SNOR_TILED_INIT=0` roll back the other two.

## Caveats

- 16-step full-width evidence is shorter than a production run; longer training and visual QA are still required before switching the default optimizer.
- A single-step loss difference (URSA max abs 0.08) is not an optimizer-quality verdict. Use held-out validation loss at matched token budget and time-to-target, as defined in `CONVERGENCE_PROTOCOL.md`.
- `order1` peak memory for SNOR is 12.89 GB (includes a 127 MB zero-grad safety buffer added after the audit).
- Numbers are specific to gfx1100 / ROCm 7.1 / Windows; CUDA is not implemented.
