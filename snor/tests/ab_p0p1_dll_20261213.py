"""A/B: BLAPO native kernel before vs after the 2026-12-13 eps/fusion rewrite.

The two arms are the SAME Python driver, the SAME seed/shape/accum and the SAME
BLAPO math; the only variable is the compiled `blapo_ffi.dll`:

  old = snor/native/_bak_p0p1_20261213/blapo_ffi.dll
        (inv = rsqrt(vhat+eps), i.e. missing the contract's second eps;
         two sqrt in the threshold; per-element gc*inv)
  new = snor/native/blapo_ffi.dll
        (inv = rsqrt(vhat+2eps) per SHARED_NUMERICAL_CONTRACT.md:69;
         squared-domain threshold; fused lambda)

Protocol (user hard rules): 20 steps, double order, skip warmup first point and
the last point, interior median. Real URSA-0.6B transformer, real fwd+bwd.

Usage:
  set HIP_VISIBLE_DEVICES=1
  python snor/tests/ab_p0p1_dll_20261213.py --tag old
  python snor/tests/ab_p0p1_dll_20261213.py --tag new
"""
from __future__ import annotations

import argparse
import json
import statistics
import sys
import time
from pathlib import Path

import torch
import torch.nn.functional as F

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
from snor.r4_blapo import BLAPO, build_blapo_groups  # noqa: E402

URSA = Path(r"K:/ai/cache/huggingface/hub/models--BAAI--URSA-0.6B-FSQ320/transformer")
OUT_DIR = ROOT / "data"
DEV = torch.device("cuda", 0)
SEED = 20261213
STEPS = 20
WARMUP = 2
SEQ = 256
BATCH = 2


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


def make_opt(model):
    defaults = dict(lr=1e-5, beta=0.95, eps=1e-8, eps_w=1e-8, weight_decay=0.0,
                    rho=1.0, cap_max=1.0, block_min=1024)
    groups = build_blapo_groups(model, (), defaults)
    return BLAPO(groups, lr=1e-5, **{k: v for k, v in defaults.items() if k != "lr"})


def run_once(model, opt, step_seed):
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


def arm(model, opt, tag):
    dts, losses = [], []
    for i in range(STEPS):
        dt, ls = run_once(model, opt, SEED + i)
        dts.append(dt)
        losses.append(ls)
    # skip cold start (first WARMUP) and last point
    core = dts[WARMUP:-1]
    return dict(tag=tag, median=statistics.median(core), mean=statistics.mean(core),
                n_core=len(core), dts=[round(x, 5) for x in dts],
                losses=[round(x, 6) for x in losses],
                param_norm=float(sum(float(p.detach().float().pow(2).sum()) for p in model.parameters()) ** 0.5))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tag", required=True, help="old / new（写进报告名）")
    args = ap.parse_args()
    assert torch.version.hip, "ROCm only"

    from snor.blapo_native import native_available
    dll = ROOT / "snor" / "native" / "blapo_ffi.dll"
    st = dll.stat()
    dll_tag = f"{st.st_size}B@{int(st.st_mtime)}"
    print(f"[dll] available={native_available()} file={dll_tag}", flush=True)

    report = {}
    for order_name, order in (("order1", "ab"), ("order2", "ba")):
        model = load_ursa()
        opt = make_opt(model)
        arms = {}
        for a in order:
            if a == "a":
                arms["arm1"] = arm(model, opt, "arm1")
            else:
                arms["arm2"] = arm(model, opt, "arm2")
        report[order_name] = arms
        print(f"[{order_name}] arm1={arms['arm1']['median']:.5f}s "
              f"arm2={arms['arm2']['median']:.5f}s", flush=True)

    # 双序内两臂都跑同一个 DLL，用来估计噪声地板
    noise = []
    for o in report.values():
        noise.append(abs(o["arm1"]["median"] - o["arm2"]["median"]) / o["arm1"]["median"] * 100)
    all_med = [v["median"] for o in report.values() for v in o.values()]
    out = dict(tag=args.tag, dll=dll_tag,
               median=statistics.median(all_med), noise_pct=round(max(noise), 3),
               orders=report)
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    p = OUT_DIR / f"ab_p0p1_dll_20261213_{args.tag}.json"
    p.write_text(json.dumps(out, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"[done] median={out['median']:.5f}s noise={out['noise_pct']:.3f}% -> {p}", flush=True)


if __name__ == "__main__":
    main()
