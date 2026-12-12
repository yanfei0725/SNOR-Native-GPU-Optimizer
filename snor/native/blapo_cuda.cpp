// pybind11 bridge for snor/native/blapo_cuda.cu
// Host builds pointer arrays once at plan construction; no per-step allocation.
// Exactly one optional D2H sync per step (global finite gate), never per block.
#include <torch/extension.h>
#include <cuda_runtime.h>
#include <vector>

void blapo_cuda_finite_scan(const float* const*, int, int, int, int*);
void blapo_cuda_fused(float* const*, const int*, int,
                      float*, float*, float*, float*, float*, float*, float*,
                      float*, const float*, int, int, int, int,
                      float, float, float, float, float, float, float, float,
                      float, float, float, float, float, float, float, float,
                      float, float, int);
void blapo_cuda_ine_final(float*, float*, float*, int, float, const int*);
void blapo_cuda_recalib(float* const*, int, int, int, const int*, int,
                        float*, float*, float);

namespace {

std::vector<float*> to_ptrs(torch::Tensor t) {
    auto a = t.data_ptr<int64_t>();
    std::vector<float*> v;
    v.reserve((size_t)t.numel());
    for (int64_t i = 0; i < t.numel(); ++i) v.push_back(reinterpret_cast<float*>(a[i]));
    return v;
}

inline int shmem_bytes(int threads) {
    return ((threads + 31) / 32) * (int)sizeof(float) + 128;
}

}  // namespace

void cuda_step(torch::Tensor ptrs, torch::Tensor gfirst, int64_t ngroups,
               torch::Tensor v_opt, torch::Tensor v_raw, torch::Tensor d_opt,
               torch::Tensor d_raw, torch::Tensor Tbuf, torch::Tensor cbuf,
               torch::Tensor invbuf, torch::Tensor S_partial, torch::Tensor S_group,
               torch::Tensor rgroup, torch::Tensor rcount,
               int64_t nblocks, int64_t k, int64_t n_total, int64_t workers,
               double lr, double beta_o, double beta_r, double eps, double eps_w,
               double eps_c, double d_safe, double rho, double cap_max, double kappa,
               double t_min, double c_g, double c_r, double delta_rate,
               double threshold_max, double tau_s, double tau_h,
               int64_t threads, int64_t global_finite, int64_t normalise_by_k,
               torch::Tensor bad) {
    auto pp = to_ptrs(ptrs);
    float** raw = pp.data();
    int th = (int)threads;
    int sh = shmem_bytes(th);

    int skip = 0;
    if (global_finite) {
        cudaMemset(bad.data_ptr<int>(), 0, sizeof(int));
        int scan_grid = (int)((nblocks + th - 1) / th);
        blapo_cuda_finite_scan<<<scan_grid, th>>>(raw, (int)nblocks, (int)k,
                                                  (int)n_total, bad.data_ptr<int>());
        int host_bad = 0;
        cudaMemcpy(&host_bad, bad.data_ptr<int>(), sizeof(int), cudaMemcpyDeviceToHost);
        skip = host_bad ? 1 : 0;
    }

    dim3 grid_fused((unsigned)nblocks, (unsigned)workers);
    blapo_cuda_fused<<<grid_fused, th, sh>>>(
        raw, gfirst.data_ptr<int>(), (int)ngroups,
        v_opt.data_ptr<float>(), v_raw.data_ptr<float>(), d_opt.data_ptr<float>(),
        d_raw.data_ptr<float>(), Tbuf.data_ptr<float>(), cbuf.data_ptr<float>(),
        invbuf.data_ptr<float>(), S_partial.data_ptr<float>(), rgroup.data_ptr<float>(),
        (int)workers, (int)k, (int)n_total, (int)normalise_by_k,
        (float)lr, (float)beta_o, (float)beta_r, (float)eps, (float)eps_w,
        (float)eps_c, (float)d_safe, (float)rho, (float)cap_max,
        (float)kappa, (float)t_min, (float)c_g, (float)c_r,
        (float)delta_rate, (float)threshold_max, (float)tau_s, (float)tau_h,
        skip);

    dim3 grid_ine((unsigned)ngroups);
    blapo_cuda_ine_final<<<grid_ine, th, sh>>>(
        S_partial.data_ptr<float>(), S_group.data_ptr<float>(),
        rgroup.data_ptr<float>(), (int)workers, (float)eps_w, rcount.data_ptr<int>());
}

void cuda_recalib(torch::Tensor ptrs, torch::Tensor gfirst, int64_t ngroups,
                  torch::Tensor S_group, torch::Tensor rgroup, torch::Tensor rcount,
                  int64_t nblocks, int64_t k, int64_t n_total, int64_t threads,
                  double eps_w) {
    auto pp = to_ptrs(ptrs);
    int th = (int)threads, sh = shmem_bytes(th);
    cudaMemset(S_group.data_ptr<float>(), 0, S_group.numel() * sizeof(float));
    blapo_cuda_recalib<<<(unsigned)nblocks, th, sh>>>(
        pp.data(), (int)nblocks, (int)k, (int)n_total, gfirst.data_ptr<int>(),
        (int)ngroups, S_group.data_ptr<float>(), rgroup.data_ptr<float>(), (float)eps_w);
    // rgroup 由 S_group / rcount 收敛；用一个小 kernel 完成，避免 host 同步。
    auto zeros = torch::zeros({(long)ngroups * ((long)th > 512 ? 512 : th)},
                              S_group.options());
    blapo_cuda_ine_final<<<(unsigned)ngroups, th, sh>>>(
        zeros.data_ptr<float>(), S_group.data_ptr<float>(), rgroup.data_ptr<float>(),
        (int)zeros.numel() / (int)ngroups, (float)eps_w, rcount.data_ptr<int>());
}

PYBIND11_MODULE(TORCH_EXTENSION_NAME, m) {
    m.def("cuda_step", &cuda_step, "BLAPO fused CUDA step");
    m.def("cuda_recalib", &cuda_recalib, "BLAPO CUDA norm recalibration");
}
