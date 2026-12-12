"""SNOR R0 — Parameter Geometry 数据类型与策略注册.

来源：用户设计文档《思考了 33s(1).docx》§2.1-2.3 与《明白…补丁.docx》§三。
字段严格按文档的 ParameterDescriptor 14 字段，不自行增删语义字段。
逻辑轴/模块角色/策略方向严格按文档 §2.2 / §2.3 的取值表。

原则：这些名称属于「元数据层」，不硬编码进任何 kernel（文档 §2.2 红线）。
"""
from __future__ import annotations

from dataclasses import dataclass, field, asdict
from typing import Any, Dict, List, Optional


class LogicalAxis:
    """文档 §2.2 逻辑轴取值。仅元数据，不进 kernel。"""

    FEATURE_IN = "FEATURE_IN"
    FEATURE_OUT = "FEATURE_OUT"
    S_FEATURE = "S_FEATURE"
    R_FEATURE = "R_FEATURE"
    HEAD = "HEAD"
    HEAD_DIM = "HEAD_DIM"
    SXPL_STAGE = "SXPL_STAGE"
    SXPL_CHANNEL = "SXPL_CHANNEL"
    FREQUENCY_BAND = "FREQUENCY_BAND"
    SCALE = "SCALE"
    WORLD_STATE = "WORLD_STATE"
    WORLD_FEATURE = "WORLD_FEATURE"
    PLANNING_RANK = "PLANNING_RANK"
    TOKEN = "TOKEN"
    EMBEDDING = "EMBEDDING"
    SCALAR = "SCALAR"
    CHANNEL = "CHANNEL"


class ModuleRole:
    """文档 2.3 /明白.docx 三 的模块角色。"""

    STRUCTURE_STREAM = "STRUCTURE_STREAM"        # S 链
    RENDER_STREAM = "RENDER_STREAM"              # R 链
    SXPL = "SXPL"
    FREQUENCY_DOMAIN = "FREQUENCY_DOMAIN"        # DCT/WPT/LWT
    WORLD_MODEL = "WORLD_MODEL"                  # HWM
    GLOBAL_STRUCTURE_PLANNER = "GLOBAL_STRUCTURE_PLANNER"  # GSP
    NORM_GATE = "NORM_GATE"
    EMBEDDING = "EMBEDDING"
    AMFR_OPERATOR = "AMFR_OPERATOR"              # 不作为独立优化参数组
    GENERIC_PROJECTION = "GENERIC_PROJECTION"


class ParameterRole:
    MATRIX_PROJECTION = "MATRIX_PROJECTION"
    LOW_RANK_PROJECTION = "LOW_RANK_PROJECTION"
    STRUCTURED_MAP = "STRUCTURED_MAP"
    GATE = "GATE"
    NORM = "NORM"
    BIAS = "BIAS"
    SCALAR_GAIN = "SCALAR_GAIN"
    EMBEDDING = "EMBEDDING"
    OPERATOR_CACHE = "OPERATOR_CACHE"            # AMFR 45 参


class UpdatePolicy:
    """文档 3.x：仅为「候选方向」，不是已验证最终算法（§2.3 明确）。"""

    FIRST_ORDER_MATRIX_AWARE = "FIRST_ORDER_MATRIX_AWARE"
    FIRST_ORDER_STRUCTURED = "FIRST_ORDER_STRUCTURED"
    FIRST_ORDER_BAND_AWARE = "FIRST_ORDER_BAND_AWARE"
    FIRST_ORDER_STATE_STABLE = "FIRST_ORDER_STATE_STABLE"
    FIRST_ORDER_LIGHTWEIGHT = "FIRST_ORDER_LIGHTWEIGHT"
    FIRST_ORDER = "FIRST_ORDER"
    EXCLUDED = "EXCLUDED"                        # AMFR 算子/缓存


class StatePolicy:
    MOMENTUM_BF16 = "MOMENTUM_BF16"
    STRUCTURED_MEMORY = "STRUCTURED_MEMORY"
    BAND_STATE = "BAND_STATE"
    STATE_STABLE = "STATE_STABLE"
    LIGHTWEIGHT = "LIGHTWEIGHT"
    NONE = "NONE"                                # 无状态/排除组


class PrecisionPolicy:
    STATE_FP32_ACC = "STATE_FP32_ACC"            # BF16 参数、FP32 累加（文档 R2/R4）
    LIGHTWEIGHT_FP32 = "LIGHTWEIGHT_FP32"
    EXCLUDED = "EXCLUDED"


class DecayPolicy:
    DECAY = "DECAY"
    NO_DECAY = "NO_DECAY"                        # Norm/Gate/Bias/标量收益
    EXCLUDED = "EXCLUDED"


class ExecutionGroup:
    MATRIX_2D = "MATRIX_2D"
    VECTOR_1D = "VECTOR_1D"
    SCALAR = "SCALAR"
    STRUCTURED = "STRUCTURED"
    EXCLUDED = "EXCLUDED"


@dataclass
class ParameterDescriptor:
    """文档 §2.1 的 14 字段 + 一个内部稳定 id 源 name。"""

    stable_id: str
    name: str
    shape: List[int]
    stride: List[int]
    dtype: str
    logical_axes: List[str]
    module_role: str
    parameter_role: str
    update_policy: str
    state_policy: str
    precision_policy: str
    decay_policy: str
    execution_group: str
    trainable: bool
    numel: int = 0
    # 非文档字段，仅作审计溯源，不参与策略
    classifier_rule: str = ""
    semantic_path: str = ""   # 层索引归一后的语义路径，仅用于分组/审计
    meta: dict = field(default_factory=dict)

    def to_dict(self) -> Dict[str, Any]:
        return asdict(self)


# 文档 §2.3 模块策略注册（初始方向，非最终算法）
MODULE_POLICY: Dict[str, Dict[str, str]] = {
    ModuleRole.STRUCTURE_STREAM: dict(
        update_policy=UpdatePolicy.FIRST_ORDER_MATRIX_AWARE,
        state_policy=StatePolicy.MOMENTUM_BF16,
        parameter_role=ParameterRole.MATRIX_PROJECTION,
        decay_policy=DecayPolicy.DECAY,
    ),
    ModuleRole.RENDER_STREAM: dict(
        update_policy=UpdatePolicy.FIRST_ORDER_MATRIX_AWARE,
        state_policy=StatePolicy.MOMENTUM_BF16,
        parameter_role=ParameterRole.MATRIX_PROJECTION,
        decay_policy=DecayPolicy.DECAY,
    ),
    ModuleRole.SXPL: dict(
        update_policy=UpdatePolicy.FIRST_ORDER_STRUCTURED,
        state_policy=StatePolicy.STRUCTURED_MEMORY,
        parameter_role=ParameterRole.STRUCTURED_MAP,
        decay_policy=DecayPolicy.DECAY,
    ),
    ModuleRole.FREQUENCY_DOMAIN: dict(
        update_policy=UpdatePolicy.FIRST_ORDER_BAND_AWARE,
        state_policy=StatePolicy.BAND_STATE,
        parameter_role=ParameterRole.STRUCTURED_MAP,
        decay_policy=DecayPolicy.DECAY,
    ),
    ModuleRole.WORLD_MODEL: dict(
        update_policy=UpdatePolicy.FIRST_ORDER_STATE_STABLE,
        state_policy=StatePolicy.STATE_STABLE,
        parameter_role=ParameterRole.STRUCTURED_MAP,
        decay_policy=DecayPolicy.DECAY,
    ),
    ModuleRole.GLOBAL_STRUCTURE_PLANNER: dict(
        update_policy=UpdatePolicy.FIRST_ORDER_STRUCTURED,
        state_policy=StatePolicy.STRUCTURED_MEMORY,
        parameter_role=ParameterRole.LOW_RANK_PROJECTION,
        decay_policy=DecayPolicy.DECAY,
    ),
    ModuleRole.NORM_GATE: dict(
        update_policy=UpdatePolicy.FIRST_ORDER_LIGHTWEIGHT,
        state_policy=StatePolicy.LIGHTWEIGHT,
        parameter_role=ParameterRole.GATE,
        decay_policy=DecayPolicy.NO_DECAY,
    ),
    ModuleRole.EMBEDDING: dict(
        update_policy=UpdatePolicy.FIRST_ORDER,
        state_policy=StatePolicy.MOMENTUM_BF16,
        parameter_role=ParameterRole.EMBEDDING,
        decay_policy=DecayPolicy.DECAY,
    ),
    ModuleRole.GENERIC_PROJECTION: dict(
        update_policy=UpdatePolicy.FIRST_ORDER_MATRIX_AWARE,
        state_policy=StatePolicy.MOMENTUM_BF16,
        parameter_role=ParameterRole.MATRIX_PROJECTION,
        decay_policy=DecayPolicy.DECAY,
    ),
    ModuleRole.AMFR_OPERATOR: dict(
        update_policy=UpdatePolicy.EXCLUDED,
        state_policy=StatePolicy.NONE,
        parameter_role=ParameterRole.OPERATOR_CACHE,
        decay_policy=DecayPolicy.EXCLUDED,
    ),
}
