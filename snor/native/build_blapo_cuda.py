#!/usr/bin/env python
"""Build/install SNOR BLAPO native CUDA extension (Linux + Windows).

统一架构目标：sm_86 (RTX30/Ampere), sm_89 (RTX40/Ada), sm_120 (RTX50/Blackwell)。
构建后 CI 检查必须验证三套 target 真的进了二进制（见 tests/check_cuda_arch.py），
不允许只凭"编译成功"就宣称支持 RTX30 系列。

用法：
  python snor/native/build_blapo_cuda.py            # build_ext --inplace
  python snor/native/build_blapo_cuda.py --ci-check  # 检查已有二进制的 arch
"""
from __future__ import annotations

import argparse
import os
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = [str(HERE / "blapo_cuda.cpp"), str(HERE / "blapo_cuda.cu")]
ARCHES = [(86, "sm_86"), (89, "sm_89"), (120, "sm_120")]
CUDA_FLAGS = ["-O3", "--use_fast_math", "-lineinfo"] + [
    f"-gencode=arch=compute_{cc},code={sm}" for cc, sm in ARCHES
]


def build(inplace: bool = True):
    from torch.utils.cpp_extension import CUDAExtension, BuildExtension
    from setuptools import setup
    argv = [sys.argv[0], "build_ext"]
    if inplace:
        argv.append("--inplace")
    sys.argv = argv
    setup(name="snor_blapo_cuda",
          ext_modules=[CUDAExtension("snor_blapo_cuda", SRC,
                                     extra_compile_args={"cxx": ["-O3"],
                                                         "nvcc": CUDA_FLAGS})],
          cmdclass={"build_ext": BuildExtension})


def ci_check():
    import glob
    pats = ["**/snor_blapo_cuda*.so", "**/snor_blapo_cuda*.pyd"]
    files = [f for p in pats for f in glob.glob(str(HERE.parents[1] / p), recursive=True)]
    if not files:
        print("[ci-check] NO binary found. Build first.", flush=True)
        return 2
    # cuobjdump -fatbin 列出所有架构；Windows 用 CUDA_HOME/bin/cuobjdump.exe
    import shutil
    tool = shutil.which("cuobjdump")
    if not tool:
        cuda_home = os.environ.get("CUDA_HOME") or os.environ.get("CUDA_PATH")
        if cuda_home:
            cand = Path(cuda_home) / "bin" / ("cuobjdump.exe" if os.name == "nt" else "cuobjdump")
            if cand.exists():
                tool = str(cand)
    if not tool:
        print("[ci-check] cuobjdump not found; cannot verify arch targets", flush=True)
        return 3
    rc = 0
    for f in files:
        out = subprocess.run([tool, "-fatbin", f], capture_output=True,
                             text=True, errors="replace").stdout
        missing = [sm for _, sm in ARCHES if sm not in out]
        print(f"[ci-check] {f}: missing={missing or 'none'}", flush=True)
        if missing:
            rc = 4
    return rc


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--ci-check", action="store_true")
    ap.add_argument("--no-inplace", action="store_true")
    a = ap.parse_args()
    if a.ci_check:
        sys.exit(ci_check())
    build(inplace=not a.no_inplace)
