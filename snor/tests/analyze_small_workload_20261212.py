"""CPU-only workload analyzer for URSA and Qwen language-tower BLAPO plans.

No GPU allocation, no optimizer state, no synchronization. It produces the
small-workload evidence requested for BLAPO Adaptive Execution.
"""
import json
import sys
from pathlib import Path

import torch
from transformers import Qwen3Config, Qwen3ForCausalLM

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
from snor.r4_blapo import build_blapo_groups  # noqa: E402
from snor.workload import analyze_groups, small_workload  # noqa: E402

OUT = ROOT.parents[1] / "2026-12-01-16-45-03" / "outputs" / "blapo_workload_analysis_20261212.json"
URSA = Path(r"K:/ai/cache/huggingface/hub/models--BAAI--URSA-0.6B-FSQ320/transformer")
QWEN = Path(r"K:/ai/models/Qwen3_VL_8B_DPE_v3-SigLIP-HD")
CU = 42  # RX 7900 XT, torch.cuda.get_device_properties(0).multi_processor_count


def ursa_model():
    cfg = json.loads((URSA / "config.json").read_text())
    qcfg = Qwen3Config(
        hidden_size=cfg["hidden_size"], intermediate_size=cfg["intermediate_size"],
        num_hidden_layers=cfg["num_hidden_layers"],
        num_attention_heads=cfg["num_attention_heads"],
        num_key_value_heads=cfg["num_key_value_heads"],
        head_dim=128, vocab_size=cfg["vocab_size"], max_position_embeddings=4096,
        rms_norm_eps=1e-6, attention_bias=False, tie_word_embeddings=False)
    with torch.device("meta"):
        model = Qwen3ForCausalLM(qcfg).to(torch.bfloat16)
    # Real URSA A/B ties lm_head to embed_tokens; named_parameters() then
    # de-duplicates it. Mirror that here or the analyzer double-counts 220M
    # embedding params and reports 699,780 instead of the real 484,111 blocks.
    model.lm_head.weight = model.model.embed_tokens.weight
    return model


def qwen_language_model():
    raw = json.loads((QWEN / "config.json").read_text())
    tc = raw["text_config"]
    qcfg = Qwen3Config(
        hidden_size=tc["hidden_size"], intermediate_size=tc["intermediate_size"],
        num_hidden_layers=tc["num_hidden_layers"],
        num_attention_heads=tc["num_attention_heads"],
        num_key_value_heads=tc["num_key_value_heads"],
        head_dim=tc["head_dim"], vocab_size=tc["vocab_size"],
        max_position_embeddings=4096, rms_norm_eps=tc["rms_norm_eps"],
        attention_bias=tc["attention_bias"], tie_word_embeddings=False,
        rope_theta=tc["rope_theta"])
    with torch.device("meta"):
        model = Qwen3ForCausalLM(qcfg).to(torch.bfloat16)
    for p in model.parameters():
        p.requires_grad_(False)
    last = qcfg.num_hidden_layers - 2
    for name, p in model.named_parameters():
        if name.startswith(tuple(f"model.layers.{i}." for i in range(last, qcfg.num_hidden_layers))):
            p.requires_grad_(True)
        elif name.startswith("model.norm."):
            p.requires_grad_(True)
    return model


def analyze(name, model):
    defaults = dict(lr=1e-5, beta=0.95, beta_o=0.95, beta_r=0.95,
                    eps=1e-8, eps_w=1e-8, eps_c=1e-8, d_safe=1e-8,
                    weight_decay=0.0, rho=1.0, cap_max=1.0,
                    block_min=1024, block_ratio=1.0, chunk_size=4096,
                    c_g=1.2, c_r=1.0, delta_rate=0.05,
                    threshold_max=1e3, tau_s=0.2, tau_h=1.5,
                    t_min=1e-8, kappa=0.05, beta_min=1e-4,
                    beta_max=0.9999, smooth_k=3.0,
                    exp_weight_decay=False, use_trust_ratio=False,
                    adaptive_beta=False, hybrid_rank1=False,
                    beta_schedule=False, relative_eps=False,
                    lion_branches=False, smooth_bound=False,
                    host_progress=True)
    groups = build_blapo_groups(model, (), defaults)
    rep = analyze_groups(name, groups, cu_count=CU, worker_cap=512)
    d = rep.to_dict()
    d["small_workload"] = small_workload(rep)
    return d


def main():
    report = {
        "ursa_0.6b": analyze("URSA-0.6B", ursa_model()),
        "qwen3_vl_language_last2": analyze("Qwen3-VL-8B language last2", qwen_language_model()),
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    for name, d in report.items():
        print(f"[WL] {name}: tensors={d['tensor_count']} blocks={d['total_blocks']} "
              f"avg_params/block={d['avg_params_per_block']} "
              f"blocks<CTA={d['blocks_lt_cta_ratio']:.2%} "
              f"blocks<wave={d['blocks_lt_wave_ratio']:.2%} "
              f"small={d['small_workload']}")
    print(f"[WL] report {OUT}")


if __name__ == "__main__":
    main()
