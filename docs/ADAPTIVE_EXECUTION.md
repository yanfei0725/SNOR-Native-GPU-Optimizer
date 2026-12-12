# BLAPO Adaptive Execution (English)

## Problem statement (2026-12-12)

The original SNOR/BLAPO result was measured on a dense 3.49B full-width model and does not extrapolate to small parameter sets. On URSA-0.6B (661M trainable params) the six-kernel path costs 0.293 s/step versus 0.113 s for native Adafactor. The question was whether this is small-workload inefficiency, and if so which part.

## Measured evidence

| Metric | URSA-0.6B | Qwen3-VL language last 2 layers |
|---|---:|---:|
| Trainable params | 661,312,512 | 385,896,960 |
| Parameter tensors | 310 | 23 |
| Logical blocks | 484,111 | 147,465 |
| Mean params / block | 1,366 | 2,617 |
| Max block | 4,096 | 4,096 |
| Tensor size min / p50 / p90 / max | 128 / 1,048,576 / 3,145,728 / 220,845,056 | 128 / 4,194,304 / 50,331,648 / 50,331,648 |
| Blocks < one CTA (256 threads) | 0.01% | 0.00% |
| Blocks < one wave (42 CUs) | 0.00% | 0.00% |
| Estimated traffic, 6-kernel path | 7.95 GB | 4.64 GB |
| Estimated traffic, fused path | 5.30 GB | 3.09 GB |
| State bytes, 6-kernel / fused | 14.5 MB / 11.6 MB | 4.4 MB / 3.5 MB |

Conclusion: this is **not** CTA under-fill and not optimizer-state memory pressure. It is a weight-streaming reduction problem. Every step must read all weights once to compute group RMS; the current six-kernel implementation pays extra full-weight/gardi disasters in separate stages.

## Per-kernel probe

HIP events are embedded in the DLL and off by default. Set `BLAPO_PROFILE=1`, call `snor_blapo_profile_get()` after `torch.cuda.synchronize()`, and read:

- `out[0]`: kernel count
- `out[1..6]`: kernel durations in ms
- `out[7..12]`: gaps after each kernel in ms
- `out[15]`: total span in ms

URSA six-kernel profile:

| Kernel | Duration |
|---|---:|
| rg_reset | 0.021 ms |
| rg_tile (group RMS) | **258.594 ms** |
| rg_final | 0.002 ms |
| block_stats (dual stats + state) | 20.025 ms |
| group_d | 0.001 ms |
| update | 12.841 ms |
| Launch gaps total | 0.057 ms |
| Span | 291.548 ms |

URSA BLAPO-S profile:

| Kernel | Duration |
|---|---:|
| one-pass group RMS | **253.164 ms** |
| fused stats/state/update | 38.209 ms |
| Launch gap | 0.003 ms |
| Span | 291.386 ms |

GPU busy ratio is >99.9%. HIP Graph replay would not help: launch gaps are ~0.02% of span. Scratch/spill remains zero in generated GCN ISA (`amdhsa_private_segment_fixed_size=0`, `amdhsa_enable_private_segment=0`).

## Implemented execution paths

- **large** (default for dense big models): existing six-kernel grid-stride pool with hierarchical tree reduction. Required for full-width 3.49B; measured 1.63–1.74 s/step vs Adafactor 3.25–3.34 s/step.
- **small** (BLAPO-S): two-kernel path. Kernel 1 computes group RMS in one pass with a last-CTA finalization counter. Kernel 2 has one CTA per logical block and performs stats, clipping, state update, coefficient, trust bound, decay and parameter update in registers/shared memory. Group `d` uses a double buffer and host pointer swap, preserving the "all blocks read old d" semantics without a third kernel.
- **ada fallback** (default for small workloads): native `torch.optim.Adafactor`. This is enabled at the trainer level when the workload analyzer classifies the plan as small. It is a runtime routing decision, not a different BLAPO formula.

## Controls

| Environment variable | Effect |
|---|---|
| `PYRAGATE_NG_R4_BLAPO=1` | enable BLAPO/SNOR path in the trainer |
| `PYRAGATE_NG_R4_BLAPO_NO_SMALL_FALLBACK=1` | disable the adaptive small-workload fallback (force BLAPO) |
| `SNOR_R4_PATH=auto|large|small` | force the native BLAPO execution path; `auto` uses the analyzer |
| `BLAPO_PROFILE=1` | enable per-kernel HIP event probe (diagnostic only) |
| `BLAPO_WORKERS=512` | set the persistent CTA worker cap |

Rollback is explicit and logged. `SNOR_BLAPO_DLL` can point to the preserved v3 DLL if needed.

## Honest assessment

BLAPO-S preserves the same math but only improves step time by 1.4% on URSA versus the six-kernel path, because the dominant group-RMS weight pass is unchanged. The adaptive fallback to Adafactor is therefore the rational default for small workloads. Further BLAPO-S work would need to reduce the group-RMS weight pass itself (e.g. cached/streaming group RMS with proven equivalence), not just fuse the later stages.
