# Incremental Norm Engine (INE) — unified group-norm maintenance (v5)

## Why this exists

BLAPO needs the group RMS `r_g = sqrt(S_g/N_g + eps_w)` at every step, where
`S_g = sum_{i in g} w_i^2`. Until v4, both execution paths recomputed `S_g` by
scanning **every weight** each step:

- six-kernel path: `blapo_rg_reset` + `blapo_rg_tile` + `blapo_rg_final`
- BLAPO-S path: `blapo_s_group_rms`

Profiling showed this scan is the dominant cost: on URSA-0.6B it is **253 ms of a
291 ms step (87%)**; at full width it streams ~7 GB of bf16 weights per step.
Making the scan faster (tiling) only improves a cost that should not exist.

INE removes the scan from the steady-state step entirely. It is a **shared
subsystem**: both BLAPO-S (small/fragmented) and BLAPO-L (large/dense) call the
same INE math with different reduction backends.

## Math and invariants

```
init:   S_g <- sum_i w_i^2                       (one full pass, once)
step t: r_g <- sqrt(S_g/N_g + eps_w)             (read by trust bound)
        w_{t+1} = a*w_t - eta*c*u                (update kernel, FP32)
        P += stored(w_{t+1})^2                   (accumulated in registers)
        S_g <- reduce(P)                         (next step's exact norm)
```

- **Exact, not approximate.** No EMA, no "refresh every K steps". The cache is
  rewritten every step from the actual write-back values.
- **Dtype-correct.** `stored(v)` applies bf16/fp16 rounding before squaring. The
  cache must match the weight that is really in memory; tracking the unrounded
  FP32 `nw` causes systematic drift (found and fixed during the audit).
- **Finite-skip consistent.** If a block skips its update (`w` unchanged), its
  partial is `stored(w)^2` of the unchanged weight. Params, optimizer state and
  norm cache therefore stay in sync without an extra barrier.

## Reduction topology (layered, bounded)

1. **Level 1 (inside update kernel, no buffer):** each CTA accumulates
   `tacc[g] += stored(w_new)^2` in registers over all blocks it owns, then one
   per-group block reduction + `atomicAdd` into `S_partial[g*W + wid]`.
2. **Level 2 (`blapo_ine_reduce`, G CTAs):** reduce the `W` partials per group to
   `S_group[g]` and `rgroup[g]`, then zero `S_partial` for the next step.

The partial buffer is `G x W` FP32 with `W <= 512` worker slots — sized by the
worker count, **not** by parameter count. No per-logical-block FP32 buffer is
materialised (the full-width model has 2,286,096 logical blocks; a per-block
partial buffer would be wasteful).

## Backends (same math, different execution)

| Path | Update backend | Step kernels |
|---|---|---|
| BLAPO-L (large) | `blapo_update_ine` + `blapo_group_d` + `blapo_block_stats` | 4 (block_stats, group_d, update_ine, ine_reduce) |
| BLAPO-S (small) | `blapo_s_fused_ine` (one CTA per logical block) | 2 (s_fused_ine, ine_reduce) |

v4 six-kernel / two-kernel entry points are retained unchanged. `SNOR_INE=0`
selects them; the DLL version gate (`5*1e6+20261214`) refuses stale binaries.

## Invalidation / recalibration

The norm cache is maintained by the update stream, so normal training needs no
manual action. It must be rebuilt when weights are changed **outside** the
optimizer: checkpoint load, EMA/weight swap, weight interpolation, or a change
in the parameter-group composition. Call `plan.recalib(ext)` (exposed through
the optimizer) to run the one-shot full scan again. `grad=None` parameters use a
zero-grad buffer and are handled without special-casing.

## Results

See `BENCHMARKS.md` § P0. Summary: full width 1.6995 -> 1.6075 s (-5.41%,
regression gate PASS, loss diff 0); URSA-0.6B 0.2886 -> 0.0361 s (-67.5%) and
**3.08x faster than native Adafactor**. Exactness across fp32/bf16/fp16 at
~1.1e-7 relative drift; NaN skip / grad=None / recalib all consistent.

## Verification

```bash
# requires Windows ROCm, HIP_VISIBLE_DEVICES=1, RX 7900 XT
python snor/tests/test_ine_parity.py
python nextgen/tests/ab_ine_fullwidth_20261212.py
python nextgen/tests/ab_ursa_ine_20261212.py
```

ISA: `native/blapo_isa_v5.s` (11 kernels, zero private segment, 121 FMA).

## Deferred work (honest status)

The following are real, tracked items — not claimed as done:

1. **Global finite gate (P4).** Spec §7 requires all-or-nothing `F_t` with
   cross-rank OR; the kernels currently use per-block skip. A separate
   correctness change (new device flag kernel + distributed semantics).
2. **Tensor-internal tiled reduction.** With INE the per-step scan is gone, so
   this now only affects the one-shot init (~20 ms at full width). Useful for
   the v4 rollback path, lower priority under v5.
3. **Dynamic grid / worker count.** 512 workers is a fixed default; URSA has
   484,111 logical blocks (~946 blocks/CTA serial). Tune against CU count and
   block size with isolated baselines before combining.
4. **BLAPO-S occupancy.** `blapo_s_fused_ine` uses 37,908 B LDS -> 1 CTA/CU on
   gfx1100. Reorganise `sg/sw` scratch to raise residency.
5. **Tile-Native dataflow / minimum-traffic model / RDNA3-specific ISA tuning.**
   Research directions; not implemented. Do not port CDNA assumptions (e.g.
   global-to-LDS builtins) to gfx1100.
