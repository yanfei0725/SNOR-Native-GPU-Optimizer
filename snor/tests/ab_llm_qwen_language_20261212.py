"""SNOR (BLAPO formula) vs native Adafactor on Qwen3-VL language tower only.

Vision tower is excluded. Due to 20 GB VRAM, only the last two decoder layers
plus the final norm are trainable; embeddings, earlier layers and lm_head stay
frozen. This is an optimizer A/B on a real VLM language stack, not a claim of
full-language-tower fine-tuning.

Same seed / shape / accumulation / trainable mask; only variable = optimizer.
Two orders are run on one loaded model with trainable weights restored from a
CPU snapshot between arms.
"""
import json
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

OUT_DIR = ROOT.parents[1] / "2026-12-01-16-45-03" / "outputs"
OUT = OUT_DIR / "ab_llm_qwen_language_20261212.json"
QWEN = Path(r"K:/ai/models/Qwen3_VL_8B_DPE_v3-SigLIP-HD")
DEV = torch.device("cuda", 0)
SEED = 20261212
SEQ = 128
BATCH = 1
STEPS = 20
TRAIN_LAST_N = 2


def load_qwen_language():
    raw = json.loads((QWEN / "config.json").read_text(encoding="utf-8"))
    tc = raw["text_config"]
    qcfg = Qwen3Config(
        hidden_size=tc["hidden_size"],
        intermediate_size=tc["intermediate_size"],
        num_hidden_layers=tc["num_hidden_layers"],
        num_attention_heads=tc["num_attention_heads"],
        num_key_value_heads=tc["num_key_value_heads"],
        head_dim=tc["head_dim"],
        vocab_size=tc["vocab_size"],
        max_position_embeddings=4096,
        rms_norm_eps=tc["rms_norm_eps"],
        attention_bias=tc["attention_bias"],
        tie_word_embeddings=False,
        rope_theta=tc["rope_theta"],
    )
    torch.cuda.empty_cache()
    model = Qwen3ForCausalLM(qcfg).to(device=DEV, dtype=torch.bfloat16)
    model.config.use_cache = False

    from safetensors import safe_open
    import glob
    files = sorted(glob.glob(str(QWEN / "model-*.safetensors")))
    sd = model.state_dict()
    copied = 0
    for fp in files:
        with safe_open(fp, framework="pt", device=str(DEV)) as f:
            for k in f.keys():
                if k.startswith("model.language_model."):
                    # Qwen3ForCausalLM state keys are model.<rest>; the VL
                    # checkpoint prefixes the language tower explicitly.
                    nk = "model." + k[len("model.language_model."):]
                elif k == "lm_head.weight":
                    nk = k
                else:
                    continue  # vision tower / multimodal projector excluded
                if nk not in sd:
                    continue
                t = f.get_tensor(k)
                sd[nk].copy_(t)
                del t
                copied += 1
    del sd

    # Freeze everything, then unfreeze only the last decoder layers + final norm.
    for p in model.parameters():
        p.requires_grad_(False)
    n_layers = qcfg.num_hidden_layers
    train_ids = set(range(n_layers - TRAIN_LAST_N, n_layers))
    prefixes = tuple(f"model.layers.{i}." for i in train_ids) + ("model.norm.",)
    n_train = 0
    for name, p in model.named_parameters():
        if name.startswith(prefixes):
            p.requires_grad_(True)
            n_train += p.numel()
    print(f"[QWEN-LANG] loaded copied={copied} layers={n_layers} "
          f"hidden={qcfg.hidden_size} vocab={qcfg.vocab_size} "
          f"trainable={n_train:,} ({n_train / 1e6:.1f}M) "
          f"total={sum(p.numel() for p in model.parameters()):,}", flush=True)
    return model


def build_opt(model, name):
    params = [p for p in model.parameters() if p.requires_grad]
    if name == "adafactor":
        return torch.optim.Adafactor(params, lr=1e-5, eps=(None, 1e-3),
                                     weight_decay=0.0, beta2_decay=-0.8)
    defaults = dict(lr=1e-5, beta=0.95, eps=1e-8, eps_w=1e-8,
                    weight_decay=0.0, rho=1.0, cap_max=1.0, block_min=1024)
    groups = build_blapo_groups(model, (), defaults)
    return BLAPO(groups, lr=1e-5, **{k: v for k, v in defaults.items() if k != "lr"})


def snapshot_trainable(model):
    return {n: p.detach().clone().cpu()
            for n, p in model.named_parameters() if p.requires_grad}


def restore_trainable(model, snap):
    with torch.no_grad():
        for n, p in model.named_parameters():
            if n in snap:
                p.copy_(snap[n].to(DEV, non_blocking=True))


def measure(model, name, snap):
    restore_trainable(model, snap)
    torch.manual_seed(SEED)
    torch.cuda.manual_seed_all(SEED)
    torch.cuda.empty_cache()
    torch.cuda.reset_peak_memory_stats()
    opt = build_opt(model, name)
    gen = torch.Generator(device=DEV).manual_seed(SEED)
    vocab = model.config.vocab_size
    dts, losses = [], []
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
        if 2 <= step <= STEPS + 1:
            losses.append(round(loss.item(), 5))
    peak = round(torch.cuda.max_memory_allocated() / 1e9, 3)
    del opt
    torch.cuda.empty_cache()
    return dict(arm=name, median=round(statistics.median(dts[2:]), 4),
                peak=peak, n=STEPS, losses=losses)


def main():
    assert torch.version.hip, "This benchmark is for the Windows ROCm box."
    print("[AB-QWEN-LANG] loading model...", flush=True)
    model = load_qwen_language()
    model.train()
    snap = snapshot_trainable(model)
    orders = {
        "order1": ["adafactor", "snor"],
        "order2": ["snor", "adafactor"],
    }
    r = {}
    for label, order in orders.items():
        r[label] = {}
        for name in order:
            m = measure(model, name, snap)
            r[label][name] = m
            print(f"[AB-QWEN-LANG] {label} {name:10s} median={m['median']}s "
                  f"peak={m['peak']}GB loss_last={m['losses'][-1]}", flush=True)
    deltas = []
    for label in orders:
        ad = r[label].get("adafactor")
        sn = r[label].get("snor")
        if ad and sn:
            deltas.append(round((sn["median"] - ad["median"]) / ad["median"] * 100, 3))
    la, lb = r["order1"]["adafactor"], r["order1"]["snor"]
    lmax = round(max(abs(a - b) for a, b in zip(la["losses"], lb["losses"])), 6)
    report = {
        "qwen3_vl_language_only": {
            "desc": ("Qwen3-VL-8B language tower only; vision excluded; "
                     f"last {TRAIN_LAST_N} decoder layers + final norm trainable; "
                     "20 steps; same seed/shape/trainable mask; only optimizer varies"),
            "orders": r,
            "deltas_percent_snor_vs_adafactor": deltas,
            "loss_max_abs_order1": lmax,
        }
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"[AB-QWEN-LANG] report {OUT}", flush=True)


if __name__ == "__main__":
    main()
