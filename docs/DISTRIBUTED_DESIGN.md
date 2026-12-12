# Level 3 — DDP / FSDP compatibility (design status, NOT implemented)

本文件记录 SNOR 分布式兼容的**设计边界**。当前实现是单卡路径；以下是诚实评估，不代表已支持。

## DDP (`torch.nn.parallel.DistributedDataParallel`)

**可行性：高（无需改 kernel）**

DDP 下每个 rank 持有独立的参数副本，梯度由 DDP 的 allreduce hook 在 `backward` 完成后同步。优化器只看到本地参数与已同步的梯度，因此：

```python
opt = SNORAdafactor(ddp_model.parameters(), ...)
```

在正常 DDP 配置下**应当可直接工作**（每个 rank 独立执行相同数量的 kernel，descriptor 的参数集在每个 rank 内静态）。

**尚未验证的风险**：
- `static plan` 的 `sig` 包含 `p.data_ptr()`。不同 rank 的指针不同，但每个 rank 各自构建自己的 plan，不冲突。
- 梯度 allreduce 与 SNOR 的 grad 指针更新顺序：必须确保 DDP hook 完成后再 `opt.step()`（PyTorch 默认如此）。
- 多卡同时启动 HIP kernel 的资源竞争未测。

**结论**：接口兼容，需在 2 卡环境实测后才能标 ✅。

## FSDP (`torch.distributed.fsdp`)

**可行性：需专门适配（未实现）**

FSDP 会把参数 flatten 成共享的 FlatParameter 并在 rank 间 shard：
- `p.numel()` 不再是原始张量形状；`p.shape` 是 shard 后的 1D。
- 参数可能跨 rank 动态 reshard（`summon_full_params`），`data_ptr()` 变化。
- SNOR 当前把每参数当作独立的 row/col variance 状态，与 FSDP 的 flat buffer 语义不同。

**需要的适配工作**（未做）：
1. 识别 `FlatParameter`，把 shard 视作逻辑参数。
2. state（row_var/col_var）按 shard 形状分配，而非原形状。
3. reshard 时触发 `static plan` 重建（`sig` 已含 ptr，但还需要形状签名）。
4. 与 FSDP 的 `post_backward_hook` / `clip_grad_norm_` 协调。

**结论**：当前**不支持** FSDP。标 ⚪ 设计预留。

## 建议的实测顺序（未来）

1. 2 卡 DDP + 单参数组，验证 loss 轨迹与单卡一致。
2. DDP + 多参数组 + scheduler。
3. FSDP 单 shard 适配（先 `sharding_strategy=FULL_SHARD` 的最小模型）。
