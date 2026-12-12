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
//        13 delta_rate, 14 tmax, 15 c_g, 16 c_r, 17 alpha, 18 eps_w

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
BLAPO_API int snor_blapo_version() {
    return BLAPO_KERNEL_VERSION * 1000000 + BLAPO_ABI_HASH;
}
BLAPO_API int snor_blapo_abi_hash() { return BLAPO_ABI_HASH; }
inline int blapo_grid(int total_work) {
    int g = g_blapo_workers > 0 ? g_blapo_workers : 512;
    if (g > total_work) g = total_work;
    return g < 1 ? 1 : g;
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

// ---- stage A: block stats + v update + coef ----
// v_raw stored BF16: EMA accumulated in FP32, cast to BF16 on store,
// reloaded via float() for h computation. v_opt/T/coef stay FP32.
__global__ void blapo_block_stats(const long long* I, const int* X, int count,
                                  const float* H, const float* rgroup,
                                  const float* dopt, const float* draw,
                                  void* diag, int diag_on, int total_blocks) {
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
            float T_base = c_g * sqrtf(fmaxf(vhat_o + eps, 0.0f));
            float T_target = fmaxf(fmaxf(T_base,
                                        c_r * sqrtf(fmaxf(vhat_r + eps, 0.0f))),
                                   T_init);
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
                float m_u = q_clip / (denom + eps_c);
                float rw = sqrtf(fmaxf(rw2m + b_h(H, g, 18), 0.0f));
                float dcap = rho * fmaxf(rw, kappa * rg);
                float c = (m_u <= dcap * dcap) ? 1.0f
                                               : dcap * rsqrtf(fmaxf(m_u + eps_c, 0.0f));
                c = fminf(c, cap_max);
                float h = (v_raw_n + eps) / fmaxf(v_opt_n + eps, eps);
                float alert = (sat_m > tau_s && h > tau_h) ? 1.0f : 0.0f;
                c *= s_alpha * (1.0f - 0.5f * alert);
                cf[b * 2] = c;
                cf[b * 2 + 1] = rsqrtf(fmaxf(denom, 0.0f));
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

        float du = 0, w2 = 0;
        for (int j = tid; j < k; j += 256) {
            int i = start + j;
            if (i < n) {
                float gv = b_load(gp, i, dtype);
                float wv = b_load(pp, i, dtype);
                float nw = wv;
                if (ok) {
                    float gc = fminf(fmaxf(gv, -T), T);   // clipped grad: register
                    float u = gc * inv;                    // preconditioned: register
                    nw = fmaf(-lr * c, u, wv * ag);         // fused update, FP32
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
            float T_base = c_gv * sqrtf(fmaxf(vhat_o + eps, 0.0f));
            float T_target = fmaxf(fmaxf(T_base,
                                        c_r * sqrtf(fmaxf(vhat_r + eps, 0.0f))), T_init);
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
                float m_u = q_clip / (denom + eps_c);
                float rw = sqrtf(fmaxf(rw2m + b_h(H, g, 18), 0.0f));
                float dcap = rho * fmaxf(rw, kappa * rg);
                float c = (m_u <= dcap * dcap) ? 1.0f
                                               : dcap * rsqrtf(fmaxf(m_u + eps_c, 0.0f));
                c = fminf(c, cap_max);
                float h = (v_raw_n + eps) / fmaxf(v_opt_n + eps, eps);
                float alert = (sat_m > tau_s && h > tau_h) ? 1.0f : 0.0f;
                c *= s_alpha * (1.0f - 0.5f * alert);
                cf[b * 2] = c;
                cf[b * 2 + 1] = rsqrtf(fmaxf(denom, 0.0f));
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
            for (int j = tid; j < k; j += 256) {
                int i = start + j;
                if (i < n) {
                    float wv = sw[j];
                    float u = sg[j] * inv;
                    float nw = fmaf(-lr * c, u, wv * ag);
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
// Reuses the proven v4 reduction kernels; called ONCE at construction /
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

// BLAPO-L update + INE partial. Same BLAPO math as blapo_update; the ONLY
// addition is tacc[g] += nw*nw accumulated into registers while nw is already
// resident, then one per-group CTA reduction + atomicAdd into S_partial.
__global__ void blapo_update_ine(const long long* I, const int* X, int count,
                                 const float* H, void* diag, int diag_on,
                                 int total_blocks, float* S_partial, int W) {
    __shared__ float sm_du[256], sm_w2[256], sm_p[256];
    __shared__ float s_c, s_inv, s_T, s_ag;
    int wid = blockIdx.x;
    int tid = threadIdx.x;
    float tacc[8];
#pragma unroll
    for (int q = 0; q < 8; ++q) tacc[q] = 0.0f;
    for (int b = wid; b < total_blocks; b += gridDim.x) {
        int t = b_owner(X, count, 4, b);
        int local = b - b_x(X, t, 4);
        int n = b_x(X, t, 0);
        int k = b_x(X, t, 2);
        int dtype = b_x(X, t, 1);
        int g = b_x(X, t, 5);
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

        float du = 0, w2 = 0;
        for (int j = tid; j < k; j += 256) {
            int i = start + j;
            if (i < n) {
                float gv = b_load(gp, i, dtype);
                float wv = b_load(pp, i, dtype);
                float nw = wv;                       // finite-skip keeps old w
                if (ok) {
                    float gc = fminf(fmaxf(gv, -T), T);
                    float u = gc * inv;
                    nw = fmaf(-lr * c, u, wv * ag);   // fused update, FP32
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
    for (int g = 0; g < 8; ++g) {
        float s = b_block_sum(tacc[g], sm_p, tid);
        if (tid == 0 && s != 0.0f) atomicAdd(&S_partial[g * W + wid], s);
        __syncthreads();
    }
}

// BLAPO-S fused update + INE partial. k<=4096 verified by host analyzer.
__global__ void blapo_s_fused_ine(const long long* I, const int* X, int count,
                                  const float* H, const float* rgroup,
                                  float* dopt, float* draw,
                                  float* dopt_next, float* draw_next,
                                  const int* gfirst, void* diag,
                                  int diag_on, int total_blocks,
                                  float* S_partial, int W) {
    __shared__ float sg[4096], sw[4096];
    __shared__ float sm[5][256];
    __shared__ float s_T, s_alpha, s_c, s_inv, s_ag;
    int wid = blockIdx.x;
    int tid = threadIdx.x;
    float tacc[8];
#pragma unroll
    for (int q = 0; q < 8; ++q) tacc[q] = 0.0f;
    for (int b = wid; b < total_blocks; b += gridDim.x) {
        int t = b_owner(X, count, 4, b);
        int local = b - b_x(X, t, 4);
        int n = b_x(X, t, 0), dtype = b_x(X, t, 1), k = b_x(X, t, 2), g = b_x(X, t, 5);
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
            float T_base = c_gv * sqrtf(fmaxf(vhat_o + eps, 0.0f));
            float T_target = fmaxf(fmaxf(T_base,
                                        c_r * sqrtf(fmaxf(vhat_r + eps, 0.0f))),
                                   T_init);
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
                float m_u = q_clip / (denom + eps_c);
                float rw = sqrtf(fmaxf(rw2m + b_h(H, g, 18), 0.0f));
                float dcap = rho * fmaxf(rw, kappa * rg);
                float c = (m_u <= dcap * dcap) ? 1.0f
                                               : dcap * rsqrtf(fmaxf(m_u + eps_c, 0.0f));
                c = fminf(c, cap_max);
                float h = (v_raw_n + eps) / fmaxf(v_opt_n + eps, eps);
                float alert = (sat_m > tau_s && h > tau_h) ? 1.0f : 0.0f;
                c *= s_alpha * (1.0f - 0.5f * alert);
                cf[b * 2] = c; cf[b * 2 + 1] = rsqrtf(fmaxf(denom, 0.0f));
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
            for (int j = tid; j < k; j += 256) {
                int i = start + j;
                if (i < n) {
                    float wv = sw[j];
                    float u = sg[j] * inv;
                    float nw = fmaf(-lr * c, u, wv * ag);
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
    for (int g = 0; g < 8; ++g) {
        float s = b_block_sum(tacc[g], sm[0], tid);
        if (tid == 0 && s != 0.0f) atomicAdd(&S_partial[g * W + wid], s);
        __syncthreads();
    }
}

// Level-2 reduction: G CTAs, one per group; sums W bounded partials, writes
// S_group[g] and r_g = sqrt(S_g/N_g + eps_w), then clears S_partial for next step.
__global__ void blapo_ine_reduce(float* S_partial, const float* rcount,
                                 const float* H, float* S_group, float* rgroup,
                                 int W) {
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
        Iptr, Xptr, count, Hf, diag, diag_on, total_blocks, Sp, W);
    prof_kernel_end(2);
    prof_kernel_begin(3);
    blapo_ine_reduce<<<G, 256, 0, 0>>>(Sp, rcount, Hf, Sg, rg, W);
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

    prof_begin();
    prof_kernel_begin(0);
    blapo_s_fused_ine<<<blapo_grid(total_blocks), 256, 0, 0>>>(
        Iptr, Xptr, count, Hf, rg, dop, drw, dop_next, drw_next,
        gf, diag, diag_on, total_blocks, Sp, W);
    prof_kernel_end(0);
    prof_kernel_begin(1);
    blapo_ine_reduce<<<G, 256, 0, 0>>>(Sp, rcount, Hf, Sg, rg, W);
    prof_kernel_end(1);
    prof_end();
}
