// SNOR native Adafactor execution kernels.
// Design constraint: no ATen/torch headers in this translation unit.
// Python passes raw device pointers; all reductions and scalar decisions stay on GPU.
#include <cstdint>
#include <pybind11/pybind11.h>
#include <hip/hip_runtime.h>
#include <hip/hip_bfloat16.h>
#include <hip/hip_fp16.h>

namespace py = pybind11;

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
        snor_store_f(row_var, state_idx, old + (mean - old) * beta, dtype);
    } else {  // col factor: mean over penultimate dim R
        int c = idx;
        for (int r = tid; r < R; r += 256) {
            float g = snor_load_f(grad, (m * R + r) * C + c, dtype) * grad_sign;
            local += g * g;
        }
        float mean = snor_block_sum(local, smem, tid) / (float)R;
        state_idx = m * C + c;
        float old = snor_load_f(col_var, state_idx, dtype);
        snor_store_f(col_var, state_idx, old + (mean - old) * beta, dtype);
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
    float u = g * rsqrtf(v) * coef;
    float p = snor_load_f(param, i, dtype) * wd_factor;
    snor_store_f(param, i, p + u, dtype);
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
    snor_store_f(variance, i, old + (g * g - old) * beta, dtype);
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
    float u = g * rsqrtf(v) * coef;
    float p = snor_load_f(param, i, dtype) * wd_factor;
    snor_store_f(param, i, p + u, dtype);
}

#define SNOR_LAUNCH_1D(kernel, n, ...)                                      \
    do {                                                                    \
        int blocks = ((n) + 255) / 256;                                     \
        kernel<<<blocks, 256, 0, stream>>>(__VA_ARGS__);                    \
    } while (0)

void snor_scalar_pre1(std::uintptr_t step_ptr,
                      std::uintptr_t p_norm_sq_ptr,
                      std::uintptr_t beta_ptr,
                      std::uintptr_t rho_ptr,
                      std::uintptr_t alpha_ptr,
                      float lr,
                      float beta2_decay,
                      float eps2,
                      float inv_sqrt_n,
                      std::uint64_t stream_val) {
    hipStream_t stream = reinterpret_cast<hipStream_t>(stream_val);
    snor_scalar_pre1_kernel<<<1, 1, 0, stream>>>(
        reinterpret_cast<float*>(step_ptr),
        reinterpret_cast<float*>(p_norm_sq_ptr),
        reinterpret_cast<float*>(beta_ptr),
        reinterpret_cast<float*>(rho_ptr),
        reinterpret_cast<float*>(alpha_ptr),
        lr, beta2_decay, eps2, inv_sqrt_n);
}

void snor_scalar_coef(std::uintptr_t alpha_ptr,
                      std::uintptr_t u_norm_sq_ptr,
                      std::uintptr_t coef_ptr,
                      float denom_scale,
                      std::uint64_t stream_val) {
    hipStream_t stream = reinterpret_cast<hipStream_t>(stream_val);
    snor_scalar_coef_kernel<<<1, 1, 0, stream>>>(
        reinterpret_cast<const float*>(alpha_ptr),
        reinterpret_cast<const float*>(u_norm_sq_ptr),
        reinterpret_cast<float*>(coef_ptr), denom_scale);
}

void snor_param_norm_sq(std::uintptr_t p, int n, int dtype,
                        std::uintptr_t out, std::uint64_t stream_val) {
    hipStream_t stream = reinterpret_cast<hipStream_t>(stream_val);
    float* o = reinterpret_cast<float*>(out);
    SNOR_LAUNCH_1D(snor_param_norm_sq_kernel, n, reinterpret_cast<const void*>(p), n, dtype, o);
}

void snor_row_col_update(std::uintptr_t grad_ptr,
                         std::uintptr_t row_ptr,
                         std::uintptr_t col_ptr,
                         int dtype,
                         int M,
                         int R,
                         int C,
                         std::uintptr_t beta_ptr,
                         int phase,
                         float grad_sign,
                         std::uint64_t stream_val) {
    hipStream_t stream = reinterpret_cast<hipStream_t>(stream_val);
    int count_x = (phase == 0) ? R : C;
    dim3 grid(count_x, M);
    snor_row_col_update_kernel<<<grid, 256, 0, stream>>>(
        reinterpret_cast<const void*>(grad_ptr),
        reinterpret_cast<void*>(row_ptr),
        reinterpret_cast<void*>(col_ptr),
        dtype, M, R, C, reinterpret_cast<const float*>(beta_ptr), phase, grad_sign);
}

void snor_row_var_mean(std::uintptr_t row_ptr,
                       int dtype,
                       int M,
                       int R,
                       std::uintptr_t out,
                       std::uint64_t stream_val) {
    hipStream_t stream = reinterpret_cast<hipStream_t>(stream_val);
    snor_row_var_mean_kernel<<<M, 256, 0, stream>>>(
        reinterpret_cast<const void*>(row_ptr), dtype, M, R, reinterpret_cast<float*>(out));
}

void snor_factored_update_norm(std::uintptr_t grad_ptr,
                               std::uintptr_t row_ptr,
                               std::uintptr_t col_ptr,
                               std::uintptr_t row_mean_ptr,
                               int dtype,
                               int M,
                               int R,
                               int C,
                               float eps1,
                               float eps1sq,
                               float grad_sign,
                               std::uintptr_t out,
                               std::uint64_t stream_val) {
    hipStream_t stream = reinterpret_cast<hipStream_t>(stream_val);
    int blocks_x = (R * C + 255) / 256;
    dim3 grid(blocks_x, M);
    snor_factored_update_norm_kernel<<<grid, 256, 0, stream>>>(
        reinterpret_cast<const void*>(grad_ptr),
        reinterpret_cast<const void*>(row_ptr),
        reinterpret_cast<const void*>(col_ptr),
        reinterpret_cast<const float*>(row_mean_ptr),
        dtype, M, R, C, eps1, eps1sq, grad_sign, reinterpret_cast<float*>(out));
}

void snor_factored_final(std::uintptr_t param_ptr,
                         std::uintptr_t grad_ptr,
                         std::uintptr_t row_ptr,
                         std::uintptr_t col_ptr,
                         std::uintptr_t row_mean_ptr,
                         int dtype,
                         int M,
                         int R,
                         int C,
                         float eps1,
                         float eps1sq,
                         float grad_sign,
                         std::uintptr_t coef_ptr,
                         float wd_factor,
                         std::uint64_t stream_val) {
    hipStream_t stream = reinterpret_cast<hipStream_t>(stream_val);
    int blocks_x = (R * C + 255) / 256;
    dim3 grid(blocks_x, M);
    snor_factored_final_kernel<<<grid, 256, 0, stream>>>(
        reinterpret_cast<void*>(param_ptr),
        reinterpret_cast<const void*>(grad_ptr),
        reinterpret_cast<const void*>(row_ptr),
        reinterpret_cast<const void*>(col_ptr),
        reinterpret_cast<const float*>(row_mean_ptr),
        dtype, M, R, C, eps1, eps1sq, grad_sign,
        reinterpret_cast<const float*>(coef_ptr), wd_factor);
}

void snor_vector_var_update(std::uintptr_t grad_ptr,
                            std::uintptr_t var_ptr,
                            int dtype,
                            int n,
                            std::uintptr_t beta_ptr,
                            float grad_sign,
                            std::uint64_t stream_val) {
    hipStream_t stream = reinterpret_cast<hipStream_t>(stream_val);
    SNOR_LAUNCH_1D(snor_vector_var_update_kernel, n,
                   reinterpret_cast<const void*>(grad_ptr),
                   reinterpret_cast<void*>(var_ptr), dtype, n,
                   reinterpret_cast<const float*>(beta_ptr), grad_sign);
}

void snor_vector_update_norm(std::uintptr_t grad_ptr,
                             std::uintptr_t var_ptr,
                             int dtype,
                             int n,
                             float eps1sq,
                             float grad_sign,
                             std::uintptr_t out,
                             std::uint64_t stream_val) {
    hipStream_t stream = reinterpret_cast<hipStream_t>(stream_val);
    SNOR_LAUNCH_1D(snor_vector_update_norm_kernel, n,
                   reinterpret_cast<const void*>(grad_ptr),
                   reinterpret_cast<const void*>(var_ptr), dtype, n, eps1sq,
                   grad_sign, reinterpret_cast<float*>(out));
}

void snor_vector_final(std::uintptr_t param_ptr,
                       std::uintptr_t grad_ptr,
                       std::uintptr_t var_ptr,
                       int dtype,
                       int n,
                       float eps1sq,
                       float grad_sign,
                       std::uintptr_t coef_ptr,
                       float wd_factor,
                       std::uint64_t stream_val) {
    hipStream_t stream = reinterpret_cast<hipStream_t>(stream_val);
    SNOR_LAUNCH_1D(snor_vector_final_kernel, n,
                   reinterpret_cast<void*>(param_ptr),
                   reinterpret_cast<const void*>(grad_ptr),
                   reinterpret_cast<const void*>(var_ptr), dtype, n, eps1sq,
                   grad_sign, reinterpret_cast<const float*>(coef_ptr), wd_factor);
}

PYBIND11_MODULE(TORCH_EXTENSION_NAME, m) {
    m.def("scalar_pre1", &snor_scalar_pre1);
    m.def("scalar_coef", &snor_scalar_coef);
    m.def("param_norm_sq", &snor_param_norm_sq);
    m.def("row_col_update", &snor_row_col_update);
    m.def("row_var_mean", &snor_row_var_mean);
    m.def("factored_update_norm", &snor_factored_update_norm);
    m.def("factored_final", &snor_factored_final);
    m.def("vector_var_update", &snor_vector_var_update);
    m.def("vector_update_norm", &snor_vector_update_norm);
    m.def("vector_final", &snor_vector_final);
}
