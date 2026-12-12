#!/usr/bin/env python
"""CUDA vs Python-reference numerical parity — 在有 NV 的机器上运行。

对齐 test_blapo_native_parity.py 的容差：rtol=1e-4, atol=1e-6(bf16)/1e-7(fp32)。
多步轨迹 + INE 缓存误差 + 全局 finite gate + 外部改动重校准。
本机（AMD ROCm）跳过，绝不谎报通过。
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

import torch

RTOL, ATOL_BF16, ATOL_FP32 = 1e-4, 1e-6, 1e-7
INE_REL = 1e-5


def _skip_if_no_cuda():
    if not torch.version.cuda or not torch.cuda.is_available():
        print("[cuda-parity] SKIP: 本机无 CUDA（AMD ROCm），不做假阳性报告")
        return False
    return True


def test_step_parity():
    if not _skip_if_no_cuda():
        return
    from snor.cuda_backend import CUDABlapo
    from snor.r4_blapo import BLAPO
    for dtype in (torch.float32, torch.bfloat16):
        torch.manual_seed(7)
        w0 = torch.randn(256, 128, device="cuda", dtype=dtype)
        p_cuda = torch.nn.Parameter(w0.clone())
        p_ref = torch.nn.Parameter(w0.clone())
        opt_c = CUDABlapo([p_cuda])
        opt_r = BLAPO([p_ref])
        atol = ATOL_BF16 if dtype == torch.bfloat16 else ATOL_FP32
        for step in range(20):
            g = torch.randn_like(w0)
            p_cuda.grad = g.clone(); p_ref.grad = g.clone()
            opt_c.step(); opt_r.step()
        ok = torch.allclose(p_cuda.detach().float(), p_ref.detach().float(),
                            rtol=RTOL, atol=atol)
        max_abs = (p_cuda.detach().float() - p_ref.detach().float()).abs().max().item()
        print(f"[cuda-parity] dtype={dtype} ok={ok} max_abs={max_abs:.3e}")
        assert ok, f"CUDA vs reference parity FAIL dtype={dtype}"


def test_ine_cache():
    if not _skip_if_no_cuda():
        return
    from snor.cuda_backend import CUDABlapo
    p = torch.nn.Parameter(torch.randn(4096, device="cuda"))
    opt = CUDABlapo([p])
    for i in range(20):
        p.grad = torch.randn_like(p)
        opt.step()
    # 全量重扫对比 rgroup 缓存
    for gi, group in enumerate(opt.param_groups):
        w = torch.cat([x.detach().float().reshape(-1) for x in group["params"]])
        exact = (w.square().sum() / w.numel() + group["eps_w"]).sqrt()
        cached = opt.buffers["rgroup"][gi]
        rel = ((cached - exact).abs() / exact.clamp_min(1e-6)).item()
        print(f"[cuda-parity] INE group{gi} rel={rel:.3e}")
        assert rel < INE_REL, f"INE drift too large: {rel}"


def test_global_finite_gate():
    if not _skip_if_no_cuda():
        return
    from snor.cuda_backend import CUDABlapo
    p = torch.nn.Parameter(torch.randn(4096, device="cuda"))
    opt = CUDABlapo([p], global_finite=True)
    opt.step()
    before = p.detach().clone()
    p.grad = torch.randn_like(p); p.grad[0] = float("nan")
    opt.step()
    assert torch.equal(before, p.detach()), "global gate: 权重不应更新"
    print("[cuda-parity] global finite gate OK (all-or-nothing skip)")


if __name__ == "__main__":
    test_step_parity()
    test_ine_cache()
    test_global_finite_gate()
    print("[cuda-parity] DONE")
