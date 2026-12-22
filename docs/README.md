# SNOR — Native GPU Optimizer Runtime

独立的原生 GPU 优化器项目。**不是 Sαkiko 的内部组件**：只依赖 PyTorch + 编译后的 HIP/CUDA 后端，可被任何 PyTorch 训练脚本直接导入。

## 本项目的两个优化器

| 公式 | 优化器 | 公式来源 | 状态 |
|---|---|---|---|
| Adafactor（torch 原生公式） | **SNOR**（SNORAdafactor 为其原生加速实现） | torch.optim.Adafactor | 数学对齐，逐参数 GPU→CPU 同步移到设备端；省显存但端到端不比原生快 |
| **BLAPO** | **SNOR**（同一优化器的 SGAO-R4 路径） | 用户文档 `SGAO-R4：Block-Local Online Tru...` | 原生 HIP 路径；满宽 16 步 A/B 快 ~50%、省 5.6GB、loss 轨迹对齐；`PYRAGATE_NG_R4_BLAPO=1` 开启 |

**命名（用户钦定）**：**SNOR 是优化器名字**，BLAPO 是公式名（来自 SGAO-R4 文档）。SNOR 同一个优化器可走两条公式路径：原生 Adafactor 公式（SNORAdafactor）或 BLAPO 公式（`r4_blapo.py` / `BLAPO` 类）。不要写成"SNOR-BLAPO"当作独立产品名。详见 `SNOR_R4_IMPLEMENTATION_SPEC.md`。

```python
from snor import SNORAdafactor
opt = SNORAdafactor(model.parameters(), lr=1e-4, beta2_decay=-0.8,
                    eps=(None, 1e-3), weight_decay=0.01, d=1.0)
# 数学对齐 torch.optim.Adafactor，逐参数 GPU→CPU 同步移到设备端标量。
```

## 设计要点

- **GPU-resident scalar**：step/rho/alpha/coef 全部是设备端 float32 tensor，优化器内部零 `.item()` 同步。
- **Native HIP backend**：descriptor 驱动的批量参数更新（Grid-Stride Worker Pool，W = CU×r），每步只更新 grad 指针，descriptor 常驻 GPU。
- **数值一致性**：fp32 rel ≤ 9e-06，bf16 rel ≤ 4e-04（对 torch.optim.Adafactor，多形状 + 混合精度 parity 测试通过）。
- **可回滚**：`native=False` 委托给 `torch.optim.Adafactor`。

## 四级兼容目标（诚实状态）

| Level | 目标 | 状态 | 说明 |
|---|---|---|---|
| **L1** | 标准 PyTorch 单 GPU 模型，直接替换 Adafactor | ✅ 已实现 | `tests/test_level1_dropin.py`：普通 nn.Module 上 loss 轨迹与 Adafactor 一致 |
| **L2** | 多参数组 / 混合精度 / 动态参数集 / LR Scheduler | ✅ 已实现 | param_groups 每步收集；fp32/bf16/fp16；参数集变化触发 plan 重建；`_hyper_sig()` 让 lr/wd 变化触发重建 |
| **L3** | DDP / FSDP 分布式训练 | ⚪ 设计预留 | 当前单卡路径可用；DDP 下各 rank 独立优化本地 shard 可行但未实测；FSDP flatten/shard 参数需专门适配，**未实现** |
| **L4** | HIP / CUDA 后端，算法与硬件解耦 | ⚠️ HIP 已实测 / CUDA 已适配未实测 | 算法层（Python）与后端（native/）已分层；HIP DLL 可用并真机验证。CUDA 侧 `blapo_cuda.{cu,cpp}` + `cuda_backend.py` 源码完成（v2 修 6 个正确性 bug），但**本机无 nvcc / NV GPU，从未编译或运行**——见 `CUDA_BACKEND_STATUS.md` |

标记说明：✅ 实测通过；⚠️ 部分实现；⚪ 仅设计/接口预留，**不代表已实现**。

## 文档索引

| 文件 | 内容 |
|---|---|
| `../CHANGELOG.md` | **v1.0 权威更新日志**：2026-12-14 后全部修复（SRUA/零初值/冷启动/低LDS/Tiled init）与数据 |
| `BLAPO_FORMULAS.md` | **完整公式参考（中英双语）**：逐步推导、每条改写背后的恒等式与实测误差 |
| `SRUA_PRECISION.md` | SRUA：bf16 亚 ULP 门控冻结的根因、机制与 17 项阻断测试 |
| `ZEROINIT_ABS_STEP_20261218.md` | 零初值绝对步长模式（打破 trust cap 锁死） |
| `COLDEST_START_LOCK_FIX_20261221.md` | 冷启动双锁根因与修复（t_min=1e-3 + min_delta_cap） |
| `LINUX_WSL_BUILD_20261218.md` | WSL/Linux 原生 `.so` 构建与 ABI |
| `SHARED_NUMERICAL_CONTRACT.md` | **唯一真值源**：公式、状态布局、容差、等价重排开关、未实现项 |
| `CUDA_BACKEND_STATUS.md` | CUDA 侧交付状态与到 NV 机器后的验收顺序 |
| `INCREMENTAL_NORM_ENGINE.md` | v5 INE 原理与实测 |
| `ADAPTIVE_EXECUTION.md` | 小/碎片 workload 的路径选择（v4 逻辑，v5 已被 INE 取代） |
| `BENCHMARKS.md` | A/B 数据汇总 |
| `CONVERGENCE_PROTOCOL.md` | 收敛证据口径（单步 loss 差不作证据） |
| `DISTRIBUTED_DESIGN.md` | DDP/FSDP 设计预留（未实现） |
| `OPTIMIZER_STATE_RESEARCH.md` | 状态压缩研究记录 |
| `SNOR_R4_IMPLEMENTATION_SPEC.md` | BLAPO 实现规格 |
| `cuda_spec_20261212.md` | 用户 docx 原规格的清洗落盘（未删改） |

## 目录

```
snor/
  __init__.py              # 公共入口：from snor import SNORAdafactor
  native_adafactor.py      # 优化器：state / 静态 plan / grouped device 执行
  geometry.py, registry.py # R0 参数几何与分类（元数据层，可选）
  native/                  # HIP 后端：raw HIP kernel + ctypes FFI + 构建脚本
  tests/                   # 各 Level 的验证脚本
```

## 构建 HIP 后端

- Windows：`native/build_snor_adafactor_ffi_win.bat`（需 `C:\rocm` junction + `.def` 导出）
- Linux/WSL：`python native/build_snor_native.py`

未编译后端时 `native=False` 仍可用（纯 PyTorch 回退）。

## 环境变量

| 变量 | 默认 | 作用 |
|---|---|---|
| `SNOR_WORKER_RATIO` | 4 | Grid-Stride worker = CU 数 × r（1–8） |
| `SNOR_GROUP_DEBUG` | 0 | bucket 调度调试日志 |
| `SNOR_GROUP_SKIP` | 0 | 分阶段跳过（定位用） |
