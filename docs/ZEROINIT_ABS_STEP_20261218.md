# BLAPO 零初值绝对步长模式（2026-12-18）

## 问题
BLAPO trust cap = `rho*max(rw, kappa*r_group)`，`rw=sqrt(mean(w²))`。
零初始化 adapter（`w≈0`）→ `cap≈rho*sqrt(eps_w)` → trust ratio `c≈0` → 学不动。
实测 20 步 `||w||=1.2e-5`（AdamW 能到 ~1）。这直接卡住 I2V 的零初始化 adapter。

## 实现（`snor/r4_blapo.py`，默认关保证 parity）
- 新参数 `zero_init_abs_step=False, zero_init_rms=1e-3, zero_init_abs_lr=1.0`。
- 开启时对 `rw < zero_init_rms` 的块把 cap 换成绝对步长 `sqrt(m_u)*zero_init_abs_lr`，
  使 `c→1`，step 与 `||w||` 解耦；非零块公式逐位不变。
- `_native_eligible()` 把该 flag 列入 exotic → 开启时强制走 Python 参考路径
  （native kernel 尚未实现该公式，杜绝「flag 开了却静默不生效」）。
- 回滚：默认 `False`，即旧 BLAPO 原样（native 路径、逐位等价）。

## ★ 关键测法教训：必须在阈值暖机后判据
BLAPO 的阈值 `T` 从 `t_min=1e-8` 以 `delta_rate=0.05/step` 爬升，前 ~100 步是暖机死区
（与 SRUA_PRECISION.md 的 T7 假阴性同一教训）。20 步测只有 1.5x（假阴性），
300 步稳态才见真章。

## 单测（`snor/tests/test_blapo_zeroinit_20261218.py`，全 PASS）
- 零初值 300 步：base `||w||=5.39e-5` vs abs-step `6.50e-2` → **1205x**，全有限。
- 非零参数（RMS≈0.3）：开启/关闭**逐位等价**，最大差 `0.000e+00`。
- step100 中间点：9.9e-4 vs 3.1e-5（32x），确认暖机曲线。
- 既有 `test_r4_blapo.py` 回归全过。

## ★ 附带审计修复：独立仓曾整体不可导入
发现工作树 `r4_blapo.py` 有未提交的半成品重构（472→975 行），引入
`snor.transaction` / `snor.address` / 整个 `snor.svo` 包 —— 全部未创建，
导致 `import snor` 直接 `ModuleNotFoundError`，独立优化器仓彻底不可用。
处理：备份破损重构为 `snor/r4_blapo.broken_refactor_20261218.py.bak`，
恢复到已发布可用的 HEAD 版本（472 行，commit 466dcfa），再在其上应用零初值 patch。
当前 `import snor` 正常、全部测试通过。中途为排查创建的 `snor/transaction.py` /
`address.py` 补缺模块在恢复 HEAD 后已无引用，按「无孤儿模块」纪律删除，复验 import 正常。

## 未接线到生产
本模式在独立 SNOR 仓验证；生产 `nextgen/train_production.py` 的 `opt_ll`（I2V 零初值
adapter）目前用 AdamW，未切 BLAPO。切换属独立 A/B 决策（见主仓纪律），本批不擅自改。
