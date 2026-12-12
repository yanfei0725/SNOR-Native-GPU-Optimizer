@echo off
setlocal
set HIP_ROOT=C:\rocm
set SRC=%~dp0snor_adafactor_ffi.cpp
set OUT=%~dp0snor_adafactor_ffi.dll
"%HIP_ROOT%\bin\hipcc.exe" -D_CMATH_=1 -D_COMPLEX_=1 -D__HIP_PLATFORM_AMD__=1 -DUSE_ROCM=1 -fms-extensions --offload-arch=gfx1100 --rocm-device-lib-path=%HIP_ROOT%\amdgcn\bitcode -I %HIP_ROOT%\include -O3 -shared -Wl,/DEF:%~dp0snor_adafactor_ffi.def -o "%OUT%" "%SRC%"
if errorlevel 1 exit /b 1
echo SNOR_FFI_BUILD_OK %OUT%
