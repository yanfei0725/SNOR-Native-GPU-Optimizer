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
// Binary identity: kernel version + ABI + precision layout. Python validates
// this before use so a stale/incompatible DLL is never silently reused.
// version 3: v3 precision (BF16 v_raw/telemetry, int32 descriptor, param-RMS)
#define BLAPO_KERNEL_VERSION 3
#define BLAPO_ABI_HASH 20261212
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

    blapo_rg_reset<<<1, 64, 0, 0>>>(rsum, G);
    blapo_rg_tile<<<blapo_grid(count), 256, 0, 0>>>(Iptr, Xptr, count, rsum, G);
    blapo_rg_final<<<1, 64, 0, 0>>>(rsum, rcount, Hf, rg, G);
    blapo_block_stats<<<blapo_grid(total_blocks), 256, 0, 0>>>(
        Iptr, Xptr, count, Hf, rg, dop, drw, diag, diag_on, total_blocks);
    blapo_group_d<<<1, 64, 0, 0>>>(Hf, dop, drw, G);
    blapo_update<<<blapo_grid(total_blocks), 256, 0, 0>>>(
        Iptr, Xptr, count, Hf, diag, diag_on, total_blocks);
}
