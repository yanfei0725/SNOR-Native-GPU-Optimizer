"""A/B matrix for the 2026-12-13 kernel variants (single-variable pairs).

Arms are the SAME Python driver, seed, shape, accumulation and BLAPO math.
The only variable is which compiled DLL is loaded (SNOR_BLAPO_DLL).

Variants (see build_blapo_ffi_variant.bat):
  v0_base  INE atomic+clear, no wd0 skip, no squared trust radius   (baseline)
  v1_ine   + INE exclusive store + touched-group reduction
  v2_wd0   v1 + weight_decay==0 update simplification
  v3_tsq   v1 + trust-radius squared domain
  v4_all   v1 + v2 + v3

Reported per variant:
  numeric   -- 5-step weight fingerprint (sha256 of bf16 bytes) and loss trace,
               so equivalence claims are checked, not assumed
  timing    -- 20 steps, double order, interior median (user hard protocol)

Usage:
  set HIP_VISIBLE_DEVICES=1
  python snor/tests/ab_variants_20261213.py --tag v2_wd0
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import statistics
import sys
import time
from pathlib import Path

import torch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

URSA = Path(r"K:/ai/cache/huggingface/hub/models--BAAI--URSA-0.6B-FSQ320/transformer")
OUT_DIR = ROOT / "data"
DEV = torch.device("cuda", 0)
SEED = 20261213
STEPS = 20
WARMUP = 2
SEQ = 256
BATCH = 2
FP_STEPS = 5


def load_ursa():
    from safetensors.torch import load_file
    from transformers import Qwen3Config, Qwen3ForCausalLM

    cfg = json.load(open(URSA / "config.json", encoding="utf-8"))
    qcfg = Qwen3Config(
        hidden_size=cfg["hidden_size"], intermediate_size=cfg["intermediate_size"],
        num_hidden_layers=cfg["num_hidden_layers"],
        num_attention_heads=cfg["num_attention_heads"],
        num_key_value_heads=cfg["num_key_value_heads"],
        head_dim=128, vocab_size=cfg["vocab_size"], max_position_embeddings=4096,
        rms_norm_eps=1e-6, attention_bias=False, tie_word_embeddings=False,
    )
    model = Qwen3ForCausalLM(qcfg).to(DEV).to(torch.bfloat16)
    sd = load_file(str(URSA / "diffusion_pytorch_model.safetensors"))
    sd.pop("lm_head.weight", None)
    model.load_state_dict(sd, strict=False)
    model.lm_head.weight = model.model.embed_tokens.weight
    model.config.use_cache = False
    model.train()
    return model


def make_opt(model, weight_decay: float):
    from snor.r4_blapo import BLAPO, build_blapo_groups

    defaults = dict(lr=1e-5, beta=0.95, eps=1e-8, eps_w=1e-8,
                    weight_decay=weight_decay, rho=1.0, cap_max=1.0, block_min=1024)
    groups = build_blapo_groups(model, (), defaults)
    return BLAPO(groups, lr=1e-5, **{k: v for k, v in defaults.items() if k != "lr"})


def fingerprint(model) -> str:
    h = hashlib.sha256()
    for n, p in sorted(model.named_parameters()):
        h.update(n.encode())
        h.update(p.detach().to(torch.bfloat16).cpu().contiguous().view(torch.uint8).numpy().tobytes())
    return h.hexdigest()[:32]


def step_once(model, opt, step_seed):
    g = torch.Generator(device=DEV).manual_seed(step_seed)
    ids = torch.randint(0, 1000, (BATCH, SEQ), device=DEV, generator=g)
    out = model(input_ids=ids, labels=ids)
    loss = out.loss
    opt.zero_grad(set_to_none=True)
    loss.backward()
    torch.cuda.synchronize(DEV)
    t0 = time.perf_counter()
    opt.step()
    torch.cuda.synchronize(DEV)
    return time.perf_counter() - t0, float(loss.detach())


def numeric_pass(tag: str):
    """5 steps from a fresh model, fixed seed, weight_decay=0 (exercises wd0)."""
    model = load_ursa()
    opt = make_opt(model, 0.0)
    losses = []
    for i in range(FP_STEPS):
        _, ls = step_once(model, opt, SEED + i)
        losses.append(round(ls, 8))
    fp0 = fingerprint(model)

    # second pass with non-zero weight decay: the wd0 fast path must NOT trigger
    model = load_ursa()
    opt = make_opt(model, 0.01)
    losses_wd = []
    for i in range(FP_STEPS):
        _, ls = step_once(model, opt, SEED + i)
        losses_wd.append(round(ls, 8))
    fp1 = fingerprint(model)
    return dict(fp_wd0=fp0, fp_wd001=fp1, loss_wd0=losses, loss_wd001=losses_wd)


def timing_pass(tag: str):
    report = {}
    for order_name, order in (("order1", "ab"), ("order2", "ba")):
        model = load_ursa()
        opt = make_opt(model, 0.0)
        arms = {}
        for a in order:
            dts, losses = [], []
            for i in range(STEPS):
                dt, ls = step_once(model, opt, SEED + i)
                dts.append(dt)
                losses.append(ls)
            core = dts[WARMUP:-1]
            arms[f"arm{a}"] = dict(median=statistics.median(core),
                                   n_core=len(core),
                                   dts=[round(x, 5) for x in dts],
                                   losses=[round(x, 6) for x in losses])
        report[order_name] = arms
        print(f"[{order_name}] arm_a={arms['arma']['median']:.5f}s "
              f"arm_b={arms['armb']['median']:.5f}s", flush=True)
    noise = [abs(o["arma"]["median"] - o["armb"]["median"]) / o["arma"]["median"] * 100
             for o in report.values()]
    all_med = [v["median"] for o in report.values() for v in o.values()]
    return dict(median=statistics.median(all_med), noise_pct=round(max(noise), 3),
                orders=report)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tag", required=True)
    ap.add_argument("--dll", default=None)
    args = ap.parse_args()
    assert torch.version.hip, "ROCm only"

    if args.dll:
        os.environ["SNOR_BLAPO_DLL"] = str(Path(args.dll).resolve())
    from snor.blapo_native import native_available

    dll = Path(os.environ.get("SNOR_BLAPO_DLL",
                              ROOT / "snor" / "native" / "blapo_ffi.dll"))
    st = dll.stat()
    dll_tag = f"{dll.name}:{st.st_size}B@{int(st.st_mtime)}"
    print(f"[dll] {dll_tag} available={native_available()}", flush=True)

    num = numeric_pass(args.tag)
    print(f"[numeric] fp_wd0={num['fp_wd0']} fp_wd0.01={num['fp_wd001']}", flush=True)

    tim = timing_pass(args.tag)

    out = dict(tag=args.tag, dll=dll_tag, median=tim["median"],
               noise_pct=tim["noise_pct"], numeric=num, orders=tim["orders"])
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    p = OUT_DIR / f"ab_variants_20261213_{args.tag}.json"
    p.write_text(json.dumps(out, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"[done] {args.tag} median={out['median']:.5f}s noise={out['noise_pct']:.3f}% -> {p}",
          flush=True)


if __name__ == "__main__":
    main()
