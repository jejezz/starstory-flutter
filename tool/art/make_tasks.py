#!/usr/bin/env python3
"""Make one drawing task per constellation: normalized star chart (task.json) in a folder.

    python make_tasks.py <out-dir> Cas Per ...

Chart space: x to the right, y DOWN, east on the LEFT, north up (the sky as seen looking up); 1 unit is about
1/60 of the figure's width; the figure's line stars fit in 60x40 units centered at (0,0); viewBox -38 -26 76 52.
task.json also holds `anchors` ([hip, x, y] of every line star) — the app uses them to place the art on the sky.
"""
import json, math, pathlib, shutil, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
cons = {c['id']: c for c in json.load(open(ROOT / 'assets/data/constellations.json', encoding='utf-8'))}
stars = json.load(open(ROOT / 'assets/data/stars.json'))['stars']
names = json.load(open(ROOT / 'assets/data/star_names.json', encoding='utf-8'))
by_pos = {(round(s[1], 3), round(s[2], 3)): s for s in stars}


def build(cid):
    c = cons[cid]
    pts = [(round(a, 3), round(b, 3)) for pl in c['lines'] for a, b in pl]
    ra0 = math.radians(sum(p[0] if abs(p[0] - pts[0][0]) < 180 else p[0] + (360 if p[0] < pts[0][0] else -360) for p in pts) / len(pts))
    de0 = math.radians(sum(p[1] for p in pts) / len(pts))

    def proj(ra, de):
        ra, de = math.radians(ra), math.radians(de)
        k = 2 / (1 + math.sin(de0) * math.sin(de) + math.cos(de0) * math.cos(de) * math.cos(ra - ra0))
        e = k * math.cos(de) * math.sin(ra - ra0)
        n = k * (math.cos(de0) * math.sin(de) - math.sin(de0) * math.cos(de) * math.cos(ra - ra0))
        return -math.degrees(e), -math.degrees(n)

    raw = [proj(a, b) for a, b in pts]
    xs, ys = [p[0] for p in raw], [p[1] for p in raw]
    w, h = max(xs) - min(xs), max(ys) - min(ys)
    k = min(60 / w, 40 / h)
    cx, cy = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2

    def norm(ra, de):
        x, y = proj(ra, de)
        return round((x - cx) * k, 2), round((y - cy) * k, 2)

    line_hips = set()
    lines = []
    anchors = {}
    for pl in c['lines']:
        row = []
        for a, b in pl:
            s = by_pos.get((round(a, 3), round(b, 3)))
            x, y = norm(a, b)
            row.append([x, y])
            if s:
                anchors[s[0]] = [s[0], x, y]
                line_hips.add(s[0])
        lines.append(row)
    out = []
    for hip, ra, de, mag, bv in stars:
        if mag > 4.8 and hip not in line_hips:
            continue
        x, y = norm(ra, de)
        if abs(x) > 38 or abs(y) > 26:
            continue
        out.append(dict(hip=hip, name=names.get(str(hip)), x=x, y=y, mag=mag, line=hip in line_hips))
    return dict(id=cid, ko=c['ko'], en=c['en'], viewBox=[-38, -26, 38, 26], scale_deg_to_unit=round(k, 3),
                stars=out, lines=lines, anchors=list(anchors.values()))


if __name__ == '__main__':
    out = pathlib.Path(sys.argv[1])
    for cid in sys.argv[2:]:
        d = out / cid
        d.mkdir(parents=True, exist_ok=True)
        shutil.copy(pathlib.Path(__file__).with_name('render.py'), d / 'render.py')
        json.dump(build(cid), open(d / 'task.json', 'w', encoding='utf-8'), ensure_ascii=False)
        print(cid, 'ok')
