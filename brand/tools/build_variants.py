#!/usr/bin/env python3
"""Emit the full symbol variant set for the M-tornante mark."""
import os
from build_mark import build

OUT = os.path.join(os.path.dirname(__file__), "..", "kit", "symbol")
os.makedirs(OUT, exist_ok=True)

INK = "#1E2A30"
CREAM = "#F1EEE8"
AMBER = "#F2A93B"

variants = {
    "m-tornante-ink.svg": dict(fill=INK),
    "m-tornante-black.svg": dict(fill="#000000"),
    "m-tornante-white.svg": dict(fill="#FFFFFF", width=33),  # thinned reversed
    "m-tornante-cream.svg": dict(fill=CREAM),
    "m-tornante-amber.svg": dict(fill=AMBER),
    # small-size cut: bolder, no dashes -> reads as a clean M at 16 px
    "m-tornante-small.svg": dict(fill=INK, width=42, dashes=False),
}

for name, kw in variants.items():
    path = os.path.join(OUT, name)
    with open(path, "w") as fh:
        fh.write(build(title="My Vehicles", **kw))
    print("wrote", os.path.relpath(path))
