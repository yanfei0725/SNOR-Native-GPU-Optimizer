from pathlib import Path

import torch
from torch.utils.cpp_extension import ROCM_HOME, load

HERE = Path(__file__).resolve().parent
SRC = HERE / "snor_adafactor_kernels.cu"

if not torch.version.hip:
    raise SystemExit("[snor-native] this module requires ROCm/HIP torch")

from pathlib import Path as _P  # noqa: E402

ninja_dir = str(_P(torch.__file__).resolve().parent.parent / "bin")
import os  # noqa: E402

os.environ["PATH"] = ninja_dir + os.pathsep + os.environ.get("PATH", "")

device_lib = Path(ROCM_HOME) / "lib" / "llvm" / "amdgcn" / "bitcode"
if not device_lib.is_dir():
    raise SystemExit(f"[snor-native] missing ROCm bitcode dir: {device_lib}")

real_hip_lib = Path(ROCM_HOME) / "lib" / "libamdhip64.so.7"
if not real_hip_lib.exists():
    raise SystemExit(f"[snor-native] missing HIP runtime: {real_hip_lib}")

link_dir = HERE / "_link"
link_dir.mkdir(exist_ok=True)
soname_link = link_dir / "libamdhip64.so"
if not soname_link.exists():
    soname_link.symlink_to(real_hip_lib)

extra_cflags = ["-O3"]
extra_cuda_cflags = ["-O3", f"--rocm-device-lib-path={device_lib}"]
extra_ldflags = [f"-L{link_dir}", f"-Wl,-rpath,{real_hip_lib.parent}"]

print("[snor-native] torch", torch.__version__)
print("[snor-native] ROCM_HOME", ROCM_HOME)
print("[snor-native] src", SRC)

mod = load(
    name="snor_adafactor_native",
    sources=[str(SRC)],
    extra_cflags=extra_cflags,
    extra_cuda_cflags=extra_cuda_cflags,
    extra_ldflags=extra_ldflags,
    verbose=True,
)

print("[snor-native] BUILD_OK", mod)
