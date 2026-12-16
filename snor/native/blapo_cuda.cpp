// pybind11 bridge for snor/native/blapo_cuda.cu  (v2, correctness rewrite)
//
// 设计：host 端在 plan 构造时一次性准备好 ptrs(int64 device 张量) / boff / blen，
// 每 step 只做 kernel launch，不做 host 端指针数组重建、不做 per-block 同步。
// 全步唯一一次 D2H 同步：global finite gate 的 1 个 int。
//
// v2 修复：不再把 ptrs 复制成 host 侧 std::vector<float*>（v1 每 step 重建
// 2.27M 项数组，约 18MB host 拷贝 + 2.27M 次循环），改为把 int64 设备张量
// 直接传给 kernel，由 kernel 自行 reinterpret_cast。
#include <torch/extension.h>
#include <c10/cuda/CUDAStream.h>
#include <cuda_runtime.h>
#include <cstdint>

// ---- .cu 侧 launcher（按 dtype 分派，模板实例化在 .cu 内完成）----
#define STEP_ARGS                                                              \
    const int64_t* ptrs, const int* boff, const int* blen, const int* gfirst,   \
    int ngroups, float* v_opt, float* v_raw, float* d_opt, float* d_raw,        \
    float* Tbuf, float* cbuf, float* invbuf, float* S_partial, float* S_group,  \
    float* rgroup, const int* rcount, int nblocks, int workers,                 \
    int normalise_by_k, float lr, float beta_o, float beta_r, float eps,        \
    float eps_w, float eps_c, float d_safe, float rho, float cap_max,           \
    float kappa, float t_min, float c_g, float c_r, float delta_rate,           \
    float threshold_max, float tau_s, float tau_h, const float* agg, int use_trust,     \
    float cx_lambda_max, float cx_ramp,                                                 \
    int threads, int global_finite, int* bad, int stream

void blapo_cuda_step_f32(STEP_ARGS);
void blapo_cuda_step_bf16(STEP_ARGS);
void blapo_cuda_step_f16(STEP_ARGS);

#define RECAL_ARGS                                                             \
    const int64_t* ptrs, const int* boff, const int* blen, const int* gfirst,   \
    int ngroups, float* S_group, float* rgroup, const int* rcount, int nblocks,  \
    int threads, float eps_w, int stream

void blapo_cuda_recalib_f32(RECAL_ARGS);
void blapo_cuda_recalib_bf16(RECAL_ARGS);
void blapo_cuda_recalib_f16(RECAL_ARGS);

namespace {

inline int cur_stream() {
    return (int)(uintptr_t)at::cuda::getCurrentCUDAStream().stream();
}

}  // namespace

void cuda_step(torch::Tensor ptrs, torch::Tensor boff, torch::Tensor blen,
               torch::Tensor gfirst, int64_t ngroups,
               torch::Tensor v_opt, torch::Tensor v_raw, torch::Tensor d_opt,
               torch::Tensor d_raw, torch::Tensor Tbuf, torch::Tensor cbuf,
               torch::Tensor invbuf, torch::Tensor S_partial, torch::Tensor S_group,
               torch::Tensor rgroup, torch::Tensor rcount,
               int64_t nblocks, int64_t workers, int64_t normalise_by_k,
               double lr, double beta_o, double beta_r, double eps, double eps_w,
               double eps_c, double d_safe, double rho, double cap_max, double kappa,
               double t_min, double c_g, double c_r, double delta_rate,
               double threshold_max, double tau_s, double tau_h, torch::Tensor agg,
               int64_t use_trust, double cx_lambda_max, double cx_ramp,
               int64_t threads, int64_t global_finite,
               int64_t dtype, torch::Tensor bad) {
    TORCH_CHECK(ptrs.is_cuda() && ptrs.is_contiguous(), "ptrs must be contiguous CUDA");
    TORCH_CHECK(ptrs.numel() == nblocks * 9, "ptrs size mismatch: ", ptrs.numel(),
                " vs ", nblocks * 9);
    TORCH_CHECK(boff.numel() == nblocks && blen.numel() == nblocks,
                "boff/blen size mismatch");
    TORCH_CHECK(v_opt.numel() == nblocks && Tbuf.numel() == nblocks,
                "per-block state size mismatch");

    const int64_t* p = ptrs.data_ptr<int64_t>();
    const int* of = boff.data_ptr<int>();
    const int* ln = blen.data_ptr<int>();
    const int* gf = gfirst.data_ptr<int>();
    const int* rc = rcount.data_ptr<int>();
    float* vo = v_opt.data_ptr<float>();
    float* vr = v_raw.data_ptr<float>();
    float* dof = d_opt.data_ptr<float>();
    float* drf = d_raw.data_ptr<float>();
    float* tb = Tbuf.data_ptr<float>();
    float* cb = cbuf.data_ptr<float>();
    float* ib = invbuf.data_ptr<float>();
    float* sp = S_partial.data_ptr<float>();
    float* sg = S_group.data_ptr<float>();
    float* rg = rgroup.data_ptr<float>();
    int* bd = bad.data_ptr<int>();
    TORCH_CHECK(agg.numel() == ngroups, "agg size mismatch: ", agg.numel(),
                " vs ", ngroups);
    const float* agp = agg.data_ptr<float>();
    const int st = cur_stream();
    const int th = (int)threads;

#define DISPATCH_STEP(FN)                                                      \
    FN(p, of, ln, gf, (int)ngroups, vo, vr, dof, drf, tb, cb, ib, sp, sg, rg,   \
       rc, (int)nblocks, (int)workers, (int)normalise_by_k, (float)lr,          \
       (float)beta_o, (float)beta_r, (float)eps, (float)eps_w, (float)eps_c,    \
       (float)d_safe, (float)rho, (float)cap_max, (float)kappa, (float)t_min,   \
       (float)c_g, (float)c_r, (float)delta_rate, (float)threshold_max,         \
       (float)tau_s, (float)tau_h, agp, (int)use_trust,                  \
       (float)cx_lambda_max, (float)cx_ramp, th, (int)global_finite, bd, st)

    if (dtype == 0) {
        DISPATCH_STEP(blapo_cuda_step_f32);
    } else if (dtype == 1) {
        DISPATCH_STEP(blapo_cuda_step_bf16);
    } else {
        DISPATCH_STEP(blapo_cuda_step_f16);
    }
#undef DISPATCH_STEP
}

void cuda_recalib(torch::Tensor ptrs, torch::Tensor boff, torch::Tensor blen,
                  torch::Tensor gfirst, int64_t ngroups, torch::Tensor S_group,
                  torch::Tensor rgroup, torch::Tensor rcount, int64_t nblocks,
                  int64_t threads, double eps_w, int64_t dtype) {
    TORCH_CHECK(ptrs.numel() == nblocks * 9, "ptrs size mismatch");
    const int64_t* p = ptrs.data_ptr<int64_t>();
    const int* of = boff.data_ptr<int>();
    const int* ln = blen.data_ptr<int>();
    const int* gf = gfirst.data_ptr<int>();
    const int* rc = rcount.data_ptr<int>();
    float* sg = S_group.data_ptr<float>();
    float* rg = rgroup.data_ptr<float>();
    const int st = cur_stream();
    const int th = (int)threads;

    if (dtype == 0) {
        blapo_cuda_recalib_f32(p, of, ln, gf, (int)ngroups, sg, rg, rc,
                               (int)nblocks, th, (float)eps_w, st);
    } else if (dtype == 1) {
        blapo_cuda_recalib_bf16(p, of, ln, gf, (int)ngroups, sg, rg, rc,
                                (int)nblocks, th, (float)eps_w, st);
    } else {
        blapo_cuda_recalib_f16(p, of, ln, gf, (int)ngroups, sg, rg, rc,
                               (int)nblocks, th, (float)eps_w, st);
    }
}

PYBIND11_MODULE(TORCH_EXTENSION_NAME, m) {
    m.def("cuda_step", &cuda_step, "BLAPO fused CUDA step (v2)");
    m.def("cuda_recalib", &cuda_recalib, "BLAPO CUDA norm recalibration (v2)");
}
