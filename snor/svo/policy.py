#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X policy — which execution path a workload uses, decided up front.

The spec is explicit: no per-step online tuning, no silent fallback.  A policy
is resolved once (from config + env) and then read by the step.  Every switch
here is also a rollback switch:

    backend      "native" | "reference"   (SNOR_R4_NATIVE=0 -> reference)
    transaction  "block" | "strict"       (SNOR_SVO_TXN=strict -> global gate)
    cx           on/off via lambda_max     (cx_lambda_max=0 -> plain BLAPO)
    svo          on/off                   (SNOR_SVO=0 -> legacy inline path)

``svo_enabled=False`` must restore the exact pre-SVO code path, not a
reimplementation of it.
"""
from __future__ import annotations

import os
from dataclasses import dataclass


def _flag(name: str, default: bool) -> bool:
    raw = os.environ.get(name)
    if raw is None:
        return default
    return raw.strip().lower() not in {"0", "false", "no", "off", ""}


@dataclass(frozen=True)
class ExecutionPolicy:
    backend: str = "native"
    transaction: str = "block"
    cx_enabled: bool = True
    svo_enabled: bool = True
    scan_mode: str = "A_native"

    @property
    def strict_global(self) -> bool:
        return self.transaction == "strict"

    @property
    def use_native(self) -> bool:
        return self.backend == "native"

    def report(self) -> dict:
        return dict(backend=self.backend, transaction=self.transaction,
                    cx_enabled=self.cx_enabled, svo_enabled=self.svo_enabled,
                    scan_mode=self.scan_mode)


def resolve_policy(cx_lambda_max: float = 0.0, native_plan: bool = True,
                   svo_enabled: bool = True) -> ExecutionPolicy:
    """Resolve the policy from constructor args + environment switches."""
    backend = "native" if (native_plan and _flag("SNOR_R4_NATIVE", True)) \
        else "reference"
    txn = "strict" if os.environ.get("SNOR_SVO_TXN", "block").strip().lower() \
        in {"strict", "global", "all"} else "block"
    scan = os.environ.get("SNOR_TXN_SCAN", "A_native").strip()
    return ExecutionPolicy(
        backend=backend,
        transaction=txn,
        cx_enabled=bool(cx_lambda_max > 0.0),
        svo_enabled=bool(svo_enabled and _flag("SNOR_SVO", True)),
        scan_mode=scan,
    )
