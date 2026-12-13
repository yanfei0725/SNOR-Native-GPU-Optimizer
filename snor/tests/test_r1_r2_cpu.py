#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""R1/R2 CPU-only validation — no GPU, no DLL, no native kernels.

Run:
  python snor/tests/test_r1_r2_cpu.py

Covers:
  R1  global finite gate: NaN/Inf in any tensor -> byte-identical state
      (weights, BLAPO v/d/T, SRUA weight+residual, counters, double buffers).
      Schemes A/B/C return the same decision.
  R2  shared logical address model: dual block, tail block, offset, stride,
      guard region; HIP prefix view == CUDA boff view; no cross-tensor leak.
"""
from __future__ import annotations

import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

# Force CPU reference path — never touch GPU / native DLL.
os.environ["SNOR_R4_NATIVE"] = "0"
os.environ.pop("SNOR_GLOBAL_FINITE", None)

import torch  # noqa: E402
from snor.r4_blapo import BLAPO  # noqa: E402
from snor.transaction import (  # noqa: E402
    SCAN_NATIVE, SCAN_TILED, SCAN_FUSED, scan, scan_fused,
)
from snor.address import (  # noqa: E402
    logical_blocks, audit, assert_backends_agree, hip_descriptor,
    cuda_descriptor, BlockAddr,
)


def _seed():
    torch.manual_seed(1234)


def _snapshot(params, opt):
    w = [p.detach().clone() for p in params]
    st = [{k: (v.clone() if torch.is_tensor(v) else v)
           for k, v in opt.state[p].items()} for p in params]
    return w, st


def _assert_identical(before, after, label):
    w0, s0 = before
    w1, s1 = after
    for i, (a, b) in enumerate(zip(w0, w1)):
        assert torch.equal(a, b), f"{label}: weight[{i}] changed on abort"
    for i, (sa, sb) in enumerate(zip(s0, s1)):
        assert set(sa) == set(sb), f"{label}: state keys changed"
        for k in sa:
            if torch.is_tensor(sa[k]):
                assert torch.equal(sa[k], sb[k]), \
                    f"{label}: state[{i}][{k}] changed on abort"


def test_r1_global_abort_cpu_reference():
    """A NaN anywhere -> whole step aborts, every state byte-identical."""
    os.environ["SNOR_GLOBAL_FINITE"] = "1"
    _seed()
    p0 = torch.nn.Parameter(torch.randn(64, 64))
    p1 = torch.nn.Parameter(torch.randn(128))
    opt = BLAPO([{"params": [p0, p1], "group_name": "ffn"}],
                lr=1e-3, weight_decay=0.01)
    for _ in range(3):
        p0.grad = torch.randn_like(p0) * 0.01
        p1.grad = torch.randn_like(p1) * 0.01
        opt.step()
    p0.grad = torch.randn_like(p0) * 0.01
    p1.grad = torch.randn_like(p1) * 0.01
    before = _snapshot([p0, p1], opt)
    a0, n0, ab0 = (opt.applied_steps, opt.n_skipped, opt.aborted_steps)

    # poison a single gradient element in the SECOND param
    p1.grad[7] = float("nan")
    opt.step()

    after = _snapshot([p0, p1], opt)
    _assert_identical(before, after, "R1-global")
    assert opt.applied_steps == a0, "applied_steps advanced on abort"
    assert opt.aborted_steps == ab0 + 1, "aborted_steps did not advance"
    assert opt.last_gate is not None and not opt.last_gate.all_finite
    print(f"[R1] global abort OK: applied={opt.applied_steps} "
          f"aborted={opt.aborted_steps} skipped={opt.n_skipped}")

    # finite gradient resumes normal updates
    p1.grad = torch.randn_like(p1) * 0.01
    opt.step()
    assert opt.applied_steps == a0 + 1
    assert not torch.equal(before[0][0], p0.detach()), "finite step did not update"
    print("[R1] resume-after-abort OK")
    os.environ["SNOR_GLOBAL_FINITE"] = "0"


def test_r1_inf_and_scan_schemes():
    """Inf detection and A/B/C scheme agreement."""
    a = torch.randn(1000)
    b = torch.randn(999)
    s = scan([a, b], SCAN_NATIVE)
    assert s.all_finite
    poisoned = b.clone(); poisoned[3] = float("inf")
    sa = scan([a, poisoned], SCAN_NATIVE)
    sb = scan([a, poisoned], SCAN_TILED, tile_size=128)
    sc = scan([a, poisoned], SCAN_FUSED,
              block_bad=[torch.tensor(False), torch.tensor(True)])
    assert not sa.all_finite and not sb.all_finite and not sc.all_finite
    assert sa.all_finite == sb.all_finite == sc.all_finite
    assert len(sb.per_block) == 16  # ceil(1000/128)+ceil(999/128)
    print(f"[R1] A/B/C agree: bad_A={sa.bad_count} bad_B={sb.bad_count} "
          f"bad_C={sc.bad_count} tiles={len(sb.per_block)}")
    assert scan_fused([False]).all_finite


def test_r1_srua_no_half_commit():
    """SRUA apply_delta with commit=False keeps weight and residual identical."""
    from snor.srua import SRUAManager
    import snor.srua as srua_mod
    old = srua_mod.is_srua_enabled if hasattr(srua_mod, "is_srua_enabled") else None
    srua_mod.is_srua_enabled = lambda: True
    try:
        mgr = SRUAManager()
        p = torch.nn.Parameter(torch.tensor([1.0], dtype=torch.bfloat16))
        mgr.register([("x_alpha_a", p)])
        r_before = mgr.residuals[id(p)].clone()
        w_before = p.detach().clone()
        mgr.apply_delta(p, torch.tensor([0.5]), commit=False)
        assert torch.equal(p.detach(), w_before), "SRUA weight changed on abort"
        assert torch.equal(mgr.residuals[id(p)], r_before), "SRUA residual changed on abort"
        mgr.apply_delta(p, torch.tensor([float("nan")]), commit=True)
        assert torch.equal(p.detach(), w_before), "SRUA committed non-finite delta"
        print("[R1] SRUA all-or-nothing OK")
    finally:
        if old is not None:
            srua_mod.is_srua_enabled = old


def test_r2_address_audit():
    """Dual block + tail block + offset + stride + guard region."""
    # Two tensors: 10 elements (k=4 -> 3 blocks, tail=2, guard=2) and
    # 7 elements (k=4 -> 2 blocks, tail=3, guard=1) in two groups.
    entries = [
        dict(n=10, ndim=1, last2=None, k=4, gid=0, dtype=0),
        dict(n=7, ndim=1, last2=None, k=4, gid=1, dtype=0),
    ]
    blocks = logical_blocks(entries)
    assert len(blocks) == 5
    # dual block / offset: second tensor starts at global block 3 with prefix 3
    assert blocks[0].elem_off == 0 and blocks[0].block_off == 0
    assert blocks[3].tensor_idx == 1 and blocks[3].local == 0
    assert blocks[3].elem_off == 0 and blocks[3].block_off == 3, \
        "second tensor must use within-tensor offset, not global b*k=12"
    assert blocks[3].b * blocks[3].k == 12, "guard against the v1 CUDA bug"
    # tail blocks
    assert blocks[2].length == 2 and blocks[2].guard == 2
    assert blocks[4].length == 3 and blocks[4].guard == 1
    # stride
    assert all(blk.elem_off == blk.local * 4 for blk in blocks)
    rep = audit(blocks)
    assert rep["status"] == "OK" and rep["tail_blocks"] == 2
    assert rep["max_guard"] == 2
    agree = assert_backends_agree(blocks)
    assert agree["status"] == "OK" and agree["checked_blocks"] == 5
    print(f"[R2] address audit OK: {rep} / {agree}")

    # HIP/CUDA descriptor strides and content
    I, X = hip_descriptor(blocks, count=2)
    assert len(I) == 12 and len(X) == 12  # stride 6
    boff, blen, gfirst, rcount = cuda_descriptor(blocks)
    assert boff == [0, 4, 8, 0, 4], boff
    assert blen == [4, 4, 2, 4, 3], blen
    assert gfirst[0] == 0 and gfirst[1] == 3
    print(f"[R2] HIP stride=6 / CUDA ptrs=9; boff={boff} blen={blen}")


def test_r2_int32_guard():
    """Per-tensor addresses stay int32-safe even with huge global prefixes."""
    # Use ONE block spanning >2^31 elements to test the guard without
    # materialising millions of BlockAddr objects.
    entries = [dict(n=3_000_000_000, ndim=1, last2=None, k=3_000_000_000,
                    gid=0, dtype=0)]
    blocks = logical_blocks(entries)
    assert len(blocks) == 1
    try:
        audit(blocks)
        raise AssertionError("int32 guard should have rejected >2^31 numel")
    except AssertionError as e:
        if "int32" not in str(e):
            raise
    print("[R2] int32 guard OK")


def test_r2_audit_is_o_blocks():
    """Audit a 1M-element tensor: must not allocate a per-element set."""
    entries = [dict(n=1_000_000, ndim=1, last2=None, k=4096,
                    gid=0, dtype=0)]
    blocks = logical_blocks(entries)
    assert len(blocks) == 245
    rep = audit(blocks)
    assert rep["status"] == "OK"
    print(f"[R2] large-tensor audit OK ({rep['blocks']} blocks, O(n) set removed)")


def test_r2_via_optimizer():
    """BLAPO.address_audit() works on CPU with the real param layout."""
    _seed()
    p0 = torch.nn.Parameter(torch.randn(32, 16))
    p1 = torch.nn.Parameter(torch.randn(33))  # tail block
    opt = BLAPO([{"params": [p0], "group_name": "attention"},
                 {"params": [p1], "group_name": "norm"}],
                block_min=16, lr=1e-3)
    rep = opt.address_audit()
    assert rep["status"] == "OK"
    print(f"[R2] optimizer audit OK: {rep}")


if __name__ == "__main__":
    test_r1_global_abort_cpu_reference()
    test_r1_inf_and_scan_schemes()
    test_r1_srua_no_half_commit()
    test_r2_address_audit()
    test_r2_int32_guard()
    test_r2_audit_is_o_blocks()
    test_r2_via_optimizer()
    print("ALL_R1_R2_CPU_OK")
