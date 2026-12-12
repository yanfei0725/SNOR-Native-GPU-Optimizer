"""Full-width INE regression gate: v4 (rollback) vs v5 INE, double order.

Same seed/shape/accum, >=16 steps, skip warmup first + last point. Two arms:
  - v4   : SNOR_INE=0  (per-step full-weight group-RMS rescan)
  - ine  : SNOR_INE=1  (P0 incremental partial-sum norm engine)
Both run the same BLAPO formula; ONLY the norm-maintenance backend differs.
Gate: INE median must not be slower than v4 by more than REGRESSION_PCT.
"""
import io
import json
import os
import re
import statistics
import sys
from contextlib import redirect_stdout
from pathlib import Path

import torch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
os.environ["PYRAGATE_NG_LOG_EVERY_STEP"] = "1"
os.environ["SNOR_R4_PATH"] = "large"   # force large path: full-width workload
from nextgen.config import NextGenConfig  # noqa: E402
from nextgen.train import run  # noqa: E402

OUT = ROOT.parents[1] / "2026-12-01-16-45-03" / "outputs" / "ab_ine_fullwidth_20261212.json"
SHAPE = (2, 16, 9, 16, 16)
STEPS, WARMUP, SEED = 16, 2, 20261212
REGRESSION_PCT = 3.0   # INE must be <= v4 + 3%
STEP_RE = re.compile(r"\[step\s+(\d+)\]\s+loss=([0-9eE+.-]+)\s+dt=([0-9.]+)s")


class Tee:
    def __init__(self, *s): self.s = s
    def write(self, t):
        for x in self.s: x.write(t)
    def flush(self):
        for x in self.s: x.flush()


def measure(ine_on):
    os.environ["SNOR_INE"] = "1" if ine_on else "0"
    cfg = NextGenConfig()
    cfg.selective_checkpoint = True
    cfg.checkpoint_every = 2
    cfg.r4_blapo = True
    cfg.snor_adafactor = False
    torch.manual_seed(SEED); torch.cuda.manual_seed_all(SEED)
    torch.cuda.empty_cache(); torch.cuda.reset_peak_memory_stats()
    buf = io.StringIO()
    with redirect_stdout(Tee(buf, sys.__stdout__)):
        summary = run(cfg, SHAPE, STEPS, device=torch.device("cuda", 0),
                      accum=1, warmup=WARMUP)
    steps = [(int(m.group(1)), float(m.group(2)), float(m.group(3)))
             for line in buf.getvalue().splitlines()
             if (m := STEP_RE.search(line))]
    tr = [s for s in steps if WARMUP <= s[0] <= STEPS + WARMUP - 2]
    return dict(median=round(statistics.median([x[2] for x in tr]), 4),
                peak=round(summary.get("peak"), 4), n=len(tr),
                losses=[round(x[1], 6) for x in steps])


if __name__ == "__main__":
    assert torch.version.hip
    print("[INE-FULL] double order: armA first, armB second, then reversed", flush=True)
    # order 1: v4 then INE ; order 2: INE then v4
    r = {"o1": {}, "o2": {}}
    for tag, seq in (("o1", ("v4", "ine")), ("o2", ("ine", "v4"))):
        for arm in seq:
            m = measure(arm == "ine")
            r[tag][arm] = m
            print(f"[INE-FULL] {tag} {arm:3s} median={m['median']}s "
                  f"peak={m['peak']}GB n={m['n']}", flush=True)
            torch.cuda.empty_cache()
    # median across orders (robust to clock drift)
    v4 = statistics.median([r["o1"]["v4"]["median"], r["o2"]["v4"]["median"]])
    ine = statistics.median([r["o1"]["ine"]["median"], r["o2"]["ine"]["median"]])
    delta = (ine - v4) / v4 * 100
    # loss parity: compare same-arm losses across orders at matched steps
    lv4, line = r["o1"]["v4"]["losses"], r["o1"]["ine"]["losses"]
    n = min(len(lv4), len(line))
    loss_max = max(abs(lv4[i] - line[i]) for i in range(n))
    gate_ok = delta <= REGRESSION_PCT
    verdict = "INE_NO_REGRESSION" if gate_ok else "INE_REGRESSION_FAIL"
    report = dict(shape=SHAPE, params=3490451583, steps=STEPS, seed=SEED,
                  orders=r, v4_median=v4, ine_median=ine,
                  delta_pct=round(delta, 3), loss_max_abs=round(loss_max, 6),
                  regression_gate_pct=REGRESSION_PCT, verdict=verdict)
    OUT.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"[INE-FULL] v4={v4}s ine={ine}s delta={delta:.2f}% "
          f"loss_max={loss_max:.6f} verdict={verdict}", flush=True)
