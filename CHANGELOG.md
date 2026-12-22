# Changelog / 更新日志

All notable changes to SNOR after 2026-12-14 are documented here. This file is
the authoritative record for the **v1.0** release. Earlier history (formula
definition, INE v5, kernel v2 correctness rewrite) stays in `README.md` and
`docs/`.

SNOR 在 2026-12-14 之后的所有重要变更记录于此。本文件是 **v1.0** 版本的权威说明。
更早的历史（公式定义、INE v5、kernel v2 正确性重写）见 `README.md` 与 `docs/`。

---

## [v1.0.0] — 2026-12-22

First tagged release. Consolidates every optimization/fix landed since 2026-12-14.
首个打标签版本。整合 2026-12-14 以来落地的全部优化与修复。

### Added / 新增

- **SRUA — selective FP32 residual for bf16 sub-ULP gates** (2026-12-15).
  Small bf16 scalar gates freeze because sub-ULP updates round to zero (measured:
  0/7 gates changed after convergence). SRUA keeps only a 4-byte FP32 quantization
  residual per registered gate — not a full master — and writes the FP32 delta back
  through a master buffer. 17 blocking tests PASS, including a controlled 0/7 → 7/7
  comparison. Rollback `SNOR_PRECISION_MODE=native`. See `docs/SRUA_PRECISION.md`.
- **`zero_init_abs_step`** (2026-12-17). Absolute step for zero-initialized params
  so the trust cap `rho·max(rw, κ·r_group)` cannot collapse to ~0 when `rw≈0`.
  See `docs/ZEROINIT_ABS_STEP_20261218.md`.
- **WSL / Linux native migration** (2026-12-18). `native/linux/blapo_ffi.so`
  built from `blapo_ffi.cpp` with hipcc 7.17 (gfx1100), ABI 20261214. `_default_native_lib()`
  picks `.so` on Linux, `.dll` on Windows. See `docs/LINUX_WSL_BUILD_20261218.md`.
- **v6 Tiled Group RMS init** (default ON). Splits each tensor into bounded tiles
  so init no longer assigns one CTA to a huge embedding. Init time −78.4%.
  Rollback `SNOR_TILED_INIT=0`.
- **v6 low-LDS BLAPO-S** (default ON). ISA LDS 37.9 KB → 5.1 KB; URSA step −41.9%.
  Rollback `SNOR_S_LOWLDS=0`.
- **min_delta_cap (hyper slot 26)** + **cold-start lock fix** (2026-12-21).
  Two serial deadlocks kept small/zero-init params frozen: (1) T cold-start lock
  `v_opt=0 → T=c_g·√eps≈1e-8 → grad clamped to 1e-8 → v_opt never grows`;
  (2) scale-invariance trap where raising `t_min` alone is cancelled by `c ∝ 1/√m_u`.
  Fix: `t_min 1e-8 → 1e-3` (default) plus absolute `min_delta_cap=0.01` in three
  C++ trust-cap sites. Measured: small param σ=0.001 moved `0.001 → 2.44` in 40 steps
  (~2000×); large-param parity bit-exact. See `docs/COLDEST_START_LOCK_FIX_20261221.md`.
- **This CHANGELOG** and refreshed README/docs index.

### Fixed / 修复

- **Block-matrix cold-start**: small and zero-init params (gates, new layers,
  low-pass heads) no longer freeze under BLAPO. Root cause is documented above;
  scalar/1-element gates are explicitly excluded from BLAPO and routed to AdamW.
- **BF16 sub-ULP gate freeze**: handled by SRUA (orthogonal to the cold-start fix).
- **Descriptor rebuild / memory arena**: native plan fully prebuilt at `__init__`
  (cold start T1 853 ms → 150 ms), two contiguous GPU arenas replace 11 allocations.

### Verified / 验证

- Native HIP DLL (v5 ABI 20261214) on RX 7900 XT / ROCm 7.0–7.1.
- Cold-start fix: 40-step native A/B, small σ=0.001 `0.001 → 2.44`, large-param parity exact.
- SRUA: 17 blocking tests PASS; INE v5 exactness 20-step `S_g` parity across fp32/bf16/fp16.
- Full-width 3.49B A/B (two orders): BLAPO 1.63–1.74 s/step vs Adafactor 3.25–3.34 s/step
  (−48~50%), loss trajectory max abs diff 0.0002.

### Honest boundaries / 诚实边界

- **CUDA backend is source-adapted, not compiled/tested on NVIDIA.** This machine is AMD
  ROCm with no `nvcc`. `snor/native/blapo_cuda.{cu,cpp}` + `cuda_backend.py` carry the same
  formulation with SM 8.6/8.9/12.0 profiles; needs NV-side build + parity + Nsight.
  See `docs/CUDA_BACKEND_STATUS.md`.
- **Native BLAPO step on 55M low-rank params is ~1.8 ms** (HIP kernel 0.165 ms). A previously
  recorded "15.75 s/step" was a *measurement artifact*: async GPU work was attributed to
  the first host sync inside `opt.step()`. The optimizer is not the bottleneck.

### Rollback switches / 回滚开关

| Switch | Default | Effect |
|---|---|---|
| `SNOR_R4_NATIVE` | 1 | 0 → Python reference path |
| `SNOR_INE` | 1 | 0 → v4 rollback (no incremental norm engine) |
| `SNOR_S_LOWLDS` | 1 | 0 → high-LDS BLAPO-S |
| `SNOR_TILED_INIT` | 1 | 0 → per-tensor init |
| `SNOR_GLOBAL_FINITE` | 0 | 1 → device-global finite gate (~26× cost, off by default) |
| `SNOR_PRECISION_MODE` | srua | `native` → disable SRUA residuals |
| `SNOR_R4_PATH` | auto | `large`/`small` force fused kernel path |

 scalar/1-element gates: always AdamW with FP32 master, never BLAPO.
