"""URSA small-teacher A/B for BLAPO Adaptive Execution.

Three arms, two orders, same seed/shape/accum/weights:
  adafactor   - torch.optim.Adafactor baseline
  snor_large  - six-kernel BLAPO path (SNOR_R4_PATH=large)
  snor_small  - two-kernel BLAPO-S path (SNOR_R4_PATH=small)
Also records per-kernel HIP-event timings and launch gaps when BLAPO_PROFILE=1.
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

OUT_DIR = ROOT.parents[1] / "2026-12-01-16-45-03" / "outputs"
OUT = OUT_DIR / "ab_ursa_adaptive_20261212.json"
URSA = Path(r"K:/ai/cache/huggingface/hub/models--BAAI--URSA-0.6B-FSQ320/transformer")
DEV = torch.device("cuda", 0)
SEED = 20261212
SEQ, BATCH, STEPS = 256, 2, 20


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
    inc = model.load_state_dict(sd, strict=False)
    model.lm_head.weight = model.model.embed_tokens.weight
    model.config.use_cache = False
    print(f"[URSA] layers={cfg['num_hidden_layers']} hidden={cfg['hidden_size']} "
          f"missing={len(inc.missing_keys)} params={sum(p.numel() for p in model.parameters()):,}",
          flush=True)
    return model


def snapshot(model):
    return {n: p.detach().cpu().clone() for n, p in model.named_parameters()}


def restore(model, snap):
    with torch.no_grad():
        for n, p in model.named_parameters():
            p.copy_(snap[n].to(DEV, non_blocking=True))


def build_opt(model, arm):
    params = [p for p in model.parameters() if p.requires_grad]
    if arm == "adafactor":
        return torch.optim.Adafactor(params, lr=1e-5, eps=(None, 1e-3),
                                     weight_decay=0.0, beta2_decay=-0.8)
    defaults = dict(lr=1e-5, beta=0.95, eps=1e-8, eps_w=1e-8,
                    weight_decay=0.0, rho=1.0, cap_max=1.0, block_min=1024)
    groups = build_blapo_groups(model, (), defaults)
    return BLAPO(groups, lr=1e-5, **{k: v for k, v in defaults.items() if k != "lr"})


def measure(model, snap, arm):
    restore(model, snap)
    torch.manual_seed(SEED); torch.cuda.manual_seed_all(SEED)
    torch.cuda.empty_cache(); torch.cuda.reset_peak_memory_stats()
    opt = build_opt(model, arm)
    gen = torch.Generator(device=DEV).manual_seed(SEED)
    vocab = model.config.vocab_size
    dts, losses, prof = [], [], None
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
        if arm != "adafactor" and step == STEPS // 2 and prof is None:
            ext = _get_ext()
            prof = ext.profile_last(DEV)
        if 2 <= step <= STEPS + 1:
            losses.append(round(loss.item(), 5))
    del opt
    return dict(arm=arm, median=round(statistics.median(dts[2:]), 4),
                peak=round(torch.cuda.max_memory_allocated() / 1e9, 3),
                n=STEPS, losses=losses, profile=prof)


def main():
    assert torch.version.hip
    print("[AB-URSA-ADP] loading model...", flush=True)
    model = load_ursa(); model.train()
    snap = snapshot(model)
    orders = {
        "order1": ["adafactor", "snor_large", "snor_small"],
        "order2": ["snor_small", "snor_large", "adafactor"],
    }
    r = {}
    for label, arms in orders.items():
        r[label] = {}
        for arm in arms:
            os.environ["SNOR_R4_PATH"] = ("large" if arm == "snor_large"
                                          else "small" if arm == "snor_small" else "auto")
            m = measure(model, snap, arm)
            r[label][arm] = m
            print(f"[AB-URSA-ADP] {label} {arm:11s} median={m['median']}s "
                  f"peak={m['peak']}GB profile={m['profile']}", flush=True)
    deltas = {}
    for label in orders:
        ada = r[label]["adafactor"]["median"]
        deltas[label] = {
            k: round((r[label][k]["median"] - ada) / ada * 100, 2)
            for k in ("snor_large", "snor_small")}
    report = {"ursa_adaptive": dict(
        desc="URSA-0.6B small teacher, 20 steps, same seed/shape/weights, 3 arms x 2 orders",
        orders=r, deltas_percent_vs_adafactor=deltas)}
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"[AB-URSA-ADP] report {OUT}", flush=True)


if __name__ == "__main__":
    main()
