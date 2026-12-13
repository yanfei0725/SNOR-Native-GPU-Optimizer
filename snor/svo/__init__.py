#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X: state-viability-driven optimizer core (Python reference).

This package is the *reference* implementation of the SVO-X mathematical core
described in the SNOR-X engineering spec.  It is not a second optimizer: it
wraps the state BLAPO already keeps and gives the four feasibility/transition
stages a single typed surface.

Layout
------
    state.py        SVOState — view over BLAPO block state
    feasibility.py  finite / descent / trust / invariant gates
    transition.py   block-local commit / abort
    policy.py       per-workload execution policy (rollback switches)
    invariants.py   executable mirror of the Lean theorems
    core.py         the three spec entry points

The GPU hot path must NOT call these Python functions per block.  They exist to
define and test the contract; the HIP/CUDA kernels implement the same scalar
arithmetic.  See docs/SVO_X.md for the mapping.
"""
from __future__ import annotations

from .state import SVOState
from .feasibility import (
    BlockFeasibility, check_finite, check_descent, check_trust,
    check_invariant, cx_gain_bounded, evaluate_blocks,
)
from .transition import (
    BlockLedger, BlockTransition, select_committable, apply_transition,
    commit_blocks, abort_all,
)
from .policy import ExecutionPolicy, resolve_policy
from .core import (
    SVOConfig, CandidateUpdate,
    make_candidate_update, check_block_feasibility, commit_block,
)

__all__ = [
    "SVOState", "SVOConfig", "CandidateUpdate",
    "BlockFeasibility", "check_finite", "check_descent", "check_trust",
    "check_invariant", "cx_gain_bounded", "evaluate_blocks",
    "BlockLedger", "BlockTransition", "select_committable", "apply_transition",
    "commit_blocks", "abort_all",
    "ExecutionPolicy", "resolve_policy",
    "make_candidate_update", "check_block_feasibility", "commit_block",
]
