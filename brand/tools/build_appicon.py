#!/usr/bin/env python3
"""App-icon assets: Android adaptive layers + square/rounded/favicon sources.

Android adaptive: 108dp viewport, logo kept inside the 66dp safe zone
(research: developer.android.com adaptive icon guidance). Monochrome layer is a
single silhouette for Android 13+ themed icons.
"""
import os
from build_mark import mark_path, POINTS

ROOT = os.path.join(os.path.dirname(__file__), "..", "kit")
AND = os.path.join(ROOT, "android", "res")
ICON = os.path.join(ROOT, "icon")
for d in (os.path.join(AND, "drawable"), os.path.join(AND, "mipmap-anydpi-v26"),
          os.path.join(AND, "values"), ICON):
    os.makedirs(d, exist_ok=True)

INK = "#1E2A30"
CREAM = "#F1EEE8"
H = 18
xs = [p[0] for p in POINTS]; ys = [p[1] for p in POINTS]
X0, X1 = min(xs) - H, max(xs) + H
Y0, Y1 = min(ys) - H, max(ys) + H
CX, CY = (X0 + X1) / 2, (Y0 + Y1) / 2
SW, SH = X1 - X0, Y1 - Y0


def place(target_w, canvas, dashes=True, width=36):
    s = target_w / SW
    tx = canvas / 2 - CX * s
    ty = canvas / 2 - CY * s
    return s, tx, ty, mark_path(width=width, dashes=dashes)


def tile_svg(name, rounded, mark_dashes=True, fg=CREAM, bg=INK, frac=0.62):
    s, tx, ty, d = place(256 * frac, 256, dashes=mark_dashes)
    rx = ' rx="56"' if rounded else ''
    body = (
        f'  <rect x="0" y="0" width="256" height="256"{rx} fill="{bg}"/>\n'
        f'  <g transform="translate({tx:.2f},{ty:.2f}) scale({s:.4f})">\n'
        f'    <path fill="{fg}" d="{d}"/>\n  </g>'
    )
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" '
           f'width="256" height="256" role="img" aria-labelledby="t">\n'
           f'  <title id="t">My Vehicles</title>\n{body}\n</svg>\n')
    with open(os.path.join(ICON, name), "w") as fh:
        fh.write(svg)
    print("wrote kit/icon/" + name)


# Square full-bleed (Play 512 / Apple 1024 source) and rounded preview.
tile_svg("app-icon-square.svg", rounded=False)
tile_svg("app-icon-rounded.svg", rounded=True)
# Favicon source: bold M (no dashes) on ink tile -> reads on light & dark tabs.
tile_svg("favicon-source.svg", rounded=True, mark_dashes=False, frac=0.66)


def android_vector(path_d, fill, s, tx, ty, viewport=108):
    return (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
        f'    android:width="108dp" android:height="108dp"\n'
        f'    android:viewportWidth="{viewport}" android:viewportHeight="{viewport}">\n'
        f'    <group android:scaleX="{s:.5f}" android:scaleY="{s:.5f}"\n'
        f'        android:translateX="{tx:.3f}" android:translateY="{ty:.3f}">\n'
        f'        <path android:fillColor="{fill}" android:pathData="{path_d}"/>\n'
        '    </group>\n'
        '</vector>\n'
    )


# Foreground: dashed cream M, ~60dp wide inside the 66dp safe zone.
s, tx, ty, d = place(60, 108, dashes=True)
with open(os.path.join(AND, "drawable", "ic_launcher_foreground.xml"), "w") as fh:
    fh.write(android_vector(d, CREAM, s, tx, ty))
# Monochrome: bold single silhouette (system tints it).
s2, tx2, ty2, d2 = place(60, 108, dashes=False, width=40)
with open(os.path.join(AND, "drawable", "ic_launcher_monochrome.xml"), "w") as fh:
    fh.write(android_vector(d2, "#FFFFFF", s2, tx2, ty2))
# Background: solid ink.
with open(os.path.join(AND, "drawable", "ic_launcher_background.xml"), "w") as fh:
    fh.write(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
        '    android:width="108dp" android:height="108dp"\n'
        '    android:viewportWidth="108" android:viewportHeight="108">\n'
        f'    <path android:fillColor="{INK}" android:pathData="M0,0h108v108h-108z"/>\n'
        '</vector>\n'
    )
with open(os.path.join(AND, "values", "ic_launcher_background.xml"), "w") as fh:
    fh.write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
             f'    <color name="ic_launcher_background">{INK}</color>\n'
             '</resources>\n')
adaptive = (
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '    <background android:drawable="@drawable/ic_launcher_background"/>\n'
    '    <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
    '    <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>\n'
    '</adaptive-icon>\n'
)
for n in ("ic_launcher.xml", "ic_launcher_round.xml"):
    with open(os.path.join(AND, "mipmap-anydpi-v26", n), "w") as fh:
        fh.write(adaptive)
print("wrote Android adaptive layers in kit/android/res/")
