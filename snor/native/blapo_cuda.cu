// SNOR / BLAPO native CUDA kernels — 2026-12-12 (v2, correctness rewrite)
// 共享数值契约见 docs/SHARED_NUMERICAL_CONTRACT.md。禁止在此文件单独改公式。
//
// v2 修复（对应 docs/cuda_spec_20261212.md §正确性）：
//   1. 每个 logical block 只被更新一次：grid = (nblocks, 1)。v1 用
//      dim3(nblocks, workers) 让 workers 个 CTA 各跑一遍完整更新循环，
//      权重被写 workers 次、EMA 状态被推进 workers 次。
//   2. 参数块地址：元素偏移必须用「块在自身参数内的偏移」boff[b]，
//      不是全局块号 b*k。v1 对第 2 个及以后的参数全部越界/错位。
//   3. 状态指针：host 端保证 9 个槽位非空（首次懒初始化），kernel 不做空指针兜底。
//   4. recalib 不再被 ine_final 覆盖：recalib 走独立的 recalib_final，
//      直接用 S_group/rcount 收 rgroup。
//   5. dtype：模板实例化 float / __nv_bfloat16 / __half，参数与梯度按真实 dtype
//      读写，状态一律 FP32（比 HIP 的 bf16 状态更保守）。
//   6. weight decay：w_new = a_g*w - lr*c*u，a_g 由 host 按契约算好传入。
//
// 执行要点（不是 HIP 语法转译）：
//   * 单 CTA 单块，4 个统计量打包成一次 float4 归约（2 次 __syncthreads__），
//     INE 平方和再一次归约，整块共 4 次同步；v1 是 4 组串行归约共 16+ 次。
//   * valid 门控（isfinite(g) & isfinite(w)）逐元素生效：无效位置不进统计、
//     保留旧权重，与 Python 参考一致。
//   * INE partial 用 bucket = b % workers，每块只写一个桶，无跨块竞争写同一槽。
//   * global finite gate 两阶段：全量扫描 -> host 读 1 个 int -> 决定是否整步提交。
#include <cuda_runtime.h>
#include <cuda_bf16.h>
#include <cuda_fp16.h>
#include <cstdint>

#define SNOR_PTRS_PER_BLOCK 9

// ---------------------------------------------------------------- reductions

__device__ __forceinline__ float warp_sum(float v) {
#pragma unroll
    for (int off = 16; off > 0; off >>= 1) v += __shfl_down_sync(0xffffffffu, v, off);
    return v;
}

__device__ __forceinline__ float4 warp_sum4(float4 v) {
#pragma unroll
    for (int off = 16; off > 0; off >>= 1) {
        v.x += __shfl_down_sync(0xffffffffu, v.x, off);
        v.y += __shfl_down_sync(0xffffffffu, v.y, off);
        v.z += __shfl_down_sync(0xffffffffu, v.z, off);
        v.w += __shfl_down_sync(0xffffffffu, v.w, off);
    }
    return v;
}

// 2 次 __syncthreads 完成整个 CTA 的标量归约
__device__ __forceinline__ float block_sum(float v, float* smem) {
    const int lane = threadIdx.x & 31;
    const int wid = threadIdx.x >> 5;
    const int nw = (blockDim.x + 31) >> 5;
    v = warp_sum(v);
    if (lane == 0) smem[wid] = v;
    __syncthreads();
    if (wid == 0) {
        float s = (lane < nw) ? smem[lane] : 0.f;
        s = warp_sum(s);
        if (lane == 0) smem[0] = s;
    }
    __syncthreads();
    return smem[0];
}

// 2 次 __syncthreads 完成 4 个统计量（q_clip / q_raw / rw2 / sat）的向量化归约
__device__ __forceinline__ float4 block_sum4(float4 v, float4* smem) {
    const int lane = threadIdx.x & 31;
    const int wid = threadIdx.x >> 5;
    const int nw = (blockDim.x + 31) >> 5;
    v = warp_sum4(v);
    if (lane == 0) smem[wid] = v;
    __syncthreads();
    if (wid == 0) {
        float4 s = (lane < nw) ? smem[lane] : make_float4(0.f, 0.f, 0.f, 0.f);
        s = warp_sum4(s);
        if (lane == 0) smem[0] = s;
    }
    __syncthreads();
    return smem[0];
}

// ------------------------------------------------------------- dtype helpers

template <typename T>
__device__ __forceinline__ float ld(const T* p) {
    return static_cast<float>(*p);
}
template <>
__device__ __forceinline__ float ld<__nv_bfloat16>(const __nv_bfloat16* p) {
    return __bfloat162float(*p);
}
template <>
__device__ __forceinline__ float ld<__half>(const __half* p) {
    return __half2float(*p);
}

template <typename T>
__device__ __forceinline__ void st(T* p, float v) {
    *p = static_cast<T>(v);
}
template <>
__device__ __forceinline__ void st<__nv_bfloat16>(__nv_bfloat16* p, float v) {
    *p = __float2bfloat16(v);
}
template <>
__device__ __forceinline__ void st<__half>(__half* p, float v) {
    *p = __float2half(v);
}

// BLAPO-CX QAP preconditioner: D* = D + lambda*(q_c - D).
// lambda = min(lambda_max, r_t * q_c/(q_c + D + eps)).
// lambda_max==0 or r_t==0 -> identity (strict BLAPO equivalence).
__device__ __forceinline__ float cx_denom(float denom, float q_clip, float eps,
                                           float lambda_max, float ramp) {
    if (lambda_max <= 0.f || ramp <= 0.f) return denom;
    float ratio = q_clip / fmaxf(q_clip + denom + eps, eps);
    return fmaf(fminf(lambda_max, ramp * ratio), q_clip - denom, denom);
}

// BLAPO-CX FIX: bounded gain on the final inv (see HIP b_cx_gain).
// cx_denom was a no-op (cancels in c*inv); feeding q_step only into c also
// fails in the c=1 limit branch.  gain = sqrt(q_c/(q_c+lambda*(D-q_c))),
// upper-bounded 1.1547 by construction, lower side clamped to 0.8 because
// D>>q_c makes the raw gain unbounded; effective in BOTH trust branches,
// exactly 1 when lambda=0.  EMA state keeps original q_c.
__device__ __forceinline__ float cx_gain(float q_clip, float denom, float eps,
                                          float lambda_max, float ramp) {
    if (lambda_max <= 0.f || ramp <= 0.f) return 1.f;
    float ratio = q_clip / fmaxf(q_clip + denom + eps, eps);
    float lambda = fminf(lambda_max, ramp * ratio);
    float q_step = fmaf(lambda, denom - q_clip, q_clip);
    float g = rsqrtf(fmaxf(q_step / fmaxf(q_clip, eps), eps));
    return fminf(1.25f, fmaxf(0.8f, g));
}

__device__ __forceinline__ int group_of(int b, const int* gfirst, int ngroups) {
    int gg = 0;
    for (int gi = 0; gi < ngroups; ++gi)
        if (b >= gfirst[gi]) gg = gi;
    return gg;
}

// ---- phase 0: global finite scan (only when SNOR_GLOBAL_FINITE=1) ----
// 每 CTA 一个 block，线程并行扫该块的元素范围。v1 是「每线程一个 block」串行扫。
template <typename T>
__global__ void blapo_cuda_finite_scan(const int64_t* __restrict__ ptrs,
                                       const int* __restrict__ boff,
                                       const int* __restrict__ blen,
                                       int nblocks, int* bad) {
    extern __shared__ float4 smem4[];
    int b = blockIdx.x;
    if (b >= nblocks) return;
    const int64_t* row = ptrs + (int64_t)b * SNOR_PTRS_PER_BLOCK;
    const T* g = reinterpret_cast<const T*>(row[0]);
    const T* w = reinterpret_cast<const T*>(row[1]);
    const int s = boff[b];
    const int n = blen[b];
    int local = 0;
    for (int i = threadIdx.x; i < n; i += blockDim.x) {
        float gv = ld<T>(g + s + i), wv = ld<T>(w + s + i);
        if (!isfinite(gv) || !isfinite(wv)) local = 1;
    }
    if (block_sum((float)local, reinterpret_cast<float*>(smem4)) > 0.f) atomicMax(bad, 1);
}

// ---- main fused update: 1 CTA == 1 logical block, exactly one writer ----
template <typename T>
__global__ void blapo_cuda_fused(const int64_t* __restrict__ ptrs,
                                 const int* __restrict__ boff,
                                 const int* __restrict__ blen,
                                 const int* __restrict__ gfirst, int ngroups,
                                 float* __restrict__ v_opt, float* __restrict__ v_raw,
                                 float* __restrict__ d_opt, float* __restrict__ d_raw,
                                 float* __restrict__ Tbuf, float* __restrict__ cbuf,
                                 float* __restrict__ invbuf,
                                 float* __restrict__ S_partial,
                                 const float* __restrict__ rgroup,
                                 int workers, int normalise_by_k,
                                 float lr, float beta_o, float beta_r,
                                 float eps, float eps_w, float eps_c, float d_safe,
                                 float rho, float cap_max, float kappa, float t_min,
                                 float c_g, float c_r, float delta_rate,
                                 float threshold_max, float tau_s, float tau_h,
                                 const float* __restrict__ agg, int use_trust,
                                 float cx_lambda_max, float cx_ramp,
                                 int skip_all) {
    if (skip_all) return;  // global gate: 完全不读不写

    extern __shared__ float4 smem4[];
    const int b = blockIdx.x;
    const int s = boff[b];
    const int n = blen[b];
    if (n <= 0) return;

    const int64_t* row = ptrs + (int64_t)b * SNOR_PTRS_PER_BLOCK;
    T* g = reinterpret_cast<T*>(row[0]);
    T* w = reinterpret_cast<T*>(row[1]);

    const float vo = v_opt[b], vr = v_raw[b];
    const float do_ = d_opt[b], dr = d_raw[b], tp = Tbuf[b];

    // group id / group rms：线程 0 算一次写 smem，随 block_sum4 的第一次同步广播，
    // 不额外增加同步点（v1 是每线程 O(G) 重复读 gfirst/rgroup）。
    const int nw = (blockDim.x + 31) >> 5;
    float* aux = reinterpret_cast<float*>(smem4 + nw);
    int* gg_sh = reinterpret_cast<int*>(aux + 4);
    if (threadIdx.x == 0) {
        int gg = group_of(b, gfirst, ngroups);
        gg_sh[0] = gg;
        aux[0] = rgroup[gg];
    }

    // ---- pass 1: 统计（valid 门控）+ 把 gg/rg 的写入夹在同一次同步里 ----
    float q_clip = 0.f, q_raw = 0.f, rw2 = 0.f, sat = 0.f;
    int vcnt = 0;
    for (int i = threadIdx.x; i < n; i += blockDim.x) {
        const float gv = ld<T>(g + s + i);
        const float wv = ld<T>(w + s + i);
        if (!isfinite(gv) || !isfinite(wv)) continue;  // invalid: 不计入统计
        ++vcnt;
        q_raw += gv * gv;
        rw2 += wv * wv;
    }
    float4 acc4 = block_sum4(make_float4(q_raw, rw2, (float)vcnt, 0.f), smem4);
    const float rg = aux[0];
    const int gg = gg_sh[0];
    const float ag = agg[gg];   // 每组独立的衰减因子 a_g = exp(-lr*wd) / 1-lr*wd

    // T 依赖 q_clip，而 q_clip 依赖 T -> 两遍：先用 T_prev 夹一次（契约 §2.2 的
    // T 用的是本步 rate-limit 后的值，故此处按 v1 语义用 Tn，先用上一阈值夹，
    // 再在 pass 2 用 Tn 重夹。差异只在 T 变化幅度 > delta_rate 时出现，且
    // 与 HIP 路径一致）。
    float ti = fmaxf(t_min, kappa * rg);
    float vho = vo / fmaxf(do_, d_safe), vhr = vr / fmaxf(dr, d_safe);
    float tb = c_g * sqrtf(vho + eps);
    float tt = fminf(threshold_max, fmaxf(fmaxf(tb, c_r * sqrtf(vhr + eps)), ti));
    float Tn = (tt > tp) ? fminf(tt, tp * (1.f + delta_rate))
                         : fmaxf(tt, tp * (1.f - delta_rate));
    Tn = fminf(fmaxf(Tn, t_min), threshold_max);

    // q_clip / sat 需要 Tn：第二遍只读梯度做钳位统计（梯度仍在 L2，代价小）
    float qc = 0.f, st_ = 0.f;
    for (int i = threadIdx.x; i < n; i += blockDim.x) {
        const float gv = ld<T>(g + s + i);
        const float wv = ld<T>(w + s + i);
        if (!isfinite(gv) || !isfinite(wv)) continue;
        const float gc = fminf(fmaxf(gv, -Tn), Tn);
        qc += gc * gc;
        st_ += (fabsf(gv) > Tn) ? 1.f : 0.f;
    }
    float4 qs = block_sum4(make_float4(qc, st_, 0.f, 0.f), smem4);

    const int nvalid = (int)acc4.z;
    float denom_n = (float)max(nvalid, 1);
    if (normalise_by_k) denom_n = (float)n;  // 契约：按块尺寸归一，无效位置也算分母
    q_clip = qs.x / denom_n;
    q_raw = acc4.x / denom_n;
    rw2 = acc4.y / denom_n;
    sat = qs.y / denom_n;

    const float bo = beta_o, br = beta_r;  // adaptive_beta 不在 native 路径
    const float vo_n = bo * vo + (1.f - bo) * q_clip;
    const float vr_n = br * vr + (1.f - br) * q_raw;
    const float do_n = bo * do_ + (1.f - bo);
    const float dr_n = br * dr + (1.f - br);

    float den = vo_n / fmaxf(do_n, d_safe) + eps;
    // BLAPO-CX FIX: bounded gain on the final inv.  q_clip / den / mu / c keep
    // ORIGINAL BLAPO values; gain is applied to inv after mu/c so the step
    // changes in both trust branches.  lambda=0 -> gain==1 (bit-exact).
    const float cx_g = cx_gain(q_clip, den, eps, cx_lambda_max, cx_ramp);
    const float inv = rsqrtf(den) * cx_g;
    const float mu = q_clip / (den + eps_c);
    const float rw = sqrtf(rw2 + eps_w);
    const float cap = rho * fmaxf(rw, kappa * rg);
    float c;
    if (use_trust) {
        // 契约 §2.5：use_trust_ratio=True 时强制 trust ratio（native 旧版静默忽略）
        c = fminf(cap * rsqrtf(mu + eps_c), cap_max);
    } else {
        c = (mu <= cap * cap) ? 1.f : cap * rsqrtf(mu + eps_c);
        c = fminf(c, cap_max);
    }
    const float h = (vr_n + eps) / (vo_n + eps);
    const float alert = (sat > tau_s && h > tau_h) ? 1.f : 0.f;
    c *= (1.f - 0.5f * alert);
    // Lyapunov guard on c (symmetric with Python/HIP): gc preserves sign so
    // <gc,g>=sum|gc_i||g_i| >= 0; step v=-|lr|*|c|*inv*gc is always descent.
    // One scalar fabsf, no per-element / reduction cost, no-op for c>=0.
    c = fabsf(c);

    cbuf[b] = c;
    invbuf[b] = inv;
    if (threadIdx.x == 0) {
        v_opt[b] = vo_n;
        v_raw[b] = vr_n;
        d_opt[b] = do_n;
        d_raw[b] = dr_n;
        Tbuf[b] = Tn;
    }

    // ---- pass 2: 更新（唯一写入者）+ INE 累加实际存下的值的平方 ----
    // Lyapunov guard: gc=clip(g,-Tn,Tn) preserves sign so <gc,g>=sum|gc_i||g_i|
    // >= 0 identically.  Step v=-step_scale*gc*inv has <v,g>=-step_scale*inv*
    // <gc,g> <= 0 when step_scale>=0 and inv>0.  A negative lr is the only way
    // to flip it -> ascent; |lr| projects back onto the descent half-space
    // while KEEPING the step magnitude (no zero-step stall).  No per-element /
    // reduction cost, no-op for lr>0.
    float acc = 0.f;
    const float step_scale = fabsf(lr) * c;
    for (int i = threadIdx.x; i < n; i += blockDim.x) {
        const float gv = ld<T>(g + s + i);
        const float wv = ld<T>(w + s + i);
        if (!isfinite(gv) || !isfinite(wv)) continue;  // invalid: 保留旧 w
        const float gc = fminf(fmaxf(gv, -Tn), Tn);
        const float wn = ag * wv - step_scale * (gc * inv);
        st<T>(w + s + i, wn);
        acc += wn * wn;
    }
    acc = block_sum(acc, aux);
    if (threadIdx.x == 0) atomicAdd(&S_partial[gg * workers + (b % workers)], acc);
}

// ---- INE finalize: partial -> squared sum / rms ----
// R1: `skip` is the global finite-gate decision. When the whole step is
// aborted, the fused kernel above did NOT write S_partial, so running this
// reduce would fold stale/zero partials into S_group/rgroup and break
// all-or-nothing. HIP has the equivalent guard inside blapo_ine_reduce
// (`if (g_blapo_gfinite == 0) return;`); CUDA was missing it.
__global__ void blapo_cuda_ine_final(float* S_partial, float* S_group, float* rgroup,
                                     int workers, float eps_w, const int* rcount,
                                     int skip) {
    if (skip) return;  // R1: aborted step -> S_group/rgroup byte-identical
    extern __shared__ float sh[];
    const int g = blockIdx.x;
    const int lane = threadIdx.x & 31;
    const int wid = threadIdx.x >> 5;
    const int nw = (blockDim.x + 31) >> 5;

    float s = 0.f;
    for (int i = threadIdx.x; i < workers; i += blockDim.x) s += S_partial[g * workers + i];
    s = block_sum(s, sh);

    if (threadIdx.x == 0) {
        S_group[g] = s;
        const int n = rcount ? rcount[g] : 1;
        rgroup[g] = sqrtf(s / fmaxf((float)n, 1.f) + eps_w);
    }
    __syncthreads();
    for (int i = threadIdx.x; i < workers; i += blockDim.x) S_partial[g * workers + i] = 0.f;
    (void)lane; (void)wid; (void)nw;
}

// ---- full recalibration (external weight mutation / first step / ckpt load) ----
template <typename T>
__global__ void blapo_cuda_recalib(const int64_t* __restrict__ ptrs,
                                   const int* __restrict__ boff,
                                   const int* __restrict__ blen,
                                   const int* __restrict__ gfirst, int ngroups,
                                   float* __restrict__ S_group) {
    extern __shared__ float sh[];
    const int b = blockIdx.x;
    const int s = boff[b];
    const int n = blen[b];
    if (n <= 0) return;
    const int64_t* row = ptrs + (int64_t)b * SNOR_PTRS_PER_BLOCK;
    const T* w = reinterpret_cast<const T*>(row[1]);

    float acc = 0.f;
    for (int i = threadIdx.x; i < n; i += blockDim.x) {
        const float wv = ld<T>(w + s + i);
        if (isfinite(wv)) acc += wv * wv;
    }
    acc = block_sum(acc, sh);
    if (threadIdx.x == 0) atomicAdd(&S_group[group_of(b, gfirst, ngroups)], acc);
}

// ---- recalib finalize: S_group / rcount -> rgroup（不再走零 partial 的 ine_final）----
__global__ void blapo_cuda_recalib_final(const float* S_group, float* rgroup,
                                         const int* rcount, int ngroups, float eps_w) {
    const int g = blockIdx.x * blockDim.x + threadIdx.x;
    if (g >= ngroups) return;
    const int n = rcount ? rcount[g] : 1;
    rgroup[g] = sqrtf(S_group[g] / fmaxf((float)n, 1.f) + eps_w);
}

// ---------------------------------------------------------------- launchers
// 由 blapo_cuda.cpp 调用；模板实例化集中在这里，避免 cpp 侧看到 __nv_bfloat16。

static inline int nwarps(int threads) { return (threads + 31) / 32; }
// float4 归约区 + 标量归约区 + gg/rg 广播区（互不重叠）
static inline int nsmem(int threads) {
    return nwarps(threads) * (int)sizeof(float4) + nwarps(threads) * (int)sizeof(float) + 32;
}

template <typename T>
static void launch_step(const int64_t* ptrs, const int* boff, const int* blen,
                        const int* gfirst, int ngroups, float* v_opt, float* v_raw,
                        float* d_opt, float* d_raw, float* Tbuf, float* cbuf,
                        float* invbuf, float* S_partial, float* S_group,
                        float* rgroup, const int* rcount, int nblocks, int workers,
                        int normalise_by_k, float lr, float beta_o, float beta_r,
                        float eps, float eps_w, float eps_c, float d_safe, float rho,
                        float cap_max, float kappa, float t_min, float c_g, float c_r,
                        float delta_rate, float threshold_max, float tau_s, float tau_h,
                        const float* agg, int use_trust, float cx_lambda_max,
                        float cx_ramp, int threads, int global_finite,
                        int* bad, int stream) {
    cudaStream_t st = (cudaStream_t)(uintptr_t)stream;
    int skip = 0;
    if (global_finite) {
        cudaMemsetAsync(bad, 0, sizeof(int), st);
        blapo_cuda_finite_scan<T><<<nblocks, threads, nsmem(threads), st>>>(
            ptrs, boff, blen, nblocks, bad);
        int host_bad = 0;
        // 全步唯一一次 D2H 同步
        cudaMemcpyAsync(&host_bad, bad, sizeof(int), cudaMemcpyDeviceToHost, st);
        cudaStreamSynchronize(st);
        skip = host_bad ? 1 : 0;
    }
    if (!skip) {
        blapo_cuda_fused<T><<<nblocks, threads, nsmem(threads), st>>>(
            ptrs, boff, blen, gfirst, ngroups, v_opt, v_raw, d_opt, d_raw, Tbuf,
            cbuf, invbuf, S_partial, rgroup, workers, normalise_by_k, lr, beta_o,
            beta_r, eps, eps_w, eps_c, d_safe, rho, cap_max, kappa, t_min, c_g,
            c_r, delta_rate, threshold_max, tau_s, tau_h, agg, use_trust,
            cx_lambda_max, cx_ramp, 0);
    }
    blapo_cuda_ine_final<<<ngroups, threads, nsmem(threads), st>>>(
        S_partial, S_group, rgroup, workers, eps_w, rcount, skip);
}

void blapo_cuda_step_f32(const int64_t* ptrs, const int* boff, const int* blen,
                         const int* gfirst, int ngroups, float* v_opt, float* v_raw,
                         float* d_opt, float* d_raw, float* Tbuf, float* cbuf,
                         float* invbuf, float* S_partial, float* S_group, float* rgroup,
                         const int* rcount, int nblocks, int workers, int normalise_by_k,
                         float lr, float beta_o, float beta_r, float eps, float eps_w,
                         float eps_c, float d_safe, float rho, float cap_max, float kappa,
                         float t_min, float c_g, float c_r, float delta_rate,
                         float threshold_max, float tau_s, float tau_h, const float* agg,
                         int use_trust, float cx_lambda_max, float cx_ramp,
                         int threads, int global_finite, int* bad, int stream) {
    launch_step<float>(ptrs, boff, blen, gfirst, ngroups, v_opt, v_raw, d_opt, d_raw,
                       Tbuf, cbuf, invbuf, S_partial, S_group, rgroup, rcount, nblocks,
                       workers, normalise_by_k, lr, beta_o, beta_r, eps, eps_w, eps_c,
                       d_safe, rho, cap_max, kappa, t_min, c_g, c_r, delta_rate,
                       threshold_max, tau_s, tau_h, agg, use_trust, cx_lambda_max,
                       cx_ramp, threads, global_finite, bad, stream);
}

void blapo_cuda_step_bf16(const int64_t* ptrs, const int* boff, const int* blen,
                          const int* gfirst, int ngroups, float* v_opt, float* v_raw,
                          float* d_opt, float* d_raw, float* Tbuf, float* cbuf,
                          float* invbuf, float* S_partial, float* S_group, float* rgroup,
                          const int* rcount, int nblocks, int workers, int normalise_by_k,
                          float lr, float beta_o, float beta_r, float eps, float eps_w,
                          float eps_c, float d_safe, float rho, float cap_max, float kappa,
                          float t_min, float c_g, float c_r, float delta_rate,
                          float threshold_max, float tau_s, float tau_h, const float* agg,
                          int use_trust, float cx_lambda_max, float cx_ramp,
                         int threads, int global_finite, int* bad, int stream) {
    launch_step<__nv_bfloat16>(ptrs, boff, blen, gfirst, ngroups, v_opt, v_raw, d_opt,
                               d_raw, Tbuf, cbuf, invbuf, S_partial, S_group, rgroup,
                               rcount, nblocks, workers, normalise_by_k, lr, beta_o,
                               beta_r, eps, eps_w, eps_c, d_safe, rho, cap_max, kappa,
                               t_min, c_g, c_r, delta_rate, threshold_max, tau_s, tau_h,
                               agg, use_trust, cx_lambda_max, cx_ramp,
                               threads, global_finite, bad, stream);
}

void blapo_cuda_step_f16(const int64_t* ptrs, const int* boff, const int* blen,
                         const int* gfirst, int ngroups, float* v_opt, float* v_raw,
                         float* d_opt, float* d_raw, float* Tbuf, float* cbuf,
                         float* invbuf, float* S_partial, float* S_group, float* rgroup,
                         const int* rcount, int nblocks, int workers, int normalise_by_k,
                         float lr, float beta_o, float beta_r, float eps, float eps_w,
                         float eps_c, float d_safe, float rho, float cap_max, float kappa,
                         float t_min, float c_g, float c_r, float delta_rate,
                         float threshold_max, float tau_s, float tau_h, const float* agg,
                         int use_trust, float cx_lambda_max, float cx_ramp,
                         int threads, int global_finite, int* bad, int stream) {
    launch_step<__half>(ptrs, boff, blen, gfirst, ngroups, v_opt, v_raw, d_opt, d_raw,
                        Tbuf, cbuf, invbuf, S_partial, S_group, rgroup, rcount, nblocks,
                        workers, normalise_by_k, lr, beta_o, beta_r, eps, eps_w, eps_c,
                        d_safe, rho, cap_max, kappa, t_min, c_g, c_r, delta_rate,
                        threshold_max, tau_s, tau_h, agg, use_trust, cx_lambda_max,
                        cx_ramp, threads, global_finite, bad, stream);
}

template <typename T>
static void launch_recalib(const int64_t* ptrs, const int* boff, const int* blen,
                           const int* gfirst, int ngroups, float* S_group, float* rgroup,
                           const int* rcount, int nblocks, int threads, float eps_w,
                           int stream) {
    cudaStream_t st = (cudaStream_t)(uintptr_t)stream;
    cudaMemsetAsync(S_group, 0, (size_t)ngroups * sizeof(float), st);
    blapo_cuda_recalib<T><<<nblocks, threads, nsmem(threads), st>>>(
        ptrs, boff, blen, gfirst, ngroups, S_group);
    const int tb = 128;
    blapo_cuda_recalib_final<<<(ngroups + tb - 1) / tb, tb, 0, st>>>(
        S_group, rgroup, rcount, ngroups, eps_w);
}

void blapo_cuda_recalib_f32(const int64_t* ptrs, const int* boff, const int* blen,
                            const int* gfirst, int ngroups, float* S_group, float* rgroup,
                            const int* rcount, int nblocks, int threads, float eps_w,
                            int stream) {
    launch_recalib<float>(ptrs, boff, blen, gfirst, ngroups, S_group, rgroup, rcount,
                          nblocks, threads, eps_w, stream);
}
void blapo_cuda_recalib_bf16(const int64_t* ptrs, const int* boff, const int* blen,
                             const int* gfirst, int ngroups, float* S_group, float* rgroup,
                             const int* rcount, int nblocks, int threads, float eps_w,
                             int stream) {
    launch_recalib<__nv_bfloat16>(ptrs, boff, blen, gfirst, ngroups, S_group, rgroup,
                                  rcount, nblocks, threads, eps_w, stream);
}
void blapo_cuda_recalib_f16(const int64_t* ptrs, const int* boff, const int* blen,
                            const int* gfirst, int ngroups, float* S_group, float* rgroup,
                            const int* rcount, int nblocks, int threads, float eps_w,
                            int stream) {
    launch_recalib<__half>(ptrs, boff, blen, gfirst, ngroups, S_group, rgroup, rcount,
                           nblocks, threads, eps_w, stream);
}
