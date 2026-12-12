"""Tiled vs legacy one-shot group-norm init time (URSA scale, 5 reps)."""
import os
import statistics
import sys
import time
from pathlib import Path

import torch

HERE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(HERE.parent))
from snor.r4_blapo import BLAPO  # noqa: E402
from snor.blapo_native import _get_ext  # noqa: E402


def build():
    torch.manual_seed(7)
    ps = [torch.nn.Parameter(torch.randn(2048, device="cuda")) for _ in range(3)]
    ps.append(torch.nn.Parameter(torch.randn(2048, 512, device="cuda")))  # ~1M dense
    groups = [{"params": ps, "group_name": "ffn"}]
    return BLAPO(groups, lr=1e-3, c_g=1.2)


def bench(tiled):
    os.environ["SNOR_TILED_INIT"] = "1" if tiled else "0"
    dt = []
    for _ in range(6):
        opt = build()                       # constructor does eager init
        plan = opt._native_plan
        torch.cuda.synchronize()
        t0 = time.perf_counter()
        plan.recalib(_get_ext())
        torch.cuda.synchronize()
        dt.append(time.perf_counter() - t0)
        del opt
    return statistics.median(dt[1:]), plan.total_tiles


def main():
    assert torch.version.hip
    # warm DLL/alloc once
    build()
    torch.cuda.synchronize()
    tl, nt = bench(True)
    ll, _ = bench(False)
    print(f"[TILED-INIT] tiled={tl*1000:.2f}ms (tiles={nt}) "
          f"legacy={ll*1000:.2f}ms delta={(tl/ll-1)*100:.1f}%")
    print("BENCH_TILED_INIT_OK")


if __name__ == "__main__":
    main()
