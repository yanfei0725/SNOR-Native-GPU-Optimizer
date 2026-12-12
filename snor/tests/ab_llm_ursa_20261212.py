"""SNOR (BLAPO formula) vs native Adafactor on REAL local LLM/VLM language towers.

Two real models, both language-layer only, both compared to Adafactor:
  A) URSA-0.6B transformer (BAAI/URSA-0.6B-FSQ320) - the "small teacher".
     Llama/Qwen3-style, 28 layers, hidden 1024, 16 heads (8 KV), QK-norm.
     lm_head is 64000-dim (FSQ head), NOT tied to vocab 215669 -> skipped.
  B) Qwen3-VL-8B language tower (text_config only) - VLM language layer.
     36 layers, hidden 4096, 32 heads (8 KV). Vision tower excluded per request.

Same seed/shape/accum, only variable = optimizer, two orders where feasible.
"""
import json
import os
import statistics
import sys
import time
from pathlib import Path

import torch
import torch.nn.functional as F
from transformers import Qwen3Config, Qwen3ForCausalLM

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
from snor.r4_blapo import BLAPO, build_blapo_groups  # noqa: E402

OUT = ROOT.parents[1] / "2026-12-01-16-45-03" / "outputs" / "ab_llm_real_models_20261212.json"
DEV = torch.device("cuda", 0)
URSA = Path(r"K:/ai/cache/huggingface/hub/models--BAAI--URSA-0.6B-FSQ320/transformer")
QWEN = Path(r"K:/ai/models/Qwen3_VL_8B_DPE_v3-SigLIP-HD")
SEED = 20261212


def load_ursa():
    from safetensors.torch import load_file
    cfg = json.load(open(URSA / "config.json"))
    qcfg = Qwen3Config(
        hidden_size=cfg["hidden_size"], intermediate_size=cfg["intermediate_size"],
        num_hidden_layers=cfg["num_hidden_layers"],
        num_attention_heads=cfg["num_attention_heads"],
        num_key_value_heads=cfg["num_key_value_heads"],
        head_dim=128,  # URSA: q_proj out=2048=16*128, k/v out=1024=8*128
        vocab_size=cfg["vocab_size"], max_position_embeddings=4096,
        rms_norm_eps=1e-6, attention_bias=False, tie_word_embeddings=False,
    )
    with torch.device("meta"):
        model = Qwen3ForCausalLM(qcfg).to(torch.bfloat16)
    sd = load_file(str(URSA / "diffusion_pytorch_model.safetensors"))
    # lm_head in URSA is 64000-dim FSQ head, incompatible with 215669 vocab -> skip
    sd.pop("lm_head.weight", None)
    model.load_state_dict(sd, strict=False, assign=True)
    model.to_empty(device=DEV)
    # Re-load onto device properly (meta + to_empty leaves uninitialised), do it clean:
    del model
    model = Qwen3ForCausalLM(qcfg).to(DEV).to(torch.bfloat16)
    inc = model.load_state_dict(sd, strict=False)
    missing = len(inc.missing_keys)
    # tie the skipped lm_head to embeddings so LM loss works
    model.lm_head.weight = model.model.embed_tokens.weight
    model.config.use_cache = False
    print(f"[URSA] loaded layers={cfg['num_hidden_layers']} hidden={cfg['hidden_size']} "
          f"vocab={cfg['vocab_size']} missing_keys={missing} "
          f"params={sum(p.numel() for p in model.parameters()):,}", flush=True)
    return model


def load_qwen_language():
    from transformers import AutoConfig
    full = AutoConfig.from_pretrained(str(QWEN), trust_remote_code=True)
    tc = full.text_config
    qcfg = Qwen3Config(
        hidden_size=tc.hidden_size, intermediate_size=tc.intermediate_size,
        num_hidden_layers=tc.num_hidden_layers,
        num_attention_heads=tc.num_attention_heads,
        num_key_value_heads=tc.num_key_value_heads,
        head_dim=tc.head_dim, vocab_size=tc.vocab_size,
        max_position_embeddings=4096, rms_norm_eps=tc.rms_norm_eps,
        attention_bias=tc.attention_bias, tie_word_embeddings=False,
        rope_theta=tc.rope_theta,
    )
    from safetensors import safe_open
    import glob
    files = sorted(glob.glob(str(QWEN / "model-*.safetensors")))
    model = Qwen3ForCausalLM(qcfg).to(DEV).to(torch.bfloat16)
    state = {}
    for fp in files:
        with safe_open(fp, framework="pt") as f:
            for k in f.keys():
                if k.startswith("model.language_model."):
                    nk = k[len("model.language_model."):]
                    state[nk] = f.get_tensor(k)
                elif k == "lm_head.weight":
                    state[k] = f.get_tensor(k)
    inc = model.load_state_dict(state, strict=False)
    print(f"[Qwen3-VL-lang] layers={tc.num_hidden_layers} hidden={tc.hidden_size} "
          f"vocab={tc.vocab_size} missing={len(inc.missing_keys)} "
          f"params={sum(p.numel() for p in model.parameters()):,}", flush=True)
    model.config.use_cache = False
    return model


def build_opt(model, name, freeze_last_n=None):
    params = [p for p in model.parameters() if p.requires_grad]
    if name == "adafactor":
        return torch.optim.Adafactor(params, lr=1e-5, eps=(None, 1e-3),
                                     weight_decay=0.0, beta2_decay=-0.8)
    defaults = dict(lr=1e-5, beta=0.95, eps=1e-8, eps_w=1e-8,
                    weight_decay=0.0, rho=1.0, cap_max=1.0, block_min=1024)
    groups = build_blapo_groups(model, (), defaults)
    return BLAPO(groups, lr=1e-5, **{k: v for k, v in defaults.items() if k != "lr"})


def measure(model, name, seq, batch, steps):
    torch.manual_seed(SEED); torch.cuda.manual_seed_all(SEED)
    opt = build_opt(model, name)
    gen = torch.Generator(device=DEV).manual_seed(SEED)
    vocab = model.config.vocab_size
    dts, losses = [], []
    for step in range(steps + 2):
        ids = torch.randint(0, vocab, (batch, seq), device=DEV, generator=gen)
        out = model(input_ids=ids)
        loss = F.cross_entropy(out.logits[:, :-1].float().reshape(-1, vocab),
                               ids[:, 1:].reshape(-1))
        opt.zero_grad(set_to_none=True)
        loss.backward()
        torch.cuda.synchronize(DEV)
        t0 = time.perf_counter()
        opt.step()
        torch.cuda.synchronize(DEV)
        dts.append(time.perf_counter() - t0)
        if 2 <= step <= steps + 1:
            losses.append(round(loss.item(), 5))
    return dict(arm=name, median=round(statistics.median(dts[2:]), 4),
                peak=round(torch.cuda.max_memory_allocated() / 1e9, 3),
                n=steps, losses=losses)


def run_model(tag, loader, seq, batch, steps, orders):
    print(f"\n[AB-{tag}] loading model...", flush=True)
    r = {}
    for label, order in orders.items():
        r[label] = {}
        for name in order:
            model = loader()
            model.train()
            torch.cuda.empty_cache(); torch.cuda.reset_peak_memory_stats()
            m = measure(model, name, seq, batch, steps)
            r[label][name] = m
            print(f"[AB-{tag}] {label} {name:10s} median={m['median']}s "
                  f"peak={m['peak']}GB loss_last={m['losses'][-1]}", flush=True)
            del model, m
            torch.cuda.empty_cache()
    d = {}
    for label in orders:
        ds = orders[label]
        a = "adafactor" if "adafactor" in ds else None
        print(f"[AB-{tag}] {label} done", flush=True)
    # compute delta per order
    deltas = []
    for label in orders:
        ad = r[label].get("adafactor")
        sn = r[label].get("snor")
        if ad and sn:
            deltas.append((sn["median"] - ad["median"]) / ad["median"] * 100)
    la = next(iter(r.values())).get("adafactor")
    lb = next(iter(r.values())).get("snor")
    lmax = max(abs(a - b) for a, b in zip(la["losses"], lb["losses"])) if la and lb else None
    return dict(orders=r, deltas=[round(x, 3) for x in deltas],
                loss_max_abs=round(lmax, 6) if lmax else None)


if __name__ == "__main__":
    assert torch.version.hip
    report = {}
    report["ursa_0.6b"] = dict(
        desc="URSA-0.6B small teacher transformer (language core, full finetune)",
        **run_model("URSA", load_ursa, 256, 2, 8,
                    {"order1": ["adafactor", "snor"], "order2": ["snor", "adafactor"]}))
    OUT_URSA = OUT.parent / "ab_llm_ursa_20261212.json"
    OUT_URSA.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"[AB-LLM] URSA report {OUT_URSA}", flush=True)
