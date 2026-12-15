#!/usr/bin/env python3
"""Turn an old star-atlas plate (public domain) into a constellation illustration in chart space.

    python3 tool/art/plate.py <id> [<id> ...]        # ids from tool/art/plates.json

For each plate: take the figure out of the page (star symbols and text are inpainted away, the page colour
becomes transparent), then warp it with a thin-plate spline so that the stars the plate shares with our sky land
on their true places in the chart space of make_tasks.py (viewBox -38 -26 76 52). The result is
content/art/<id>.png (1040x760, 10 px per chart unit), which build_art.py ships like an SVG.

Needs: pip install opencv-python-headless scipy numpy
plates.json: {id: {src, license, inner:[x0,y0,x1,y1] (page area inside the frame), anchors:[[hip,px,py],...],
                   keep:[[x,y,r],...] (dark details to keep, e.g. an eye), thr: dark threshold}}
"""
import json, pathlib, sys
import cv2, numpy as np
from scipy.interpolate import RBFInterpolator

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
from make_tasks import build  # noqa: E402

PX = 10  # pixels per chart unit
# The picture is larger than the chart (-38 -26 76 52) so a figure that spills over the stars is not cut off.
VB = (-52, -38, 104, 76)


def process(cid, cfg):
    img = cv2.imread(str(HERE / 'plates' / cfg['src']))
    if img is None:
        raise SystemExit(f'{cfg["src"]} not found in tool/art/plates/ (download it first, see plates.json "url")')
    h, w = img.shape[:2]
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    chart = {s['hip']: (s['x'], s['y']) for s in build(cid)['stars']}

    # 1. snap the anchor guesses to detected star symbols (dark compact blobs)
    n, _, st, cen = cv2.connectedComponentsWithStats((gray < 85).astype(np.uint8), 8)
    s = w / 1920.0
    ps = 1.0 if cfg.get('native') else s  # scale of the coordinates written in plates.json
    blobs = [cen[i] for i in range(1, n) if 120 * s * s <= st[i][4] <= 2500 * s * s and 18 * s <= st[i][2] <= 70 * s and 18 * s <= st[i][3] <= 70 * s]
    src, dst = [], []
    for hip, px, py in cfg['anchors']:
        px, py = px * ps, py * ps
        if blobs:
            b = min(blobs, key=lambda b: (b[0] - px) ** 2 + (b[1] - py) ** 2)
            if ((b[0] - px) ** 2 + (b[1] - py) ** 2) ** .5 < 35 * s:
                px, py = b[0], b[1]
        src.append((px, py))
        dst.append(chart[hip])
    src, dst = np.array(src, float), np.array(dst, float)

    # 2. remove star symbols and text: inpaint dark ink
    ink = (gray < cfg.get('thr', 70)).astype(np.uint8)
    keep = np.zeros_like(ink)
    for x, y, r in cfg.get('keep', []):
        cv2.circle(keep, (int(x * ps), int(y * ps)), max(1, int(r * ps)), 1, -1)
    ink = cv2.dilate(ink & (1 - keep), np.ones((max(3, int(9 * s)),) * 2, np.uint8))
    clean = cv2.inpaint(img, ink * 255, 5, cv2.INPAINT_TELEA)

    # 3. cut out the figure (largest region unlike the page colour inside the frame)
    x0, y0, x1, y1 = [int(v * ps) for v in cfg['inner']]
    inside = np.zeros((h, w), np.uint8)
    inside[y0:y1, x0:x1] = 1
    bg = np.median(clean[y0:y1, x0:x1].reshape(-1, 3), axis=0)
    lab = cv2.cvtColor(clean, cv2.COLOR_BGR2LAB).astype(np.float32)
    bgl = cv2.cvtColor(np.uint8([[bg]]), cv2.COLOR_BGR2LAB)[0, 0].astype(np.float32)
    # the page colour drifts slowly across a plate: estimate it as a smooth field from the pixels that already look
    # like page (normalised blur), twice, then call everything unlike that field the figure
    thr_d = cfg.get('dist', 14)
    near = (np.linalg.norm(lab - bgl, axis=2) <= thr_d) & (inside > 0)
    for _ in range(2):
        m = near.astype(np.float32)
        num = cv2.GaussianBlur(lab * m[..., None], (0, 0), 60 * s)
        den = cv2.GaussianBlur(m, (0, 0), 60 * s)[..., None]
        field = num / np.maximum(den, 1e-3)
        near = (np.linalg.norm(lab - field, axis=2) <= thr_d) & (inside > 0)
    fg = ((~near) & (inside > 0)).astype(np.uint8)
    if 'polygon' in cfg:  # figure whose colour is too close to the page (white horse): outline traced by hand
        fg = np.zeros_like(fg)
        cv2.fillPoly(fg, [(np.array(cfg['polygon'], float) * ps).astype(np.int32)], 1)
    for poly in cfg.get('exclude', []):  # neighbouring figures that belong to another constellation
        cv2.fillPoly(fg, [np.array(poly, float).__mul__(ps).astype(np.int32)], 0)
    k = max(3, int(9 * s)) | 1
    fg = cv2.morphologyEx(fg, cv2.MORPH_OPEN, np.ones((k, k), np.uint8))
    nn, l2, s2, _ = cv2.connectedComponentsWithStats(fg, 8)
    fg = (l2 == 1 + np.argmax(s2[1:, 4])).astype(np.uint8)
    k2 = max(3, int(15 * s)) | 1
    fg = cv2.morphologyEx(fg, cv2.MORPH_CLOSE, np.ones((k2, k2), np.uint8))
    # fill only small holes (leftover text, stars); big gaps between legs and tail stay see-through
    holes = 1 - fg
    nh, lh, sh, _ = cv2.connectedComponentsWithStats(holes, 4)
    fill = fg.copy()
    for i in range(1, nh):
        if sh[i][4] < 2500 * s * s:
            fill[lh == i] = 1
    alpha = cv2.GaussianBlur((fill * 255).astype(np.uint8), (5, 5), 0)

    # 4. thin-plate-spline warp: chart pixel -> plate pixel (backward map), exact on the anchors
    ow, oh = VB[2] * PX, VB[3] * PX
    # Base: least-squares similarity (rotation + uniform scale + shift) chart -> plate, so proportions of the figure
    # are never distorted. On top, a thin-plate spline of the leftover residuals, smoothed hard (cfg 'smoothing')
    # so it only nudges the figure toward the stars instead of stretching it.
    zc = dst[:, 0] + 1j * dst[:, 1]
    zp = src[:, 0] + 1j * src[:, 1]
    A_ = np.stack([zc, np.ones_like(zc)], 1)
    (m_, t_), *_ = np.linalg.lstsq(A_, zp, rcond=None)
    base = lambda pts: np.stack([((pts[:, 0] + 1j * pts[:, 1]) * m_ + t_).real, ((pts[:, 0] + 1j * pts[:, 1]) * m_ + t_).imag], 1)
    resid = src - base(dst)
    print(f'{cid}: similarity scale={abs(m_):.1f}px/unit rot={np.degrees(np.angle(m_)):.0f}deg residual(chart units)=',
          np.round(np.hypot(*resid.T) / abs(m_), 1).tolist())
    rbf = RBFInterpolator(dst, resid, kernel='thin_plate_spline', smoothing=cfg.get('smoothing', 30.0) * abs(m_) ** 2 / 100, degree=1)
    ow, oh = VB[2] * PX, VB[3] * PX
    gx, gy = np.meshgrid(np.arange(ow), np.arange(oh))
    cp = np.stack([(VB[0] + (gx + 0.5) / PX).ravel(), (VB[1] + (gy + 0.5) / PX).ravel()], 1)
    mp = (base(cp) + rbf(cp)).reshape(oh, ow, 2).astype(np.float32)
    rgb = clean.astype(np.float32) * (alpha[..., None] / 255.0)  # premultiplied: no light halo at the edge
    warped = cv2.remap(np.dstack([rgb, alpha.astype(np.float32)]), mp[..., 0], mp[..., 1], cv2.INTER_AREA if False else cv2.INTER_LINEAR,
                       borderMode=cv2.BORDER_CONSTANT, borderValue=0)
    a = warped[..., 3:4]
    col = np.where(a > 1, warped[..., :3] / np.maximum(a, 1) * 255.0, 0)
    out = np.dstack([np.clip(col, 0, 255), np.clip(a, 0, 255)]).astype(np.uint8)
    dest = ROOT / 'content/art' / f'{cid}.png'
    cv2.imwrite(str(dest), out)
    err = np.hypot(*(base(dst) + rbf(dst) - src).T) / s
    print(f'{cid}: {dest.relative_to(ROOT)} anchors={len(src)} max-fit-error={err.max():.1f}px(plate 1920 scale)')


if __name__ == '__main__':
    plates = json.load(open(HERE / 'plates.json', encoding='utf-8'))
    for cid in sys.argv[1:]:
        process(cid, plates[cid])
