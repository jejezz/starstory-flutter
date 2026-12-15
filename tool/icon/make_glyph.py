#!/usr/bin/env python3
"""Draw assets/icon/source_glyph.png: an open storybook under a bright star (own drawing, no third-party art).

    python3 tool/icon/make_glyph.py

The app prop for the icon (conventions/icons.md): transparent 1024px PNG, later set on the dark tile by
generate_icons.py. Drawn at 4x and shrunk for clean edges.
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw

S = 4096
K = S / 1024
OUT = Path(__file__).resolve().parents[2] / 'assets' / 'icon' / 'source_glyph.png'

GOLD = (255, 214, 64, 255)
GOLD_EDGE = (236, 168, 24, 255)
PAGE = (255, 246, 222, 255)
PAGE_SHADE = (240, 222, 178, 255)
COVER = (60, 98, 190, 255)
COVER_EDGE = (36, 62, 140, 255)
INK = (206, 160, 80, 255)


def P(pts):
    return [(x * K, y * K) for x, y in pts]


def star(d, cx, cy, r, fill, edge, w=10, inner=0.46, rot=-90):
    pts = []
    for i in range(10):
        a = math.radians(rot + i * 36)
        rr = r if i % 2 == 0 else r * inner
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    d.polygon(P(pts), fill=fill)
    d.line(P(pts + [pts[0], pts[1]]), fill=edge, width=int(w * K), joint='curve')


def sparkle(d, cx, cy, r, fill):
    pts = []
    for i in range(8):
        a = math.radians(-90 + i * 45)
        rr = r if i % 2 == 0 else r * 0.28
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    d.polygon(P(pts), fill=fill)


def curve(p0, p1, p2, n=24):
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0],
             (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]) for t in [i / n for i in range(n + 1)]]


def main():
    im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # cover under the pages
    cover = curve((100, 560), (300, 600), (512, 690)) + curve((512, 690), (724, 600), (924, 560))[1:] \
        + [(924, 800), (512, 930)] + [(100, 800)]
    d.polygon(P(cover), fill=COVER, outline=COVER_EDGE, width=int(10 * K))
    # left and right pages: top edge dips toward the spine like an open book
    for side in (-1, 1):
        def X(x):
            return 512 + side * x
        top = curve((X(0), 640), (X(190), 540), (X(380), 520))
        bottom = curve((X(380), 800), (X(190), 780), (X(0), 880))
        pts = top + bottom
        d.polygon(P(pts), fill=PAGE, outline=INK, width=int(8 * K))
        # lines of "text"
        for i, y in enumerate((650, 695, 740)):
            x1, x2 = 150, 340 - (i % 2) * 40
            d.line(P([(X(x1), y - 20), (X(x2), y - 26)]), fill=INK, width=int(11 * K))
    d.line(P([(512, 640), (512, 880)]), fill=COVER_EDGE, width=int(8 * K))
    # the star above the book
    star(d, 512, 330, 215, GOLD, GOLD_EDGE, w=12)
    sparkle(d, 215, 250, 58, GOLD)
    sparkle(d, 815, 215, 70, GOLD)
    sparkle(d, 860, 400, 40, GOLD)
    sparkle(d, 160, 430, 34, GOLD)
    out = im.resize((1024, 1024), Image.LANCZOS)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    out.save(OUT)
    print('wrote', OUT)


if __name__ == '__main__':
    main()
