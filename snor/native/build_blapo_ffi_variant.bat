@echo off
rem Build the 2026-12-13 A/B matrix. Every variant uses the SAME source; only
rem -D differs, so each pair is a single-variable comparison.
setlocal
set HIP_ROOT=C:\rocm
set HERE=%~dp0
set SRC=%HERE%blapo_ffi.cpp
set DEF=%HERE%blapo_ffi.def
set OUTDIR=%HERE%_ab_20261213
set COMMON=-D_CMATH_=1 -D_COMPLEX_=1 -D__HIP_PLATFORM_AMD__=1 -DUSE_ROCM=1 -fms-extensions --offload-arch=gfx1100 --rocm-device-lib-path=%HIP_ROOT%\amdgcn\bitcode -I %HIP_ROOT%\include -O3 -shared

if not exist "%OUTDIR%" mkdir "%OUTDIR%"

call :build v0_base "-DSNOR_INE_EXCL=0" "-DSNOR_INE_TOUCHED=0" "-DSNOR_WD0=0" "-DSNOR_TRUST_SQ=0"
call :build v1_ine  "-DSNOR_WD0=0" "-DSNOR_TRUST_SQ=0"
call :build v2_wd0  "-DSNOR_TRUST_SQ=0"
call :build v3_tsq  "-DSNOR_WD0=0"
call :build v4_all  "-DSNOR_AB_ALL=1"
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
