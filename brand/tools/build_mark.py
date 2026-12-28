#!/usr/bin/env python3
"""Generate the My Vehicles 'M-tornante' symbol as clean filled SVG masters.

The M is a road: four capsule segments (round caps + round joins via overlap)
unioned with the nonzero rule, with centerline dashes cut as real holes
(counter-wound rects). No strokes, no masks -> scales, cuts and recolours cleanly.
"""
import math
import sys

# Centerline of the M on a 256 canvas (left stem, valley, right stem).
POINTS = [(58, 194), (58, 62), (128, 148), (198, 62), (198, 194)]


def sub(a, b):
    return (a[0] - b[0], a[1] - b[1])


def add(a, b):
    return (a[0] + b[0], a[1] + b[1])


def mul(a, s):
    return (a[0] * s, a[1] * s)


def norm(a):
    l = math.hypot(a[0], a[1])
    return (a[0] / l, a[1] / l)


def perp(u):
    # left normal (screen coords, y down)
    return (-u[1], u[0])


def f(x):
    return f"{x:.2f}".rstrip("0").rstrip(".")


def pt(p):
    return f"{f(p[0])},{f(p[1])}"


def capsule(a, b, h):
    """Filled capsule (rect + semicircle caps) from a to b, half-width h.
    Wound clockwise on screen so overlaps union under nonzero."""
    u = norm(sub(b, a))
    n = perp(u)
    a1 = add(a, mul(n, h))
    b1 = add(b, mul(n, h))
    b2 = sub(b, mul(n, h))
    a2 = sub(a, mul(n, h))
    # caps bulge outward (away from the segment); sweep=0 on screen.
    return (
        f"M{pt(a1)} L{pt(b1)} "
        f"A{f(h)},{f(h)} 0 0 0 {pt(b2)} "
        f"L{pt(a2)} "
        f"A{f(h)},{f(h)} 0 0 0 {pt(a1)} Z"
    )


def dash_holes(points, h, dash_w, dash_len, gap, margin):
    """CCW rects along each segment, kept away from the bends (margin)."""
    t = dash_w / 2.0
    holes = []
    for a, b in zip(points, points[1:]):
        u = norm(sub(b, a))
        n = perp(u)
        L = math.hypot(*sub(b, a))
        usable = L - 2 * margin
        if usable < dash_len:
            continue
        # center the dash pattern within the usable range
        n_dash = int((usable + gap) // (dash_len + gap))
        used = n_dash * dash_len + (n_dash - 1) * gap
        start = margin + (usable - used) / 2.0
        for i in range(n_dash):
            s0 = start + i * (dash_len + gap)
            s1 = s0 + dash_len
            c0 = add(a, mul(u, s0))
            c1 = add(a, mul(u, s1))
            p1 = add(c0, mul(n, t))
            p2 = add(c1, mul(n, t))
            p3 = sub(c1, mul(n, t))
            p4 = sub(c0, mul(n, t))
            # counter-clockwise on screen (opposite of capsules) -> hole
            holes.append(f"M{pt(p1)} L{pt(p4)} L{pt(p3)} L{pt(p2)} Z")
    return holes


def mark_path(width=36, dash_w=10, dash_len=22, gap=16, margin=22, dashes=True):
    h = width / 2.0
    parts = [capsule(a, b, h) for a, b in zip(POINTS, POINTS[1:])]
    if dashes:
        parts += dash_holes(POINTS, h, dash_w, dash_len, gap, margin)
    return " ".join(parts)


def build(width=36, dash_w=10, dash_len=22, gap=16, margin=22,
          fill="#1E2A30", dashes=True, size=256, title="My Vehicles"):
    d = mark_path(width, dash_w, dash_len, gap, margin, dashes)
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" '
        f'width="{size}" height="{size}" role="img" aria-labelledby="t">\n'
        f'  <title id="t">{title}</title>\n'
        f'  <path fill="{fill}" fill-rule="nonzero" d="{d}"/>\n'
        f'</svg>\n'
    )


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "mark.svg"
    with open(out, "w") as fh:
        fh.write(build())
    print("wrote", out)
