# BLAPO-CX (Continuation eXtension) — 实现说明

> **重要更正（2026-12-13）**：本文描述的原始 QAP（`D*=D+λ(q_c−D)`）经实测
> 与代数复核，在 Trust 激活分支是数学 no-op（denom 被 `c·inv` 约掉），
> 在默认限幅分支也几乎无效；native 上 lmax 0 vs 0.25 逐位零差异。
> **已修复为作用在最终 inv 上的有界增益**，详见 `docs/BLAPO_CX_FIX.md`。
> 下文公式保留作历史记录，实现以 FIX 文档为准。

来源：`思考了 28s(2).docx`。本文件记录**已实现**的部分与**未验证**的边界，
不把未经测试的收益写成既成事实。

## 1. 设计原则

`改变更新公式，不改变历史状态的含义。` 三层：

- L0 原始状态层：`v_opt/v_raw/d_opt/d_raw/T/INE/SRUA` 完全继承，不重置。
- L1 Continuation 更新层：从严格等价逐步过渡到 QAP 公式。
- L2 Native 执行层：标量路径融合，复用寄存器，不新增全尺寸张量。

## 2. QAP 公式（已实现）

```
D_b      = vhat_o + eps
r_t      = min(1, cx_age_g / N_ramp)
lambda_b = min(lambda_max, r_t * q_c / (q_c + D_b + eps))
D*_b     = D_b + lambda_b * (q_c - D_b)        # fmaf 形式
m*_b     = q_c / (D*_b + eps_c)
c*_b     = 1                       if m* <= Delta^2
           Delta * rsqrt(m*+eps_c) otherwise
w_{t+1}  = a_g w_t - eta * c* * rsqrt(D*+eps) * g_c
```

`lambda_max ∈ [0, 0.25]`，默认 `0.0`。`N_ramp` 默认 512，可配。

**冷启动严格等价**：`cx_age=0 => r_t=0 => lambda=0 => D*=D => m*=m => c*=c =>
w_{t+1}` 逐位等于旧 BLAPO。即使 `lambda_max=0.25`，第一步也不变。
`lambda_max=0` 时所有步都不变（完整回滚）。

## 3. 状态与热启动

- 新增状态：每组一个 `cx_age` 计数器（int），不新增任何全尺寸张量。
- 只在 **Commit** 步递增；Abort 不推进（与 R1 事务门一致）。
- 旧 checkpoint 无 `_cx` 键：`cx_age` 置 0，第一步严格等价。
- 新 checkpoint 保存 `_cx`：`version / enabled / lambda_max / ramp / age / signature`。
- 块签名校验覆盖：参数顺序、shape、dtype、分组名、SRUA 注册名、
  INE 布局块数、双缓冲存在性。任何不符显式 `RuntimeError`，禁止静默错位。

## 4. Native 实现（源码级，未编译）

- HIP `blapo_ffi.cpp`：`b_cx_denom()` device helper，在 3 处 `denom` 计算点接入；
  hyper slot 21=`lambda_max`、22=`r_t`，由 `refresh_hyper()` 每步写入。
- CUDA `blapo_cuda.cu` / `.cpp`：同样 helper，新增两个 launcher 参数，
  `CUDABlapo` 传 `cx_lambda_max` 与 `min(1, cx_age/ramp)`。
- 两者默认 `lambda_max=0` 恒等，不改变现有 DLL 行为。
- **未编译、未运行**：本机无 hipcc/nvcc/NV GPU。需要真实后端编译 + parity + profile。

## 5. 与其他候选的关系

现有 `hybrid_rank1` 就是 `lambda_max=0.25`、无 ramp 的 QAP 特例。CX 泛化了它。
两者同时开启会叠加修改 `denom`；默认 CX 关闭（`lambda_max=0`）故无影响。

## 6. 验证（CPU only）

`snor/tests/test_cx_cpu.py`（9 项全过）：
- lambda_max=0：12 步与旧 BLAPO 逐位一致。
- lambda_max=0.25：第 1 步仍逐位一致。
- D*>0 稳定性；Trust 两分支；ramp 曲线；20 步迁移。
- checkpoint round-trip 保留 cx_age；旧 ckpt 冷启动；签名/配置不符显式报错。

`snor/tests/test_r1_r2_cpu.py` 与 `bench_finite_scan_cpu.py` 覆盖 R1/R2 与 A/B/C 扫描。

## 7. 未验证 / 不得宣称

- QAP 是否改善真实视频质量、收敛速度 —— **未实验**，只是候选。
- GPU 上 CX 的延迟、寄存器、ISA —— 本机无 GPU，未测。
- R3 的 lambda_max 搜索 {0, 0.025, 0.05, 0.10, 0.15, 0.25} —— 未做。
- R5 真实视频训练盲评 —— 未做。
- 误差分析（FP32 顺序 / BF16 v_raw / rsqrt 近似）—— 仅给出稳定性下界 D*>0，
  未给出完整误差边界。

按 docx 的验收门槛：`T_target = N_target × T_step`。不能只用单步耗时宣布成功。
