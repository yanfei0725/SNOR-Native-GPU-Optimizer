# SNOR CUDA 后端交付状态（2026-12-12）

## 已完成（源码层）
- `snor/native/blapo_cuda.cu`：fused BLAPO+INE kernel（clip 统计、双 EMA、trust scale、参数更新、stored(w)² 累加单遍）；warp shuffle + CTA shared + partial + finalize 两级归约；全局 finite gate 两阶段；全量 recalib kernel。
- `snor/native/blapo_cuda.cpp`：pybind11 桥，每步最多 1 次 D2H（global gate 开启时），默认 0 次。
- `snor/cuda_backend.py`：SM8.6/8.9/12.0 三档 launch profile + generic fallback；最低能力门槛检查；`CUDABlapo` PyTorch 接口，**native 状态进 state_dict**（修 HIP 后端缺口）；无 kernel 时显式报错（不静默换公式）。
- `snor/native/build_blapo_cuda.py`：统一构建 sm_86/sm_89/sm_120；`--ci-check` 用 cuobjdump 验证二进制确实含三套架构。
- `snor/tests/test_cuda_dispatch_host.py`：无需 NV 的 host 契约测试。
- `docs/SHARED_NUMERICAL_CONTRACT.md`：从真实源码提取的公式/状态/容差契约，作为所有后端的唯一真值源。

## 未完成 / 必须诚实标注
1. **当前机器是 AMD ROCm，没有 NV GPU，没有 CUDA Toolkit**。CUDA kernel 从未编译、从未运行。数值正确性、性能、sm_86/89/120 真机兼容性**全部未验证**。禁止宣称"CUDA 后端已可用/已超越原生"。
2. **HIP kernel `use_trust_ratio` 与 Python 参考存在已知分歧**：Python 有强制 trust ratio 分支，HIP kernel 没有且未列入排除项 → native 静默忽略。CUDA kernel 当前也未实现该分支（默认 False 时一致；开启即不一致）。
3. **CUDA fused kernel 的 v_raw 用 FP32 存储**（HIP 是 BF16），数值上更保守但状态布局与 HIP 不兼容，跨后端 ckpt 不能直接互导。
4. **DDP/FSDP 全集成、Nsight 剖析、Compute Sanitizer、Level A/B/C 完整 benchmark 尚未跑**（需 NV 环境）。
5. `docs/cuda_spec_20261212.md` 是用户 docx 原规格的清洗落盘，未删改。

## 到 NV 机器后的验收顺序
```bash
python snor/native/build_blapo_cuda.py
python snor/native/build_blapo_cuda.py --ci-check     # 必须三架构都在
python snor/tests/test_cuda_dispatch_host.py
python snor/tests/test_cuda_parity.py                  # 待补：对 Python 参考 allclose
python snor/tests/bench_cuda_levels.py                 # 待补：Level A kernel / B opt / C 真训练
```

## 兼容性口径
最低支持 RTX 30 系列（SM 8.6），不是只编译过就算——必须在真 SM8.6 卡上通过数值测试。
CUDA Toolkit 12.8+，驱动按 12.8 GA 对应版本（Linux 570.26 / Windows 570.65）验证。
Ampere / Ada / Blackwell 各自 tune，禁止三档共用一套 launch 配置。
