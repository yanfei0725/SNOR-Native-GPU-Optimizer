# BLAPO-CX FIX — QAP no-op 根因与修复

## 一句话

旧的 QAP（`D* = D + λ(q_c−D)`）在 Trust 激活分支被自己的代数约成恒等，
在 Trust 限幅分支（默认）也几乎不动。修复把 λ 改成最终步长上的**有界增益**，
两个分支都生效，热启动仍逐位等价。CPU 验证：`ALL_CX_FIX_CPU_OK`。

## 1. 根因（用户实测，已复核）

### 1a. 脏 DLL
提交的 `blapo_ffi.dll`（219136 B，PE 12-12 21:20）在 lmax=0 时与训练路径 DLL
差 `1.46e-06`；用 hipcc 从 CX 源码重编的 `blapo_ffi_cxrebuilt.dll`（220160 B）
差值降到 `3.7e-09`（正常 native-vs-python fp32 归约差）。
**源码是干净的，提交上去的二进制不是那次编的产物。** 此前文档写"未编译"不准确。

### 1b. native CX 逐位无效
生产路径 small+ine_lowlds，6 步，lmax 0 vs 0.25：
`h21=0.25 h22=0.625`（hyper 写进去了），`max|d| = 0.000e+00`（一个字没变）。

### 1c. 代数机理
`gc = clip(g,±T)` 保号。Trust 激活分支：

```
m_u = q_c/(D+eps_c),  c = Δ·rsqrt(m_u+eps_c),  inv = rsqrt(D+eps)
⇒  c·inv = Δ / sqrt(q_c + eps_c·D)          # denom 被约掉
```

`D` 只在 `eps_c·D ≈ 1e-8` 里残留，小于 float32 ULP(`1.19e-7`) → 逐位不变。
MFO-1 更彻底（`_s_raw = Δ·rsqrt(q_clip + eps_c·B)`），约得干净 → 精确 0。
Python 没做该化简，只剩 1e-9~1e-4 舍入残差——曾被误读成"CX 生效"。

用户对照：rho 1.0→1000 让块进 c=1 分支后，CX 差异才出现（native 1.6e-5,
python 3.1e-5）。默认 `dcap≈rms(w)≈0.02`、`m_u≈1`，几乎所有块在限幅分支。
更根本：`denom=v̂_opt` 本身就是 `q_c` 的 EMA，稳态 `q/D≈0.99`，`D*` 位移仅
~2.6%，还被约分吃掉。

## 2. 修复方案

不推倒公式，只**换 λ 的作用点**。`D` 与 `c` 的计算全部保持旧 BLAPO 原值，
在最终 `inv` 上乘一个有界增益：

```
q_step = q_c + λ(D − q_c)            # λ = min(λ_max, r_t·q_c/(q_c+D+eps)) 不变
gain   = sqrt(q_c / q_step)          # = 1/sqrt(1 + λ(D/q_c − 1))
inv'   = inv · gain
```

`λ≤0.25 ⇒ q_step/q_c ∈ [0.75,1.25] ⇒ gain ∈ [0.894,1.155]`，有界。

**为什么作用在 inv 而非 c**：`c·inv` 的激活分支约掉 D 但保留 q_c；限幅分支
`c=1`，步长只剩 `inv·gc`。只有乘在 `inv` 上，两个分支才能同时生效。实测
（限幅 dcap=0.02）：q/D=0.99 时 diff=-2.53e-5；激活分支（dcap=1000）q/D=0.99
时 diff=-1.26e-3。改 `c`（经 m_u）的方案在激活分支全 0，已证伪。

**热启动**：λ=0 或 ramp=0 → `q_step==q_c` → `gain==sqrt(1)==1` 精确，逐位等价。
EMA 状态仍消费原始 `q_c`，历史含义不变。

## 3. 验证（CPU-only，未占 GPU）

`snor/tests/test_cx_fix_cpu.py` 6 项全过：
1. 旧 QAP 在 MFO-1 中逐位 no-op（复现 0.000e+00）；
2. 新公式可见差异 2.47e-5..2.99e-3；
3. λ=0/ramp=0 逐位等价；
4. q_step>0 且有界；
5. 真实 6 步 step：max|d| 从 0 变 5.364e-07；
6. 热启动第一步（cx_age=0, lmax=0.25）逐位等价。

全套 7 个 CPU 套件回归通过（cx_fix/cx/lyapunov/r1r2/validation/r4/srua）。

## 4. 改动落点

- `snor/r4_blapo.py`：`cx_step_gain()` / inv 乘 gain；m_u 用回原 q_c；
  `cx_preconditioner()` 保留但标 DEPRECATED（API/checkpoint 兼容）。
- `snor/native/blapo_ffi.cpp`：`b_cx_gain()`，三处 stat kernel 在 `_mfo_inv`
  分支结束后统一 `*= cx_gain`。
- `snor/native/blapo_cuda.cu`：`cx_gain()`，`inv = rsqrtf(den)*cx_g`。

## 5. 未验证 / 风险

- **GPU kernel 未编译**（本机无编译器/显卡）：HIP/CUDA 改动是源码级，
  未做 parity/ISA/延迟验证。需要你在有卡的机器上重编并跑 parity。
- 脏 DLL 仍未替换：仓库里的 `blapo_ffi.dll` 不是 CX 源码编的产物。
  修复代码要真正生效，**必须重新编译并替换 DLL**——否则 Python 参考修好了，
  native 跑的还是旧二进制。
- gain 有界 ±11%，是"质量改进候选"，不宣称收敛/质量收益。
  是否保留 CX 仍需真实视频 A/B 决定（见任务书 R5）。
