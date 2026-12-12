// SNOR native Adafactor execution kernels for Windows ROCm, FFI/ctypes entry points.
// No Python/pybind headers: MSVC 14.51 <cmath> conflicts with ROCm clang HIP wrapper.
#include <hip/hip_runtime.h>
#include <hip/hip_bfloat16.h>
#include <hip/hip_fp16.h>

typedef unsigned long long u64;
#define SNOR_API extern "C" __attribute__((dllexport))

// dtype code: 0=fp32, 1=bf16, 2=fp16
__device__ __forceinline__ float snor_load_f(const void* p, int i, int dtype) {
    if (dtype == 0) return reinterpret_cast<const float*>(p)[i];
    if (dtype == 1) return float(reinterpret_cast<const hip_bfloat16*>(p)[i]);
    return __half2float(reinterpret_cast<const __half*>(p)[i]);
}

__device__ __forceinline__ void snor_store_f(void* p, int i, float v, int dtype) {
    if (dtype == 0) {
        reinterpret_cast<float*>(p)[i] = v;
    } else if (dtype == 1) {
        reinterpret_cast<hip_bfloat16*>(p)[i] = hip_bfloat16(v);
    } else {
        reinterpret_cast<__half*>(p)[i] = __float2half(v);
    }
}

__device__ __forceinline__ float snor_block_sum(float v, float* smem, int tid) {
    smem[tid] = v;
    __syncthreads();
    for (int stride = 128; stride > 0; stride >>= 1) {
        if (tid < stride) smem[tid] += smem[tid + stride];
        __syncthreads();
    }
    return smem[0];
}

__global__ void snor_scalar_pre1_kernel(float* step,
                                        float* p_norm_sq,
                                        float* beta,
                                        float* rho,
                                        float* alpha,
                                        float lr,
                                        float beta2_decay,
                                        float eps2,
                                        float inv_sqrt_n) {
    if (blockIdx.x != 0 || threadIdx.x != 0) return;
    float s = *step + 1.0f;
    *step = s;
    float b = powf(s, beta2_decay);
    float r = fminf(lr, rsqrtf(s));
    float pnorm = sqrtf(fmaxf(*p_norm_sq, 0.0f));
    *beta = b;
    *rho = r;
    *alpha = fmaxf(pnorm * inv_sqrt_n, eps2) * r;
}

__global__ void snor_scalar_coef_kernel(const float* alpha,
                                        const float* u_norm_sq,
                                        float* coef,
                                        float denom_scale) {
    if (blockIdx.x != 0 || threadIdx.x != 0) return;
    float unorm = sqrtf(fmaxf(*u_norm_sq, 0.0f));
    float denom = fmaxf(1.0f, unorm * denom_scale);
    *coef = -*alpha / denom;
}

__global__ void snor_param_norm_sq_kernel(const void* p, int n, int dtype, float* out) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    int i = blockIdx.x * 256 + tid;
    float v = 0.0f;
    if (i < n) {
        float x = snor_load_f(p, i, dtype);
        v = x * x;
    }
    float s = snor_block_sum(v, smem, tid);
    if (tid == 0) atomicAdd(out, s);
}

__global__ void snor_row_col_update_kernel(const void* grad,
                                           void* row_var,
                                           void* col_var,
                                           int dtype,
                                           int M,
                                           int R,
                                           int C,
                                           const float* beta_ptr,
                                           int phase,
                                           float grad_sign) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    int idx = blockIdx.x;
    int m = blockIdx.y;
    float beta = *beta_ptr;
    float local = 0.0f;
    int state_idx = 0;

    if (phase == 0) {  // row factor: mean over last dim C
        int r = idx;
        int base = (m * R + r) * C;
        for (int c = tid; c < C; c += 256) {
            float g = snor_load_f(grad, base + c, dtype) * grad_sign;
            local += g * g;
        }
        float mean = snor_block_sum(local, smem, tid) / (float)C;
        state_idx = m * R + r;
        float old = snor_load_f(row_var, state_idx, dtype);
        snor_store_f(row_var, state_idx, fmaf((mean - old), beta, old), dtype);
    } else {  // col factor: mean over penultimate dim R
        int c = idx;
        for (int r = tid; r < R; r += 256) {
            float g = snor_load_f(grad, (m * R + r) * C + c, dtype) * grad_sign;
            local += g * g;
        }
        float mean = snor_block_sum(local, smem, tid) / (float)R;
        state_idx = m * C + c;
        float old = snor_load_f(col_var, state_idx, dtype);
        snor_store_f(col_var, state_idx, fmaf((mean - old), beta, old), dtype);
    }
}

__global__ void snor_row_var_mean_kernel(const void* row_var,
                                         int dtype,
                                         int M,
                                         int R,
                                         float* out) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    int m = blockIdx.x;
    float local = 0.0f;
    for (int r = tid; r < R; r += 256) {
        local += snor_load_f(row_var, m * R + r, dtype);
    }
    float mean = snor_block_sum(local, smem, tid) / (float)R;
    if (tid == 0) out[m] = mean;
}

__device__ __forceinline__ float snor_factored_var(const void* row_var,
                                                    const void* col_var,
                                                    int dtype,
                                                    int m,
                                                    int r,
                                                    int c,
                                                    int R,
                                                    int C,
                                                    const float* row_mean,
                                                    float eps1,
                                                    float eps1sq) {
    float rv = snor_load_f(row_var, m * R + r, dtype);
    float cv = snor_load_f(col_var, m * C + c, dtype);
    float denom = fmaxf(row_mean[m], eps1);
    float v = rv * cv / denom;
    return fmaxf(v, eps1sq);
}

__global__ void snor_factored_update_norm_kernel(const void* grad,
                                                  const void* row_var,
                                                  const void* col_var,
                                                  const float* row_mean,
                                                  int dtype,
                                                  int M,
                                                  int R,
                                                  int C,
                                                  float eps1,
                                                  float eps1sq,
                                                  float grad_sign,
                                                  float* out) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    int m = blockIdx.y;
    int total = R * C;
    int idx = blockIdx.x * 256 + tid;
    float local = 0.0f;
    if (idx < total) {
        int r = idx / C;
        int c = idx - r * C;
        float g = snor_load_f(grad, m * total + idx, dtype) * grad_sign;
        float v = snor_factored_var(row_var, col_var, dtype, m, r, c, R, C,
                                    row_mean, eps1, eps1sq);
        float u = g * rsqrtf(v);
        local = u * u;
    }
    float s = snor_block_sum(local, smem, tid);
    if (tid == 0) atomicAdd(out, s);
}

__global__ void snor_factored_final_kernel(void* param,
                                           const void* grad,
                                           const void* row_var,
                                           const void* col_var,
                                           const float* row_mean,
                                           int dtype,
                                           int M,
                                           int R,
                                           int C,
                                           float eps1,
                                           float eps1sq,
                                           float grad_sign,
                                           const float* coef_ptr,
                                           float wd_factor) {
    int m = blockIdx.y;
    int total = R * C;
    int idx = blockIdx.x * 256 + threadIdx.x;
    if (idx >= total) return;
    int i = m * total + idx;
    int r = idx / C;
    int c = idx - r * C;
    float coef = *coef_ptr;
    float g = snor_load_f(grad, i, dtype) * grad_sign;
    float v = snor_factored_var(row_var, col_var, dtype, m, r, c, R, C,
                                row_mean, eps1, eps1sq);
    float u0 = g * rsqrtf(v);
    float p = snor_load_f(param, i, dtype) * wd_factor;
    snor_store_f(param, i, fmaf(u0, coef, p), dtype);
}

__global__ void snor_vector_var_update_kernel(const void* grad,
                                               void* variance,
                                               int dtype,
                                               int n,
                                               const float* beta_ptr,
                                               float grad_sign) {
    int i = blockIdx.x * 256 + threadIdx.x;
    if (i >= n) return;
    float beta = *beta_ptr;
    float g = snor_load_f(grad, i, dtype) * grad_sign;
    float old = snor_load_f(variance, i, dtype);
    snor_store_f(variance, i, fmaf((g * g - old), beta, old), dtype);
}

__global__ void snor_vector_update_norm_kernel(const void* grad,
                                                const void* variance,
                                                int dtype,
                                                int n,
                                                float eps1sq,
                                                float grad_sign,
                                                float* out) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    int i = blockIdx.x * 256 + tid;
    float local = 0.0f;
    if (i < n) {
        float g = snor_load_f(grad, i, dtype) * grad_sign;
        float v = fmaxf(snor_load_f(variance, i, dtype), eps1sq);
        float u = g * rsqrtf(v);
        local = u * u;
    }
    float s = snor_block_sum(local, smem, tid);
    if (tid == 0) atomicAdd(out, s);
}

__global__ void snor_vector_final_kernel(void* param,
                                         const void* grad,
                                         const void* variance,
                                         int dtype,
                                         int n,
                                         float eps1sq,
                                         float grad_sign,
                                         const float* coef_ptr,
                                         float wd_factor) {
    int i = blockIdx.x * 256 + threadIdx.x;
    if (i >= n) return;
    float coef = *coef_ptr;
    float g = snor_load_f(grad, i, dtype) * grad_sign;
    float v = fmaxf(snor_load_f(variance, i, dtype), eps1sq);
    float u0 = g * rsqrtf(v);
    float p = snor_load_f(param, i, dtype) * wd_factor;
    snor_store_f(param, i, fmaf(u0, coef, p), dtype);
}

// ---- grouped/multi-tensor execution: flat persistent work queue ----
// Descriptor layout (int64 fields per tensor):
//   0 p, 1 grad, 2 state0, 3 state1, 4 row_mean, 5 step,
//   6 p_norm_sq, 7 u_norm_sq, 8 beta, 9 rho, 10 alpha, 11 coef,
//   12 n, 13 M, 14 R, 15 C, 16 dtype,
//   17 elem_off  = prefix sum of ceil(n/256)
//   18 row_off   = prefix sum of M*R   (row_col phase 0)
//   19 col_off   = prefix sum of M*C   (row_col phase 1)
//   20 mean_off  = prefix sum of M     (row_var_mean)
#define SNOR_I_STRIDE 21
#define SNOR_F_STRIDE 10   // +1: field 9 = sum-state flag (0=mean state, 1=sum state)
// Static Grid-Stride Worker Pool (Experiment A):
// gridDim.x = W = CU_count * r, a small fixed number configured from host.
// Each worker strides over tasks; task count and worker count are decoupled.
// No global atomic work queue, no per-tile block explosion.
// A scheduling chunk groups CHUNK_TILES compute tiles so reductions amortize
// their block-sum/atomic over many tiles of the same parameter.
#define SNOR_CHUNK_TILES 16
static int g_snor_workers = 0;

__device__ __forceinline__ u64 snor_i(const long long* I, int t, int k) {
    return (u64)I[t * SNOR_I_STRIDE + k];
}
__device__ __forceinline__ int snor_ii(const long long* I, int t, int k) {
    return (int)I[t * SNOR_I_STRIDE + k];
}
__device__ __forceinline__ float snor_f(const float* F, int t, int k) {
    return F[t * SNOR_F_STRIDE + k];
}
// Feature bits packed into float field 9 to avoid growing the descriptor again.
// bit0 = sum-state, bit1 = separable rsqrt scaling, bit2 = reserved (squared clip).
__device__ __forceinline__ bool snor_flag(const float* F, int t, int bit) {
    return ((int)snor_f(F, t, 9) & (1 << bit)) != 0;
}
// Flat work index -> owning tensor. Offsets are monotonic, so a small binary
// search replaces integer division/modulo in the launch path. Descriptors are
// a few KB and stay in L1/L2 for the whole step.
__device__ __forceinline__ int snor_owner(const long long* I, int count, int field, int w) {
    int lo = 0, hi = count - 1;
    while (lo < hi) {
        int mid = (lo + hi + 1) >> 1;
        if (snor_ii(I, mid, field) <= w) lo = mid; else hi = mid - 1;
    }
    return lo;
}
// Host-only: pick the fixed worker pool size. Never scales with task count.
inline int snor_worker_grid(int total_work) {
    int g = g_snor_workers > 0 ? g_snor_workers : total_work;
    if (g > total_work) g = total_work;  // avoid idle workers on tiny buckets
    return g < 1 ? 1 : g;
}
SNOR_API void snor_set_workers(int workers) {
    g_snor_workers = workers > 0 ? workers : 0;
}

__global__ void snor_group_param_norm_kernel(const long long* I,
                                             int count,
                                             int total_tiles) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    for (int tile = blockIdx.x; tile < total_tiles; tile += gridDim.x) {
        int t = snor_owner(I, count, 17, tile);
        int i = (tile - snor_ii(I, t, 17)) * 256 + tid;
        int n = snor_ii(I, t, 12);
        float acc = 0.0f;
        if (i < n) {
            int dtype = snor_ii(I, t, 16);
            float x = snor_load_f((const void*)snor_i(I, t, 0), i, dtype);
            acc = fmaf(x, x, 0.0f);
        }
        float s = snor_block_sum(acc, smem, tid);
        // Full-coverage partial slot: every valid tile writes exactly once,
        // so no zeroing and no atomic contention across 3.49B elements.
        if (tid == 0) ((float*)snor_i(I, t, 6))[tile - snor_ii(I, t, 17)] = s;
    }
}

__global__ void snor_group_scalar_pre1_kernel(const long long* I, const float* F) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    int t = blockIdx.x;
    int tiles = (snor_ii(I, t, 12) + 255) / 256;
    const float* pnorm = (const float*)snor_i(I, t, 6);
    float local = 0.0f;
    for (int j = tid; j < tiles; j += 256) local = fmaf(pnorm[j], 1.0f, local);
    float psum = snor_block_sum(local, smem, tid);
    if (tid == 0) {
        float* step = (float*)snor_i(I, t, 5);
        float s = *step + 1.0f;
        *step = s;
        float b = powf(s, snor_f(F, t, 1));
        float r = fminf(snor_f(F, t, 0), rsqrtf(s));
        float alpha = fmaxf(sqrtf(fmaxf(psum, 0.0f)) * snor_f(F, t, 7),
                            snor_f(F, t, 2)) * r;
        *(float*)snor_i(I, t, 8) = b;
        *(float*)snor_i(I, t, 9) = r;
        *(float*)snor_i(I, t, 10) = alpha;
    }
}

__global__ void snor_group_scalar_coef_kernel(const long long* I, const float* F) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    int t = blockIdx.x;
    int tiles = (snor_ii(I, t, 12) + 255) / 256;
    const float* unorm = (const float*)snor_i(I, t, 7);
    float local = 0.0f;
    for (int j = tid; j < tiles; j += 256) local = fmaf(unorm[j], 1.0f, local);
    float usum = snor_block_sum(local, smem, tid);
    if (tid == 0) {
        float u = sqrtf(fmaxf(usum, 0.0f));
        float denom = fmaxf(1.0f, u * snor_f(F, t, 8));
        *(float*)snor_i(I, t, 11) = -(*(float*)snor_i(I, t, 10)) / denom;
    }
}

__global__ void snor_group_row_col_kernel(const long long* I,
                                          const float* F,
                                          int count,
                                          int total_work,
                                          int phase) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    int field = phase == 0 ? 18 : 19;
    for (int w = blockIdx.x; w < total_work; w += gridDim.x) {
        int t = snor_owner(I, count, field, w);
        int local = w - snor_ii(I, t, field);
        int M = snor_ii(I, t, 13);
        int R = snor_ii(I, t, 14);
        int C = snor_ii(I, t, 15);
        int dim = phase == 0 ? R : C;
        int m = local / dim;
        int k = local - m * dim;
        int dtype = snor_ii(I, t, 16);
        float sign = snor_f(F, t, 5);
        float beta = *(float*)snor_i(I, t, 8);
        bool sum_state = snor_flag(F, t, 0);
        const void* grad = (const void*)snor_i(I, t, 1);
        float acc = 0.0f;

        if (phase == 0) {
            int base = (m * R + k) * C;
            for (int c = tid; c < C; c += 256) {
                float g = snor_load_f(grad, base + c, dtype) * sign;
                acc = fmaf(g, g, acc);
            }
            float stat = snor_block_sum(acc, smem, tid);
            if (!sum_state) stat /= (float)C;
            void* row = (void*)snor_i(I, t, 2);
            int si = m * R + k;
            float old = snor_load_f(row, si, dtype);
            snor_store_f(row, si, fmaf((stat - old), beta, old), dtype);
        } else {
            for (int r = tid; r < R; r += 256) {
                float g = snor_load_f(grad, (m * R + r) * C + k, dtype) * sign;
                acc = fmaf(g, g, acc);
            }
            float stat = snor_block_sum(acc, smem, tid);
            if (!sum_state) stat /= (float)R;
            void* col = (void*)snor_i(I, t, 3);
            int si = m * C + k;
            float old = snor_load_f(col, si, dtype);
            snor_store_f(col, si, fmaf((stat - old), beta, old), dtype);
        }
    }
}

__global__ void snor_group_row_var_mean_kernel(const long long* I,
                                               const float* F,
                                               int count,
                                               int total_work) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    for (int w = blockIdx.x; w < total_work; w += gridDim.x) {
        int t = snor_owner(I, count, 20, w);
        int m = w - snor_ii(I, t, 20);
        int R = snor_ii(I, t, 14);
        int dtype = snor_ii(I, t, 16);
        const void* row = (const void*)snor_i(I, t, 2);
        bool sum_state = snor_flag(F, t, 0);
        float local = 0.0f;
        for (int r = tid; r < R; r += 256) local += snor_load_f(row, m * R + r, dtype);
        float stat = snor_block_sum(local, smem, tid);
        if (!sum_state) stat /= (float)R;
        if (tid == 0) ((float*)snor_i(I, t, 4))[m] = stat;
    }
}

__global__ void snor_group_update_norm_kernel(const long long* I,
                                              const float* F,
                                              int count,
                                              int total_tiles) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    for (int tile = blockIdx.x; tile < total_tiles; tile += gridDim.x) {
        int t = snor_owner(I, count, 17, tile);
        int i = (tile - snor_ii(I, t, 17)) * 256 + tid;
        int n = snor_ii(I, t, 12);
        float local = 0.0f;
        if (i < n) {
            int R = snor_ii(I, t, 14);
            int C = snor_ii(I, t, 15);
            int rc = R * C;
            int m = i / rc;
            int e = i - m * rc;
            int r = e / C;
            int c = e - r * C;
            int dtype = snor_ii(I, t, 16);
            float sign = snor_f(F, t, 5);
            const void* grad = (const void*)snor_i(I, t, 1);
            const void* row = (const void*)snor_i(I, t, 2);
            const void* col = (const void*)snor_i(I, t, 3);
            const float* rmean = (const float*)snor_i(I, t, 4);
            float rv = snor_load_f(row, m * R + r, dtype);
            float cv = snor_load_f(col, m * C + c, dtype);
            bool sum_state = snor_flag(F, t, 0);
            float den_floor = snor_f(F, t, 3) * (sum_state ? (float)(R * C) : 1.0f);
            float den = fmaxf(rmean[m], den_floor);
            float inv_v;
            if (snor_flag(F, t, 1)) {
                inv_v = fminf(sqrtf(den) * rsqrtf(rv) * rsqrtf(cv),
                              rsqrtf(snor_f(F, t, 4)));
            } else {
                inv_v = rsqrtf(fmaxf(rv * cv / den, snor_f(F, t, 4)));
            }
            float u = snor_load_f(grad, i, dtype) * sign * inv_v;
            local = u * u;
        }
        float s = snor_block_sum(local, smem, tid);
        if (tid == 0) ((float*)snor_i(I, t, 7))[tile - snor_ii(I, t, 17)] = s;
    }
}

__global__ void snor_group_factored_final_kernel(const long long* I,
                                                 const float* F,
                                                 int count,
                                                 int total_tiles) {
    for (int tile = blockIdx.x; tile < total_tiles; tile += gridDim.x) {
        int t = snor_owner(I, count, 17, tile);
        int i = (tile - snor_ii(I, t, 17)) * 256 + threadIdx.x;
        int n = snor_ii(I, t, 12);
        if (i >= n) continue;
        int R = snor_ii(I, t, 14);
        int C = snor_ii(I, t, 15);
        int rc = R * C;
        int m = i / rc;
        int e = i - m * rc;
        int r = e / C;
        int c = e - r * C;
        int dtype = snor_ii(I, t, 16);
        float sign = snor_f(F, t, 5);
        const void* grad = (const void*)snor_i(I, t, 1);
        const void* row = (const void*)snor_i(I, t, 2);
        const void* col = (const void*)snor_i(I, t, 3);
        const float* rmean = (const float*)snor_i(I, t, 4);
        float rv = snor_load_f(row, m * R + r, dtype);
        float cv = snor_load_f(col, m * C + c, dtype);
        bool sum_state = snor_flag(F, t, 0);
        float den_floor = snor_f(F, t, 3) * (sum_state ? (float)(R * C) : 1.0f);
        float den = fmaxf(rmean[m], den_floor);
        float inv_v;
        if (snor_flag(F, t, 1)) {
            inv_v = fminf(sqrtf(den) * rsqrtf(rv) * rsqrtf(cv),
                          rsqrtf(snor_f(F, t, 4)));
        } else {
            inv_v = rsqrtf(fmaxf(rv * cv / den, snor_f(F, t, 4)));
        }
        float coef = *(float*)snor_i(I, t, 11);
        float u0 = snor_load_f(grad, i, dtype) * sign * inv_v;
        float p = snor_load_f((const void*)snor_i(I, t, 0), i, dtype) * snor_f(F, t, 6);
        snor_store_f((void*)snor_i(I, t, 0), i, fmaf(u0, coef, p), dtype);
    }
}

__global__ void snor_group_vector_var_update_kernel(const long long* I,
                                                    const float* F,
                                                    int count,
                                                    int total_tiles) {
    for (int tile = blockIdx.x; tile < total_tiles; tile += gridDim.x) {
        int t = snor_owner(I, count, 17, tile);
        int i = (tile - snor_ii(I, t, 17)) * 256 + threadIdx.x;
        int n = snor_ii(I, t, 12);
        if (i >= n) continue;
        int dtype = snor_ii(I, t, 16);
        float sign = snor_f(F, t, 5);
        float g = snor_load_f((const void*)snor_i(I, t, 1), i, dtype) * sign;
        float* var = (float*)snor_i(I, t, 2);
        float old = snor_load_f(var, i, dtype);
        float beta = *(float*)snor_i(I, t, 8);
        snor_store_f(var, i, fmaf((g * g - old), beta, old), dtype);
    }
}

__global__ void snor_group_vector_update_norm_kernel(const long long* I,
                                                     const float* F,
                                                     int count,
                                                     int total_tiles) {
    __shared__ float smem[256];
    int tid = threadIdx.x;
    for (int tile = blockIdx.x; tile < total_tiles; tile += gridDim.x) {
        int t = snor_owner(I, count, 17, tile);
        int i = (tile - snor_ii(I, t, 17)) * 256 + tid;
        int n = snor_ii(I, t, 12);
        float local = 0.0f;
        if (i < n) {
            int dtype = snor_ii(I, t, 16);
            float g = snor_load_f((const void*)snor_i(I, t, 1), i, dtype) * snor_f(F, t, 5);
            float v = fmaxf(snor_load_f((const void*)snor_i(I, t, 2), i, dtype),
                            snor_f(F, t, 4));
            float u = g * rsqrtf(v);
            local = u * u;
        }
        float s = snor_block_sum(local, smem, tid);
        if (tid == 0) ((float*)snor_i(I, t, 7))[tile - snor_ii(I, t, 17)] = s;
    }
}

__global__ void snor_group_vector_final_kernel(const long long* I,
                                               const float* F,
                                               int count,
                                               int total_tiles) {
    for (int tile = blockIdx.x; tile < total_tiles; tile += gridDim.x) {
        int t = snor_owner(I, count, 17, tile);
        int i = (tile - snor_ii(I, t, 17)) * 256 + threadIdx.x;
        int n = snor_ii(I, t, 12);
        if (i >= n) continue;
        int dtype = snor_ii(I, t, 16);
        float sign = snor_f(F, t, 5);
        float g = snor_load_f((const void*)snor_i(I, t, 1), i, dtype) * sign;
        float v = fmaxf(snor_load_f((const void*)snor_i(I, t, 2), i, dtype),
                        snor_f(F, t, 4));
        float coef = *(float*)snor_i(I, t, 11);
        float u0 = g * rsqrtf(v);
        float p = snor_load_f((const void*)snor_i(I, t, 0), i, dtype) * snor_f(F, t, 6);
        snor_store_f((void*)snor_i(I, t, 0), i, fmaf(u0, coef, p), dtype);
    }
}

SNOR_API void snor_group_param_norm(u64 I, u64 F, int count, int total_tiles) {
    int g = snor_worker_grid(total_tiles);
    snor_group_param_norm_kernel<<<g, 256, 0, 0>>>(
        (const long long*)I, count, total_tiles);
}

SNOR_API void snor_group_scalar_pre1(u64 I, u64 F, int count) {
    snor_group_scalar_pre1_kernel<<<count, 256, 0, 0>>>(
        (const long long*)I, (const float*)F);
}

SNOR_API void snor_group_scalar_coef(u64 I, u64 F, int count) {
    snor_group_scalar_coef_kernel<<<count, 256, 0, 0>>>(
        (const long long*)I, (const float*)F);
}

SNOR_API void snor_group_row_col(u64 I, u64 F, int count, int total_work, int phase) {
    int g = snor_worker_grid(total_work);
    snor_group_row_col_kernel<<<g, 256, 0, 0>>>(
        (const long long*)I, (const float*)F, count, total_work, phase);
}

SNOR_API void snor_group_row_var_mean(u64 I, u64 F, int count, int total_work) {
    int g = snor_worker_grid(total_work);
    snor_group_row_var_mean_kernel<<<g, 256, 0, 0>>>(
        (const long long*)I, (const float*)F, count, total_work);
}

SNOR_API void snor_group_update_norm(u64 I, u64 F, int count, int total_tiles) {
    int g = snor_worker_grid(total_tiles);
    snor_group_update_norm_kernel<<<g, 256, 0, 0>>>(
        (const long long*)I, (const float*)F, count, total_tiles);
}

SNOR_API void snor_group_factored_final(u64 I, u64 F, int count, int total_tiles) {
    int g = snor_worker_grid(total_tiles);
    snor_group_factored_final_kernel<<<g, 256, 0, 0>>>(
        (const long long*)I, (const float*)F, count, total_tiles);
}

SNOR_API void snor_group_vector_var_update(u64 I, u64 F, int count, int total_tiles) {
    int g = snor_worker_grid(total_tiles);
    snor_group_vector_var_update_kernel<<<g, 256, 0, 0>>>(
        (const long long*)I, (const float*)F, count, total_tiles);
}

SNOR_API void snor_group_vector_update_norm(u64 I, u64 F, int count, int total_tiles) {
    int g = snor_worker_grid(total_tiles);
    snor_group_vector_update_norm_kernel<<<g, 256, 0, 0>>>(
        (const long long*)I, (const float*)F, count, total_tiles);
}

SNOR_API void snor_group_vector_final(u64 I, u64 F, int count, int total_tiles) {
    int g = snor_worker_grid(total_tiles);
    snor_group_vector_final_kernel<<<g, 256, 0, 0>>>(
        (const long long*)I, (const float*)F, count, total_tiles);
}

SNOR_API void snor_scalar_pre1(u64 step_ptr,
                               u64 p_norm_sq_ptr,
                               u64 beta_ptr,
                               u64 rho_ptr,
                               u64 alpha_ptr,
                               float lr,
                               float beta2_decay,
                               float eps2,
                               float inv_sqrt_n) {
    snor_scalar_pre1_kernel<<<1, 1, 0, 0>>>(
        reinterpret_cast<float*>(step_ptr),
        reinterpret_cast<float*>(p_norm_sq_ptr),
        reinterpret_cast<float*>(beta_ptr),
        reinterpret_cast<float*>(rho_ptr),
        reinterpret_cast<float*>(alpha_ptr),
        lr, beta2_decay, eps2, inv_sqrt_n);
}

SNOR_API void snor_scalar_coef(u64 alpha_ptr,
                               u64 u_norm_sq_ptr,
                               u64 coef_ptr,
                               float denom_scale) {
    snor_scalar_coef_kernel<<<1, 1, 0, 0>>>(
        reinterpret_cast<const float*>(alpha_ptr),
        reinterpret_cast<const float*>(u_norm_sq_ptr),
        reinterpret_cast<float*>(coef_ptr), denom_scale);
}

SNOR_API void snor_param_norm_sq(u64 p, int n, int dtype, u64 out) {
    float* o = reinterpret_cast<float*>(out);
    int blocks = (n + 255) / 256;
    snor_param_norm_sq_kernel<<<blocks, 256, 0, 0>>>(
        reinterpret_cast<const void*>(p), n, dtype, o);
}

SNOR_API void snor_row_col_update(u64 grad_ptr,
                                  u64 row_ptr,
                                  u64 col_ptr,
                                  int dtype,
                                  int M,
                                  int R,
                                  int C,
                                  u64 beta_ptr,
                                  int phase,
                                  float grad_sign) {
    int count_x = (phase == 0) ? R : C;
    dim3 grid(count_x, M);
    snor_row_col_update_kernel<<<grid, 256, 0, 0>>>(
        reinterpret_cast<const void*>(grad_ptr),
        reinterpret_cast<void*>(row_ptr),
        reinterpret_cast<void*>(col_ptr),
        dtype, M, R, C, reinterpret_cast<const float*>(beta_ptr), phase, grad_sign);
}

SNOR_API void snor_row_var_mean(u64 row_ptr, int dtype, int M, int R, u64 out) {
    snor_row_var_mean_kernel<<<M, 256, 0, 0>>>(
        reinterpret_cast<const void*>(row_ptr), dtype, M, R, reinterpret_cast<float*>(out));
}

SNOR_API void snor_factored_update_norm(u64 grad_ptr,
                                        u64 row_ptr,
                                        u64 col_ptr,
                                        u64 row_mean_ptr,
                                        int dtype,
                                        int M,
                                        int R,
                                        int C,
                                        float eps1,
                                        float eps1sq,
                                        float grad_sign,
                                        u64 out) {
    int blocks_x = (R * C + 255) / 256;
    dim3 grid(blocks_x, M);
    snor_factored_update_norm_kernel<<<grid, 256, 0, 0>>>(
        reinterpret_cast<const void*>(grad_ptr),
        reinterpret_cast<const void*>(row_ptr),
        reinterpret_cast<const void*>(col_ptr),
        reinterpret_cast<const float*>(row_mean_ptr),
        dtype, M, R, C, eps1, eps1sq, grad_sign, reinterpret_cast<float*>(out));
}

SNOR_API void snor_factored_final(u64 param_ptr,
                                  u64 grad_ptr,
                                  u64 row_ptr,
                                  u64 col_ptr,
                                  u64 row_mean_ptr,
                                  int dtype,
                                  int M,
                                  int R,
                                  int C,
                                  float eps1,
                                  float eps1sq,
                                  float grad_sign,
                                  u64 coef_ptr,
                                  float wd_factor) {
    int blocks_x = (R * C + 255) / 256;
    dim3 grid(blocks_x, M);
    snor_factored_final_kernel<<<grid, 256, 0, 0>>>(
        reinterpret_cast<void*>(param_ptr),
        reinterpret_cast<const void*>(grad_ptr),
        reinterpret_cast<const void*>(row_ptr),
        reinterpret_cast<const void*>(col_ptr),
        reinterpret_cast<const float*>(row_mean_ptr),
        dtype, M, R, C, eps1, eps1sq, grad_sign,
        reinterpret_cast<const float*>(coef_ptr), wd_factor);
}

SNOR_API void snor_vector_var_update(u64 grad_ptr,
                                     u64 var_ptr,
                                     int dtype,
                                     int n,
                                     u64 beta_ptr,
                                     float grad_sign) {
    int blocks = (n + 255) / 256;
    snor_vector_var_update_kernel<<<blocks, 256, 0, 0>>>(
        reinterpret_cast<const void*>(grad_ptr),
        reinterpret_cast<void*>(var_ptr), dtype, n,
        reinterpret_cast<const float*>(beta_ptr), grad_sign);
}

SNOR_API void snor_vector_update_norm(u64 grad_ptr,
                                      u64 var_ptr,
                                      int dtype,
                                      int n,
                                      float eps1sq,
                                      float grad_sign,
                                      u64 out) {
    int blocks = (n + 255) / 256;
    snor_vector_update_norm_kernel<<<blocks, 256, 0, 0>>>(
        reinterpret_cast<const void*>(grad_ptr),
        reinterpret_cast<const void*>(var_ptr), dtype, n, eps1sq,
        grad_sign, reinterpret_cast<float*>(out));
}

SNOR_API void snor_vector_final(u64 param_ptr,
                                u64 grad_ptr,
                                u64 var_ptr,
                                int dtype,
                                int n,
                                float eps1sq,
                                float grad_sign,
                                u64 coef_ptr,
                                float wd_factor) {
    int blocks = (n + 255) / 256;
    snor_vector_final_kernel<<<blocks, 256, 0, 0>>>(
        reinterpret_cast<void*>(param_ptr),
        reinterpret_cast<const void*>(grad_ptr),
        reinterpret_cast<const void*>(var_ptr), dtype, n, eps1sq,
        grad_sign, reinterpret_cast<const float*>(coef_ptr), wd_factor);
}
