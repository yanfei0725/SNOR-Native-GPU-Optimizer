# R0 — Baseline, Source Consistency, and Contract Freeze

日期：2026-12-13。本文记录 SNOR-X / SVO-X 开工前的基线事实，用于回答
「当前仓库里到底有什么、哪些已验证、哪些只是源码级」。**不把 CPU PASS 写成
GPU PASS，不把源码级接线写成已交付。**

## 1. Git 基线

| 项 | 值 |
|---|---|
| 分支 | `main` |
| HEAD（R0 时点） | `8479be2416f674443ecbe0a6ac5eb8f2e7ff10da` |
| 远端 | `https://github.com/yanfei0725/SNOR-Native-GPU-Optimizer.git` |

## 2. 源码 SHA-256（R0 时点）

```
516411610cebe43a42cc320497136a3e4f79e168554a972db07b2369cb0632e9  snor/r4_blapo.py
817cd356a9e93f0edf0f889e7684fb95bb4c103a52c2e142e05bfff3483e8675  snor/blapo_native.py
953534da5dbb45d0aa0199fc5dfdf6db4077b9596abb00a902b726763d38f818  snor/native/blapo_ffi.cpp
c71ae65dcd43704d5cc1856dfd77a1c99dc566bd8bd81e60190092cbe2e25f29  snor/native/blapo_cuda.cu
5c848f23a41bc65e695693a3ba82320ad65bbe89ecfba3df6d3802063a915a5b  snor/transaction.py
19e0d5a78635b7eb4b8eb8deedb5f738f789a5684873d539d800bec0b14ad7de  snor/address.py
```

## 3. DLL 事实（已于 2026-12-13 21:19 修复）

**修复前（脏二进制）：**

```
snor/native/blapo_ffi.dll   219136 B   mtime 2026-12-13 15:28
sha256 ec0b03a5c461105bfa8b79aab33721ecaf99a1be7fdcc1a709e75ddb4dc9f951
```

证据：DLL mtime `15:28` 早于 `blapo_ffi.cpp` mtime `21:08`；此前实测该 DLL 在
`lmax=0` 时与训练路径 DLL 差 `1.46e-06`，从 CX 源码重编后降到 `3.7e-09`。
**源码干净，提交的二进制不是那次编译的产物。**

**修复后：**

```
snor/native/blapo_ffi.dll   221184 B   mtime 2026-12-13 21:19
sha256 61a7794bf6af3db600ed4dfe6dbcc0b2f42dab0ac3c9fb9e57ad30a0c34729e5
```

从当前 `blapo_ffi.cpp` 用 hipcc (ROCm 7.2) `--offload-arch=gfx1100` 重编，
`EXIT=0`，16 warning / 0 error，14 个导出符号齐全。旧 DLL 备份为
`blapo_ffi.dll.dirty_backup_20261213`。

**实测闭环**：重编后 native 上 `lmax 0 vs 0.25` 的 `max|Δw| = 6.26e-07`
（旧 DLL 是精确 `0`），`lmax=0` 时 native vs Python 差 `2.27e-13`。
详见 `docs/GPU_BASELINE_20261213.md`。

## 4. CX 在源码 vs 二进制的状态

- 源码：`b_cx_gain`（HIP）13 处引用，`cx_gain`（CUDA）3 处引用，均已接入三处
  stat kernel 的 `_mfo_inv *= cx_gain`。
- 二进制：设备端 helper 会被内联，`strings` 查不到 `cx_gain` 符号属正常，**不能**
  据此判断 DLL 是否含 CX。唯一可靠判据是重编 + 数值对照（见 §3）。
- 因此当前结论只能是：**源码级已接入，二进制级未验证。**

## 5. 事务语义分层（Python / HIP / CUDA）

| 层 | 提交粒度 | 实现 | 验证状态 |
|---|---|---|---|
| Python 参考 | 每参数（`valid` 标量，比 block-local 更严） | `snor/transaction.py` + `svo/transition.py` | CPU PASS |
| HIP native | 每 block（`bad` sentinel + no-op swap） | `blapo_ffi.cpp` | 未编译验证 |
| CUDA native | 每 block | `blapo_cuda.cu` | 未编译验证 |

严格全局 all-or-nothing 仅作诊断模式（`SNOR_GLOBAL_FINITE=1`），默认关闭。

## 6. 文档滞后点（R0 必须统一）

1. `README.md` / `SHARED_NUMERICAL_CONTRACT.md` 对 CUDA 后端状态描述为「DESIGN」，
   而实际已有 `blapo_cuda.cu` + `blapo_cuda.cpp` 源码；应改为「源码级、未实机验证」。
2. 全局事务状态此前被写成「已实现」，实际只有 CPU 参考验证，GPU 热路径代价未测。
3. BLAPO-CX 旧文档曾把「六档差异 1.49e-8」当 null result，实际是**公式被约分成
   no-op**，已在 `docs/BLAPO_CX_FIX.md` 更正。

## 7. 本轮（SVO-X）新增且已 CPU 验证

| 模块 | 内容 | 验证 |
|---|---|---|
| `snor/svo/` | state / feasibility / transition / policy / invariants / core | `test_svo_cpu.py` 10 项 PASS |
| `snor/tuning/` | candidates / workload / benchmark / selector / cache | `test_tuning_cpu.py` 8 项 PASS |
| BLAPO 接线 | 参考路径 9 处提交走 `svo.transition`，`SNOR_SVO=0` 逐位回滚 | `test_svo_cpu.py::test_10` PASS |
| CX gain 有界 | `clamp(sqrt(q_c/q_step), 0.8, 1.25)`，修正 D>>q_c 时无下界 | `test_svo_cpu.py::test_2` PASS |

## 8. 仍未验证（诚实清单）

**已完成（本轮 GPU 实测）**：

- HIP DLL 重编 + 二进制级 CX 生效性对照（`6.26e-07`，旧为 `0`）。
- native vs Python parity：`lmax=0` 差 `2.27e-13`。
- §10.1 层 2 性能 baseline：单张量 4 档规模 + 32 张量 344M 模型。
  native 8.893 ms/step、峰值 2882.7 MB；Python 参考 214.4 ms、5958.8 MB。
- CX 开销实测为 0（4M 时 lmax 0 与 0.25 都是 10.519 ms）。

**仍未验证**：

- 训练质量：time-to-quality、验证 loss、视频盲评 —— 需要真实训练任务。
- R2 执行优化：persistent CTA 调度、descriptor 直达、唯一写者 INE partial、
  LDS/VGPR 调优、软件流水线、向量化读取 —— **全部未做**，当前数字是 baseline。
- kernel 级细分：单 kernel 时间、occupancy、寄存器压力、spill、访存 stall
  —— 未用 rocprof 采集。
- CUDA 后端：本机无 NVIDIA 卡，`blapo_cuda.cu` 未编译验证。
- 多 GPU / DDP / FSDP。
- 调优系统接真实 kernel 跑搜索（逻辑已 CPU 验证）。
- Lean 4 形式化（仅 Python 可执行镜像）。

详见 `docs/GPU_BASELINE_20261213.md`。
