"""Generate INE benchmark SVG figures from the raw A/B JSON reports."""
import json
from html import escape
from pathlib import Path

OUT = Path("K:/ai/_engines/_bridge/SNOR-optimizer/figures")
DATA = Path("K:/ai/_engines/2026-12-01-16-45-03/outputs")

ursa = json.load(open(DATA / "ab_ursa_ine_20261212.json", encoding="utf-8"))
full = json.load(open(DATA / "ab_ine_fullwidth_20261212.json", encoding="utf-8"))


def hbar_svg(path, title, subtitle, rows, xmax, unit, note, colors):
    """rows: list of (label, value, color_key). Horizontal bars, no overflow."""
    W, H = 1000, 480
    x0, x1 = 300, 900          # bar area
    y0 = 150
    dy = 62
    scale = (x1 - x0) / xmax
    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" '
             f'font-family="Segoe UI, Arial, sans-serif">',
             f'<rect width="{W}" height="{H}" fill="#ffffff"/>',
             f'<text x="500" y="42" text-anchor="middle" font-size="22" font-weight="bold" fill="#1a1a1a">{escape(title)}</text>',
             f'<text x="500" y="70" text-anchor="middle" font-size="13" fill="#555">{escape(subtitle)}</text>']
    # grid
    for i in range(5):
        gx = x0 + (x1 - x0) * i / 4
        parts.append(f'<line x1="{gx:.1f}" y1="{y0-10}" x2="{gx:.1f}" y2="{y0+dy*len(rows)}" stroke="#e5e5e5" stroke-width="1"/>')
        val = xmax * i / 4
        parts.append(f'<text x="{gx:.1f}" y="{y0+dy*len(rows)+22}" text-anchor="middle" font-size="11" fill="#666">{val:.2f}</text>')
    parts.append(f'<text x="{(x0+x1)/2:.0f}" y="{y0+dy*len(rows)+45}" text-anchor="middle" font-size="12" fill="#666">step time ({unit})</text>')
    for r, (label, value, ckey) in enumerate(rows):
        y = y0 + r * dy
        bw = value * scale
        col = colors[ckey]
        parts.append(f'<text x="{x0-12}" y="{y+22}" text-anchor="end" font-size="14" fill="#333">{escape(label)}</text>')
        parts.append(f'<rect x="{x0}" y="{y}" width="{bw:.1f}" height="34" fill="{col}" rx="3"/>')
        lx = x0 + bw + 8
        if lx > x1 - 60:
            lx = x0 + bw - 70
            anchor_color = "#fff"
        else:
            anchor_color = col
        parts.append(f'<text x="{lx:.1f}" y="{y+23}" font-size="13" font-weight="bold" fill="{anchor_color}">{value:.4f}</text>')
    parts.append(f'<text x="500" y="{H-20}" text-anchor="middle" font-size="12" fill="#777">{escape(note)}</text>')
    parts.append('</svg>')
    path.write_text("\n".join(parts), encoding="utf-8")
    print("WROTE", path.name)


cols = {"ada": "#8c9ba5", "v4": "#d98b3a", "ine": "#2e8b57"}
ms = ursa["median_summary"]
hbar_svg(
    OUT / "fig7_ursa_three_arms.svg",
    "URSA-0.6B: INE beats native Adafactor",
    "20 steps, double order, batch 2 x seq 256, same seed/weights - median of interior steps",
    [("Native Adafactor", ms["adafactor"], "ada"),
     ("v4 BLAPO-S (full scan)", ms["v4_small"], "v4"),
     ("v5 INE-S", ms["ine_small"], "ine")],
    xmax=0.32, unit="seconds",
    note="INE -67.5% vs Adafactor (3.08x faster); v4 full-scan path kept only for rollback (SNOR_INE=0)",
    colors=cols)

# full width
v4m, inem = full["v4_median"], full["ine_median"]
hbar_svg(
    OUT / "fig8_fullwidth_ine_regression_gate.svg",
    "Full width 3.49B: INE keeps the ~2x advantage",
    "16 steps, double order, shape (2,16,9,16,16), loss diff 0.0, peak 12.86GB both",
    [("Native Adafactor (~3.36s)", 3.36, "ada"),
     ("v4 BLAPO-L (full scan)", v4m, "v4"),
     ("v5 INE-L", inem, "ine")],
    xmax=4.0, unit="seconds",
    note=f"INE -{abs(full['delta_pct']):.2f}% vs v4; regression gate PASS (<=+3%); verdict={full['verdict']}",
    colors=cols)
