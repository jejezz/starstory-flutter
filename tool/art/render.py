#!/usr/bin/env python3
"""Render a constellation illustration fragment over its stars (for drawing and checking).

    python render.py <task-dir> <fragment.svg> <out.png>

<task-dir>/task.json comes from make_tasks.py. The fragment is only SVG elements in the chart's
coordinate space (viewBox -38 -26 76 52). Stars and stick-figure lines are drawn on top, like in the app.
"""
import json, pathlib, subprocess, sys

d = pathlib.Path(sys.argv[1])
task = json.load(open(d / 'task.json', encoding='utf-8'))
frag = open(sys.argv[2], encoding='utf-8').read() if sys.argv[2] != '-' else ''
out = pathlib.Path(sys.argv[3]).resolve()
W, H = 900, 616
parts = [f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="-38 -26 76 52" width="{W}" height="{H}">',
         '<defs><linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#050a1c"/><stop offset="1" stop-color="#0d1a3a"/></linearGradient></defs>',
         '<rect x="-38" y="-26" width="76" height="52" fill="url(#bg)"/>', '<g id="art">', frag, '</g>']
for pl in task['lines']:
    parts.append('<polyline points="%s" fill="none" stroke="#f5c451" stroke-width="0.25" stroke-opacity="0.9"/>' % ' '.join(f'{x},{y}' for x, y in pl))
for s in task['stars']:
    r = max(0.25, (5.2 - s['mag']) * 0.22)
    parts.append(f'<circle cx="{s["x"]}" cy="{s["y"]}" r="{r:.2f}" fill="{"#fff6d8" if s["line"] else "#9fb0d8"}"/>')
parts.append('</svg>')
(d / '_tmp.html').write_text('<body style="margin:0;background:#000">' + ''.join(parts) + '</body>', encoding='utf-8')
subprocess.run(['C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', '--headless', '--disable-gpu', f'--screenshot={out}',
                f'--window-size={W},{H}', '--hide-scrollbars', (d / '_tmp.html').resolve().as_uri()], check=True, capture_output=True, timeout=60)
print('ok', out)
