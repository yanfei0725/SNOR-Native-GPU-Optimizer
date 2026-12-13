// BLAPO-R4 native HIP kernels (v3: precision-tuned).
// Python is a glue layer only: static descriptors + ONE FFI call per step.
//
// Precision policy (per user spec):
//   FP32 (must): v_opt, d_opt/d_raw(group), gradient, reduction partials,
//                norm/RMS accumulators, all update arithmetic (FMA).
//   BF16 (storage only): v_raw, update_rms, raw_energy(telemetry).
//                        v_raw EMA is accumulated in FP32, then cast to BF16;
//                        read back via float() before use.
//   INT32: descriptor integer indices (split from 64-bit pointer array).
//   No temporary tensor materialisation: clipped grad / u / delta / decay
//   all computed in registers inside the update kernel.
#include <hip/hip_runtime.h>
#include <hip/hip_bfloat16.h>
#include <hip/hip_fp16.h>

typedef unsigned long long u64;
#define BLAPO_API extern "C" __attribute__((dllexport))

// ---- 2026-12-13 等价重排开关（置 0 重编译即回滚到原写法，用于 A/B）----
// SNOR_SQRT_THRESHOLD: 阈值在平方域比较，两次 sqrt + 两次 max -> 一次 sqrt。
//   数学等价；float32 实测与直接写法逐位相同（max_rel = 0.000e+00）。
// SNOR_FUSED_LAMBDA: 把逐元素的 gc*inv 合并进标量 λ = lr*c*inv，
//   每元素省一次乘法。数学等价；float32 max_rel = 1.18e-07（舍入级）。
#ifndef SNOR_SQRT_THRESHOLD
#define SNOR_SQRT_THRESHOLD 1
#endif
#ifndef SNOR_FUSED_LAMBDA
#define SNOR_FUSED_LAMBDA 1
#endif
// SNOR_ALERT_XMUL: 告警判据 h=(v_raw+eps)/(v_opt+eps) > tau_h 改成交叉相乘
//   v_raw+eps > tau_h*(v_opt+eps)。分母严格 >= eps > 0，实数下严格等价；
//   每 block 省一次浮点除法。float 下非逐位等价（边界舍入），由 parity 覆盖。
#ifndef SNOR_ALERT_XMUL
#define SNOR_ALERT_XMUL 1
#endif
// SNOR_INE_EXCL: 当 gridDim.x == W 时，每个 (group, worker) 槽位只有唯一写入者，
//   atomicAdd 降级为普通 store，且 reduce kernel 不再清零 partial（下一有效步
//   全槽位覆盖）。不满足 gridDim.x == W 时运行时自动退回 atomicAdd + 清零。
#ifndef SNOR_INE_EXCL
#define SNOR_INE_EXCL 1
#endif
// SNOR_INE_TOUCHED: CTA 只对实际触及的 group 做 LDS 归约与同步，其余 group
//   直接写 0（exclusive 模式）或跳过（atomic 模式）。省掉无效的 8 轮归约+sync。
#ifndef SNOR_INE_TOUCHED
#define SNOR_INE_TOUCHED 1
#endif
// SNOR_WD0: weight_decay == 0 的参数组（host 精确判定，写入 hyper[19]）
//   跳过 a_g 乘法：w' = fma(-λ, g_c, w)。a_g 恰为 1.0f 时 w*1.0f 在 IEEE 下
//   精确等于 w，故本改写**逐位等价**，不是近似。
#ifndef SNOR_WD0
#define SNOR_WD0 1
#endif
// SNOR_TRUST_SQ: Trust radius 平方域化。dcap = rho*max(rw, kappa*rg)，
//   其中 rw = sqrt(max(rw2m+eps_w, 0))。令 A = max(rw2m+eps_w, kappa^2*rg^2)，
//   则 dcap^2 = rho^2*A，判据 m_u <= dcap^2 可直接在平方域比较，
//   非激活分支不再需要算 sqrt。激活分支用 rho*sqrt(A)。
//   注意：比较从 (rho*max(rw,kappa*rg))^2 改成 rho^2*A，浮点舍入不同，
//   边界 block 可能翻转，必须用 parity 量化。
#ifndef SNOR_TRUST_SQ
#define SNOR_TRUST_SQ 1
#endif
// SNOR_MFO1: Trust 系数与预条件合并（MFO-1）。
//   D = vhat + eps, B = D + eps_c, E = D + eps, m_u = q_c / B。
//   原路径分别算 c 与 inv=rsqrt(E)，最终只用到乘积 s = c*inv。
//   激活分支（m_u > dcap^2）且 eps_c == eps（即 B == E）时：
//     s = dcap*rsqrt(m_u+eps_c) * rsqrt(B) = dcap*rsqrt(q_c + eps_c*B)
//   两个 rsqrt 合成一个，且不再需要 m_u。非激活分支 s = rsqrt(B) 不变。
//   eps_c != eps 时不启用（host 按组判定写 hyper[20]），仍走原式：
//   一般式 s = dcap*sqrt(B/(E*(q_c+eps_c*B))) 仍含除法，没有收益。
// SNOR_MFO2: Trust 激活判断平方域化（MFO-2）。
//   m_u <= dcap^2  <=>  q_c <= dcap^2 * B   （仅需 B > 0，由 fmaxf(d_safe) 保证）
//   免去为判断而单独计算 m_u 的除法。
#ifndef SNOR_MFO1
#define SNOR_MFO1 1
#endif
#ifndef SNOR_MFO2
#define SNOR_MFO2 1
#endif

// Parameter tensor load/store by dtype code (0=fp32, 1=bf16, 2=fp16)
__device__ __forceinline__ float b_load(const void* p, int i, int dtype) {
    if (dtype == 0) return reinterpret_cast<const float*>(p)[i];
    if (dtype == 1) return float(reinterpret_cast<const hip_bfloat16*>(p)[i]);
    return __half2float(reinterpret_cast<const __half*>(p)[i]);
}
__device__ __forceinline__ void b_store(void* p, int i, float v, int dtype) {
    if (dtype == 0) { reinterpret_cast<float*>(p)[i] = v; }
    else if (dtype == 1) { reinterpret_cast<hip_bfloat16*>(p)[i] = hip_bfloat16(v); }
    else { reinterpret_cast<__half*>(p)[i] = __float2half(v); }
}
// BF16 storage helpers for v_raw / telemetry (arithmetic stays FP32)
__device__ __forceinline__ float bload_bf(const void* p, int i) {
    return float(reinterpret_cast<const hip_bfloat16*>(p)[i]);
}
__device__ __forceinline__ void bstore_bf(void* p, int i, float v) {
    reinterpret_cast<hip_bfloat16*>(p)[i] = hip_bfloat16(v);
}
// v5 INE: value EXACTLY as it lands in storage (dtype rounding applied).
// The norm cache MUST track the stored weight, not the pre-round FP32 value,
// otherwise bf16/fp16 params drift from the full-rescan reference every step.
__device__ __forceinline__ float b_stored(float v, int dtype) {
    if (dtype == 1) return float(hip_bfloat16(v));
    if (dtype == 2) return __half2float(__float2half(v));
    return v;
}

// ---- descriptor: pointers (int64) + indices (int32), split ----
// pointer array I (stride 6): 0 p, 1 grad, 2 v_opt(fp32), 3 v_raw(bf16),
//                             4 T(fp32), 5 coef(fp32)
// index array  X (stride 6, all INT32-safe): 0 n, 1 dtype, 2 k, 3 nblocks,
//                             4 block_off, 5 gid
// NOTE: no elem_off/total_elem -- full-model element prefix (3.49e9) overflows
// int32. Group RMS is computed per-block (block_off ~1.46e6, int32-safe).
#define B_I_STRIDE 6
#define B_X_STRIDE 6
#define B_H_STRIDE 24
// hyper: 0 lr, 1 beta_o, 2 beta_r, 3 eps, 4 eps_c, 5 d_safe, 6 a_g,
//        7 rho, 8 cap_max, 9 t_min, 10 kappa, 11 tau_s, 12 tau_h,
//        13 delta_rate, 14 tmax, 15 c_g, 16 c_r, 17 alpha, 18 eps_w,
//        19 wd0_flag, 20 epsc_eq_eps_flag,
//        21 cx_lambda_max, 22 cx_ramp (r_t), 23 reserved
// BLAPO-CX: lambda_max=0 or ramp=0 -> identity (strict BLAPO equivalence).
__device__ __forceinline__ float b_cx_denom(float denom, float q_clip, float eps,
                                             float lambda_max, float ramp) {
    if (lambda_max <= 0.0f || ramp <= 0.0f) return denom;
    float ratio = q_clip / fmaxf(q_clip + denom + eps, eps);
    float lambda = fminf(lambda_max, ramp * ratio);
    // fmaf form: D* = D + lambda*(q_c - D)
    return fmaf(lambda, q_clip - denom, denom);
}

// BLAPO-CX FIX: repaired QAP as a bounded multiplier on the FINAL step.
// Old b_cx_denom was a mathematical no-op: c*inv = dcap/sqrt(q_c+eps_c*D)
// cancels denom (below float32 ULP).  Feeding q_step only into c (m_u) also
// fails in the c=1 limit branch (the DEFAULT: dcap~0.02, m_u~1).
// The only form effective in BOTH trust branches is a gain on inv:
//     q_step = q_c + lambda*(D - q_c),  gain = sqrt(q_c / q_step)
// Upper side is naturally bounded (q_step >= (1-lambda)q_c -> gain <= 1.1547
// at lambda=0.25).  Lower side is UNBOUNDED when D >> q_c (gradient collapse /
// d_safe dominance), so it is clamped to [0.8, 1.25] -- an unbounded shrink is
// not "bounded gain".  lambda=0 or ramp=0 => gain==1 EXACTLY (bit-exact hot
// start).  EMA state keeps original q_c.  See docs/BLAPO_CX_FIX.md.
__device__ __forceinline__ float b_cx_gain(float q_clip, float denom, float eps,
                                            float lambda_max, float ramp) {
    if (lambda_max <= 0.0f || ramp <= 0.0f) return 1.0f;
    float ratio = q_clip / fmaxf(q_clip + denom + eps, eps);
    float lambda = fminf(lambda_max, ramp * ratio);
    float q_step = fmaf(lambda, denom - q_clip, q_clip);
    float g = rsqrtf(fmaxf(q_step / fmaxf(q_clip, eps), eps));
    return fminf(1.25f, fmaxf(0.8f, g));
}

__device__ __forceinline__ u64 b_i(const long long* I, int t, int k) {
    return (u64)I[t * B_I_STRIDE + k];
}
__device__ __forceinline__ int b_x(const int* X, int t, int k) {
    return X[t * B_X_STRIDE + k];
}
__device__ __forceinline__ float b_h(const float* H, int g, int k) {
    return H[g * B_H_STRIDE + k];
}
__device__ __forceinline__ int b_owner(const int* X, int count, int field, int w) {
    int lo = 0, hi = count - 1;
    while (lo < hi) {
        int mid = (lo + hi + 1) >> 1;
        if (b_x(X, mid, field) <= w) lo = mid; else hi = mid - 1;
    }
    return lo;
}
__device__ __forceinline__ float b_block_sum(float v, float* smem, int tid) {
    smem[tid] = v;
    __syncthreads();
    for (int s = 128; s > 0; s >>= 1) {
        if (tid < s) smem[tid] += smem[tid + s];
        __syncthreads();
    }
    return smem[0];
}

static int g_blapo_workers = 0;
BLAPO_API void snor_blapo_set_workers(int workers) {
    g_blapo_workers = workers > 0 ? workers : 0;
}

// ---- v6 global finite gate (spec §7 all-or-nothing) ----
// Device-global F_t: 1 = all finite (commit), 0 = any non-finite in ANY block
// -> the WHOLE step is skipped (params, v/d/T, coef unchanged). No GPU->CPU
// sync: the flag lives on device and is read at the top of every stage kernel.
// gating is off by default (call gf_reset+gf_scan only when enabled), because
// a full finite scan costs an extra weight/grad pass; end-to-end A/B decides.
__device__ int g_blapo_gfinite = 1;
__global__ void blapo_gf_reset() { g_blapo_gfinite = 1; }
__global__ void blapo_gf_scan(const long long* I, const int* X, int count) {
    __shared__ float sm[256];
    int tid = threadIdx.x;
    float bad = 0.0f;
    for (int t = blockIdx.x; t < count; t += gridDim.x) {
        int n = b_x(X, t, 0), dtype = b_x(X, t, 1);
        const void* gp = (const void*)b_i(I, t, 1);
        const void* pp = (const void*)b_i(I, t, 0);
        for (int i = tid; i < n; i += 256) {
            float g = b_load(gp, i, dtype);
            float w = b_load(pp, i, dtype);
            if (!(isfinite(g) && isfinite(w))) bad += 1.0f;
        }
    }
    sm[tid] = bad;
    __syncthreads();
    for (int s = 128; s > 0; s >>= 1) {
        if (tid < s) sm[tid] += sm[tid + s];
        __syncthreads();
    }
    if (tid == 0 && sm[0] > 0.5f) atomicMin(&g_blapo_gfinite, 0);
}
// Host hook for distributed finite OR (DDP/FSDP): after the cluster-wide
// reduction, call with the combined flag (0 = some rank non-finite). This is
// a low-frequency path (only when a NaN has been observed), not a per-step sync.
BLAPO_API void snor_blapo_finite_or(int rank_flag) {
    int v = rank_flag ? 1 : 0;
    hipMemcpyToSymbol(g_blapo_gfinite, &v, sizeof(int), 0, hipMemcpyHostToDevice);
}
// Enable/disable the global gate. Off by default; each step calls reset+scan
// only when enabled. Rolls back to per-block sentinel semantics when off.
static bool g_gf_enabled = false;
BLAPO_API void snor_blapo_set_global_finite(int on) {
    g_gf_enabled = on != 0;
    // Reset the device flag when toggling so a previous skipped step (F_t=0)
    // does not linger and wrongly skip steps after the gate is disabled.
    int one = 1;
    hipMemcpyToSymbol(g_blapo_gfinite, &one, sizeof(int), 0, hipMemcpyHostToDevice);
}
// gf_begin is defined after blapo_grid (below).

// ---- optional per-kernel profiling (off by default; no sync in step) ----
static bool g_blapo_profile = false;
static bool g_blapo_events_ready = false;
static int g_blapo_profile_nk = 0;
static hipEvent_t g_blapo_ev[14];  // 6 kernels x start/end + overall start/end
BLAPO_API void snor_blapo_set_profile(int on) {
    if (on && !g_blapo_events_ready) {
        for (int i = 0; i < 14; ++i) hipEventCreate(&g_blapo_ev[i]);
        g_blapo_events_ready = true;
    }
    g_blapo_profile = on != 0;
}
// out[0]=kernel count, out[1..6]=kernel durations (ms),
// out[7..12]=gaps between kernels (ms), out[15]=total span (ms).
// Caller must synchronize before calling this (profiling only).
BLAPO_API void snor_blapo_profile_get(float* out) {
    for (int i = 0; i < 16; ++i) out[i] = 0.0f;
    if (!g_blapo_events_ready) return;
    int nk = g_blapo_profile_nk;
    if (nk < 1 || nk > 6) return;
    float prev_end = 0.0f, first_start = 0.0f;
    out[0] = (float)nk;
    for (int k = 0; k < nk; ++k) {
        float s = 0.0f, e = 0.0f;
        hipEventElapsedTime(&s, g_blapo_ev[12], g_blapo_ev[2 * k]);
        hipEventElapsedTime(&e, g_blapo_ev[12], g_blapo_ev[2 * k + 1]);
        if (k == 0) {
            first_start = s;
            out[7] = 0.0f;
        } else {
            out[7 + k] = s - prev_end;
        }
        out[1 + k] = e - s;
        prev_end = e;
    }
    float total = 0.0f;
    hipEventElapsedTime(&total, g_blapo_ev[12], g_blapo_ev[13]);
    out[15] = total - first_start;
}

inline void prof_mark(int idx) {
    if (g_blapo_profile) hipEventRecord(g_blapo_ev[idx], 0);
}
inline void prof_begin() {
    if (!g_blapo_profile) return;
    g_blapo_profile_nk = 0;
    hipEventRecord(g_blapo_ev[12], 0);
}
inline void prof_end() {
    if (g_blapo_profile) hipEventRecord(g_blapo_ev[13], 0);
}
inline void prof_kernel_begin(int k) {
    prof_mark(2 * k);
    if (g_blapo_profile && g_blapo_profile_nk < k + 1) g_blapo_profile_nk = k + 1;
}
inline void prof_kernel_end(int k) { prof_mark(2 * k + 1); }

// Binary identity: kernel version + ABI + precision layout. Python validates
// this before use so a stale/incompatible DLL is never silently reused.
// version 4: BLAPO-S two-kernel fused path + d double buffer + event probe.
// version 5: INE shared incremental norm engine (partial-sum based group RMS).
//            v4 entry points are retained unchanged for rollback.
#define BLAPO_KERNEL_VERSION 5
#define BLAPO_ABI_HASH 20261214
// v6 additions keep version 5 base ABI for v4/v5 rollback compatibility;
// tiled-init / low-LDS / global-finite entries are feature-gated by exports.
BLAPO_API int snor_blapo_version() {
    return BLAPO_KERNEL_VERSION * 1000000 + BLAPO_ABI_HASH;
}
BLAPO_API int snor_blapo_abi_hash() { return BLAPO_ABI_HASH; }
inline int blapo_grid(int total_work) {
    int g = g_blapo_workers > 0 ? g_blapo_workers : 512;
    if (g > total_work) g = total_work;
    return g < 1 ? 1 : g;
}
// Called at the top of every step FFI: reset F_t to 1, then scan all grad/weight
// for finiteness. Grid-stride over tensors; one extra read pass (measured in A/B).
static inline void gf_begin(const long long* I, const int* X, int count) {
    if (!g_gf_enabled) return;
    blapo_gf_reset<<<1, 1, 0, 0>>>();
    blapo_gf_scan<<<blapo_grid(count), 256, 0, 0>>>(I, X, count);
}

// ---- group RMS ----
__global__ void blapo_rg_reset(float* rsum, int G) {
    int i = threadIdx.x;
    if (i < G) rsum[i] = 0.0f;
}
// Group RMS via per-PARAMETER traversal (no prefix sums at all -> int32-safe).
// Grid-stride over the count parameters; each CTA reduces w^2 within a param
// (param numel is int32-safe), then one atomicAdd per (CTA, group).
// This is the correct, non-buggy path: v2's element-prefix total_elem=3.49e9
// overflowed int and silently skipped this reduction.
__global__ void blapo_rg_tile(const long long* I, const int* X, int count,
                              float* rsum, int G) {
    __shared__ float sm[8][256];
    int tid = threadIdx.x;
    float acc[8];
#pragma unroll
    for (int g = 0; g < 8; ++g) acc[g] = 0.0f;
    for (int t = blockIdx.x; t < count; t += gridDim.x) {
        int n = b_x(X, t, 0);           // single-param numel, int32-safe
        int dtype = b_x(X, t, 1);
        int g = b_x(X, t, 5);
        const void* pp = (const void*)b_i(I, t, 0);
        float mine = 0.0f;
        for (int i = tid; i < n; i += 256) {
            float w = b_load(pp, i, dtype);
            mine += w * w;
        }
        if (g >= 0 && g < 8) acc[g] += mine;
    }
#pragma unroll
    for (int g = 0; g < G; ++g) {
        float s = b_block_sum(acc[g], sm[g], tid);
        if (tid == 0) atomicAdd(&rsum[g], s);
    }
}
__global__ void blapo_rg_final(const float* rsum, const float* rcount,
                               const float* H, float* rgroup, int G) {
    int g = threadIdx.x;
    if (g >= G) return;
    float mean = rsum[g] / fmaxf(rcount[g], 1.0f);
    rgroup[g] = sqrtf(fmaxf(mean + b_h(H, g, 18), 0.0f));
}

// ---- v6 Tiled Group RMS (tensor-internal parallelism) ----
// v4's blapo_rg_tile assigns ONE CTA per parameter tensor; a 220M-element
// embedding is scanned by a single CTA (256 threads, ~860k iterations).
// This kernel splits every tensor into bounded tiles so many CTAs share the
// scan. Descriptor TD (int32, stride 4) is built ONCE by Python glue:
//   {entry_idx, elem_start, elem_len, gid}
// elem_start is within a single tensor -> int32-safe (max tensor 220M << 2^31).
// No global element prefix (the 3.49e9 overflow bug stays avoided). Each CTA
// accumulates per-group sums over its assigned tiles, then one atomicAdd per
// group into rsum. Used ONLY by one-shot init / recalib, not the steady step.
__global__ void blapo_rg_tiled(const long long* I, const int* X, const int* TD,
                               int total_tiles, float* rsum, int G) {
    __shared__ float sm[8][256];
    int tid = threadIdx.x;
    float acc[8];
#pragma unroll
    for (int g = 0; g < 8; ++g) acc[g] = 0.0f;
    for (int t = blockIdx.x; t < total_tiles; t += gridDim.x) {
        int e = TD[t * 4 + 0];
        int start = TD[t * 4 + 1];
        int len = TD[t * 4 + 2];
        int g = TD[t * 4 + 3];
        int n = b_x(X, e, 0);
        int dtype = b_x(X, e, 1);
        const void* pp = (const void*)b_i(I, e, 0);
        float mine = 0.0f;
        for (int i = tid; i < len; i += 256) {
            int idx = start + i;
            if (idx < n) {
                float w = b_load(pp, idx, dtype);
                mine += w * w;
            }
        }
        if (g >= 0 && g < 8) acc[g] += mine;
    }
#pragma unroll
    for (int g = 0; g < G; ++g) {
        float s = b_block_sum(acc[g], sm[g], tid);
        if (tid == 0 && s != 0.0f) atomicAdd(&rsum[g], s);
    }
}

// ---- stage A: block stats + v update + coef ----
// v_raw stored BF16: EMA accumulated in FP32, cast to BF16 on store,
// reloaded via float() for h computation. v_opt/T/coef stay FP32.
__global__ void blapo_block_stats(const long long* I, const int* X, int count,
                                  const float* H, const float* rgroup,
                                  const float* dopt, const float* draw,
                                  void* diag, int diag_on, int total_blocks) {
    if (g_blapo_gfinite == 0) return;   // global finite gate
    __shared__ float sm_clip[256], sm_raw[256], sm_w2[256], sm_sat[256], sm_bad[256];
    __shared__ float s_T, s_alpha;
    int tid = threadIdx.x;
    for (int b = blockIdx.x; b < total_blocks; b += gridDim.x) {
        int t = b_owner(X, count, 4, b);
        int local = b - b_x(X, t, 4);
        int n = b_x(X, t, 0);
        int k = b_x(X, t, 2);
        int dtype = b_x(X, t, 1);
        int g = b_x(X, t, 5);
        int start = local * k;
        int cnt = min(k, n - start);
        void* gp = (void*)b_i(I, t, 1);
        void* pp = (void*)b_i(I, t, 0);
        float* vo = (float*)b_i(I, t, 2);
        void* vr = (void*)b_i(I, t, 3);   // BF16
        float* tp = (float*)b_i(I, t, 4);

        float lr = b_h(H, g, 0);
        float beta_o = b_h(H, g, 1), beta_r = b_h(H, g, 2);
        float eps = b_h(H, g, 3), eps_c = b_h(H, g, 4), d_safe = b_h(H, g, 5);
        float rho = b_h(H, g, 7), cap_max = b_h(H, g, 8), t_min = b_h(H, g, 9);
        float kappa = b_h(H, g, 10), tau_s = b_h(H, g, 11), tau_h = b_h(H, g, 12);
        float delta_rate = b_h(H, g, 13), tmax = b_h(H, g, 14);
        float c_g = b_h(H, g, 15), c_r = b_h(H, g, 16), alpha = b_h(H, g, 17);
        float rg = rgroup[g];

        float v_opt, v_raw, d_old_o, d_old_r, Tp;
        if (tid == 0) {
            v_opt = vo[b];
            v_raw = bload_bf(vr, b);          // BF16 -> FP32
            d_old_o = dopt[g]; d_old_r = draw[g]; Tp = tp[b];
            float vhat_o = v_opt / fmaxf(d_old_o, d_safe);
            float vhat_r = v_raw / fmaxf(d_old_r, d_safe);
            float T_init = fmaxf(t_min, kappa * rg);
#if SNOR_SQRT_THRESHOLD
            // 平方域：sqrt(max(cg^2*(vhat_o+eps), cr^2*(vhat_r+eps), T_init^2))
            float T_target = sqrtf(fmaxf(fmaxf(c_g * c_g * fmaxf(vhat_o + eps, 0.0f),
                                               c_r * c_r * fmaxf(vhat_r + eps, 0.0f)),
                                          T_init * T_init));
#else
            float T_base = c_g * sqrtf(fmaxf(vhat_o + eps, 0.0f));
            float T_target = fmaxf(fmaxf(T_base,
                                        c_r * sqrtf(fmaxf(vhat_r + eps, 0.0f))),
                                   T_init);
#endif
            T_target = fminf(T_target, tmax);
            float T0 = fmaxf(Tp, t_min);
            float T = (T_target > T0) ? fminf(T_target, T0 * (1.0f + delta_rate))
                                      : fmaxf(T_target, T0 * (1.0f - delta_rate));
            T = fminf(fmaxf(T, t_min), tmax);
            s_T = T; s_alpha = alpha;
        }
        __syncthreads();
        float T = s_T;

        float qc = 0, qr = 0, rw2 = 0, sat = 0, bad = 0;
        for (int j = tid; j < k; j += 256) {
            int i = start + j;
            if (i < n) {
                float gv = b_load(gp, i, dtype);
                float wv = b_load(pp, i, dtype);
                float gc = fminf(fmaxf(gv, -T), T);
                qc += gc * gc; qr += gv * gv; rw2 += wv * wv;
                sat += (fabsf(gv) > T) ? 1.0f : 0.0f;
                if (!(isfinite(gv) && isfinite(wv))) bad += 1.0f;
            }
        }
        float sc = b_block_sum(qc, sm_clip, tid);
        float sr = b_block_sum(qr, sm_raw, tid);
        float sw = b_block_sum(rw2, sm_w2, tid);
        float ss = b_block_sum(sat, sm_sat, tid);
        float sb = b_block_sum(bad, sm_bad, tid);
        float inv_cnt = 1.0f / fmaxf((float)cnt, 1.0f);
        float q_clip = sc * inv_cnt, q_raw = sr * inv_cnt, rw2m = sw * inv_cnt;
        float sat_m = ss * inv_cnt;
        bool finite_ok = (sb < 0.5f);

        if (tid == 0) {
            float* cf = (float*)b_i(I, t, 5);
            tp[b] = finite_ok ? T : Tp;
            if (finite_ok) {
                float v_opt_n = fmaf(beta_o, v_opt, (1.0f - beta_o) * q_clip);
                // FP32 EMA first, then cast to BF16 for storage
                float v_raw_n = fmaf(beta_r, v_raw, (1.0f - beta_r) * q_raw);
                vo[b] = v_opt_n;
                bstore_bf(vr, b, v_raw_n);   // FP32 -> BF16 storage
                float d_new_o = fmaf(beta_o, d_old_o, (1.0f - beta_o));
                float vhat = v_opt_n / fmaxf(d_new_o, d_safe);
                float denom = vhat + eps;
                // BLAPO-CX FIX: bounded gain on the final inv (see b_cx_gain).
                // q_clip / denom / m_u / c keep their ORIGINAL BLAPO values;
                // cx_gain is applied to _mfo_inv after the branch below, so the
                // step changes in BOTH trust branches.  lambda=0 -> gain==1.
                float cx_gain = b_cx_gain(q_clip, denom, eps,
                                          b_h(H, g, 21), b_h(H, g, 22));
                float m_u = q_clip / (denom + eps_c);
#if SNOR_TRUST_SQ
                // A = max(rw2m + eps_w, kappa^2*rg^2) >= 0，dcap^2 = rho^2*A。
                // 非激活分支因此不再需要独立的 sqrt（rw 只为 dcap 服务）。
                float _A = fmaxf(rw2m + b_h(H, g, 18), kappa * kappa * rg * rg);
                float _dcap2 = rho * rho * _A;
#else
                float rw = sqrtf(fmaxf(rw2m + b_h(H, g, 18), 0.0f));
                float dcap = rho * fmaxf(rw, kappa * rg);
                float _dcap2 = dcap * dcap;
#endif
#if SNOR_MFO2
                // MFO-2：m_u <= dcap^2 <=> q_c <= dcap^2 * B（B>0 由 fmaxf(d_safe) 保证）
                bool _active = (q_clip > _dcap2 * (denom + eps_c));
#else
                bool _active = (m_u > _dcap2);
#endif
                // c 与 _mfo_inv 必须声明在 #if 之外：关闭 MFO1 时下面的
                // 回滚分支仍要写它们，否则 -DSNOR_MFO1=0 直接编译失败
                // （实测 undeclared identifier 'c'）。
                float c;
                float _mfo_inv;
#if SNOR_MFO1
                // MFO-1：eps_c == eps（B == E）时把 c*inv 合成单个 rsqrt
                if (b_h(H, g, 20) > 0.5f) {                 // host 判定 eps_c == eps
                    float _B = denom + eps_c;
                    if (!_active) {
                        c = 1.0f;
                        _mfo_inv = rsqrtf(fmaxf(_B, 0.0f));
                    } else {
#if SNOR_TRUST_SQ
                        float _dcap = rho * sqrtf(_A);
#else
                        float _dcap = dcap;
#endif
                        // s_raw = dcap * rsqrt(q_c + eps_c*B)；与 cap_max 截断结合：
                        // s = min(s_raw, cap_max*rsqrt(B))
                        float _s_raw = _dcap * rsqrtf(fmaxf(q_clip + eps_c * _B, 0.0f));
                        float _s_cap = cap_max * rsqrtf(fmaxf(_B, 0.0f));
                        c = 1.0f;
                        _mfo_inv = fminf(_s_raw, _s_cap);
                    }
                } else
#endif
                {
#if SNOR_TRUST_SQ
                    c = _active ? rho * sqrtf(_A) * rsqrtf(fmaxf(m_u + eps_c, 0.0f)) : 1.0f;
#else
                    c = _active ? dcap * rsqrtf(fmaxf(m_u + eps_c, 0.0f)) : 1.0f;
#endif
                    c = fminf(c, cap_max);
                    _mfo_inv = rsqrtf(fmaxf(denom + eps, 0.0f));
                }
                // BLAPO-CX FIX: apply bounded gain to the final inv. Effective
                // in both trust branches; gain==1 exact when lambda==0.
                _mfo_inv *= cx_gain;
#if SNOR_ALERT_XMUL
                float alert = (sat_m > tau_s &&
                               v_raw_n + eps > tau_h * fmaxf(v_opt_n + eps, eps))
                              ? 1.0f : 0.0f;
#else
                float h = (v_raw_n + eps) / fmaxf(v_opt_n + eps, eps);
                float alert = (sat_m > tau_s && h > tau_h) ? 1.0f : 0.0f;
#endif
                c *= s_alpha * (1.0f - 0.5f * alert);
                // Lyapunov guard: gc=clip(g,-T,T) preserves sign so <gc,g>=sum
                // |gc_i||g_i| >= 0 identically.  Step v=-lr*c*inv*gc therefore
                // satisfies <v,g> = -lr*c*inv*<gc,g> <= 0 iff lr*c >= 0.
                // lion alpha (s_alpha<0) is the only way to flip it -> ascent.
                // Project onto the descent half-space with one scalar fabsf on
                // the block-level c: |c| keeps the step magnitude, curing both
                // ascent AND the zero-step stall.  No extra pass / reduction /
                // per-element work; bit-exact no-op when alpha>=0 (default).
                c = fabsf(c);
                cf[b * 2] = c;
                cf[b * 2 + 1] = _mfo_inv;
                if (diag_on) bstore_bf(diag, total_blocks + b, q_raw);  // raw_energy BF16
            } else {
                cf[b * 2] = -1.0f;  // sentinel: skip update
            }
        }
        __syncthreads();
    }
}

// ---- group d update (after all blocks read old d) ----
__global__ void blapo_group_d(const float* H, float* dopt, float* draw, int G) {
    if (g_blapo_gfinite == 0) return;   // global finite gate: skip whole step
    int g = threadIdx.x;
    if (g >= G) return;
    float bo = b_h(H, g, 1), br = b_h(H, g, 2);
    dopt[g] = fmaf(bo, dopt[g], 1.0f - bo);
    draw[g] = fmaf(br, draw[g], 1.0f - br);
}

// ---- stage B: fused update (registers only) + BF16 telemetry ----
__global__ void blapo_update(const long long* I, const int* X, int count,
                             const float* H, void* diag, int diag_on,
                             int total_blocks) {
    __shared__ float sm_du[256], sm_w2[256];
    __shared__ float s_c, s_inv, s_T, s_ag;
    int tid = threadIdx.x;
    for (int b = blockIdx.x; b < total_blocks; b += gridDim.x) {
        int t = b_owner(X, count, 4, b);
        int local = b - b_x(X, t, 4);
        int n = b_x(X, t, 0);
        int k = b_x(X, t, 2);
        int dtype = b_x(X, t, 1);
        int g = b_x(X, t, 5);
        int start = local * k;
        int cnt = min(k, n - start);
        void* gp = (void*)b_i(I, t, 1);
        void* pp = (void*)b_i(I, t, 0);
        float* tp = (float*)b_i(I, t, 4);
        float lr = b_h(H, g, 0);
        float eps_w = b_h(H, g, 18);

        if (tid == 0) {
            const float* cf = (const float*)b_i(I, t, 5);
            s_c = cf[b * 2]; s_inv = cf[b * 2 + 1];
            s_T = tp[b]; s_ag = b_h(H, g, 6);
        }
        __syncthreads();
        bool ok = (s_c >= 0.0f);
        float c = s_c, inv = s_inv, T = s_T, ag = s_ag;
        #if SNOR_WD0
        const bool wd0 = (b_h(H, g, 19) > 0.5f);   // host 精确判定 wd==0
        #endif
        float step_scale = fabsf(lr) * c * inv;   // λ = η·c'·inv; lr projected via |lr| for Lyapunov guard

        float du = 0, w2 = 0;
        for (int j = tid; j < k; j += 256) {
            int i = start + j;
            if (i < n) {
                float gv = b_load(gp, i, dtype);
                float wv = b_load(pp, i, dtype);
                float nw = wv;
                if (ok) {
                    float gc = fminf(fmaxf(gv, -T), T);   // clipped grad: register
#if SNOR_FUSED_LAMBDA
                    #if SNOR_WD0
                    if (wd0) nw = fmaf(-step_scale, gc, wv);
                    else      nw = fmaf(-step_scale, gc, wv * ag);  // w' = a_g*w - λ*g_c
                    #else
                    nw = fmaf(-step_scale, gc, wv * ag);  // w' = a_g*w - λ*g_c
                    #endif
#else
                    float u = gc * inv;                    // preconditioned: register
                    #if SNOR_WD0
                    if (wd0) nw = fmaf(-fabsf(lr) * c, u, wv);
                    else      nw = fmaf(-fabsf(lr) * c, u, wv * ag);         // fused update, FP32
                    #else
                    nw = fmaf(-fabsf(lr) * c, u, wv * ag);         // fused update, FP32
                    #endif
#endif
                    b_store(pp, i, nw, dtype);
                }
                float d = nw - wv;
                du += d * d; w2 += wv * wv;
            }
        }
        if (diag_on && ok) {
            float sdu = b_block_sum(du, sm_du, tid);
            float sw2 = b_block_sum(w2, sm_w2, tid);
            if (tid == 0) {
                float inv_cnt = 1.0f / fmaxf((float)cnt, 1.0f);
                float upd = sqrtf(fmaxf(sdu * inv_cnt, 0.0f) /
                                  fmaxf(sw2 * inv_cnt + eps_w, eps_w));
                bstore_bf(diag, b, upd);   // update_rms BF16
            }
        }
        __syncthreads();
    }
}

// ---- BLAPO-S: adaptive small-workload execution ----
// Same BLAPO math/state semantics as the six-kernel path. Two kernels only:
//   1) one-pass group RMS with last-CTA finalization (no reset/final kernels)
//   2) one CTA per logical block: stats -> state -> coefficient -> update
// Group d is double-buffered by the host (dopt_next/draw_next), preserving the
// "all blocks read old d" barrier without a third kernel.
__global__ void blapo_s_group_rms(const long long* I, const int* X, int count, int G,
                                  const float* H, float* rsum, const float* rcount,
                                  float* rgroup, const int* group_cta_count,
                                  int* counter) {
    __shared__ float sm[8][256];
    int tid = threadIdx.x;
    float acc[8];
    bool touched[8];
#pragma unroll
    for (int g = 0; g < 8; ++g) { acc[g] = 0.0f; touched[g] = false; }
    for (int t = blockIdx.x; t < count; t += gridDim.x) {
        int n = b_x(X, t, 0), dtype = b_x(X, t, 1), g = b_x(X, t, 5);
        const void* pp = (const void*)b_i(I, t, 0);
        if (g < 0 || g >= 8 || g >= G) continue;
        float mine = 0.0f;
        for (int i = tid; i < n; i += 256) {
            float w = b_load(pp, i, dtype);
            mine += w * w;
        }
        acc[g] += mine;
        touched[g] = true;
    }
    for (int g = 0; g < G; ++g) {
        if (!touched[g]) continue;
        float s = b_block_sum(acc[g], sm[g], tid);
        if (tid == 0) atomicAdd(&rsum[g], s);
    }
    __threadfence();
    for (int g = 0; g < G; ++g) {
        if (!touched[g]) continue;
        if (tid == 0) {
            int old = atomicAdd(&counter[g], 1);
            if (old == group_cta_count[g] - 1) {
                float mean = rsum[g] / fmaxf(rcount[g], 1.0f);
                rgroup[g] = sqrtf(fmaxf(mean + b_h(H, g, 18), 0.0f));
                rsum[g] = 0.0f;       // ready for next step (no reset kernel)
                counter[g] = 0;
            }
        }
        __syncthreads();
    }
}

__global__ void blapo_s_fused(const long long* I, const int* X, int count,
                              const float* H, const float* rgroup,
                              float* dopt, float* draw,
                              float* dopt_next, float* draw_next,
                              const int* gfirst, void* diag,
                              int diag_on, int total_blocks) {
    // k <= 4096 verified by the host analyzer for this path.
    __shared__ float sg[4096], sw[4096];
    __shared__ float sm[5][256];
    __shared__ float s_T, s_alpha, s_c, s_inv, s_ag;
    int tid = threadIdx.x;
    for (int b = blockIdx.x; b < total_blocks; b += gridDim.x) {
        int t = b_owner(X, count, 4, b);
        int local = b - b_x(X, t, 4);
        int n = b_x(X, t, 0), dtype = b_x(X, t, 1), k = b_x(X, t, 2), g = b_x(X, t, 5);
        int start = local * k, cnt = min(k, n - start);
        if (k > 4096) continue;  // host must not route oversized blocks here
        void* gp = (void*)b_i(I, t, 1);
        void* pp = (void*)b_i(I, t, 0);
        float* vo = (float*)b_i(I, t, 2);
        void* vr = (void*)b_i(I, t, 3);
        float* tp = (float*)b_i(I, t, 4);

        float lr = b_h(H, g, 0), be_o = b_h(H, g, 1), be_r = b_h(H, g, 2);
        float eps = b_h(H, g, 3), eps_c = b_h(H, g, 4), d_safe = b_h(H, g, 5);
        float rho = b_h(H, g, 7), cap_max = b_h(H, g, 8), t_min = b_h(H, g, 9);
        float kappa = b_h(H, g, 10), tau_s = b_h(H, g, 11), tau_h = b_h(H, g, 12);
        float delta_rate = b_h(H, g, 13), tmax = b_h(H, g, 14);
        float c_gv = b_h(H, g, 15), c_r = b_h(H, g, 16), alpha = b_h(H, g, 17);
        float rg = rgroup[g];

        if (tid == 0) {
            float v_opt = vo[b], v_raw = bload_bf(vr, b);
            float d_old_o = dopt[g], d_old_r = draw[g], Tp = tp[b];
            // Double-buffered group d update (same recurrence as blapo_group_d).
            // Only the group's first block writes, avoiding redundant races.
            if (b == gfirst[g]) {
                dopt_next[g] = fmaf(be_o, d_old_o, 1.0f - be_o);
                draw_next[g] = fmaf(be_r, d_old_r, 1.0f - be_r);
            }
            float vhat_o = v_opt / fmaxf(d_old_o, d_safe);
            float vhat_r = v_raw / fmaxf(d_old_r, d_safe);
            float T_init = fmaxf(t_min, kappa * rg);
#if SNOR_SQRT_THRESHOLD
            float T_target = sqrtf(fmaxf(fmaxf(c_gv * c_gv * fmaxf(vhat_o + eps, 0.0f),
                                               c_r * c_r * fmaxf(vhat_r + eps, 0.0f)),
                                          T_init * T_init));
#else
            float T_base = c_gv * sqrtf(fmaxf(vhat_o + eps, 0.0f));
            float T_target = fmaxf(fmaxf(T_base,
                                        c_r * sqrtf(fmaxf(vhat_r + eps, 0.0f))), T_init);
#endif
            T_target = fminf(T_target, tmax);
            float T0 = fmaxf(Tp, t_min);
            float T = (T_target > T0) ? fminf(T_target, T0 * (1.0f + delta_rate))
                                      : fmaxf(T_target, T0 * (1.0f - delta_rate));
            T = fminf(fmaxf(T, t_min), tmax);
            s_T = T; s_alpha = alpha;
        }
        __syncthreads();
        float T = s_T;

        float qc = 0, qr = 0, rw2 = 0, sat = 0, bad = 0;
        for (int j = tid; j < k; j += 256) {
            int i = start + j;
            if (i < n) {
                float gv = b_load(gp, i, dtype);
                float wv = b_load(pp, i, dtype);
                float gc = fminf(fmaxf(gv, -T), T);
                sg[j] = gc; sw[j] = wv;
                qc += gc * gc; qr += gv * gv; rw2 += wv * wv;
                sat += (fabsf(gv) > T) ? 1.0f : 0.0f;
                if (!(isfinite(gv) && isfinite(wv))) bad += 1.0f;
            }
        }
        sm[0][tid] = qc; sm[1][tid] = qr; sm[2][tid] = rw2;
        sm[3][tid] = sat; sm[4][tid] = bad;
        __syncthreads();
        for (int s = 128; s > 0; s >>= 1) {
            if (tid < s) {
#pragma unroll
                for (int f = 0; f < 5; ++f) sm[f][tid] += sm[f][tid + s];
            }
            __syncthreads();
        }
        float inv_cnt = 1.0f / fmaxf((float)cnt, 1.0f);
        float q_clip = sm[0][0] * inv_cnt, q_raw = sm[1][0] * inv_cnt;
        float rw2m = sm[2][0] * inv_cnt, sat_m = sm[3][0] * inv_cnt;
        bool finite_ok = (sm[4][0] < 0.5f);
        float* cf = (float*)b_i(I, t, 5);

        if (tid == 0) {
            if (finite_ok) {
                float v_opt = vo[b], v_raw = bload_bf(vr, b);
                float d_old_o = dopt[g];
                float v_opt_n = fmaf(be_o, v_opt, (1.0f - be_o) * q_clip);
                float v_raw_n = fmaf(be_r, v_raw, (1.0f - be_r) * q_raw);
                float d_new_o = fmaf(be_o, d_old_o, 1.0f - be_o);
                float vhat = v_opt_n / fmaxf(d_new_o, d_safe);
                float denom = vhat + eps;
                // BLAPO-CX FIX: bounded gain on the final inv (see b_cx_gain).
                // q_clip / denom / m_u / c keep their ORIGINAL BLAPO values;
                // cx_gain is applied to _mfo_inv after the branch below, so the
                // step changes in BOTH trust branches.  lambda=0 -> gain==1.
                float cx_gain = b_cx_gain(q_clip, denom, eps,
                                          b_h(H, g, 21), b_h(H, g, 22));
                float m_u = q_clip / (denom + eps_c);
#if SNOR_TRUST_SQ
                // A = max(rw2m + eps_w, kappa^2*rg^2) >= 0，dcap^2 = rho^2*A。
                // 非激活分支因此不再需要独立的 sqrt（rw 只为 dcap 服务）。
                float _A = fmaxf(rw2m + b_h(H, g, 18), kappa * kappa * rg * rg);
                float _dcap2 = rho * rho * _A;
#else
                float rw = sqrtf(fmaxf(rw2m + b_h(H, g, 18), 0.0f));
                float dcap = rho * fmaxf(rw, kappa * rg);
                float _dcap2 = dcap * dcap;
#endif
#if SNOR_MFO2
                // MFO-2：m_u <= dcap^2 <=> q_c <= dcap^2 * B（B>0 由 fmaxf(d_safe) 保证）
                bool _active = (q_clip > _dcap2 * (denom + eps_c));
#else
                bool _active = (m_u > _dcap2);
#endif
                // c 与 _mfo_inv 必须声明在 #if 之外：关闭 MFO1 时下面的
                // 回滚分支仍要写它们，否则 -DSNOR_MFO1=0 直接编译失败
                // （实测 undeclared identifier 'c'）。
                float c;
                float _mfo_inv;
#if SNOR_MFO1
                // MFO-1：eps_c == eps（B == E）时把 c*inv 合成单个 rsqrt
                if (b_h(H, g, 20) > 0.5f) {                 // host 判定 eps_c == eps
                    float _B = denom + eps_c;
                    if (!_active) {
                        c = 1.0f;
                        _mfo_inv = rsqrtf(fmaxf(_B, 0.0f));
                    } else {
#if SNOR_TRUST_SQ
                        float _dcap = rho * sqrtf(_A);
#else
                        float _dcap = dcap;
#endif
                        // s_raw = dcap * rsqrt(q_c + eps_c*B)；与 cap_max 截断结合：
                        // s = min(s_raw, cap_max*rsqrt(B))
                        float _s_raw = _dcap * rsqrtf(fmaxf(q_clip + eps_c * _B, 0.0f));
                        float _s_cap = cap_max * rsqrtf(fmaxf(_B, 0.0f));
                        c = 1.0f;
                        _mfo_inv = fminf(_s_raw, _s_cap);
                    }
                } else
#endif
                {
#if SNOR_TRUST_SQ
                    c = _active ? rho * sqrtf(_A) * rsqrtf(fmaxf(m_u + eps_c, 0.0f)) : 1.0f;
#else
                    c = _active ? dcap * rsqrtf(fmaxf(m_u + eps_c, 0.0f)) : 1.0f;
#endif
                    c = fminf(c, cap_max);
                    _mfo_inv = rsqrtf(fmaxf(denom + eps, 0.0f));
                }
                // BLAPO-CX FIX: apply bounded gain to the final inv. Effective
                // in both trust branches; gain==1 exact when lambda==0.
                _mfo_inv *= cx_gain;
#if SNOR_ALERT_XMUL
                float alert = (sat_m > tau_s &&
                               v_raw_n + eps > tau_h * fmaxf(v_opt_n + eps, eps))
                              ? 1.0f : 0.0f;
#else
                float h = (v_raw_n + eps) / fmaxf(v_opt_n + eps, eps);
                float alert = (sat_m > tau_s && h > tau_h) ? 1.0f : 0.0f;
#endif
                c *= s_alpha * (1.0f - 0.5f * alert);
                // Lyapunov guard: gc=clip(g,-T,T) preserves sign so <gc,g>=sum
                // |gc_i||g_i| >= 0 identically.  Step v=-lr*c*inv*gc therefore
                // satisfies <v,g> = -lr*c*inv*<gc,g> <= 0 iff lr*c >= 0.
                // lion alpha (s_alpha<0) is the only way to flip it -> ascent.
                // Project onto the descent half-space with one scalar fabsf on
                // the block-level c: |c| keeps the step magnitude, curing both
                // ascent AND the zero-step stall.  No extra pass / reduction /
                // per-element work; bit-exact no-op when alpha>=0 (default).
                c = fabsf(c);
                cf[b * 2] = c;
                cf[b * 2 + 1] = _mfo_inv;
                vo[b] = v_opt_n;
                bstore_bf(vr, b, v_raw_n);
                tp[b] = T;
                if (diag_on) bstore_bf(diag, total_blocks + b, q_raw);
                s_c = c; s_inv = cf[b * 2 + 1];
            } else {
                cf[b * 2] = -1.0f;
                cf[b * 2 + 1] = 0.0f;
                s_c = -1.0f; s_inv = 0.0f;
            }
            s_ag = b_h(H, g, 6);
        }
        __syncthreads();
        float du = 0.0f, w2sum = 0.0f;
        if (s_c >= 0.0f) {
            float c = s_c, inv = s_inv, ag = s_ag;
            #if SNOR_WD0
            const bool wd0 = (b_h(H, g, 19) > 0.5f);   // host 精确判定 wd==0
            #endif
            float step_scale = fabsf(lr) * c * inv;   // λ = η·c'·inv; Lyapunov descent guard
            for (int j = tid; j < k; j += 256) {
                int i = start + j;
                if (i < n) {
                    float wv = sw[j];
#if SNOR_FUSED_LAMBDA
                    float nw;
                    #if SNOR_WD0
                    if (wd0) nw = fmaf(-step_scale, sg[j], wv);
                    else      nw = fmaf(-step_scale, sg[j], wv * ag);
                    #else
                    nw = fmaf(-step_scale, sg[j], wv * ag);
                    #endif
#else
                    float u = sg[j] * inv;
                    float nw;
                    #if SNOR_WD0
                    if (wd0) nw = fmaf(-fabsf(lr) * c, u, wv);
                    else      nw = fmaf(-fabsf(lr) * c, u, wv * ag);
                    #else
                    nw = fmaf(-fabsf(lr) * c, u, wv * ag);
                    #endif
#endif
                    b_store(pp, i, nw, dtype);
                    if (diag_on) { float d = nw - wv; du += d * d; w2sum += wv * wv; }
                }
            }
        }
        if (diag_on) {
            sm[0][tid] = du; sm[1][tid] = w2sum;
            __syncthreads();
            for (int s = 128; s > 0; s >>= 1) {
                if (tid < s) { sm[0][tid] += sm[0][tid + s]; sm[1][tid] += sm[1][tid + s]; }
                __syncthreads();
            }
            if (tid == 0) {
                float inv_cnt = 1.0f / fmaxf((float)cnt, 1.0f);
                float upd = sqrtf(fmaxf(sm[0][0] * inv_cnt, 0.0f) /
                                  fmaxf(sm[1][0] * inv_cnt + b_h(H, g, 18), b_h(H, g, 18)));
                bstore_bf(diag, b, upd);
            }
        }
        __syncthreads();
    }
}

// ---- one FFI entry ----
BLAPO_API void snor_blapo_step(u64 I, u64 X, u64 F, u64 H_ptr, u64 rsum_ptr,
                               u64 rcount_ptr, u64 rgroup_ptr,
                               u64 dopt_ptr, u64 draw_ptr, u64 diag_ptr,
                               int count, int G, int total_blocks, int diag_on) {
    const long long* Iptr = (const long long*)I;
    const int* Xptr = (const int*)X;
    float* Hf = (float*)H_ptr;
    float* rsum = (float*)rsum_ptr;
    const float* rcount = (const float*)rcount_ptr;
    float* rg = (float*)rgroup_ptr;
    float* dop = (float*)dopt_ptr;
    float* drw = (float*)draw_ptr;
    void* diag = diag_on ? (void*)diag_ptr : nullptr;

    gf_begin(Iptr, Xptr, count);
    prof_begin();
    prof_kernel_begin(0);
    blapo_rg_reset<<<1, 64, 0, 0>>>(rsum, G);
    prof_kernel_end(0);
    prof_kernel_begin(1);
    blapo_rg_tile<<<blapo_grid(count), 256, 0, 0>>>(Iptr, Xptr, count, rsum, G);
    prof_kernel_end(1);
    prof_kernel_begin(2);
    blapo_rg_final<<<1, 64, 0, 0>>>(rsum, rcount, Hf, rg, G);
    prof_kernel_end(2);
    prof_kernel_begin(3);
    blapo_block_stats<<<blapo_grid(total_blocks), 256, 0, 0>>>(
        Iptr, Xptr, count, Hf, rg, dop, drw, diag, diag_on, total_blocks);
    prof_kernel_end(3);
    prof_kernel_begin(4);
    blapo_group_d<<<1, 64, 0, 0>>>(Hf, dop, drw, G);
    prof_kernel_end(4);
    prof_kernel_begin(5);
    blapo_update<<<blapo_grid(total_blocks), 256, 0, 0>>>(
        Iptr, Xptr, count, Hf, diag, diag_on, total_blocks);
    prof_kernel_end(5);
    prof_end();
}

// BLAPO-S entry: same state format, two kernels, double-buffered group d.
// Host swaps dopt<->dopt_next and draw<->draw_next after each step.
BLAPO_API void snor_blapo_step_s(u64 I, u64 X, u64 F, u64 H_ptr,
                                 u64 rsum_ptr, u64 rcount_ptr, u64 rgroup_ptr,
                                 u64 dopt_ptr, u64 draw_ptr,
                                 u64 dopt_next_ptr, u64 draw_next_ptr,
                                 u64 gfirst_ptr, u64 diag_ptr,
                                 u64 counter_ptr, u64 group_cta_ptr,
                                 int count, int G, int total_blocks, int diag_on) {
    const long long* Iptr = (const long long*)I;
    const int* Xptr = (const int*)X;
    float* Hf = (float*)H_ptr;
    float* rsum = (float*)rsum_ptr;
    const float* rcount = (const float*)rcount_ptr;
    float* rg = (float*)rgroup_ptr;
    float* dop = (float*)dopt_ptr;
    float* drw = (float*)draw_ptr;
    float* dop_next = (float*)dopt_next_ptr;
    float* drw_next = (float*)draw_next_ptr;
    const int* gf = (const int*)gfirst_ptr;
    void* diag = diag_on ? (void*)diag_ptr : nullptr;
    int* counter = (int*)counter_ptr;
    const int* gcta = (const int*)group_cta_ptr;

    gf_begin(Iptr, Xptr, count);
    prof_begin();
    prof_kernel_begin(0);
    blapo_s_group_rms<<<blapo_grid(count), 256, 0, 0>>>(
        Iptr, Xptr, count, G, Hf, rsum, rcount, rg, gcta, counter);
    prof_kernel_end(0);
    prof_kernel_begin(1);
    blapo_s_fused<<<blapo_grid(total_blocks), 256, 0, 0>>>(
        Iptr, Xptr, count, Hf, rg, dop, drw, dop_next, drw_next,
        gf, diag, diag_on, total_blocks);
    prof_kernel_end(1);
    prof_end();
}

// ============================================================================
// v5 — Incremental Norm Engine (INE).
//
// A SINGLE norm-maintenance subsystem shared by BLAPO-S and BLAPO-L. It removes
// the per-step full-weight rescan (v4 `rg_reset`+`rg_tile`, ~7GB bf16 reads on
// the 3.49B model). Exact, not approximate, and refreshed EVERY step:
//
//   init : S_g = sum_i w_i^2              (one full pass, once)
//   step : while writing w_{t+1}, accumulate P += w_{t+1}^2 in registers
//          -> S_partial[g*W + worker]  (atomicAdd, W = worker count, bounded)
//          reduce S_partial -> S_g -> r_g = sqrt(S_g/N_g + eps_w)
//          r_g is read by the NEXT step's trust-bound computation.
//
// The partial is derived from the weight ACTUALLY written back. On finite-skip
// the weight is unchanged (nw = wv), so the partial equals the cached norm and
// weight/state/norm-cache stay consistent without any extra barrier.
//
// Layered reduction (user requirement): level 1 is the per-CTA per-group sum
// inside the update kernel (no per-block FP32 buffer materialised); level 2 is
// a small G-CTA reduce over G*W partials. Partial buffer size is bounded by
// worker count, independent of model size.
// ============================================================================

// One-shot full init: S_g = sum w^2, r_g = sqrt(S_g/N_g + eps_w).
// Legacy per-tensor scan (v4 path); called ONCE at construction /
// re-calibration, never in the steady-state step.
BLAPO_API void snor_blapo_ine_init(u64 I, u64 X, u64 H_ptr, u64 S_ptr,
                                   u64 rcount_ptr, u64 rgroup_ptr,
                                   int count, int G) {
    const long long* Iptr = (const long long*)I;
    const int* Xptr = (const int*)X;
    float* Hf = (float*)H_ptr;
    float* S = (float*)S_ptr;                 // S_group[G]
    const float* rcount = (const float*)rcount_ptr;
    float* rg = (float*)rgroup_ptr;
    blapo_rg_reset<<<1, 64, 0, 0>>>(S, G);
    blapo_rg_tile<<<blapo_grid(count), 256, 0, 0>>>(Iptr, Xptr, count, S, G);
    blapo_rg_final<<<1, 64, 0, 0>>>(S, rcount, Hf, rg, G);
}

// v6 tiled one-shot init: same math, tensor-internal parallelism.
BLAPO_API void snor_blapo_ine_init_tiled(u64 I, u64 X, u64 TD_ptr,
                                         u64 H_ptr, u64 S_ptr,
                                         u64 rcount_ptr, u64 rgroup_ptr,
                                         int total_tiles, int G) {
    const long long* Iptr = (const long long*)I;
    const int* Xptr = (const int*)X;
    const int* TD = (const int*)TD_ptr;
    float* Hf = (float*)H_ptr;
    float* S = (float*)S_ptr;
    const float* rcount = (const float*)rcount_ptr;
    float* rg = (float*)rgroup_ptr;
    blapo_rg_reset<<<1, 64, 0, 0>>>(S, G);
    blapo_rg_tiled<<<blapo_grid(total_tiles), 256, 0, 0>>>(
        Iptr, Xptr, TD, total_tiles, S, G);
    blapo_rg_final<<<1, 64, 0, 0>>>(S, rcount, Hf, rg, G);
}

// BLAPO-L update + INE partial. Same BLAPO math as blapo_update; the ONLY
// addition is tacc[g] += nw*nw accumulated into registers while nw is already
// resident, then one per-group CTA reduction + atomicAdd into S_partial.
__global__ void blapo_update_ine(const long long* I, const int* X, int count,
                                 const float* H, void* diag, int diag_on,
                                 int total_blocks, float* S_partial, int W, int G) {
    __shared__ float sm_du[256], sm_w2[256], sm_p[256];
    __shared__ float s_c, s_inv, s_T, s_ag;
    if (g_blapo_gfinite == 0) return;   // global finite gate
    int wid = blockIdx.x;
    int tid = threadIdx.x;
    float tacc[8];
#pragma unroll
    for (int q = 0; q < 8; ++q) tacc[q] = 0.0f;
#if SNOR_INE_TOUCHED
    unsigned touched = 0u;   // 位图：本 CTA 实际写过的 group（逐 block 统一）
#endif
#if SNOR_INE_EXCL
    // 独占槽位前提：gridDim.x == W。不满足则运行时退回 atomicAdd + 清零。
    const bool excl = (gridDim.x == W);
#endif
    for (int b = wid; b < total_blocks; b += gridDim.x) {
        int t = b_owner(X, count, 4, b);
        int local = b - b_x(X, t, 4);
        int n = b_x(X, t, 0);
        int k = b_x(X, t, 2);
        int dtype = b_x(X, t, 1);
        int g = b_x(X, t, 5);
#if SNOR_INE_TOUCHED
        if (g >= 0 && g < 8) touched |= (1u << g);   // 逐 block 统一，全 CTA 一致
#endif
        int start = local * k;
        void* gp = (void*)b_i(I, t, 1);
        void* pp = (void*)b_i(I, t, 0);
        float* tp = (float*)b_i(I, t, 4);
        float lr = b_h(H, g, 0);
        float eps_w = b_h(H, g, 18);

        if (tid == 0) {
            const float* cf = (const float*)b_i(I, t, 5);
            s_c = cf[b * 2]; s_inv = cf[b * 2 + 1];
            s_T = tp[b]; s_ag = b_h(H, g, 6);
        }
        __syncthreads();
        bool ok = (s_c >= 0.0f);
        float c = s_c, inv = s_inv, T = s_T, ag = s_ag;
        #if SNOR_WD0
        const bool wd0 = (b_h(H, g, 19) > 0.5f);   // host 精确判定 wd==0
        #endif
        float step_scale = fabsf(lr) * c * inv;   // λ = η·c'·inv; lr projected via |lr| for Lyapunov guard

        float du = 0, w2 = 0;
        for (int j = tid; j < k; j += 256) {
            int i = start + j;
            if (i < n) {
                float gv = b_load(gp, i, dtype);
                float wv = b_load(pp, i, dtype);
                float nw = wv;                       // finite-skip keeps old w
                if (ok) {
                    float gc = fminf(fmaxf(gv, -T), T);
#if SNOR_FUSED_LAMBDA
                    #if SNOR_WD0
                    if (wd0) nw = fmaf(-step_scale, gc, wv);
                    else      nw = fmaf(-step_scale, gc, wv * ag);
                    #else
                    nw = fmaf(-step_scale, gc, wv * ag);
                    #endif
#else
                    float u = gc * inv;
                    #if SNOR_WD0
                    if (wd0) nw = fmaf(-fabsf(lr) * c, u, wv);
                    else      nw = fmaf(-fabsf(lr) * c, u, wv * ag);   // fused update, FP32
                    #else
                    nw = fmaf(-fabsf(lr) * c, u, wv * ag);   // fused update, FP32
                    #endif
#endif
                    b_store(pp, i, nw, dtype);        // actual write-back
                }
                // Accumulate the ROUNDED stored value: bf16/fp16 params must
                // track what is actually in memory (no systematic drift).
                float nws = b_stored(nw, dtype);
                if (g >= 0 && g < 8) tacc[g] = fmaf(nws, nws, tacc[g]);
                float d = nw - wv;
                du += d * d; w2 += wv * wv;
            }
        }
        if (diag_on && ok) {
            float sdu = b_block_sum(du, sm_du, tid);
            float sw2 = b_block_sum(w2, sm_w2, tid);
            if (tid == 0) {
                float inv_cnt = 1.0f / fmaxf((float)min(k, n - start), 1.0f);
                float upd = sqrtf(fmaxf(sdu * inv_cnt, 0.0f) /
                                  fmaxf(sw2 * inv_cnt + eps_w, eps_w));
                bstore_bf(diag, b, upd);
            }
        }
        __syncthreads();
    }
    // level-1 reduction: per-CTA per-group partial -> bounded S_partial.
    // 上界必须是 min(8, G)：exclusive 模式会无条件覆盖槽位，写成 8 会越界
    // 覆盖 arena 中 S_partial 之后的张量（实测导致 rgroup 变 NaN）。
    const int gn = (G < 8) ? G : 8;
    for (int g = 0; g < gn; ++g) {
#if SNOR_INE_TOUCHED
        if (!(touched & (1u << g))) {
#if SNOR_INE_EXCL
            // 独占模式必须覆盖全槽位：未触及的 group 直接写 0，免归约免同步。
            if (excl && tid == 0) S_partial[g * W + wid] = 0.0f;
#endif
            continue;
        }
#endif
        float s = b_block_sum(tacc[g], sm_p, tid);
#if SNOR_INE_EXCL
        if (tid == 0) {
            if (excl) S_partial[g * W + wid] = s;          // 唯一写入者
            else if (s != 0.0f) atomicAdd(&S_partial[g * W + wid], s);
        }
#else
        if (tid == 0 && s != 0.0f) atomicAdd(&S_partial[g * W + wid], s);
#endif
        __syncthreads();
    }
}

// BLAPO-S fused update + INE partial. k<=4096 verified by host analyzer.
// RELOAD=true: do NOT cache clipped-grad/weight in LDS (saves 32KB); re-load
// them from global memory in the update pass. Math is identical; the trade-off
// is one extra grad/weight read vs 6x more resident CTAs on gfx1100. Selection
// is via env SNOR_S_LOWLDS and validated by end-to-end A/B, not by assumption.
template <bool RELOAD>
__global__ void blapo_s_fused_ine_impl(const long long* I, const int* X, int count,
                                  const float* H, const float* rgroup,
                                  float* dopt, float* draw,
                                  float* dopt_next, float* draw_next,
                                  const int* gfirst, void* diag,
                                  int diag_on, int total_blocks,
                                  float* S_partial, int W, int G) {
    __shared__ float sm[5][256];
    __shared__ float sg_cache[RELOAD ? 1 : 4096], sw_cache[RELOAD ? 1 : 4096];
#define sg sg_cache
#define sw sw_cache
    __shared__ float s_T, s_alpha, s_c, s_inv, s_ag;
    if (g_blapo_gfinite == 0) {
        // Global skip: host still swaps d buffers after this call. Copy d into
        // the next buffer so the swap is a semantic no-op (d unchanged).
        if (threadIdx.x == 0) {
            for (int g = 0; g < G; ++g) {
                dopt_next[g] = dopt[g]; draw_next[g] = draw[g];
            }
        }
        return;
    }
    int wid = blockIdx.x;
    int tid = threadIdx.x;
    float tacc[8];
#pragma unroll
    for (int q = 0; q < 8; ++q) tacc[q] = 0.0f;
#if SNOR_INE_TOUCHED
    unsigned touched = 0u;   // 位图：本 CTA 实际写过的 group（逐 block 统一）
#endif
#if SNOR_INE_EXCL
    // 独占槽位前提：gridDim.x == W。不满足则运行时退回 atomicAdd + 清零。
    const bool excl = (gridDim.x == W);
#endif
    for (int b = wid; b < total_blocks; b += gridDim.x) {
        int t = b_owner(X, count, 4, b);
        int local = b - b_x(X, t, 4);
        int n = b_x(X, t, 0), dtype = b_x(X, t, 1), k = b_x(X, t, 2), g = b_x(X, t, 5);
#if SNOR_INE_TOUCHED
        if (g >= 0 && g < 8) touched |= (1u << g);   // 逐 block 统一，全 CTA 一致
#endif
        int start = local * k, cnt = min(k, n - start);
        if (k > 4096) continue;
        void* gp = (void*)b_i(I, t, 1);
        void* pp = (void*)b_i(I, t, 0);
        float* vo = (float*)b_i(I, t, 2);
        void* vr = (void*)b_i(I, t, 3);
        float* tp = (float*)b_i(I, t, 4);
        float lr = b_h(H, g, 0), be_o = b_h(H, g, 1), be_r = b_h(H, g, 2);
        float eps = b_h(H, g, 3), eps_c = b_h(H, g, 4), d_safe = b_h(H, g, 5);
        float rho = b_h(H, g, 7), cap_max = b_h(H, g, 8), t_min = b_h(H, g, 9);
        float kappa = b_h(H, g, 10), tau_s = b_h(H, g, 11), tau_h = b_h(H, g, 12);
        float delta_rate = b_h(H, g, 13), tmax = b_h(H, g, 14);
        float c_gv = b_h(H, g, 15), c_r = b_h(H, g, 16), alpha = b_h(H, g, 17);
        float rg = rgroup[g];

        if (tid == 0) {
            float v_opt = vo[b], v_raw = bload_bf(vr, b);
            float d_old_o = dopt[g], d_old_r = draw[g], Tp = tp[b];
            if (b == gfirst[g]) {
                dopt_next[g] = fmaf(be_o, d_old_o, 1.0f - be_o);
                draw_next[g] = fmaf(be_r, d_old_r, 1.0f - be_r);
            }
            float vhat_o = v_opt / fmaxf(d_old_o, d_safe);
            float vhat_r = v_raw / fmaxf(d_old_r, d_safe);
            float T_init = fmaxf(t_min, kappa * rg);
#if SNOR_SQRT_THRESHOLD
            float T_target = sqrtf(fmaxf(fmaxf(c_gv * c_gv * fmaxf(vhat_o + eps, 0.0f),
                                               c_r * c_r * fmaxf(vhat_r + eps, 0.0f)),
                                          T_init * T_init));
#else
            float T_base = c_gv * sqrtf(fmaxf(vhat_o + eps, 0.0f));
            float T_target = fmaxf(fmaxf(T_base,
                                        c_r * sqrtf(fmaxf(vhat_r + eps, 0.0f))),
                                   T_init);
#endif
            T_target = fminf(T_target, tmax);
            float T0 = fmaxf(Tp, t_min);
            float T = (T_target > T0) ? fminf(T_target, T0 * (1.0f + delta_rate))
                                      : fmaxf(T_target, T0 * (1.0f - delta_rate));
            T = fminf(fmaxf(T, t_min), tmax);
            s_T = T; s_alpha = alpha;
        }
        __syncthreads();
        float T = s_T;

        float qc = 0, qr = 0, rw2 = 0, sat = 0, bad = 0;
        for (int j = tid; j < k; j += 256) {
            int i = start + j;
            if (i < n) {
                float gv = b_load(gp, i, dtype);
                float wv = b_load(pp, i, dtype);
                float gc = fminf(fmaxf(gv, -T), T);
                if (!RELOAD) { sg[j] = gc; sw[j] = wv; }
                qc += gc * gc; qr += gv * gv; rw2 += wv * wv;
                sat += (fabsf(gv) > T) ? 1.0f : 0.0f;
                if (!(isfinite(gv) && isfinite(wv))) bad += 1.0f;
            }
        }
        sm[0][tid] = qc; sm[1][tid] = qr; sm[2][tid] = rw2;
        sm[3][tid] = sat; sm[4][tid] = bad;
        __syncthreads();
        for (int s = 128; s > 0; s >>= 1) {
            if (tid < s) {
#pragma unroll
                for (int f = 0; f < 5; ++f) sm[f][tid] += sm[f][tid + s];
            }
            __syncthreads();
        }
        float inv_cnt = 1.0f / fmaxf((float)cnt, 1.0f);
        float q_clip = sm[0][0] * inv_cnt, q_raw = sm[1][0] * inv_cnt;
        float rw2m = sm[2][0] * inv_cnt, sat_m = sm[3][0] * inv_cnt;
        bool finite_ok = (sm[4][0] < 0.5f);
        float* cf = (float*)b_i(I, t, 5);

        if (tid == 0) {
            if (finite_ok) {
                float v_opt = vo[b], v_raw = bload_bf(vr, b);
                float d_old_o = dopt[g];
                float v_opt_n = fmaf(be_o, v_opt, (1.0f - be_o) * q_clip);
                float v_raw_n = fmaf(be_r, v_raw, (1.0f - be_r) * q_raw);
                float d_new_o = fmaf(be_o, d_old_o, 1.0f - be_o);
                float vhat = v_opt_n / fmaxf(d_new_o, d_safe);
                float denom = vhat + eps;
                // BLAPO-CX FIX: bounded gain on the final inv (see b_cx_gain).
                // q_clip / denom / m_u / c keep their ORIGINAL BLAPO values;
                // cx_gain is applied to _mfo_inv after the branch below, so the
                // step changes in BOTH trust branches.  lambda=0 -> gain==1.
                float cx_gain = b_cx_gain(q_clip, denom, eps,
                                          b_h(H, g, 21), b_h(H, g, 22));
                float m_u = q_clip / (denom + eps_c);
#if SNOR_TRUST_SQ
                // A = max(rw2m + eps_w, kappa^2*rg^2) >= 0，dcap^2 = rho^2*A。
                // 非激活分支因此不再需要独立的 sqrt（rw 只为 dcap 服务）。
                float _A = fmaxf(rw2m + b_h(H, g, 18), kappa * kappa * rg * rg);
                float _dcap2 = rho * rho * _A;
#else
                float rw = sqrtf(fmaxf(rw2m + b_h(H, g, 18), 0.0f));
                float dcap = rho * fmaxf(rw, kappa * rg);
                float _dcap2 = dcap * dcap;
#endif
#if SNOR_MFO2
                // MFO-2：m_u <= dcap^2 <=> q_c <= dcap^2 * B（B>0 由 fmaxf(d_safe) 保证）
                bool _active = (q_clip > _dcap2 * (denom + eps_c));
#else
                bool _active = (m_u > _dcap2);
#endif
                // c 与 _mfo_inv 必须声明在 #if 之外：关闭 MFO1 时下面的
                // 回滚分支仍要写它们，否则 -DSNOR_MFO1=0 直接编译失败
                // （实测 undeclared identifier 'c'）。
                float c;
                float _mfo_inv;
#if SNOR_MFO1
                // MFO-1：eps_c == eps（B == E）时把 c*inv 合成单个 rsqrt
                if (b_h(H, g, 20) > 0.5f) {                 // host 判定 eps_c == eps
                    float _B = denom + eps_c;
                    if (!_active) {
                        c = 1.0f;
                        _mfo_inv = rsqrtf(fmaxf(_B, 0.0f));
                    } else {
#if SNOR_TRUST_SQ
                        float _dcap = rho * sqrtf(_A);
#else
                        float _dcap = dcap;
#endif
                        // s_raw = dcap * rsqrt(q_c + eps_c*B)；与 cap_max 截断结合：
                        // s = min(s_raw, cap_max*rsqrt(B))
                        float _s_raw = _dcap * rsqrtf(fmaxf(q_clip + eps_c * _B, 0.0f));
                        float _s_cap = cap_max * rsqrtf(fmaxf(_B, 0.0f));
                        c = 1.0f;
                        _mfo_inv = fminf(_s_raw, _s_cap);
                    }
                } else
#endif
                {
#if SNOR_TRUST_SQ
                    c = _active ? rho * sqrtf(_A) * rsqrtf(fmaxf(m_u + eps_c, 0.0f)) : 1.0f;
#else
                    c = _active ? dcap * rsqrtf(fmaxf(m_u + eps_c, 0.0f)) : 1.0f;
#endif
                    c = fminf(c, cap_max);
                    _mfo_inv = rsqrtf(fmaxf(denom + eps, 0.0f));
                }
                // BLAPO-CX FIX: apply bounded gain to the final inv. Effective
                // in both trust branches; gain==1 exact when lambda==0.
                _mfo_inv *= cx_gain;
#if SNOR_ALERT_XMUL
                float alert = (sat_m > tau_s &&
                               v_raw_n + eps > tau_h * fmaxf(v_opt_n + eps, eps))
                              ? 1.0f : 0.0f;
#else
                float h = (v_raw_n + eps) / fmaxf(v_opt_n + eps, eps);
                float alert = (sat_m > tau_s && h > tau_h) ? 1.0f : 0.0f;
#endif
                c *= s_alpha * (1.0f - 0.5f * alert);
                // Lyapunov guard (see the other stat kernels): project the
                // block-level c onto >= 0; gc is sign-preserving so <gc,g> >= 0
                // and lr*c >= 0 is exactly the descent condition.  One scalar
                // fmaxf, no per-element cost, no-op for default alpha>=0.
                c = fabsf(c);
                cf[b * 2] = c; cf[b * 2 + 1] = _mfo_inv;
                vo[b] = v_opt_n; bstore_bf(vr, b, v_raw_n); tp[b] = T;
                if (diag_on) bstore_bf(diag, total_blocks + b, q_raw);
                s_c = c; s_inv = cf[b * 2 + 1];
            } else {
                cf[b * 2] = -1.0f; cf[b * 2 + 1] = 0.0f;
                s_c = -1.0f; s_inv = 0.0f;
            }
            s_ag = b_h(H, g, 6);
        }
        __syncthreads();
        float du = 0.0f, w2sum = 0.0f;
        if (s_c >= 0.0f) {
            float c = s_c, inv = s_inv, ag = s_ag;
            #if SNOR_WD0
            const bool wd0 = (b_h(H, g, 19) > 0.5f);   // host 精确判定 wd==0
            #endif
            float step_scale = fabsf(lr) * c * inv;   // λ = η·c'·inv; Lyapunov descent guard
            for (int j = tid; j < k; j += 256) {
                int i = start + j;
                if (i < n) {
                    float gv = RELOAD ? b_load(gp, i, dtype) : 0.0f;
                    float wv = RELOAD ? b_load(pp, i, dtype) : sw[j];
                    float gc = RELOAD ? fminf(fmaxf(gv, -T), T) : sg[j];
#if SNOR_FUSED_LAMBDA
                    float nw = fmaf(-step_scale, gc, wv * ag);
#else
                    float u = gc * inv;
                    float nw;
                    #if SNOR_WD0
                    if (wd0) nw = fmaf(-fabsf(lr) * c, u, wv);
                    else      nw = fmaf(-fabsf(lr) * c, u, wv * ag);
                    #else
                    nw = fmaf(-fabsf(lr) * c, u, wv * ag);
                    #endif
#endif
                    b_store(pp, i, nw, dtype);
                    float nws = b_stored(nw, dtype);   // ROUNDED stored value
                    if (g >= 0 && g < 8) tacc[g] = fmaf(nws, nws, tacc[g]);
                    if (diag_on) { float d = nw - wv; du += d * d; w2sum += wv * wv; }
                }
            }
        } else {
            // finite-skip: weight unchanged -> partial must equal stored w^2.
            for (int j = tid; j < k; j += 256) {
                int i = start + j;
                if (i < n && g >= 0 && g < 8) {
                    float wv = b_load(pp, i, dtype);   // already rounded in storage
                    tacc[g] = fmaf(wv, wv, tacc[g]);
                }
            }
        }
        if (diag_on) {
            sm[0][tid] = du; sm[1][tid] = w2sum;
            __syncthreads();
            for (int s = 128; s > 0; s >>= 1) {
                if (tid < s) { sm[0][tid] += sm[0][tid + s]; sm[1][tid] += sm[1][tid + s]; }
                __syncthreads();
            }
            if (tid == 0) {
                float inv_cnt = 1.0f / fmaxf((float)cnt, 1.0f);
                float upd = sqrtf(fmaxf(sm[0][0] * inv_cnt, 0.0f) /
                                  fmaxf(sm[1][0] * inv_cnt + b_h(H, g, 18), b_h(H, g, 18)));
                bstore_bf(diag, b, upd);
            }
        }
        __syncthreads();
    }
    const int gn = (G < 8) ? G : 8;
    for (int g = 0; g < gn; ++g) {
#if SNOR_INE_TOUCHED
        if (!(touched & (1u << g))) {
#if SNOR_INE_EXCL
            if (excl && tid == 0) S_partial[g * W + wid] = 0.0f;
#endif
            continue;
        }
#endif
        float s = b_block_sum(tacc[g], sm[0], tid);
#if SNOR_INE_EXCL
        if (tid == 0) {
            if (excl) S_partial[g * W + wid] = s;
            else if (s != 0.0f) atomicAdd(&S_partial[g * W + wid], s);
        }
#else
        if (tid == 0 && s != 0.0f) atomicAdd(&S_partial[g * W + wid], s);
#endif
        __syncthreads();
    }
}

#undef sg
#undef sw

// Host dispatcher for the two fused variants. lowlds=true selects the
// no-LDS-cache variant (RELOAD); both share identical BLAPO math.
static inline void launch_s_fused_ine(bool lowlds, const long long* Iptr,
        const int* Xptr, int count, const float* Hf, const float* rg,
        float* dop, float* drw, float* dop_next, float* drw_next,
        const int* gf, void* diag, int diag_on, int total_blocks,
        float* Sp, int W, int G) {
    if (lowlds) {
        blapo_s_fused_ine_impl<true><<<blapo_grid(total_blocks), 256, 0, 0>>>(
            Iptr, Xptr, count, Hf, rg, dop, drw, dop_next, drw_next,
            gf, diag, diag_on, total_blocks, Sp, W, G);
    } else {
        blapo_s_fused_ine_impl<false><<<blapo_grid(total_blocks), 256, 0, 0>>>(
            Iptr, Xptr, count, Hf, rg, dop, drw, dop_next, drw_next,
            gf, diag, diag_on, total_blocks, Sp, W, G);
    }
}

// Level-2 reduction: G CTAs, one per group; sums W bounded partials, writes
// S_group[g] and r_g = sqrt(S_g/N_g + eps_w), then clears S_partial for next step.
// excl=1: 上游 update kernel 用独占 store 覆盖了 [0,W) 全部槽位，
//   下一有效步必然全覆盖，因此不需要清零（省掉 G*W 次全局写）。
__global__ void blapo_ine_reduce(float* S_partial, const float* rcount,
                                 const float* H, float* S_group, float* rgroup,
                                 int W, int excl) {
    if (g_blapo_gfinite == 0) return;   // skip whole step: keep cached S_g
    __shared__ float sm[256];
    int g = blockIdx.x;
    int tid = threadIdx.x;
    float s = 0.0f;
    for (int w = tid; w < W; w += 256) s += S_partial[g * W + w];
    sm[tid] = s;
    __syncthreads();
    for (int stride = 128; stride > 0; stride >>= 1) {
        if (tid < stride) sm[tid] += sm[tid + stride];
        __syncthreads();
    }
    if (tid == 0) {
        float total = sm[0];
        S_group[g] = total;
        float mean = total / fmaxf(rcount[g], 1.0f);
        rgroup[g] = sqrtf(fmaxf(mean + b_h(H, g, 18), 0.0f));
    }
#if SNOR_INE_EXCL
    if (excl) return;                  // 独占写入：无需清零
#endif
    for (int w = tid; w < W; w += 256) S_partial[g * W + w] = 0.0f;
}

// ---- v5 FFI entries ----
BLAPO_API void snor_blapo_step_ine(u64 I, u64 X, u64 H_ptr, u64 S_partial_ptr,
                                   u64 rcount_ptr, u64 rgroup_ptr, u64 S_group_ptr,
                                   u64 dopt_ptr, u64 draw_ptr, u64 diag_ptr,
                                   int count, int G, int total_blocks, int W,
                                   int diag_on) {
    const long long* Iptr = (const long long*)I;
    const int* Xptr = (const int*)X;
    float* Hf = (float*)H_ptr;
    float* Sp = (float*)S_partial_ptr;
    const float* rcount = (const float*)rcount_ptr;
    float* rg = (float*)rgroup_ptr;
    float* Sg = (float*)S_group_ptr;
    float* dop = (float*)dopt_ptr;
    float* drw = (float*)draw_ptr;
    void* diag = diag_on ? (void*)diag_ptr : nullptr;

    gf_begin(Iptr, Xptr, count);
    prof_begin();
    prof_kernel_begin(0);
    blapo_block_stats<<<blapo_grid(total_blocks), 256, 0, 0>>>(
        Iptr, Xptr, count, Hf, rg, dop, drw, diag, diag_on, total_blocks);
    prof_kernel_end(0);
    prof_kernel_begin(1);
    blapo_group_d<<<1, 64, 0, 0>>>(Hf, dop, drw, G);
    prof_kernel_end(1);
    prof_kernel_begin(2);
    blapo_update_ine<<<blapo_grid(total_blocks), 256, 0, 0>>>(
        Iptr, Xptr, count, Hf, diag, diag_on, total_blocks, Sp, W, G);
    prof_kernel_end(2);
    prof_kernel_begin(3);
    // 独占槽位仅在 gridDim.x == W 时成立（= blapo_grid(total_blocks) == W）。
    int _excl = (blapo_grid(total_blocks) == W) ? 1 : 0;
    blapo_ine_reduce<<<G, 256, 0, 0>>>(Sp, rcount, Hf, Sg, rg, W, _excl);
    prof_kernel_end(3);
    prof_end();
}

BLAPO_API void snor_blapo_step_s_ine(u64 I, u64 X, u64 H_ptr, u64 S_partial_ptr,
                                     u64 rcount_ptr, u64 rgroup_ptr, u64 S_group_ptr,
                                     u64 dopt_ptr, u64 draw_ptr, u64 dopt_next_ptr,
                                     u64 draw_next_ptr, u64 gfirst_ptr, u64 diag_ptr,
                                     int count, int G, int total_blocks, int W,
                                     int diag_on) {
    const long long* Iptr = (const long long*)I;
    const int* Xptr = (const int*)X;
    float* Hf = (float*)H_ptr;
    float* Sp = (float*)S_partial_ptr;
    const float* rcount = (const float*)rcount_ptr;
    float* rg = (float*)rgroup_ptr;
    float* Sg = (float*)S_group_ptr;
    float* dop = (float*)dopt_ptr;
    float* drw = (float*)draw_ptr;
    float* dop_next = (float*)dopt_next_ptr;
    float* drw_next = (float*)draw_next_ptr;
    const int* gf = (const int*)gfirst_ptr;
    void* diag = diag_on ? (void*)diag_ptr : nullptr;

    gf_begin(Iptr, Xptr, count);
    prof_begin();
    prof_kernel_begin(0);
    launch_s_fused_ine(false, Iptr, Xptr, count, Hf, rg, dop, drw,
                       dop_next, drw_next, gf, diag, diag_on, total_blocks, Sp, W, G);
    prof_kernel_end(0);
    prof_kernel_begin(1);
    // 独占槽位仅在 gridDim.x == W 时成立（= blapo_grid(total_blocks) == W）。
    int _excl = (blapo_grid(total_blocks) == W) ? 1 : 0;
    blapo_ine_reduce<<<G, 256, 0, 0>>>(Sp, rcount, Hf, Sg, rg, W, _excl);
    prof_kernel_end(1);
    prof_end();
}

// v6 low-LDS variant: identical math/state, no sg/sw LDS cache (RELOAD).
BLAPO_API void snor_blapo_step_s_ine_lowlds(u64 I, u64 X, u64 H_ptr, u64 S_partial_ptr,
                                     u64 rcount_ptr, u64 rgroup_ptr, u64 S_group_ptr,
                                     u64 dopt_ptr, u64 draw_ptr, u64 dopt_next_ptr,
                                     u64 draw_next_ptr, u64 gfirst_ptr, u64 diag_ptr,
                                     int count, int G, int total_blocks, int W,
                                     int diag_on) {
    const long long* Iptr = (const long long*)I;
    const int* Xptr = (const int*)X;
    float* Hf = (float*)H_ptr;
    float* Sp = (float*)S_partial_ptr;
    const float* rcount = (const float*)rcount_ptr;
    float* rg = (float*)rgroup_ptr;
    float* Sg = (float*)S_group_ptr;
    float* dop = (float*)dopt_ptr;
    float* drw = (float*)draw_ptr;
    float* dop_next = (float*)dopt_next_ptr;
    float* drw_next = (float*)draw_next_ptr;
    const int* gf = (const int*)gfirst_ptr;
    void* diag = diag_on ? (void*)diag_ptr : nullptr;
    gf_begin(Iptr, Xptr, count);
    launch_s_fused_ine(true, Iptr, Xptr, count, Hf, rg, dop, drw,
                       dop_next, drw_next, gf, diag, diag_on, total_blocks, Sp, W, G);
    // 独占槽位仅在 gridDim.x == W 时成立（= blapo_grid(total_blocks) == W）。
    int _excl = (blapo_grid(total_blocks) == W) ? 1 : 0;
    blapo_ine_reduce<<<G, 256, 0, 0>>>(Sp, rcount, Hf, Sg, rg, W, _excl);
}
