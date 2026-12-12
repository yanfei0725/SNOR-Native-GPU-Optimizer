# Convergence Comparison Protocol (English)

Single-step training loss must **not** be used to judge optimizer quality when formulas differ. In the URSA A/B the maximum pointwise loss difference is 0.08. That number only says the update rules are different; it is not evidence that one optimizer converges better.

Use these three metrics instead:

1. **Validation loss at matched token budget.** Freeze a held-out token set. After every `N` optimizer steps, evaluate the same number of validation tokens with the same precision and no dropout. Compare validation loss at the same total seen tokens, not at the same step count if batch/sequence differs.
2. **Time-to-target.** Choose a target validation loss from a short reference run. Report wall-clock time and total tokens needed to reach it. This combines step speed and sample efficiency, and is the practical decision metric.
3. **Final held-out loss at equal wall-clock.** Fix a compute budget (e.g. 30 minutes on the same GPU) and compare held-out loss at the end.

Required reporting fields:

- model, trainable parameter count, train/validation split, tokenizer and seed
- tokens per optimizer step, optimizer steps, total seen tokens
- validation loss curve (not training loss)
- wall-clock time and time-to-target
- peak memory and whether gradient accumulation is used
- environment: GPU, ROCm/CUDA version, dtype, compiler/kernel version

For SNOR/BLAPO full-width video training, this protocol is not yet complete; current evidence is step time, peak memory and short training-loss alignment only. The adaptive small-workload fallback is an execution-polity choice based on measured step time, not a convergence claim.
