// SNOR / BLAPO native CUDA kernels — 2026-12-12
// 共享数值契约见 docs/SHARED_NUMERICAL_CONTRACT.md。禁止在此文件单独改公式。
// 设计要点（不是 HIP 语法转译）：
//   * fused: clip 统计 + 双 EMA 状态 + trust scale + 参数更新 + INE partial sum 单遍完成；
//   * hierarchical reduction: warp shuffle -> CTA shared -> partial buffer -> finalize；
//   * architecture-aware launch: 由 host 端按 SM 8.6 / 8.9 / 12.0 选 threads 与 elems/thread；
//   * global finite gate 两阶段：先全量 finite scan，再决定是否整步提交。
#include <cuda_runtime.h>
#include <cstdint>

// ptrs layout per block: [grad, weight, v_opt, v_raw, d_opt, d_raw, T, c, inv]
#define SNOR_PTRS_PER_BLOCK 9

__device__ __forceinline__ float warp_sum(float v) {
    for (int off = 16; off > 0; off >>= 1) v += __shfl_down_sync(0xffffffff, v, off);
    return v;
}
__device__ __forceinline__ float block_sum(float v, float* smem) {
    int lane = threadIdx.x & 31, wid = threadIdx.x >> 5;
    v = warp_sum(v);
    if (lane == 0) smem[wid] = v;
    __syncthreads();
    int nw = blockDim.x >> 5;
    float s = (threadIdx.x < nw) ? smem[threadIdx.x] : 0.f;
    if (wid == 0) s = warp_sum(s);
    __syncthreads();
    if (threadIdx.x == 0) smem[0] = s;
    __syncthreads();
    return smem[0];
}

// ---- phase 0: global finite scan (only when SNOR_GLOBAL_FINITE=1) ----
__global__ void blapo_cuda_finite_scan(const float* const* ptrs, int total_blocks,
                                       int k, int n_total, int* bad) {
    int b = blockIdx.x * blockDim.x + threadIdx.x;
    if (b >= total_blocks) return;
    int start = b * k;
    int end = min(start + k, n_total);
    const float* g = ptrs[b * SNOR_PTRS_PER_BLOCK + 0];
    const float* w = ptrs[b * SNOR_PTRS_PER_BLOCK + 1];
    for (int i = start; i < end; ++i) {
        if (!isfinite(g[i]) || !isfinite(w[i])) { atomicMax(bad, 1); return; }
    }
}

// ---- main fused update ----
// Each CTA owns one logical block. Group id is derived from block id by host-built
// gfirst_t: gfirst[g] = first block of group g (monotonic).
__global__ void blapo_cuda_fused(
    float* const* ptrs, const int* gfirst, int ngroups,
    float* v_opt, float* v_raw, float* d_opt, float* d_raw, float* Tbuf,
    float* cbuf, float* invbuf, float* S_partial, const float* rgroup,
    int workers, int k, int n_total, int normalise_by_k,
    float lr, float beta_o, float beta_r, float eps, float eps_w, float eps_c,
    float d_safe, float rho, float cap_max, float kappa, float t_min,
    float c_g, float c_r, float delta_rate, float threshold_max,
    float tau_s, float tau_h, int skip_all) {

    extern __shared__ float smem_raw[];
    float* smem = smem_raw;
    int b = blockIdx.x;
    if (b >= 0 && skip_all) return;             // global gate: no read/write at all
    int wid = blockIdx.y;                        // worker slot for INE partial
    int start = b * k;
    int end = min(start + k, n_total);
    int count = end - start;
    if (count <= 0) return;

    float* g = ptrs[b * SNOR_PTRS_PER_BLOCK + 0];
    float* w = ptrs[b * SNOR_PTRS_PER_BLOCK + 1];
    float vo = v_opt[b], vr = v_raw[b], do_ = d_opt[b], dr = d_raw[b], tp = Tbuf[b];

    // group id: binary-ish small loop (groups <= ~16 in practice)
    int gg = 0;
    for (int gidx = 0; gidx < ngroups; ++gidx) if (b >= gfirst[gidx]) gg = gidx;
    float rg = rgroup[gg];

    // threshold with rate limit (contract §2 step 1)
    float vho = vo / fmaxf(do_, d_safe), vhr = vr / fmaxf(dr, d_safe);
    float ti = fmaxf(t_min, kappa * rg);
    float tb = c_g * sqrtf(vho + eps);
    float tt = fminf(threshold_max, fmaxf(fmaxf(tb, c_r * sqrtf(vhr + eps)), ti));
    float Tn = (tt > tp) ? fminf(tt, tp * (1.f + delta_rate))
                         : fmaxf(tt, tp * (1.f - delta_rate));
    Tn = fminf(fmaxf(Tn, t_min), threshold_max);

    float q_clip = 0.f, q_raw = 0.f, rw2 = 0.f, sat = 0.f;
    for (int i = start + threadIdx.x; i < end; i += blockDim.x) {
        float gv = g[i], wv = w[i];
        float gc = fminf(fmaxf(gv, -Tn), Tn);
        q_clip += gc * gc; q_raw += gv * gv; rw2 += wv * wv;
        sat += (fabsf(gv) > Tn) ? 1.f : 0.f;
    }
    float denom_n = (float)max(count, 1);
    if (normalise_by_k) denom_n = (float)k;
    q_clip = block_sum(q_clip, smem) / denom_n;
    __syncthreads();
    q_raw  = block_sum(q_raw,  smem) / denom_n;
    __syncthreads();
    rw2    = block_sum(rw2,    smem) / denom_n;
    __syncthreads();
    sat    = block_sum(sat,    smem) / denom_n;
    __syncthreads();

    float bo = beta_o, br = beta_r;             // adaptive_beta not in native path
    float vo_n = bo * vo + (1.f - bo) * q_clip;
    float vr_n = br * vr + (1.f - br) * q_raw;
    float do_n = bo * do_ + (1.f - bo);
    float dr_n = br * dr + (1.f - br);

    float den = vo_n / fmaxf(do_n, d_safe) + eps;
    float inv = rsqrtf(den);
    float mu = q_clip / (den + eps_c);
    float rw = sqrtf(rw2 + eps_w);
    float cap = rho * fmaxf(rw, kappa * rg);
    float c = (mu <= cap * cap) ? 1.f : cap * rsqrtf(mu + eps_c);
    c = fminf(c, cap_max);
    float h = (vr_n + eps) / (vo_n + eps);
    float alert = (sat > tau_s && h > tau_h) ? 1.f : 0.f;
    c *= (1.f - 0.5f * alert);
    cbuf[b] = c; invbuf[b] = inv;
    if (threadIdx.x == 0) {
        v_opt[b] = vo_n; v_raw[b] = vr_n; d_opt[b] = do_n; d_raw[b] = dr_n; Tbuf[b] = Tn;
    }

    // update + INE partial: accumulate square of ACTUAL STORED value
    float acc = 0.f;
    for (int i = start + threadIdx.x; i < end; i += blockDim.x) {
        float wv = w[i], gv = fminf(fmaxf(g[i], -Tn), Tn);
        float wn = wv - lr * c * (gv * inv);
        w[i] = wn;
        acc += wn * wn;
    }
    acc = block_sum(acc, smem);
    if (threadIdx.x == 0) atomicAdd(&S_partial[gg * workers + wid], acc);
}

// ---- INE finalize: partial -> squared sum / rms ----
// Shared-memory variant bound to Python.
__global__ void blapo_cuda_ine_final(float* S_partial, float* S_group, float* rgroup,
                                     int workers, float eps_w, const int* rcount) {
    extern __shared__ float sh[];
    int g = blockIdx.x;
    float s = 0.f;
    for (int i = threadIdx.x; i < workers; i += blockDim.x) s += S_partial[g * workers + i];
    int lane = threadIdx.x & 31, w = threadIdx.x >> 5;
    s = warp_sum(s);
    if (lane == 0) sh[w] = s;
    __syncthreads();
    if (w == 0 && lane < (blockDim.x >> 5)) {
        float v = sh[lane];
        for (int off = 16; off > 0; off >>= 1) v += __shfl_down_sync(0xffffffff, v, off);
        if (lane == 0) {
            S_group[g] = s = v;
            int n = rcount ? rcount[g] : 1;
            rgroup[g] = sqrtf(v / fmaxf(n, 1) + eps_w);
        }
    }
    __syncthreads();
    if (threadIdx.x < workers) S_partial[g * workers + threadIdx.x] = 0.f;
}

// ---- full recalibration (external weight mutation / first step / ckpt load) ----
__global__ void blapo_cuda_recalib(float* const* ptrs, int total_blocks, int k, int n_total,
                                   const int* gfirst, int ngroups, float* S_group, float* rgroup,
                                   float eps_w) {
    extern __shared__ float sh[];
    int b = blockIdx.x;
    if (b >= total_blocks) return;
    int start = b * k, end = min(start + k, n_total);
    float* w = ptrs[b * SNOR_PTRS_PER_BLOCK + 1];
    float acc = 0.f;
    for (int i = start + threadIdx.x; i < end; i += blockDim.x) acc += w[i] * w[i];
    int lane = threadIdx.x & 31, wid = threadIdx.x >> 5;
    acc = warp_sum(acc);
    if (lane == 0) sh[wid] = acc;
    __syncthreads();
    if (wid == 0) {
        float v = sh[lane];
        for (int off = 16; off > 0; off >>= 1) v += __shfl_down_sync(0xffffffff, v, off);
        if (lane == 0) {
            int gg = 0;
            for (int gi = 0; gi < ngroups; ++gi) if (b >= gfirst[gi]) gg = gi;
            atomicAdd(&S_group[gg], v);
        }
    }
    // rgroup finalized by blapo_cuda_ine_final with zeroed partials; caller zeroes S_group first.
}
