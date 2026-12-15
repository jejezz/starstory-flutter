#!/usr/bin/env python3
"""content/art/<id>.svg (source of truth) -> assets/art/<id>.svg + assets/data/art/art.json (anchor stars).

    python3 tool/art/build_art.py

Each SVG is a fragment (no <svg> root) in the chart space of make_tasks.py (viewBox -38 -26 76 52). The app wraps it,
and places it on the sky by fitting `anchors` ([hip, x, y]) to where those stars are on screen.
"""
import json, pathlib, re, shutil, sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
from make_tasks import build  # noqa: E402

FORBIDDEN = re.compile(r'<\s*(svg|style|filter|mask|clipPath|pattern|marker|text|image|script|foreignObject)\b|xlink:href="(?!#)|href="(?!#)', re.I)

src = ROOT / 'content/art'
dst = ROOT / 'assets/art'
dst.mkdir(parents=True, exist_ok=True)
for old in list(dst.glob('*.svg')) + list(dst.glob('*.png')):
    old.unlink()
art = {}
names = sorted({f.stem for f in src.glob('*.svg')} | {f.stem for f in src.glob('*.png')})
for cid in names:
    png, svg = src / f'{cid}.png', src / f'{cid}.svg'
    task = build(cid)
    if len(task['anchors']) < 3:
        raise SystemExit(f'{cid}: fewer than 3 anchor stars')
    if png.exists():  # an old-atlas plate warped into chart space (plate.py); wins over a hand-drawn SVG
        shutil.copy(png, dst / png.name)
        art[cid] = {'png': True, 'viewBox': [-52, -38, 104, 76], 'anchors': task['anchors']}
        print(cid, 'png', len(task['anchors']), 'anchors')
        continue
    text = svg.read_text(encoding='utf-8')
    if FORBIDDEN.search(text):
        raise SystemExit(f'{svg.name}: contains a forbidden element or external reference')
    shutil.copy(svg, dst / svg.name)
    art[cid] = {'anchors': task['anchors']}
    print(cid, 'svg', len(task['anchors']), 'anchors')
out = ROOT / 'assets/data/art/art.json'
out.parent.mkdir(parents=True, exist_ok=True)
json.dump({'v': 1, 'viewBox': [-38, -26, 76, 52], 'art': art}, open(out, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
