#!/usr/bin/env python
"""Host-only CUDA backend contract tests — 不需要 NV 机器即可运行。

验证：架构 dispatch 表完整性、最低能力门槛、公式常量与共享契约一致、
state_dict  round-trip 字段。真正的 kernel 数值/性能测试在有 NV 的机器上跑
test_cuda_parity.py + benchmarks（见 docs/CUDA_BACKEND_STATUS.md）。
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))


def test_arch_table():
    from snor.cuda_backend import ARCH_PROFILES, MIN_CC, GENERIC_PROFILE
    assert (8, 6) in ARCH_PROFILES and (8, 9) in ARCH_PROFILES and (12, 0) in ARCH_PROFILES
    assert MIN_CC == (8, 6)
    for cc, p in ARCH_PROFILES.items():
        assert p["threads"] in (128, 256, 512), (cc, p)
        assert p["workers"] >= 128, (cc, p)
        assert GENERIC_PROFILE["threads"] > 0
    print("[cuda-host] arch table OK sm86/sm89/sm120 + generic fallback")


def test_no_silent_fallback():
    from snor.cuda_backend import detect_profile
    import torch
    if torch.version.cuda:
        return  # 有 CUDA 时由真机测试覆盖
    try:
        detect_profile(0)
    except RuntimeError as e:
        assert "不是 CUDA build" in str(e)
        print("[cuda-host] non-CUDA build raises explicit error (no silent fallback)")
    else:
        raise AssertionError("detect_profile must fail on non-CUDA build")


def test_numerical_constants_match_reference():
    import inspect
    from snor.r4_blapo import BLAPO
    src = inspect.signature(BLAPO.__init__)
    defaults = {k: v.default for k, v in src.parameters.items()}
    assert defaults["lr"] == 1e-3 and defaults["beta"] == 0.95
    assert defaults["eps"] == 1e-8 and defaults["kappa"] == 0.05
    assert defaults["c_g"] == 1.2 and defaults["c_r"] == 1.0
    assert defaults["delta_rate"] == 0.05 and defaults["cap_max"] == 1.0
    assert defaults["block_min"] == 1024 and defaults["chunk_size"] == 4096
    print("[cuda-host] BLAPO constants match SHARED_NUMERICAL_CONTRACT")


def test_state_dict_keys():
    import torch
    from snor.cuda_backend import CUDABlapo
    if not torch.version.cuda:
        print("[cuda-host] CUDA unavailable, skip state_dict runtime test")
        return
    p = torch.nn.Parameter(torch.randn(4096, device="cuda"))
    opt = CUDABlapo([p])
    p.grad = torch.randn_like(p)
    opt.step()
    sd = opt.state_dict()
    assert "_snor_cuda" in sd and "v_opt" in sd["_snor_cuda"]
    print("[cuda-host] state_dict contains native state (HIP backend gap fixed)")


if __name__ == "__main__":
    test_arch_table()
    test_no_silent_fallback()
    test_numerical_constants_match_reference()
    test_state_dict_keys()
    print("[cuda-host] ALL PASS")
