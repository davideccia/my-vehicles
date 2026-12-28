#!/usr/bin/env python3
"""Outline the 'My Vehicles' wordmark from Space Grotesk (OFL) into SVG paths.

No live <text>: glyphs are converted to filled outlines so the wordmark is
font-independent. Cap height is normalised to `cap` units, baseline at y=0,
y-down (glyph bodies sit above the baseline at negative y).
"""
import os
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.recordingPen import DecomposingRecordingPen

FONT = os.path.join(os.path.dirname(__file__), "fonts", "SpaceGrotesk-var.ttf")
TEXT = "My Vehicles"
WEIGHT = 500
TRACKING = 0.02  # em, optical spacing


def load_font():
    font = TTFont(FONT)
    if "fvar" in font:
        instantiateVariableFont(font, {"wght": WEIGHT}, inplace=True)
    return font


def wordmark_path(font, cap=150.0, tracking_em=TRACKING):
    """Return (path_d, width, cap, ascent, descent) in y-down units, baseline y=0."""
    upm = font["head"].unitsPerEm
    cap_h = getattr(font["OS/2"], "sCapHeight", None) or int(upm * 0.7)
    scale = cap / cap_h
    cmap = font.getBestCmap()
    gs = font.getGlyphSet()
    hmtx = font["hmtx"]
    x = 0.0
    parts = []
    tracking = tracking_em * upm * scale
    for ch in TEXT:
        gname = cmap.get(ord(ch))
        if gname is None:
            continue
        adv, lsb = hmtx[gname]
        glyph = gs[gname]
        if ch != " ":
            rec = DecomposingRecordingPen(gs)
            glyph.draw(rec)
            pen = SVGPathPen(gs)
            tpen = TransformPen(pen, (scale, 0, 0, -scale, x, 0))
            rec.replay(tpen)
            d = pen.getCommands()
            if d:
                parts.append(d)
        x += adv * scale + tracking
    width = x - tracking  # drop trailing tracking
    ascent = cap
    descent = getattr(font["OS/2"], "sTypoDescender", -int(upm * 0.2)) * scale
    return " ".join(parts), width, cap, ascent, descent


def standalone_svg(path_d, width, cap, descent, fill="#1E2A30", pad=10):
    # bbox: x[0,width], y[-cap, -descent] (descent negative -> below baseline)
    top = -cap
    bottom = -descent
    h = bottom - top
    vb_w = width + 2 * pad
    vb_h = h + 2 * pad
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {vb_w:.1f} {vb_h:.1f}" '
        f'role="img" aria-labelledby="t">\n'
        f'  <title id="t">My Vehicles</title>\n'
        f'  <g transform="translate({pad},{pad - top:.1f})">\n'
        f'    <path fill="{fill}" d="{path_d}"/>\n'
        f'  </g>\n'
        f'</svg>\n'
    )


if __name__ == "__main__":
    font = load_font()
    d, w, cap, asc, desc = wordmark_path(font)
    out = os.path.join(os.path.dirname(__file__), "..", "kit", "wordmark")
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, "my-vehicles-wordmark-ink.svg"), "w") as fh:
        fh.write(standalone_svg(d, w, cap, desc))
    print(f"wordmark width={w:.1f} cap={cap} descent={desc:.1f}")
    print("wrote kit/wordmark/my-vehicles-wordmark-ink.svg")
