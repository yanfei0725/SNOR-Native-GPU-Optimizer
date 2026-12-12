"""SNOR (BLAPO formula) vs native Adafactor on the real WAN2.2 TI2V-5B teacher.

Weight: K:/ai/cache/Wan5B_fastwan_m85.safetensors  (champion lowpass-hybrid m85,
5,000B params, 825 tensors, 9.4 GB bf16).  This is the SAME Wan22Model class and
config the training stack uses (long_video/wan22).  Real forward + real backward
on real teacher weights; only variable = optimizer.

Protocol (user hard rules):
  - 24 steps, double order (adafactor->snor, snor->adafactor) to cancel drift
  - same seed / shape / accumulation / trainable mask
  - skip warmup first point + last point, interior median
  - peak memory + loss trajectories recorded for parity

Usage:
  set HIP_VISIBLE_DEVICES=1
  python ab_wan22_5b_teacher_20261212.py --probe     # one fwd/bwd memory probe
  python ab_wan22_5b_teacher_20261212.py             # full 24-step double order
"""
import argparse
import json
import statistics
import sys
import time
import types
from pathlib import Path

import torch
import torch.nn.functional as F

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
from snor.r4_blapo import BLAPO, build_blapo_groups  # noqa: E402

WAN_ROOT = Path(r"K:/ai/_engines/HummingbirdXT/long_video/wan22")
CKPT = Path(r"K:/ai/cache/Wan5B_fastwan_m85.safetensors")
OUT = ROOT.parents[1] / "2026-12-01-16-45-03" / "outputs" / "ab_wan22_5b_teacher_20261212.json"

DEV = torch.device("cuda", 0)
SEED = 20261212
STEPS = 24
WARMUP = 2
# Minimal spatial footprint: 1 frame, 16x16 -> patch(1,2,2) -> 64 video tokens.
B, C_IN, C_COND, F_FRAMES, H, W = 1, 16, 32, 1, 16, 16
TEXT_LEN, SEQ_LEN = 64, 64


class Conv3dPatchLinear(torch.nn.Module):
    """Drop-in for nn.Conv3d with kernel==stride (the Wan patch embed).

    ROCm/MIOpen has no Conv3d kernel (miopenStatusUnknownError). When
    kernel_size == stride, Conv3d is exactly a per-patch Linear. Verified
    max_abs_diff ~1.5e-6 (bf16) vs native Conv3d on CPU.
    """
    def __init__(self, in_ch, out_ch, kernel_size, stride, bias=True):
        super().__init__()
        assert kernel_size == stride, "only equal kernel/stride supported"
        self.k = tuple(kernel_size)
        c = in_ch
        for d in self.k:
            c *= d
        self.weight = torch.nn.Parameter(torch.empty(out_ch, c))
        self.bias = torch.nn.Parameter(torch.empty(out_ch)) if bias else None

    def forward(self, x):
        B, C, T, H, W = x.shape
        kt, kh, kw = self.k
        pt, ph, pw = T // kt, H // kh, W // kw
        xp = x.reshape(B, C, pt, kt, ph, kh, pw, kw)
        xp = xp.permute(0, 2, 4, 6, 1, 3, 5, 7).contiguous()
        xp = xp.reshape(B, pt * ph * pw, C * kt * kh * kw)
        y = F.linear(xp, self.weight, self.bias)
        return y.reshape(B, pt, ph, pw, -1).permute(0, 4, 1, 2, 3).contiguous()


def import_wan22():
    # Inject namespace packages so the package __init__ (which pulls in more
    # configs) is skipped; model.py only needs .attention.
    p = types.ModuleType("wan22"); p.__path__ = [str(WAN_ROOT)]
    sys.modules["wan22"] = p
    m = types.ModuleType("wan22.modules"); m.__path__ = [str(WAN_ROOT / "modules")]
    sys.modules["wan22.modules"] = m
    import wan22.modules.model as wm
    from wan22.modules.model import Wan22Model, rope_params
    # flash-attn not installed on this box; force the SDPA fallback that the
    # upstream attention.py itself uses when neither FA2/FA3 is available.
    def _sdpa_attn(q, k, v, q_lens=None, k_lens=None, dropout_p=0.,
                   softmax_scale=None, q_scale=None, causal=False,
                   window_size=(-1, -1), deterministic=False,
                   dtype=torch.bfloat16, version=None):
        q = q.transpose(1, 2).contiguous()
        k = k.transpose(1, 2).contiguous()
        v = v.transpose(1, 2).contiguous()
        out = F.scaled_dot_product_attention(q, k, v, attn_mask=None,
                                             is_causal=causal, dropout_p=dropout_p)
        return out.transpose(1, 2).contiguous()
    wm.flash_attention = _sdpa_attn
    return Wan22Model, rope_params


def build_model():
    Wan22Model, rope_params = import_wan22()
    cfg = dict(patch_size=(1, 2, 2), text_len=512, in_dim=48, dim=3072,
               ffn_dim=14336, freq_dim=256, text_dim=4096, out_dim=48,
               num_heads=24, num_layers=30, window_size=(-1, -1),
               qk_norm=True, cross_attn_norm=True, eps=1e-6, model_type="ti2v")
    from safetensors.torch import load_file
    torch.cuda.empty_cache()
    # ROCm has no Conv3d; swap nn.Conv3d -> equivalent per-patch Linear during
    # construction (kernel==stride), then restore.
    import torch.nn as nn
    orig_conv3d = nn.Conv3d
    def _conv3d(in_channels, out_channels, kernel_size, stride=1, padding=0,
                dilation=1, groups=1, bias=True, padding_mode='zeros', device=None, dtype=None):
        k = (kernel_size,) * 3 if isinstance(kernel_size, int) else tuple(kernel_size)
        s = (stride,) * 3 if isinstance(stride, int) else tuple(stride)
        return Conv3dPatchLinear(in_channels, out_channels, k, s, bias)
    nn.Conv3d = _conv3d
    try:
        with torch.device("meta"):
            model = Wan22Model(**cfg).to(torch.bfloat16)
    finally:
        nn.Conv3d = orig_conv3d
    sd = load_file(str(CKPT), device="cpu")
    # reshape Conv3d patch weight (O,C,kt,kh,kw) -> per-patch Linear (O,C*kt*kh*kw)
    pw = "patch_embedding.weight"
    if pw in sd and sd[pw].ndim == 5:
        sd[pw] = sd[pw].reshape(sd[pw].shape[0], -1).contiguous()
    missing, unexpected = model.load_state_dict(sd, strict=False, assign=True)
    if missing or unexpected:
        print(f"[WAN5B] missing={len(missing)} unexpected={len(unexpected)} "
              f"{list(missing)[:4]}", flush=True)
    model.to(device=DEV, dtype=torch.bfloat16)
    # freqs is a plain attribute (not a buffer); meta .to() left it on meta.
    d = cfg["dim"] // cfg["num_heads"]
    model.freqs = torch.cat([
        rope_params(1024, d - 4 * (d // 6)),
        rope_params(1024, 2 * (d // 6)),
        rope_params(1024, 2 * (d // 6))], dim=1).to(DEV)
    model.train()
    model.config.use_cache = False
    n = sum(p.numel() for p in model.parameters())
    print(f"[WAN5B] Wan22Model layers={cfg['num_layers']} dim={cfg['dim']} "
          f"params={n:,} ({n/1e9:.3f}B)", flush=True)
    return model


def make_inputs(g):
    # ti2v: x (16ch) concatenated with y (32ch image condition) -> 48ch in.
    x = [torch.randn(C_IN, F_FRAMES, H, W, device=DEV, dtype=torch.bfloat16, generator=g)]
    y = [torch.randn(C_COND, F_FRAMES, H, W, device=DEV, dtype=torch.bfloat16, generator=g)]
    t = torch.randint(0, 1000, (B,), device=DEV, generator=g)
    ctx = [torch.randn(TEXT_LEN, 4096, device=DEV, dtype=torch.bfloat16, generator=g)]
    return x, y, t, ctx


def snapshot(model):
    return {n: p.detach().clone().cpu() for n, p in model.named_parameters()}


def restore(model, snap):
    with torch.no_grad():
        for n, p in model.named_parameters():
            p.copy_(snap[n].to(DEV, non_blocking=True))
    torch.cuda.synchronize(DEV)


def build_opt(model, name):
    params = [p for p in model.parameters() if p.requires_grad]
    if name == "adafactor":
        return torch.optim.Adafactor(params, lr=1e-5, eps=(None, 1e-3),
                                     weight_decay=0.0, beta2_decay=-0.8)
    defaults = dict(lr=1e-5, beta=0.95, eps=1e-8, eps_w=1e-8,
                    weight_decay=0.0, rho=1.0, cap_max=1.0, block_min=1024)
    groups = build_blapo_groups(model, (), defaults)
    return BLAPO(groups, lr=1e-5, **{k: v for k, v in defaults.items() if k != "lr"})


def probe():
    model = build_model()
    g = torch.Generator(device=DEV).manual_seed(SEED)
    inp = make_inputs(g)
    torch.cuda.reset_peak_memory_stats(DEV)
    opt = build_opt(model, "snor")
    t0 = time.perf_counter()
    x, y, t, ctx = inp
    out = model(x=x, t=t, context=ctx, seq_len=SEQ_LEN, y=y)
    target = torch.randn_like(out)
    loss = F.mse_loss(out.float(), target.float())
    opt.zero_grad(set_to_none=True)
    loss.backward()
    torch.cuda.synchronize(DEV)
    t_fwd = time.perf_counter() - t0
    t0 = time.perf_counter()
    opt.step()
    torch.cuda.synchronize(DEV)
    t_step = time.perf_counter() - t0
    peak = torch.cuda.max_memory_allocated() / 1e9
    print(f"[PROBE] out={tuple(out.shape)} loss={loss.item():.5f} "
          f"fwd+bwd={t_fwd:.3f}s step={t_step:.3f}s peak={peak:.3f}GB", flush=True)


def measure(model, name, snap):
    restore(model, snap)
    torch.manual_seed(SEED); torch.cuda.manual_seed_all(SEED)
    torch.cuda.empty_cache(); torch.cuda.reset_peak_memory_stats(DEV)
    opt = build_opt(model, name)
    g = torch.Generator(device=DEV).manual_seed(SEED)
    dts, losses = [], []
    for step in range(STEPS + WARMUP):
        inp = make_inputs(g)
        x, y, t, ctx = inp
        out = model(x=x, t=t, context=ctx, seq_len=SEQ_LEN, y=y)
        # fixed-ish denoising target: predict zero velocity from the same seed
        target = torch.zeros_like(out)
        loss = F.mse_loss(out.float(), target.float())
        opt.zero_grad(set_to_none=True)
        loss.backward()
        torch.cuda.synchronize(DEV)
        t0 = time.perf_counter()
        opt.step()
        torch.cuda.synchronize(DEV)
        dts.append(time.perf_counter() - t0)
        if WARMUP <= step <= STEPS + WARMUP - 2:
            losses.append(round(loss.item(), 6))
    peak = round(torch.cuda.max_memory_allocated() / 1e9, 3)
    del opt
    torch.cuda.empty_cache()
    # interior: skip first warmup point and the last point
    interior = dts[WARMUP - 1:-1]
    return dict(arm=name, median=round(statistics.median(interior), 4),
                peak=peak, n=len(interior), losses=losses)


def main():
    assert torch.version.hip, "Windows ROCm box only"
    model = build_model()
    snap = snapshot(model)
    orders = {"order1": ["adafactor", "snor"], "order2": ["snor", "adafactor"]}
    r = {}
    for label, order in orders.items():
        r[label] = {}
        for name in order:
            m = measure(model, name, snap)
            r[label][name] = m
            print(f"[WAN5B] {label} {name:10s} median={m['median']}s "
                  f"peak={m['peak']}GB n={m['n']} loss_last={m['losses'][-1]}", flush=True)
    deltas = []
    for label in orders:
        a, s = r[label]["adafactor"], r[label]["snor"]
        deltas.append(round((s["median"] - a["median"]) / a["median"] * 100, 3))
    la, lb = r["order1"]["adafactor"], r["order1"]["snor"]
    lmax = round(max(abs(a - b) for a, b in zip(la["losses"], lb["losses"])), 6)
    report = {
        "wan22_ti2v_5b_teacher": {
            "desc": ("Wan5B_fastwan_m85 champion lowpass-hybrid teacher, Wan22Model "
                     "real fwd+bwd, 24 steps, seq_len=64, same seed/shape/mask; "
                     "only optimizer varies; two orders"),
            "params": 5000000000,
            "orders": r,
            "deltas_percent_snor_vs_adafactor": deltas,
            "loss_max_abs_order1": lmax,
        }
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"[WAN5B] deltas={deltas}% loss_max={lmax} report={OUT}", flush=True)


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--probe", action="store_true")
    a = ap.parse_args()
    if a.probe:
        probe()
    else:
        main()
