@echo off
rem MFO-1 / MFO-2 single-variable A/B (2026-12-13).
rem Same source, only -D differs. v5 is the shipped default (everything on),
rem v6 turns MFO-1/MFO-2 off and keeps every other rewrite identical, so the
rem pair isolates exactly the two new rewrites.
setlocal
set HIP_ROOT=C:\rocm
set HERE=%~dp0
set SRC=%HERE%blapo_ffi.cpp
set DEF=%HERE%blapo_ffi.def
set OUTDIR=%HERE%_ab_20261213
set COMMON=-D_CMATH_=1 -D_COMPLEX_=1 -D__HIP_PLATFORM_AMD__=1 -DUSE_ROCM=1 -fms-extensions --offload-arch=gfx1100 --rocm-device-lib-path=%HIP_ROOT%\amdgcn\bitcode -I %HIP_ROOT%\include -O3 -shared

if not exist "%OUTDIR%" mkdir "%OUTDIR%"

call :build v6_mfo_off "-DSNOR_MFO1=0" "-DSNOR_MFO2=0"
goto :eof

:build
set NAME=%~1
shift
set EXTRAS=
:collect
if "%~1"=="" goto run
set EXTRAS=%EXTRAS% %~1
shift
goto collect
:run
echo === building %NAME% :%EXTRAS% ===
"%HIP_ROOT%\bin\hipcc.exe" %COMMON% -Wl,/DEF:%DEF% -o "%OUTDIR%\%NAME%.dll" "%SRC%" %EXTRAS%
if errorlevel 1 (
  echo BUILD_FAIL %NAME%
  exit /b 1
)
echo BLAPO_FFI_BUILD_OK %NAME%
exit /b 0
