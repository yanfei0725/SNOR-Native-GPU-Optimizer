#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""R2 — Cross-backend shared logical address model (HIP <-> CUDA).

The two native backends index the same logical blocks differently:

    HIP  : descriptor X stride 6 -> [n, dtype, k, nblocks, block_off, gid]
           owner found by prefix search over `block_off`, within-tensor
           element offset = (b - block_off[t]) * k, guard via b_load(i<n).
    CUDA : ptrs stride 9, host builds `boff[b] = j*k` (WITHIN tensor),
           `blen[b] = min(k, n - j*k)`, `gfirst[g]`, `rcount[g]`.
           owner implicit in the per-block pointer row.

Bug class this module prevents (CUDA v1, see blapo_cuda.cu header):
    using the GLOBAL block number `b*k` as the element offset -> every tensor
    after the first is addressed out of bounds.  Another: element-prefix
    totals (3.49e9) overflowing int32 -> silent skipped reduction.

`logical_blocks()` is the single source of truth. HIP and CUDA both derive
their descriptors from it; `audit()` checks the invariants on CPU so no GPU
is required.  Covered: dual/multiple blocks, tail block, offset, stride and
the protected (guard) region.
"""
from __future__ import annotations

import math
from dataclasses import dataclass
from typing import Dict, List, Sequence, Tuple

# Descriptor strides — must match the C++ #defines exactly.
HIP_I_STRIDE = 6
HIP_X_STRIDE = 6
HIP_H_STRIDE = 24
CUDA_PTRS_PER_BLOCK = 9
INT32_MAX = 2_147_483_647


@dataclass(frozen=True)
class DescriptorLayout:
    name: str
    i_stride: int
    x_stride: int
    h_stride: int
    ptrs_per_block: int

    def slot(self, t: int, k: int) -> int:
        """Flat index of pointer slot k for tensor t (HIP pointer array)."""
        return t * self.i_stride + k

    def xslot(self, t: int, k: int) -> int:
        return t * self.x_stride + k


HIP_LAYOUT = DescriptorLayout("hip", HIP_I_STRIDE, HIP_X_STRIDE,
                              HIP_H_STRIDE, HIP_I_STRIDE)
CUDA_LAYOUT = DescriptorLayout("cuda", CUDA_PTRS_PER_BLOCK, 0, 0,
                               CUDA_PTRS_PER_BLOCK)


def block_count(n: int, ndim: int, last2: Tuple[int, int] | None,
                block_min: int, ratio: float) -> int:
    """Exact mirror of BLAPO._block_count / NativeBlapoPlan._block_count."""
    if ndim >= 2 and last2 is not None:
        m, r = last2
        return max(block_min, int(math.ceil(ratio * (m * r) / max(1, m + r))))
    return max(block_min, n)


@dataclass(frozen=True)
class BlockAddr:
    b: int                  # global logical block index
    tensor_idx: int         # which parameter
    gid: int                # parameter group
    n: int                  # parameter numel
    k: int                  # block size (stride)
    block_off: int          # HIP: global block prefix of this tensor
    local: int              # block index within its tensor
    elem_off: int           # WITHIN-tensor element offset (local * k)
    length: int             # valid elements in this block (tail-safe)
    guard: int              # padded-but-invalid elements (protection region)
    dtype_code: int

    @property
    def guarded(self) -> bool:
        return self.guard > 0


def logical_blocks(entries: Sequence[dict]) -> List[BlockAddr]:
    """Build the canonical block table from plan entries.

    Each entry: {n, ndim, last2, k, gid, dtype}.  Returns blocks in global
    order with both HIP (block_off prefix) and CUDA (elem_off = boff) views
    resolved to the SAME within-tensor offset.
    """
    out: List[BlockAddr] = []
    b = 0
    block_off_prefix = 0
    for ti, e in enumerate(entries):
        n = int(e["n"])
        k = int(e["k"])
        gid = int(e["gid"])
        dtype = int(e.get("dtype", 0))
        if n <= 0 or k <= 0:
            raise ValueError(f"entry {ti}: n={n} k={k} must be > 0")
        nb = (n + k - 1) // k
        for j in range(nb):
            elem_off = j * k
            length = min(k, n - elem_off)
            out.append(BlockAddr(
                b=b, tensor_idx=ti, gid=gid, n=n, k=k,
                block_off=block_off_prefix, local=j, elem_off=elem_off,
                length=length, guard=k - length, dtype_code=dtype,
            ))
            b += 1
        block_off_prefix += nb
    return out


def hip_descriptor(blocks: Sequence[BlockAddr], count: int) -> Tuple[List[int], List[int]]:
    """Emit HIP pointer/index arrays (stride 6). Pointers are symbolic ids here."""
    I: List[int] = []
    X: List[int] = []
    seen = set()
    for e_blk in blocks:
        ti = e_blk.tensor_idx
        if ti not in seen:
            seen.add(ti)
            I.extend([ti, -(ti + 1), ti * 100, ti * 200, ti * 300, ti * 400])
            X.extend([e_blk.n, e_blk.dtype_code, e_blk.k,
                      (e_blk.n + e_blk.k - 1) // e_blk.k,
                      e_blk.block_off, e_blk.gid])
    assert len(I) == count * HIP_I_STRIDE
    assert len(X) == count * HIP_X_STRIDE
    return I, X


def cuda_descriptor(blocks: Sequence[BlockAddr]) -> Tuple[List[int], List[int], List[int], List[int]]:
    """Emit CUDA boff / blen / gfirst / rcount from the same block table."""
    boff = [blk.elem_off for blk in blocks]
    blen = [blk.length for blk in blocks]
    gids = sorted({blk.gid for blk in blocks})
    gfirst, rcount = [], []
    for g in gids:
        gl = [blk for blk in blocks if blk.gid == g]
        gfirst.append(gl[0].b)
        rcount.append(max(1, sum(blk.length for blk in gl)))
    return boff, blen, gfirst, rcount


def audit(blocks: Sequence[BlockAddr], layout: DescriptorLayout = HIP_LAYOUT) -> dict:
    """CPU-only invariant check shared by both backends. Raises on violation."""
    if not blocks:
        raise ValueError("empty block table")
    errs: List[str] = []
    for blk in blocks:
        # 1. tail block never reads/writes past parameter end
        if blk.elem_off + blk.length != min(blk.n, blk.elem_off + blk.k):
            errs.append(f"b={blk.b}: tail length inconsistent")
        if blk.length > blk.k or blk.length <= 0:
            errs.append(f"b={blk.b}: bad length {blk.length} (k={blk.k})")
        if blk.guard < 0:
            errs.append(f"b={blk.b}: negative guard")
        # 2. within-tensor offset must be local*k, NEVER global b*k
        if blk.elem_off != blk.local * blk.k:
            errs.append(f"b={blk.b}: elem_off != local*k (cross-tensor leak)")
        # 3. int32 safety: per-tensor numel & prefix offsets, not global elements
        if blk.elem_off + blk.k > INT32_MAX or blk.n > INT32_MAX:
            errs.append(f"b={blk.b}: int32 overflow in per-tensor address")
        if blk.block_off > INT32_MAX:
            errs.append(f"b={blk.b}: block_off int32 overflow")
    # 4+5. no gap / no duplicate / full coverage — INTERVAL based, O(blocks).
    # The old per-element set made audit() O(n): a 220M-param tensor would
    # allocate a 220M-entry set just to validate the layout. Never do that.
    by_tensor: Dict[int, List[BlockAddr]] = {}
    for blk in blocks:
        by_tensor.setdefault(blk.tensor_idx, []).append(blk)
    for ti, blks in by_tensor.items():
        n = blks[0].n
        intervals = sorted((b.elem_off, b.elem_off + b.length) for b in blks)
        cursor = 0
        for lo, hi in intervals:
            if lo != cursor:
                errs.append(f"tensor {ti}: gap/overlap at element {cursor} "
                            f"(next block starts {lo})")
                break
            cursor = hi
        else:
            if cursor != n:
                errs.append(f"tensor {ti}: coverage {cursor}/{n}")
    # 6. block indices contiguous
    if [blk.b for blk in blocks] != list(range(len(blocks))):
        errs.append("block indices not contiguous")
    if errs:
        raise AssertionError("address audit FAILED:\n  " + "\n  ".join(errs))
    return dict(blocks=len(blocks), tensors=len(by_tensor),
                layout=layout.name, tail_blocks=sum(1 for b in blocks if b.guarded),
                max_guard=max((b.guard for b in blocks), default=0),
                status="OK")


def assert_backends_agree(blocks: Sequence[BlockAddr]) -> dict:
    """HIP block_off prefix search and CUDA boff array must resolve identically."""
    I, X = hip_descriptor(blocks, len({b.tensor_idx for b in blocks}))
    boff, blen, gfirst, rcount = cuda_descriptor(blocks)
    for blk in blocks:
        t = blk.tensor_idx
        # HIP owner: block_off[t] <= b < block_off[t] + nblocks[t]
        nb = X[HIP_LAYOUT.xslot(t, 3)]
        prefix = X[HIP_LAYOUT.xslot(t, 4)]
        if not (prefix <= blk.b < prefix + nb):
            raise AssertionError(f"HIP owner mismatch for b={blk.b}")
        hip_elem = (blk.b - prefix) * X[HIP_LAYOUT.xslot(t, 2)]
        if hip_elem != boff[blk.b]:
            raise AssertionError(
                f"backend disagreement b={blk.b}: HIP elem={hip_elem} CUDA boff={boff[blk.b]}")
        if blen[blk.b] != blk.length:
            raise AssertionError(f"blen mismatch b={blk.b}")
    return dict(status="OK", checked_blocks=len(blocks),
                hip_stride=(HIP_I_STRIDE, HIP_X_STRIDE),
                cuda_ptrs_per_block=CUDA_PTRS_PER_BLOCK)
