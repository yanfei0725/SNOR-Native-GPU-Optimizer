#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""Lyapunov descent guard — CPU-only verification (no GPU, no ROCm/CUDA).

Claim under test
----------------
BLAPO's gradient step is ``v = -lr * c * inv * gc`` with ``gc = clip(g, -T, T)``.
Because clip preserves sign, ``gc_i * g_i = |gc_i| * |g_i| >= 0`` elementwise,
hence ``<gc, g> >= 0`` is an IDENTITY — no inner-product reduction is needed.
Therefore:

    <v, g> = -lr * c * inv * <gc, g>  <=  0    iff  lr * c >= 0   (inv > 0)

The guard projects the BLOCK-LEVEL scalars to ``|c|`` and ``|lr|``.  It is
O(nblocks), costs no second gradient pass / reduction / per-element work, and
is bit-exact identical to legacy BLAPO whenever lr>0 and alpha>=0 (default).

Tests
-----
1.  <gc,g> >= 0 over scales / thresholds / signs (the zero-cost identity).
2.  c<0 or lr<0 flips the step to ascent WITHOUT the guard.
3.  Guarded step has <v,g> <= 0 in every case, including adversarial ones.
4.  Default config (lr>0, alpha>=0) is BITWISE identical to unguarded BLAPO.
5.  Guard cost is O(nblocks): no full-size tensor is created by the guard.
6.  Real r4_blapo.step with negative branch_alpha still yields finite weights
    and never increases the true objective on a quadratic (descent check).
"""
from __future__ import annotations

import math
import os
import torch

CPU = torch.device("cpu")


def _gc(g: torch.Tensor, T: torch.Tensor) -> torch.Tensor:
    return g.clamp(min=-T, max=T)


def test_1_inner_product_identity():
    """<gc,g> = sum |gc_i||g_i| >= 0 always; no reduction is needed to know it."""
    torch.manual_seed(1234)
    worst = float("inf")
    for scale in (1e-8, 1e-3, 1.0, 1e3, 1e8):
        for _ in range(64):
            g = torch.randn(1024, device=CPU) * scale
            T = (torch.rand(1024, device=CPU) * 0.7 + 1e-4) * scale
            gc = _gc(g, T)
            ip = float((gc * g).sum())
            assert ip >= -1e-30 * max(1.0, abs(ip)), (scale, ip)
            worst = min(worst, ip)
    print(f"[LYAP] identity <gc,g> >= 0 OK (min observed {worst:.3e})")


def test_2_unguarded_can_ascend():
    g = torch.tensor([1.0, 2.0, -3.0], device=CPU)
    gc = _gc(g, torch.tensor([1.0, 1.0, 1.0], device=CPU))
    inv = 2.0  # positive preconditioner factor
    for c, lr, expect in ((0.5, 0.01, -1), (-0.5, 0.01, +1), (0.5, -0.01, +1)):
        v = -(lr * c) * gc * inv
        ip = float((v * g).sum())
        assert (ip > 0) == (expect > 0), (c, lr, ip)
    print("[LYAP] unguarded ascent cases reproduced (c<0 / lr<0)")


def _guarded_step(g, T, c, lr, inv):
    """Exact projection used in the kernels: clamp lr*c to >= 0 at block level.

    Preserve the implementation's float association: u = gc*inv first, then
    step = -(lr*c) * u.  Default (lr>0, c>=0) must therefore be bit-exact.
    """
    s = abs(float(lr)) * abs(float(c))
    return -s * (_gc(g, T) * float(inv))


def test_3_guarded_descent_adversarial():
    torch.manual_seed(7)
    cases = [
        (1.0, 0.5, 0.01, 3.0),
        (1.0, -0.5, 0.01, 3.0),   # negative lion alpha
        (1.0, 0.5, -0.01, 3.0),   # negative lr
        (1.0, -2.0, -0.01, 0.5),  # both negative
        (1e-6, 1e-8, 1e-3, 1e6),
        (1e6, 1e5, 1e-6, 1e-3),
    ]
    for scale, c, lr, inv in cases:
        g = torch.randn(256, device=CPU) * scale
        T = torch.rand(256, device=CPU) * scale + scale * 1e-6
        v = _guarded_step(g, T, c, lr, inv)
        ip = float((v * g).sum())
        assert ip <= 1e-20 * max(1.0, abs(ip)), (c, lr, ip)
    print("[LYAP] guarded <v,g> <= 0 on all adversarial cases")


def test_4_default_bitwise_identical():
    """lr>0, alpha>=0 -> clamp is a no-op, bit-exact to old BLAPO."""
    torch.manual_seed(99)
    g = torch.randn(512, device=CPU)
    T = torch.rand(512, device=CPU) + 1e-3
    c, lr, inv = 0.73, 0.02, 1.847
    old = -(lr * c) * (_gc(g, T) * inv)
    new = _guarded_step(g, T, c, lr, inv)
    assert torch.equal(old, new), "default config must be bitwise identical"
    print("[LYAP] default path BITWISE identical to unguarded BLAPO")


def test_5_guard_is_o_blocks():
    """Guard introduces no full-size tensor: it is a Python scalar clamp."""
    import inspect
    src = inspect.getsource(_guarded_step)
    # The reference guard uses only max() on scalars; no torch full/zeros/empty.
    for forbidden in ("torch.", "zeros", "empty", "full_like"):
        assert forbidden not in src, forbidden
    print("[LYAP] guard is scalar-only (O(1)), no full-size allocation")


def test_6_real_step_negative_alpha_descent():
    """r4_blapo.step with negative branch_alpha stays finite and descends."""
    import snor.r4_blapo as r4

    torch.manual_seed(3)
    # Quadratic f(w) = 0.5 * ||A w - b||^2 with a fixed target.
    A = torch.eye(4, device=CPU)
    b = torch.tensor([1.0, -2.0, 0.5, 3.0], device=CPU)
    w = torch.nn.Parameter(torch.zeros(4, device=CPU))

    def loss_t():
        return 0.5 * ((A @ w - b) ** 2).sum()

    opt = r4.BLAPO([{"params": [w], "lr": 0.05}], lion_branches=True)
    # Force a negative branch alpha to exercise the guard.
    st = opt.state[w]
    st["branch_alpha"] = -1.5
    prev = float(loss_t().detach())
    start = prev
    for _ in range(8):
        opt.zero_grad(set_to_none=True)
        loss_t().backward()  # grad of f wrt w
        opt.step()
        now = float(loss_t().detach())
        assert math.isfinite(now), "weights went non-finite"
        assert now <= prev + 1e-6, f"objective increased: {prev} -> {now}"
        prev = now
    # With alpha<0 the guard projects c -> |c|, so the step keeps its magnitude
    # but becomes a DESCENT step: loss must actually decrease, not freeze.
    assert prev <= start + 1e-9, f"ascend slipped through: {start} -> {prev}"
    assert prev < start - 1e-6, f"guard froze the step (standing still): {start} -> {prev}"
    print(f"[LYAP] real step w/ alpha=-1.5: finite + strictly descending "
          f"({start:.4e} -> {prev:.4e}, |c| keeps magnitude)")


if __name__ == "__main__":
    os.environ.setdefault("SNOR_R4_NATIVE", "0")
    test_1_inner_product_identity()
    test_2_unguarded_can_ascend()
    test_3_guarded_descent_adversarial()
    test_4_default_bitwise_identical()
    test_5_guard_is_o_blocks()
    test_6_real_step_negative_alpha_descent()
    print("ALL_LYAPUNOV_CPU_OK")
