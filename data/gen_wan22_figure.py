"""Generate fig10 (WAN2.2 TI2V-5B teacher A/B) in the repo's SVG style."""
import json
from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
data = json.loads((ROOT / "data/ab_wan22_5b_teacher_20261212.json").read_text(encoding="utf-8"))
r = data["wan22_ti2v_5b_teacher"]
o1, o2 = r["orders"]["order1"], r["orders"]["order2"]
ada = statistics_median = (o1["adafactor"]["median"] + o2["adafactor"]["median"]) / 2
snr = (o1["snor"]["median"] + o2["snor"]["median"]) / 2
delta = (snr - ada) / ada * 100
speedup = ada / snr

W, H = 1000, 560
s = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" font-family="Segoe UI, Arial, sans-serif">',
     f'<rect width="{W}" height="{H}" fill="#ffffff"/>',
     '<text x="500" y="38" text-anchor="middle" font-size="22" font-weight="bold" fill="#1a1a1a">WAN2.2 TI2V-5B teacher: SNOR vs Adafactor</text>',
     '<text x="500" y="63" text-anchor="middle" font-size="13" fill="#555">Real Wan22Model fwd+bwd, 5.000B params, 24 steps, double order, same seed/shape; only optimizer varies</text>']

# Panel 1: step-time bars, x0=300, xmax=5.0s -> 558px width
x0, xmax, span = 300.0, 5.0, 558.0
def bw(v): return v / xmax * span
for i in range(0, 6):
    x = x0 + bw(i)
    s.append(f'<line x1="{x:.1f}" y1="100" x2="{x:.1f}" y2="330" stroke="#e5e5e5" stroke-width="1"/>')
    s.append(f'<text x="{x:.1f}" y="348" text-anchor="middle" font-size="11" fill="#666">{i}</text>')
s.append('<text x="580" y="370" text-anchor="middle" font-size="12" fill="#666">optimizer step time (seconds, lower is better)</text>')
rows = [
    ("Adafactor  order1", o1["adafactor"]["median"], "#8c9ba5", False),
    ("Adafactor  order2", o2["adafactor"]["median"], "#8c9ba5", False),
    ("SNOR  order1", o1["snor"]["median"], "#2e8b57", False),
    ("SNOR  order2", o2["snor"]["median"], "#2e8b57", False),
    ("Adafactor  median", ada, "#5b6b75", True),
    ("SNOR  median", snr, "#1e7a4a", True),
]
y = 118
for label, v, col, bold in rows:
    w = bw(v)
    s.append(f'<text x="{x0-12:.1f}" y="{y+22}" text-anchor="end" font-size="13" font-weight="{"bold" if bold else "normal"}" fill="#333">{escape(label)}</text>')
    s.append(f'<rect x="{x0:.1f}" y="{y}" width="{w:.1f}" height="26" fill="{col}" rx="3"/>')
    lx = x0 + w + 8
    anchor = "#fff" if w > 430 else col
    s.append(f'<text x="{lx:.1f}" y="{y+19}" font-size="12" font-weight="bold" fill="{anchor}">{v:.4f}</text>')
    y += 38
s.append(f'<text x="500" y="400" text-anchor="middle" font-size="14" font-weight="bold" fill="#1e7a4a">SNOR {delta:.1f}% vs Adafactor  ({speedup:.2f}x faster), both orders agree</text>')

# Panel 2: loss trajectory parity first 12 steps (order1)
la, ls = o1["adafactor"]["losses"][:12], o1["snor"]["losses"][:12]
allv = la + ls
lo, hi = min(allv) - 0.05, max(allv) + 0.05
px0, px1, py0, py1 = 90, 470, 440, 520
def X(i): return px0 + (px1 - px0) * i / (len(la) - 1)
def Y(v): return py1 - (py1 - py0) * (v - lo) / (hi - lo)
s.append('<text x="280" y="425" text-anchor="middle" font-size="15" font-weight="bold" fill="#1a1a1a">Loss trajectory (order1, first 12 steps)</text>')
s.append(f'<line x1="{px0}" y1="{py0}" x2="{px0}" y2="{py1}" stroke="#888" stroke-width="2"/>')
s.append(f'<line x1="{px0}" y1="{py1}" x2="{px1}" y2="{py1}" stroke="#888" stroke-width="2"/>')
for vals, col, name in ((la, "#8c9ba5", "Adafactor"), (ls, "#2e8b57", "SNOR")):
    pts = " ".join(f"{X(i):.1f},{Y(v):.1f}" for i, v in enumerate(vals))
    s.append(f'<polyline points="{pts}" fill="none" stroke="{col}" stroke-width="2"/>')
    for i, v in enumerate(vals):
        s.append(f'<circle cx="{X(i):.1f}" cy="{Y(v):.1f}" r="2.4" fill="{col}"/>')
s.append(f'<text x="{px1+10}" y="{Y(la[-1]):.1f}" font-size="11" fill="#8c9ba5">Adafactor</text>')
s.append(f'<text x="{px1+10}" y="{Y(ls[-1])+14:.1f}" font-size="11" fill="#2e8b57">SNOR</text>')
s.append(f'<text x="280" y="548" text-anchor="middle" font-size="11" fill="#777">loss_max_abs={r["loss_max_abs_order1"]:.4f} (different formulas; not convergence evidence)</text>')
s.append('</svg>')
out = ROOT / "figures/fig10_wan22_5b_teacher.svg"
out.write_text("\n".join(s), encoding="utf-8")
print("WROTE", out.name)
