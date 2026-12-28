#!/usr/bin/env python3
"""Generate the M-tornante mark in alternative palettes + a comparison sheet.

Palettes from research/inspirazione-logo.md (P1 verde officina, P2 terracotta),
shown next to the current ink+amber equity. Assets land in kit/palettes/<name>/.
"""
import os
from build_mark import mark_path, POINTS

ROOT = os.path.join(os.path.dirname(__file__), "..")
H = 18
xs = [p[0] for p in POINTS]; ys = [p[1] for p in POINTS]
X0, X1 = min(xs) - H, max(xs) + H
Y0, Y1 = min(ys) - H, max(ys) + H
CX, CY = (X0 + X1) / 2, (Y0 + Y1) / 2
SW = X1 - X0

PALETTES = {
    "attuale": dict(label="Attuale · ink + ambra", light="#F1EEE8", mark="#1E2A30",
                    tile="#1E2A30", tilemark="#F1EEE8", accent="#F2A93B"),
    "verde": dict(label="Verde officina", light="#FAF6EE", mark="#2E6B4E",
                  tile="#2E6B4E", tilemark="#FAF6EE", accent="#E8A13A"),
    "terracotta": dict(label="Terracotta", light="#FBF7F1", mark="#E4573D",
                       tile="#E4573D", tilemark="#FBF7F1", accent="#7FA98C"),
}


def symbol_svg(fill, size=256):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" '
            f'width="{size}" height="{size}"><path fill="{fill}" d="{mark_path()}"/></svg>')


def tile_svg(bg, fg, rounded=True, frac=0.62, dashes=True):
    s = (256 * frac) / SW
    tx = 128 - CX * s; ty = 128 - CY * s
    rx = ' rx="56"' if rounded else ''
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" '
            f'width="256" height="256"><rect width="256" height="256"{rx} fill="{bg}"/>'
            f'<g transform="translate({tx:.2f},{ty:.2f}) scale({s:.4f})">'
            f'<path fill="{fg}" d="{mark_path(dashes=dashes)}"/></g></svg>')


def main():
    for name, p in PALETTES.items():
        d = os.path.join(ROOT, "kit", "palettes", name)
        os.makedirs(d, exist_ok=True)
        open(os.path.join(d, "symbol.svg"), "w").write(symbol_svg(p["mark"]))
        open(os.path.join(d, "symbol-reversed.svg"), "w").write(symbol_svg(p["tilemark"]))
        open(os.path.join(d, "app-icon-rounded.svg"), "w").write(tile_svg(p["tile"], p["tilemark"]))
        open(os.path.join(d, "app-icon-square.svg"), "w").write(tile_svg(p["tile"], p["tilemark"], rounded=False))
        print("wrote kit/palettes/" + name)

    # comparison HTML (self-contained, inline SVG)
    cols = []
    for name, p in PALETTES.items():
        sw = "".join(
            f'<div class="sw"><span style="background:{c}"></span><code>{c}</code></div>'
            for c in (p["mark"], p["light"], p["tile"], p["accent"]))
        cols.append(f'''
        <div class="col">
          <h2>{p["label"]}</h2>
          <div class="icon">{tile_svg(p["tile"], p["tilemark"])}</div>
          <div class="row">
            <div class="cell light" style="background:{p['light']}">{symbol_svg(p['mark'])}</div>
            <div class="cell dark" style="background:{p['tile']}">{symbol_svg(p['tilemark'])}</div>
          </div>
          <div class="sws">{sw}</div>
        </div>''')
    html = f'''<!doctype html><html lang="it"><head><meta charset="utf-8">
<style>
 body{{font-family:-apple-system,Helvetica,Arial,sans-serif;margin:0;background:#fff;color:#1E2A30}}
 .wrap{{max-width:1180px;margin:0 auto;padding:40px}}
 h1{{font-size:26px;margin:0 0 4px}} .sub{{color:#666;margin:0 0 28px}}
 .cols{{display:grid;grid-template-columns:repeat(3,1fr);gap:28px}}
 .col h2{{font-size:17px;margin:0 0 14px}}
 .icon svg{{width:150px;height:150px;border-radius:34px;box-shadow:0 6px 20px rgba(0,0,0,.12)}}
 .row{{display:flex;gap:12px;margin:18px 0}}
 .cell{{flex:1;border-radius:14px;display:flex;align-items:center;justify-content:center;padding:18px}}
 .cell svg{{width:84px;height:84px}}
 .sws{{display:grid;grid-template-columns:1fr 1fr;gap:8px}}
 .sw{{display:flex;align-items:center;gap:8px;font-size:12px}}
 .sw span{{width:22px;height:22px;border-radius:6px;border:1px solid rgba(0,0,0,.1)}}
 code{{color:#444}}
</style></head><body><div class="wrap">
<h1>My Vehicles — confronto palette</h1>
<p class="sub">Stesso segno M-tornante, tre palette. Icona app · segno su chiaro · reversed.</p>
<div class="cols">{''.join(cols)}</div>
</div></body></html>'''
    open(os.path.join(ROOT, "palette-confronto.html"), "w").write(html)
    print("wrote palette-confronto.html")


if __name__ == "__main__":
    main()
