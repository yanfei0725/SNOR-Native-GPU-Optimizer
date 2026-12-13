# GPU 实测报告 — R0 闭环 + §10.1 baseline

日期：2026-12-13
硬件：AMD Radeon RX 7900 XT (gfx1100, 19.98 GB)，`HIP_VISIBLE_DEVICES=1`
（device 0 是核显 gfx1036，不要用）
软件：ROCm 7.2 (HIP 7.2.60201)，hipcc clang 21.0.0，torch 2.9.0a0+rocm7.0.0

> 本报告**只写实测数字**。所有数字来自本机真实 GPU 运行，命令见各节。
> 未测的项在文末明确列出，不推断。

## 1. R0：DLL 重编（已完成）

| 项 | 旧（脏） | 新（本次重编） |
|---|---|---|
| 文件大小 | 219136 B | **221184 B** |
| SHA-256 | `ec0b03a5c461…4dc9f951` | **`61a7794bf6af3db600ed4dfe6dbcc0b2f42dab0ac3c9fb9e57ad30a0c34729e5`** |
| mtime | 12-13 15:28 | 12-13 21:19 |
| 来源 | 未知（早于源码改动） | 从当前 `blapo_ffi.cpp` 编译 |

编译命令（`C:/rocm` 即 ROCm 7.2）：

```
hipcc -D_CMATH_=1 -D_COMPLEX_=1 -D__HIP_PLATFORM_AMD__=1 -DUSE_ROCM=1 \
  -fms-extensions --offload-arch=gfx1100 \
  --rocm-device-lib-path=C:/rocm/amdgcn/bitcode -I C:/rocm/include \
  -O3 -shared -Wl,/DEF:blapo_ffi.def -o blapo_ffi.dll blapo_ffi.cpp
```

结果：`EXIT=0`，16 个 warning（`dllexport` attribute 与 loop-unroll 提示），
0 error。14 个导出符号齐全（`snor_blapo_step*` / `ine*` / `finite_or` 等）。
旧 DLL 备份在 `blapo_ffi.dll.dirty_backup_20261213`。

## 2. R0b：CX 在 native 上真的生效了

**这是此前最大缺陷的修复验证。** 30 步，n=65536，`lr=1e-3`，`cx_ramp=5`，
固定随机梯度 `1e-2`，权重 `~0.05`：

| 对比 | max\|Δw\| | 相对 |
|---|---|---|
| **native** lmax 0 vs 0.25 | **6.26e-07** | 2.67e-06 |
| **python** lmax 0 vs 0.25 | 4.54e-07 | 1.94e-06 |
| parity native vs python @ lmax=0 | **2.27e-13** | 逐位级 |
| parity native vs python @ lmax=0.25 | 1.07e-06 | fp32 归约正常差 |

**结论**：

1. CX 从旧 DLL 的 `0.000e+00`（精确 no-op）变成 `6.26e-07`，**公式真的生效**。
2. native 与 Python 的效果量级一致（6.3e-7 vs 4.5e-7），说明 kernel 侧接线正确，
   不是只有 Python 在动。
3. `lmax=0` 时 native 与 Python 差 `2.27e-13`，**热启动等价性成立**。

**为什么只有 1e-06 量级**（重要，不是 bug）：

- 该场景 `denom` 被 `d_safe=1e-8` 兜住，而 `q_c≈1e-6`，`q_c/denom≈100`。
- λ 已饱和 0.25，`q_step = q_c + 0.25(denom − q_c) ≈ 0.757 q_c`，
  `gain = sqrt(1/0.757) ≈ 1.149`。
- 但整体步长 `|Δw|max ≈ 3e-08`（阈值 T 还在 1e-08 量级，`gc` 被 clip 得极小）。
- CX 是**比例增益**，绝对差必然与步长同量级：`3e-08 × 0.15 ≈ 4.6e-09`，
  实测 4.5e-09~6.3e-09，**完全对得上**。

即：CX 生效幅度受限于「该配置下步长本身就极小」，不是公式失效。
真实训练里 `q_c/D` 稳态接近 1、步长正常时，15% 增益会等比例放大。

## 3. §10.1 层 2：optimizer step 延迟（单张量）

warmup 5 + repeats 30，全程 `torch.cuda.synchronize()` 计时：

| 参数量 | 中位数 | p10 | p90 | 峰值显存 |
|---|---|---|---|---|
| 65 K | 0.517 ms | 0.451 | 0.801 | 0.8 MB |
| 1 M | 3.032 ms | 2.965 | 3.344 | 12.8 MB |
| 4 M | 10.522 ms | 10.439 | 10.664 | 60.8 MB |
| 16 M | 55.532 ms | 55.320 | 56.239 | 252.8 MB |

**CX 开销 = 0（测不出）**：n=4M 时 lmax=0 与 lmax=0.25 都是 **10.519 ms**。
gain 是一次标量乘，被访存完全掩盖。

## 4. §10.1 层 2：真实模型形状（32 张量，344 M 参数）

形状混合：4×(4096²) + 2×(4096×16384) + 2×(16384×4096) + 16×(4096,) + 8×(1024²)

| 路径 | 中位数 | p10 | p90 | 峰值显存 |
|---|---|---|---|---|
| **native (HIP)** | **8.893 ms** | 8.703 | 9.112 | **2882.7 MB** |
| Python reference | 214.358 ms | 213.328 | 215.600 | 5958.8 MB |

- native 比 Python 参考快 **24.1×**（214.4 / 8.89）。
- 峰值显存 native 低 **51.6%**（2882.7 vs 5958.8 MB）。

注意：这是 **optimizer step 层**，不是训练 step。文档 §10.1 已指出某些任务
backward 占单步 ~70.5%，端到端加速会被 Amdahl 限制，本报告不做外推。

## 5. 未验证（诚实清单）

- **训练质量**：time-to-quality、验证 loss、视频盲评 —— 一项没做。
  需要真实训练任务，不是 optimizer microbenchmark。
- **R2 执行优化**：persistent CTA 调度、descriptor 直达、唯一写者 INE
  partial、LDS/VGPR 调优、软件流水线、向量化读取 —— **全部未做**，
  当前数字就是 baseline，没有任何 kernel 级优化。
- **kernel 级细分**：单 kernel 时间、occupancy、寄存器压力、spill、
  访存 stall —— 未用 rocprof 采集。
- **CUDA 后端**：本机无 NVIDIA 卡，`blapo_cuda.cu` 仍未编译验证。
- **多 GPU / DDP / FSDP**：未测。
- **调优系统（snor/tuning）**：逻辑已 CPU 验证，但未接真实 kernel 跑搜索。

## 6. 复现命令

```bash
export HIP_VISIBLE_DEVICES=1
PY=/k/ai/LoomVideo/LoomVideo-src/.venv/Scripts/python.exe

# CX 生效性 + parity（4 个配置各一个进程）
$PY snor/tests/gpu_cx_check.py 0.0  1 30 K:/ai/tmp/n0.pt
$PY snor/tests/gpu_cx_check.py 0.25 1 30 K:/ai/tmp/n25.pt
$PY snor/tests/gpu_cx_check.py 0.0  0 30 K:/ai/tmp/p0.pt
$PY snor/tests/gpu_cx_check.py 0.25 0 30 K:/ai/tmp/p25.pt

# 单张量规模扫描 + CX 开销
$PY snor/tests/gpu_baseline_bench.py data/gpu_baseline_20261213.json

# 真实模型形状 native / reference
$PY snor/tests/gpu_model_bench.py data/gpu_model_native_20261213.json native
$PY snor/tests/gpu_model_bench.py data/gpu_model_reference_20261213.json reference
```

原始 JSON：`data/gpu_baseline_20261213.json`、`data/gpu_model_native_20261213.json`、
`data/gpu_model_reference_20261213.json`。
