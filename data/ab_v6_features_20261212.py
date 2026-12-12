"""v6 features A/B: LDS cache vs low-LDS, and global finite gate cost.

URSA-0.6B, 20 steps, 3 arms x 2 orders, same seed/shape/weights:
  cached     - SNOR_S_LOWLDS=0, gate off (v5-equivalent fused path)
  lowlds     - SNOR_S_LOWLDS=1, gate off (37KB -> 5KB LDS)
  lowlds_gf  - SNOR_S_LOWLDS=1, SNOR_GLOBAL_FINITE=1 (adds finite scan)

Hard rule: median of interior steps, two opposite orders, no concurrent GPU work.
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
from snor.blapo_native import _get_ext  # noqa: E402

OUT = Path(r"K:/ai/_engines/2026-12-01-16-45-03/outputs/ab_v6_features_20261212.json")
URSA = Path(r"K:/ai/cache/huggingface/hub/models--BAAI--URSA-0.6B-FSQ320/transformer")
DEV = torch.device("cuda", 0)
SEED, SEQ, BATCH, STEPS = 20261212, 256, 2, 20


def load_ursa():
    from safetensors.torch import load_file
    cfg = json.load(open(URSA / "config.json"))
    qcfg = Qwen3Config(
        hidden_size=cfg["hidden_size"], intermediate_size=cfg["intermediate_size"],
        num_hidden_layers=cfg["num_hidden_layers"],
        num_attention_heads=cfg["num_attention_heads"],
        num_key_value_heads=cfg["num_key_value_heads"], head_dim=128,
        vocab_size=cfg["vocab_size"], max_position_embeddings=4096,
        rms_norm_eps=1e-6, attention_bias=False, tie_word_embeddings=False)
    model = Qwen3ForCausalLM(qcfg).to(DEV).to(torch.bfloat16)
    sd = load_file(str(URSA / "diffusion_pytorch_model.safetensors"))
    sd.pop("lm_head.weight", None)
    model.load_state_dict(sd, strict=False)
    model.lm_head.weight = model.model.embed_tokens.weight
    model.config.use_cache = False
    return model


def snapshot(model):
    return {n: p.detach().cpu().clone() for n, p in model.named_parameters()}


def restore(model, snap):
    with torch.no_grad():
        for n, p in model.named_parameters():
            p.copy_(snap[n].to(DEV, non_blocking=True))


def measure(model, snap, arm):
    restore(model, snap)
    os.environ["SNOR_R4_PATH"] = "small"
    os.environ["SNOR_S_LOWLDS"] = "1" if arm != "cached" else "0"
    os.environ["SNOR_GLOBAL_FINITE"] = "1" if arm == "lowlds_gf" else "0"
    ext = _get_ext()
    ext._set_global_finite(arm == "lowlds_gf")
    torch.manual_seed(SEED); torch.cuda.manual_seed_all(SEED)
    torch.cuda.empty_cache()
    defaults = dict(lr=1e-5, beta=0.95, eps=1e-8, eps_w=1e-8,
                    weight_decay=0.0, rho=1.0, cap_max=1.0, block_min=1024)
    groups = build_blapo_groups(model, (), defaults)
    opt = BLAPO(groups, lr=1e-5, **{k: v for k, v in defaults.items() if k != "lr"})
    gen = torch.Generator(device=DEV).manual_seed(SEED)
    vocab = model.config.vocab_size
    dts = []
    for step in range(STEPS + 2):
        ids = torch.randint(0, vocab, (BATCH, SEQ), device=DEV, generator=gen)
        out = model(input_ids=ids, use_cache=False)
        loss = F.cross_entropy(out.logits[:, :-1].float().reshape(-1, vocab),
                               ids[:, 1:].reshape(-1))
        opt.zero_grad(set_to_none=True)
        loss.backward()
        torch.cuda.synchronize(DEV)
        t0 = time.perf_counter()
        opt.step()
        torch.cuda.synchronize(DEV)
        dts.append(time.perf_counter() - t0)
    path = opt._native_plan.active_path
    del opt
    return dict(arm=arm, median=round(statistics.median(dts[2:]), 4), path=path)


def main():
    assert torch.version.hip
    print("[V6-AB] loading URSA...", flush=True)
    model = load_ursa(); model.train()
    snap = snapshot(model)
    arms = ("cached", "lowlds", "lowlds_gf")
    orders = {"o1": list(arms), "o2": list(reversed(arms))}
    r = {}
    for label, seq in orders.items():
        r[label] = {}
        for arm in seq:
            m = measure(model, snap, arm)
            r[label][arm] = m
            print(f"[V6-AB] {label} {arm:10s} median={m['median']}s path={m['path']}",
                  flush=True)
    summary = {a: statistics.median([r[o][a]["median"] for o in orders]) for a in arms}
    print(f"[V6-AB] summary={summary}", flush=True)
    print(f"[V6-AB] lowlds vs cached={(summary['lowlds']/summary['cached']-1)*100:.2f}% "
          f"gate cost={(summary['lowlds_gf']/summary['lowlds']-1)*100:.2f}%", flush=True)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(dict(orders=r, summary=summary), indent=2), encoding="utf-8")


if __name__ == "__main__":
    main()
