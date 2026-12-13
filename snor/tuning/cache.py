#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SVO-X tuning — fingerprint-keyed config cache.

Keyed on WorkloadFingerprint.digest(), never on the bare GPU name.  A hit
returns the last *validated* config for that exact (arch, toolkit, compiler,
dtype, size distribution, block layout, ABI) tuple.
"""
from __future__ import annotations

import json
import os
from typing import Optional

from .candidates import KernelConfig
from .workload import WorkloadFingerprint


class ConfigCache:
    def __init__(self, path: Optional[str] = None):
        self.path = path or os.path.join(
            os.path.expanduser("~"), ".snor", "tuning_cache.json")
        self._data: dict = {}
        self._load()

    def _load(self) -> None:
        if os.path.isfile(self.path):
            try:
                with open(self.path, "r", encoding="utf-8") as f:
                    self._data = json.load(f)
            except Exception:
                self._data = {}

    def _save(self) -> None:
        d = os.path.dirname(self.path)
        if d:
            os.makedirs(d, exist_ok=True)
        tmp = self.path + ".tmp"
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(self._data, f, indent=2, sort_keys=True)
        os.replace(tmp, self.path)

    def get(self, fp: WorkloadFingerprint) -> Optional[KernelConfig]:
        rec = self._data.get(fp.digest())
        if not rec:
            return None
        return KernelConfig(**rec["config"])

    def put(self, fp: WorkloadFingerprint, cfg: KernelConfig,
            step_ms: float) -> None:
        self._data[fp.digest()] = dict(
            config=cfg.as_dict(), step_ms=float(step_ms),
            fingerprint=fp.as_dict())
        self._save()

    def invalidate(self, fp: WorkloadFingerprint) -> None:
        self._data.pop(fp.digest(), None)
        self._save()

    def clear(self) -> None:
        self._data = {}
        self._save()
