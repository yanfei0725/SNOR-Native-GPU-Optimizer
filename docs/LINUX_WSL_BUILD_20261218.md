# BLAPO native HIP kernel — Linux / WSL build (2026-12-18)

Full migration of the native BLAPO optimizer from Windows PE `.dll` to Linux ELF `.so`.

## Status

- **Binary**: `snor/native/linux/blapo_ffi.so` (124 KB, gfx1100 / AMD Radeon RX 7900 XT)
- **ABI**: `snor_blapo_version()` returns `25261214` — matches the Python glue (`V5_VER`)
- **Symbols**: all 13 exports present (`snor_blapo_step`, `snor_blapo_step_ine`,
  `snor_blapo_step_s_ine`, `snor_blapo_step_s_ine_lowlds`, `snor_blapo_ine_init*`,
  `snor_blapo_set_workers`, `snor_blapo_set_profile`, `snor_blapo_profile_get`,
  `snor_blapo_finite_or`, `snor_blapo_set_global_finite`, `snor_blapo_version`)
- **Smoke test**: `test_blapo_wsl_gpu_20261218.py` — BLAPO optimizer constructed,
  3 steps executed on GPU, all params finite, no HIP errors.

## Build (in the ROCm venv on Linux/WSL)

The ROCm Python wheel ships `hipcc`, device bitcode and `libamdhip64.so.7`, but no
unversioned `libamdhip64.so` symlink and `hipcc` cannot auto-discover the device library
path. Two setup steps are needed:

```bash
source ~/venvs/rocm/bin/activate
ROCM=$(hipconfig --rocmpath)

# 1) linker looks for the unversioned soname (venv-local, no sudo required)
ln -sf "$ROCM/lib/libamdhip64.so.7" "$ROCM/lib/libamdhip64.so"

# 2) compile the HIP source into an ELF shared object
hipcc -shared -fPIC -O3 \
  --offload-arch=gfx1100 \
  --rocm-device-lib-path="$ROCM/lib/llvm/amdgcn/bitcode" \
  -o snor/native/linux/blapo_ffi.so \
  snor/native/blapo_ffi.cpp
```

`dllexport` attributes in the source produce harmless "unknown attribute ignored"
warnings on Linux — ELF exports all `extern "C"` symbols by default.

For other GPUs replace `gfx1100` with the target architecture (e.g. `gfx90a`, `gfx942`).

## Runtime selection

`snor/blapo_native.py::_default_native_lib()` picks the platform-native binary:

- `os.name == "nt"` → `native/blapo_ffi.dll`
- Linux/WSL → `native/linux/blapo_ffi.so` (falls back to `.dll` if missing)
- `SNOR_BLAPO_DLL=/path/to/binary` explicitly overrides either choice

No code changes needed at the call site — `native_available()` / `_get_ext()` work unchanged.

## Verification

```bash
ROCR_VISIBLE_DEVICES=0 PYRAGATE_NG_R4_BLAPO=1 \
  python test_blapo_wsl_gpu_20261218.py
# expect: OPT BLAPO / step 0..2 finite=True / BLAPO_WSL_SMOKE_OK
```

## Notes

- The first few optimizer steps show near-zero parameter drift by design: BLAPO's
  threshold scheduler (`t_min`, `delta_rate`) ramps up in the cold start. This is
  not a kernel failure — check `finite=True` and kernel execution, not step-0 delta.
- The Windows `.dll` and Linux `.so` are built from possibly divergent `blapo_ffi.cpp`
  copies in the two repos. The `.so` shipped here was built from the production tree
  source whose version ABI matches this glue layer.
