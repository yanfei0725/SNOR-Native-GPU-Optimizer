"""Micro-benchmark: host-side launch overhead of the 6-kernel BLAPO step.

Uses a tiny real descriptor (count=1, n=1) so kernels launch validly but do
near-zero work. Measures pure launch cost with a final sync. Run AFTER the
end-to-end A/B (not concurrently, to avoid GPU contention).
"""
import ctypes
import statistics
import time
from pathlib import Path

import torch

DLL = Path(__file__).resolve().parents[1] / "native" / "blapo_ffi.dll"


def bench():
    dll = ctypes.CDLL(str(DLL))
    U, I = ctypes.c_ulonglong, ctypes.c_int
    step = getattr(dll, "snor_blapo_step")
    step.argtypes = [U] * 10 + [I] * 4
    step.restype = None
    dev = torch.device("cuda", 0)
    # 1 param, n=1, k=1, 1 block, group 0
    w = torch.zeros(1, dtype=torch.float32, device=dev)
    p = w.data_ptr()
    Ibuf = torch.tensor([p, p, p, p, p, p], dtype=torch.int64, device=dev)
    Xbuf = torch.tensor([1, 0, 1, 1, 0, 0], dtype=torch.int32, device=dev)
    Hbuf = torch.ones(24, dtype=torch.float32, device=dev)
    z = torch.zeros(1, dtype=torch.float32, device=dev)

    def call():
        step(Ibuf.data_ptr(), Xbuf.data_ptr(), z.data_ptr(), Hbuf.data_ptr(),
             z.data_ptr(), z.data_ptr(), z.data_ptr(), z.data_ptr(),
             z.data_ptr(), z.data_ptr(), 1, 1, 1, 0)

    for _ in range(200):
        call()
    torch.cuda.synchronize(dev)
    # synced per-iteration (full 6-kernel drain + launch)
    samples = []
    for _ in range(1000):
        t0 = time.perf_counter()
        call()
        torch.cuda.synchronize(dev)
        samples.append((time.perf_counter() - t0) * 1e6)
    # batched: launch N without per-iteration sync
    t0 = time.perf_counter()
    for _ in range(1000):
        call()
    torch.cuda.synchronize(dev)
    batched_us = (time.perf_counter() - t0) * 1e6 / 1000
    print(f"[launch] synced_median_us={statistics.median(samples):.1f} "
          f"batched_per_step_us={batched_us:.1f} "
          f"(6 kernels/step, tiny work)", flush=True)


if __name__ == "__main__":
    assert torch.version.hip
    bench()
