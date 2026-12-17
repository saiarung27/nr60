import sys, json, numpy as np, cv2
from multiprocessing import Pool
import webtests as W
COND = ['negative, 1-cell black quiet zone', 'negative on dark card (2-cell black surround)', 'negative, no quiet zone']
def patch(f, mid, px, cond):
    m = 255 - W.G['dict'][f].generateImageMarker(mid, 6 * 20)
    m = np.pad(m, 20 if cond.startswith('negative, 1') else (40 if 'dark card' in cond else 0), constant_values=0)
    return cv2.resize(m, (px, px), interpolation=cv2.INTER_AREA)
def task(i):
    rng = np.random.default_rng(1000 + i)
    bg = cv2.imread(W.BSDS[i], cv2.IMREAD_GRAYSCALE); bg = cv2.resize(bg, None, fx=1.5, fy=1.5, interpolation=cv2.INTER_CUBIC)
    h, w = bg.shape
    px = int(rng.integers(70, 171)); cx, cy = rng.uniform(px, w - px), rng.uniform(px, h - px)
    ang = rng.uniform(0, 2 * np.pi); s = px / 2
    R = np.array([[np.cos(ang), -np.sin(ang)], [np.sin(ang), np.cos(ang)]])
    quad = np.array([[-s, -s], [s, -s], [s, s], [-s, s]]) @ R.T + rng.uniform(-0.18, 0.18, (4, 2)) * px + [cx, cy]
    _ = rng.integers(0, 2)
    ids = {'NR60': int(rng.integers(0, 60)), 'ArUco4x4_50': int(rng.integers(0, 50)), 'AprilTag16h5': int(rng.integers(0, 30))}
    recs = []
    for f in W.FAM:
        for cond in COND:
            m = patch(f, ids[f], px, cond)
            src = np.float32([[0, 0], [px, 0], [px, px], [0, px]]); H = cv2.getPerspectiveTransform(src, np.float32(quad))
            warped = cv2.warpPerspective(m, H, (w, h)); mask = cv2.warpPerspective(np.full((px, px), 255, np.uint8), H, (w, h)).astype(np.float32) / 255
            img = np.clip(bg * (1 - mask) + warped * mask, 0, 255).astype(np.uint8)
            dets = {f'OpenCV r{r}': W.cvdet((f, r), img) for r in W.RADII[f]}
            if f in W.NATIVE: dets.update({f'native bits{b}': W.natdet((f, b), img) for b in (1, 2)})
            for dk, hits in dets.items():
                on = [hid for hid, x, y in hits if cv2.pointPolygonTest(np.float32(quad), (float(x), float(y)), True) > -5]
                recs.append((f, dk, cond, ids[f] in on, any(x != ids[f] for x in on)))
    return recs
if __name__ == '__main__':
    with Pool(4, initializer=W.init) as p:
        recs = [r for rs in p.map(task, range(500), chunksize=4) for r in rs]
    agg = {}
    for f, dk, cond, ok, wrong in recs:
        s = agg.setdefault(f'{f} | {dk} | {cond}', [0, 0, 0]); s[0] += 1; s[1] += ok; s[2] += wrong
    json.dump(agg, open('/home/claude/review/logs/web-inverted.json', 'w'), indent=1)
    for k, (n, ok, wr) in agg.items(): print(f'{k:75s} own ID {ok:3d}/{n}  wrong ID at marker {wr:3d}/{n}')
