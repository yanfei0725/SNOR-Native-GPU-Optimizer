"""Level 1: SNORAdafactor drops into a plain PyTorch model (no nextgen).

Run:  python -m pytest snor/tests/test_level1_dropin.py -v
Or:   python snor/tests/test_level1_dropin.py
"""
import sys
from pathlib import Path

import torch

ROOT = Path(__file__).resolve().parents[2]   # .../pyragate
sys.path.insert(0, str(ROOT))

from snor import SNORAdafactor  # noqa: E402


def run_steps(cls, p0, grads, dtype, steps=6, **kwargs):
    torch.manual_seed(1234)
    p = p0.detach().clone().to(device="cuda", dtype=dtype)
    opt = cls([p], lr=2e-4, beta2_decay=-0.8, eps=(None, 1e-3),
              weight_decay=0.01, d=1.0, foreach=True, **kwargs)
    out = []
    for g in grads:
        p.grad = g.to(device=p.device, dtype=dtype).clone()
        opt.step()
    torch.cuda.synchronize()
    return p.detach().float().cpu()


def check(dtype, shape, steps=6):
    torch.manual_seed(20261212)
    p0 = torch.randn(shape) * 0.3
    grads = [torch.randn(shape) * 0.05 for _ in range(steps)]
    ref = run_steps(torch.optim.Adafactor, p0, grads, dtype, steps)
    got = run_steps(SNORAdafactor, p0, grads, dtype, steps, native=False)
    diff = (got - ref).abs()
    rel = diff.max().item() / max(ref.abs().max().item(), 1e-6)
    finite = bool(torch.isfinite(got).all().item())
    print(f"[L1] dtype={dtype} shape={shape} max_abs={diff.max().item():.3e} "
          f"rel={rel:.3e} finite={finite}", flush=True)
    assert finite and rel < 3e-3, f"L1 parity failed rel={rel}"


def test_native_off_parity():
    """native=False must be a pure-PyTorch Adafactor (portability fallback)."""
    assert torch.version.hip or torch.cuda.is_available()
    if not torch.version.hip:
        print("[L1] no HIP torch, native=False still works on CUDA", flush=True)
    check(torch.float32, (7, 11))
    check(torch.bfloat16, (7, 11))
    check(torch.float32, (23,))


if __name__ == "__main__":
    test_native_off_parity()
    print("[L1] ALL_LEVEL1_OK")
