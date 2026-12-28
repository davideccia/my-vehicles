#!/usr/bin/env python3
"""Compose horizontal and stacked lockups from the M symbol + wordmark."""
import os
from build_mark import mark_path, POINTS
from build_wordmark import load_font, wordmark_path

OUT = os.path.join(os.path.dirname(__file__), "..", "kit", "lockups")
os.makedirs(OUT, exist_ok=True)

INK = "#1E2A30"
WHITE = "#FFFFFF"

# native symbol bbox
xs = [p[0] for p in POINTS]
ys = [p[1] for p in POINTS]
H = 36 / 2
SYM_X0, SYM_X1 = min(xs) - H, max(xs) + H
SYM_Y0, SYM_Y1 = min(ys) - H, max(ys) + H
SYM_W, SYM_H = SYM_X1 - SYM_X0, SYM_Y1 - SYM_Y0


def svg(vb_w, vb_h, body, title):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {vb_w:.1f} {vb_h:.1f}" '
        f'role="img" aria-labelledby="t">\n  <title id="t">{title}</title>\n'
        f'{body}\n</svg>\n'
    )


def horizontal(fill=INK, sym_h=160, cap=120, gap=40, pad=24):
    font = load_font()
    wd, ww, _, _, desc = wordmark_path(font, cap=cap)
    s = sym_h / SYM_H
    sym_w = SYM_W * s
    Hh = sym_h + 2 * pad
    cy = Hh / 2
    sym_tx, sym_ty = pad - SYM_X0 * s, cy - sym_h / 2 - SYM_Y0 * s
    baseline = cy + cap / 2
    wm_tx = pad + sym_w + gap
    W = wm_tx + ww + pad
    body = (
        f'  <g id="symbol" transform="translate({sym_tx:.2f},{sym_ty:.2f}) scale({s:.4f})">\n'
        f'    <path fill="{fill}" d="{mark_path()}"/>\n  </g>\n'
        f'  <g id="wordmark" transform="translate({wm_tx:.2f},{baseline:.2f})">\n'
        f'    <path fill="{fill}" d="{wd}"/>\n  </g>'
    )
    return svg(W, Hh, body, "My Vehicles")


def stacked(fill=INK, sym_h=180, cap=110, gap=44, pad=24):
    font = load_font()
    wd, ww, _, _, desc = wordmark_path(font, cap=cap)
    s = sym_h / SYM_H
    sym_w = SYM_W * s
    W = max(sym_w, ww) + 2 * pad
    sym_tx = (W - sym_w) / 2 - SYM_X0 * s
    sym_ty = pad - SYM_Y0 * s
    wm_tx = (W - ww) / 2
    baseline = pad + sym_h + gap + cap
    desc_h = -desc * (cap / 150.0)
    Hh = baseline + desc_h + pad
    body = (
        f'  <g id="symbol" transform="translate({sym_tx:.2f},{sym_ty:.2f}) scale({s:.4f})">\n'
        f'    <path fill="{fill}" d="{mark_path()}"/>\n  </g>\n'
        f'  <g id="wordmark" transform="translate({wm_tx:.2f},{baseline:.2f})">\n'
        f'    <path fill="{fill}" d="{wd}"/>\n  </g>'
    )
    return svg(W, Hh, body, "My Vehicles")


if __name__ == "__main__":
    files = {
        "lockup-horizontal-ink.svg": horizontal(INK),
        "lockup-horizontal-white.svg": horizontal(WHITE),
        "lockup-stacked-ink.svg": stacked(INK),
        "lockup-stacked-white.svg": stacked(WHITE),
    }
    for name, content in files.items():
        with open(os.path.join(OUT, name), "w") as fh:
            fh.write(content)
        print("wrote kit/lockups/" + name)
