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

## Caveats

- 16-step full-width evidence is shorter than a production run; longer training and visual QA are still required before switching the default optimizer.
- A single-step loss difference (URSA max abs 0.08) is not an optimizer-quality verdict. Use held-out validation loss at matched token budget and time-to-target, as defined in `CONVERGENCE_PROTOCOL.md`.
- `order1` peak memory for SNOR is 12.89 GB (includes a 127 MB zero-grad safety buffer added after the audit).
- Numbers are specific to gfx1100 / ROCm 7.1 / Windows; CUDA is not implemented.
