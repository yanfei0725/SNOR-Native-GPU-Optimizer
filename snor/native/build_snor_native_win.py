import os
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = HERE / "snor_adafactor_kernels.cu"
HIP_ROOT = Path(os.environ.get("SNOR_HIP_ROOT", r"C:\rocm"))

# These must be set before importing torch.utils.cpp_extension on torch 2.9 Windows.
os.environ["ROCM_HOME"] = str(HIP_ROOT)
os.environ["CUDA_HOME"] = str(HIP_ROOT)
MSVC_BIN = r"C:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.51.36231\bin\Hostx64\x64"
os.environ["PATH"] = (
    MSVC_BIN + os.pathsep + r"K:\ai\ai-stack\w64devkit\bin" + os.pathsep +
    str(HIP_ROOT / "bin") + os.pathsep + os.environ.get("PATH", "")
)
os.environ.setdefault("PYTORCH_ROCM_ARCH", "gfx1100")

import torch  # noqa: E402
import torch.utils.cpp_extension as cpp_ext  # noqa: E402

# ROCm torch sets CUDA_HOME global to None even when env is set; patch the
# module global so Windows `_prepare_ldflags` can emit a harmless /LIBPATH.
cpp_ext.CUDA_HOME = str(HIP_ROOT)
load = cpp_ext.load

# The source is already HIP C++; torch 2.9 hipify would return hipified_path=None
# for it and emit a broken ninja rule. Patch hipify to keep the original path.
import torch.utils.hipify.hipify_python as hp  # noqa: E402
from types import SimpleNamespace  # noqa: E402


def _fake_hipify(*args, **kwargs):
    files = kwargs.get("extra_files") or []
    return {os.path.abspath(f): SimpleNamespace(hipified_path=os.path.abspath(f)) for f in files}


hp.hipify = _fake_hipify

# hipcc/clang on Windows rejects torch's MSVC-only `/std:c++17` flag in CUDA flags.
_orig_write_ninja = cpp_ext._write_ninja_file


def _write_ninja_no_msvc_std(*args, **kwargs):
    cflags = kwargs.get("cuda_cflags")
    if cflags:
        kwargs["cuda_cflags"] = [f for f in cflags if str(f).strip('"') != "/std:c++17"]
    return _orig_write_ninja(*args, **kwargs)


cpp_ext._write_ninja_file = _write_ninja_no_msvc_std

bitcode = HIP_ROOT / "amdgcn" / "bitcode"
extra_cuda = ["-O3"]
if bitcode.is_dir():
    extra_cuda.append(f"--rocm-device-lib-path={bitcode}")

build_dir = HERE / "_build_win"
build_dir.mkdir(exist_ok=True)

print("[snor-win] torch", torch.__version__)
print("[snor-win] HIP_ROOT", HIP_ROOT)
print("[snor-win] src", SRC)

mod = load(
    name="snor_adafactor_native_win",
    sources=[str(SRC)],
    extra_cflags=["-O3"],
    extra_cuda_cflags=extra_cuda,
    build_directory=str(build_dir),
    verbose=True,
)
print("[snor-win] BUILD_OK", mod)
