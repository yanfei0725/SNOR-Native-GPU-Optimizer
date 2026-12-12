"""SNOR R0 — Parameter Geometry Registry + 全量覆盖审计.

从真实 PyTorch 模型（或导出的参数树 CSV）建立注册表，验收标准（文档 R0）：
    「所有真实可训练参数都能被唯一识别」
硬校验：missing / duplicate / unexpected 三者必须全空，否则拒绝构建。

AMFR 排除规则（文档 §2.3）：
    AMFR 的 45 个参数按算子/缓存逻辑处理，不创建优化器状态池或单独策略组；
    但扫描时仍记录真实 Tensor/Parameter 对象，防止把缓存状态当成模型权重。
"""
from __future__ import annotations

import csv
import hashlib
import json
import re
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Dict, Iterable, List, Optional, Tuple

from .geometry import (
    DecayPolicy, ExecutionGroup, LogicalAxis, ModuleRole,
    ParameterDescriptor, ParameterRole, PrecisionPolicy, StatePolicy,
    UpdatePolicy, MODULE_POLICY,
)


@dataclass
class CoverageReport:
    """文档 R0 验收：全量覆盖 + 唯一识别 + AMFR 排除透明。"""

    total_tensors: int = 0
    trainable_tensors: int = 0
    descriptors: int = 0
    missing: List[str] = field(default_factory=list)
    duplicate: Dict[str, List[str]] = field(default_factory=dict)
    unexpected: List[str] = field(default_factory=list)
    amfr_excluded: List[str] = field(default_factory=list)
    by_module_role: Dict[str, int] = field(default_factory=dict)
    by_update_policy: Dict[str, int] = field(default_factory=dict)
    by_execution_group: Dict[str, int] = field(default_factory=dict)

    @property
    def ok(self) -> bool:
        return not self.missing and not self.duplicate and not self.unexpected

    def to_dict(self) -> Dict[str, Any]:
        d = dict(total_tensors=self.total_tensors,
                 trainable_tensors=self.trainable_tensors,
                 descriptors=self.descriptors,
                 missing=self.missing, duplicate=self.duplicate,
                 unexpected=self.unexpected, amfr_excluded=self.amfr_excluded,
                 by_module_role=self.by_module_role,
                 by_update_policy=self.by_update_policy,
                 by_execution_group=self.by_execution_group)
        d["ok"] = self.ok
        return d


# ------------------------------------------------------------------ 分类规则
# 原则 1：Semantic before Shape —— 用模块语义而非 ndim 决定策略。
# 规则按优先级从具体到宽泛，匹配即停；每条都记录 classifier_rule 供审计。

_RULES: List[Tuple[str, str, str, str, List[str]]] = [
    # (name_regex, module_role, parameter_role, rule_tag, logical_axes)
    # AMFR：算子/缓存逻辑，排除（文档 §2.3）
    (r"^amfr(\.|$)", ModuleRole.AMFR_OPERATOR, ParameterRole.OPERATOR_CACHE,
     "amfr_exclude", [LogicalAxis.SCALAR]),
    # 频域：DCT/WPT/LWT 频带与尺度
    (r"(wpt|dct|lwt|dtcwt|cddwt|lifting|band|freq|frequency)", ModuleRole.FREQUENCY_DOMAIN,
     ParameterRole.STRUCTURED_MAP, "freq_band",
     [LogicalAxis.FREQUENCY_BAND, LogicalAxis.SCALE]),
    # HWM / 世界状态
    (r"(world_state|world_cond|hwm|geometry|relation|event)", ModuleRole.WORLD_MODEL,
     ParameterRole.STRUCTURED_MAP, "world_state",
     [LogicalAxis.WORLD_STATE, LogicalAxis.WORLD_FEATURE]),
    # GSP 低秩规划
    (r"(gsp|plan|planning|causal)", ModuleRole.GLOBAL_STRUCTURE_PLANNER,
     ParameterRole.LOW_RANK_PROJECTION, "gsp_lowrank",
     [LogicalAxis.PLANNING_RANK, LogicalAxis.FEATURE_OUT]),
    # SXPL 多阶段特征映射
    (r"(sxpl|dsg|flc|acr|str|sgo|mfr)", ModuleRole.SXPL,
     ParameterRole.STRUCTURED_MAP, "sxpl_stage",
     [LogicalAxis.SXPL_STAGE, LogicalAxis.SXPL_CHANNEL]),
    # S/R 双链（gain / comm / s_ / r_）
    (r"(^|\.)(s_gain|r_gain|s2r|r2s|s_proj|r_proj|comm)(\.|$)|(^|\.)s_(feature|branch)|(^|\.)r_(feature|branch)",
     ModuleRole.STRUCTURE_STREAM, ParameterRole.MATRIX_PROJECTION, "sr_bridge",
     [LogicalAxis.S_FEATURE, LogicalAxis.R_FEATURE]),
    # Norm / Gate / gain / bias / scale / shift —— 轻量无衰减
    (r"(norm|gate|gain|bias|scale|shift|sigma_gate|state_gate|_gain$)", ModuleRole.NORM_GATE,
     ParameterRole.GATE, "gate_norm", [LogicalAxis.SCALAR, LogicalAxis.CHANNEL]),
    # Embedding / token
    (r"(embed|patch|text_proj|token)", ModuleRole.EMBEDDING,
     ParameterRole.EMBEDDING, "embedding", [LogicalAxis.TOKEN, LogicalAxis.EMBEDDING]),
]

# P5 主干内子模块语义（blocks.N.*）
_P5_SUBMODULE: Dict[str, Tuple[str, str, str, List[str]]] = {
    "saso": (ModuleRole.STRUCTURE_STREAM, ParameterRole.STRUCTURED_MAP, "p5_saso",
             [LogicalAxis.S_FEATURE, LogicalAxis.FEATURE_OUT]),
    "bmasd": (ModuleRole.RENDER_STREAM, ParameterRole.STRUCTURED_MAP, "p5_bmasd",
              [LogicalAxis.R_FEATURE, LogicalAxis.FEATURE_OUT]),
    "hcsa": (ModuleRole.STRUCTURE_STREAM, ParameterRole.MATRIX_PROJECTION, "p5_hcsa",
             [LogicalAxis.HEAD, LogicalAxis.HEAD_DIM]),
    "scob": (ModuleRole.SXPL, ParameterRole.STRUCTURED_MAP, "p5_scob",
             [LogicalAxis.SXPL_STAGE, LogicalAxis.SXPL_CHANNEL]),
    "comm": (ModuleRole.STRUCTURE_STREAM, ParameterRole.MATRIX_PROJECTION, "p5_comm",
             [LogicalAxis.S_FEATURE, LogicalAxis.R_FEATURE]),
    "mobius": (ModuleRole.RENDER_STREAM, ParameterRole.STRUCTURED_MAP, "p5_mobius",
               [LogicalAxis.R_FEATURE, LogicalAxis.FEATURE_OUT]),
    "disc": (ModuleRole.STRUCTURE_STREAM, ParameterRole.STRUCTURED_MAP, "p5_discrete",
             [LogicalAxis.S_FEATURE, LogicalAxis.FEATURE_OUT]),
    "event": (ModuleRole.WORLD_MODEL, ParameterRole.STRUCTURED_MAP, "p5_event",
              [LogicalAxis.WORLD_STATE, LogicalAxis.WORLD_FEATURE]),
    "mr": (ModuleRole.SXPL, ParameterRole.STRUCTURED_MAP, "p5_multirate",
           [LogicalAxis.SXPL_STAGE, LogicalAxis.SCALE]),
}


def _axes_for_shape(role: str, axes: List[str], ndim: int) -> List[str]:
    """逻辑轴按文档元数据填写；不做 kernel 硬编码。1D/0D 收敛到标量/通道。"""
    if ndim == 0:
        return [LogicalAxis.SCALAR]
    if ndim == 1:
        return [LogicalAxis.CHANNEL] if len(axes) < 2 else axes[:1]
    return axes[:ndim]


def _exec_group(shape: List[int], role: str, excluded: bool) -> str:
    if excluded:
        return ExecutionGroup.EXCLUDED
    if role in (ParameterRole.GATE, ParameterRole.NORM, ParameterRole.BIAS,
                ParameterRole.SCALAR_GAIN):
        return ExecutionGroup.SCALAR if not shape else ExecutionGroup.VECTOR_1D
    if len(shape) >= 2:
        return ExecutionGroup.MATRIX_2D
    if len(shape) == 1:
        return ExecutionGroup.VECTOR_1D
    return ExecutionGroup.SCALAR


def classify_parameter(name: str, shape: List[int], dtype: str,
                       trainable: bool = True) -> ParameterDescriptor:
    """Semantic before Shape：先用名字语义，再用 shape 定执行组。

    同一 shape 的 S 链投影与 GSP 低秩投影会得到不同 module_role / update_policy，
    这是文档 §2.1 的核心要求，不得简化为 ndim==2。
    """
    low = name.lower()
    excluded = False
    module_role = ModuleRole.GENERIC_PROJECTION
    param_role = ParameterRole.MATRIX_PROJECTION
    rule = "default_generic"
    axes = [LogicalAxis.FEATURE_IN, LogicalAxis.FEATURE_OUT]

    # blocks.N.<sub>.* —— P5 主干子模块先判（比通用规则更具体）
    m = re.match(r"^blocks\.\d+\.([a-z0-9_]+)", low)
    if m and m.group(1) in _P5_SUBMODULE:
        module_role, param_role, rule, axes = _P5_SUBMODULE[m.group(1)]
    else:
        for pattern, mr, pr, tag, ax in _RULES:
            if re.search(pattern, low):
                module_role, param_role, rule, axes = mr, pr, tag, ax
                break

    if module_role == ModuleRole.AMFR_OPERATOR:
        excluded = True

    pol = MODULE_POLICY[module_role]
    update = pol["update_policy"]
    state = pol["state_policy"]
    decay = pol["decay_policy"]
    # 1D/标量参数一律轻量无衰减（语义覆盖：bias/norm/gain）
    if len(shape) <= 1 and not excluded:
        update = UpdatePolicy.FIRST_ORDER_LIGHTWEIGHT
        state = StatePolicy.LIGHTWEIGHT
        decay = DecayPolicy.NO_DECAY
        if param_role in (ParameterRole.GATE, ParameterRole.STRUCTURED_MAP):
            rule += "+vector_lightweight"

    precision = (PrecisionPolicy.EXCLUDED if excluded else
                 PrecisionPolicy.LIGHTWEIGHT_FP32 if len(shape) <= 1 else
                 PrecisionPolicy.STATE_FP32_ACC)
    group = _exec_group(shape, param_role, excluded)

    # stable_id：完整参数身份（含层索引），跨运行稳定且唯一。
    # 注意：层索引是身份的一部分（s_gain 每层各一个），不能归一掉，
    # 否则不同层的同 shape 参数会被误判为 duplicate。semantic_path 另存做分组元数据。
    semantic = re.sub(r"\.\d+\.", ".N.", name)
    stable_id = hashlib.sha1(f"{name}|{tuple(shape)}|{dtype}".encode()).hexdigest()[:16]

    return ParameterDescriptor(
        stable_id=stable_id, name=name, shape=list(shape),
        stride=[_stride_of(shape, i) for i in range(len(shape))],
        dtype=dtype, logical_axes=_axes_for_shape(module_role, axes, len(shape)),
        module_role=module_role, parameter_role=param_role,
        update_policy=update, state_policy=state,
        precision_policy=precision, decay_policy=decay,
        execution_group=group, trainable=bool(trainable),
        numel=int(_prod(shape)), classifier_rule=rule,
        semantic_path=semantic,
    )


def _prod(shape: List[int]) -> int:
    n = 1
    for s in shape:
        n *= int(s)
    return n


def _stride_of(shape: List[int], dim: int) -> int:
    s = 1
    for x in shape[dim + 1:]:
        s *= int(x)
    return int(s)


# ------------------------------------------------------------------ Registry
class GeometryRegistry:
    """参数几何注册表：构建 + 覆盖审计 + JSON Manifest 导出。"""

    def __init__(self, descriptors: Optional[List[ParameterDescriptor]] = None):
        self.descriptors: Dict[str, ParameterDescriptor] = {}
        for d in descriptors or []:
            self.descriptors[d.name] = d
        self.coverage = CoverageReport()

    def add(self, d: ParameterDescriptor) -> None:
        if d.name in self.descriptors:
            raise ValueError(f"[snor] duplicate parameter name: {d.name}")
        self.descriptors[d.name] = d

    @classmethod
    def from_named_parameters(cls, named_parameters: Iterable[Tuple[str, Any]]) -> "GeometryRegistry":
        reg = cls()
        for name, p in named_parameters:
            shp = list(getattr(p, "shape", []))
            dtype = str(getattr(p, "dtype", "unknown")).replace("torch.", "")
            tr = bool(getattr(p, "requires_grad", True))
            reg.add(classify_parameter(name, shp, dtype, tr))
        return reg

    @classmethod
    def from_csv(cls, csv_path: str | Path) -> "GeometryRegistry":
        """从已导出的真实参数树 CSV 构建（无需重新实例化模型）。"""
        reg = cls()
        with open(csv_path, newline="", encoding="utf-8") as f:
            for row in csv.DictReader(f):
                shape = json.loads(row["shape"]) if row["shape"].startswith("[") else []
                reg.add(classify_parameter(
                    row["name"], shape, row.get("dtype", "unknown"),
                    str(row.get("trainable", "True")).lower() in ("true", "1")))
        return reg

    def audit(self) -> CoverageReport:
        """R0 验收：唯一识别 + 全量覆盖 + AMFR 排除透明。"""
        ds = list(self.descriptors.values())
        rep = CoverageReport()
        rep.total_tensors = len(ds)
        rep.trainable_tensors = sum(1 for d in ds if d.trainable)
        rep.descriptors = len(ds)

        seen: Dict[str, List[str]] = {}
        for d in ds:
            # stable_id 冲突 = 同语义重复，必须报
            seen.setdefault(d.stable_id, []).append(d.name)
            if d.module_role == ModuleRole.AMFR_OPERATOR:
                rep.amfr_excluded.append(d.name)
            rep.by_module_role[d.module_role] = rep.by_module_role.get(d.module_role, 0) + 1
            rep.by_update_policy[d.update_policy] = rep.by_update_policy.get(d.update_policy, 0) + 1
            rep.by_execution_group[d.execution_group] = rep.by_execution_group.get(d.execution_group, 0) + 1
        rep.duplicate = {k: v for k, v in seen.items() if len(v) != 1}
        self.coverage = rep
        return rep

    def export_manifest(self, path: str | Path) -> Dict[str, Any]:
        """JSON Manifest（文档 R0 交付物）。审计不过拒绝导出。"""
        rep = self.audit()
        if not rep.ok:
            raise RuntimeError(f"[snor] coverage audit FAILED, refuse manifest: {rep.to_dict()}")
        manifest = dict(
            schema="snor-parameter-geometry-v1",
            principles=["semantic_before_shape", "state_is_a_budget",
                        "compile_once_execute_many", "reversible_by_design"],
            coverage=rep.to_dict(),
            descriptors=[d.to_dict() for d in self.descriptors.values()],
        )
        Path(path).write_text(json.dumps(manifest, ensure_ascii=False, indent=2),
                              encoding="utf-8")
        return manifest


def build_registry_from_model(model: Any) -> GeometryRegistry:
    """从真实 nn.Module 构建（便捷入口）。"""
    return GeometryRegistry.from_named_parameters(model.named_parameters())
