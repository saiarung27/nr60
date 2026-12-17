"""Reviewer's camera-realism tests for NR60 vs ArUco 4x4_50 vs AprilTag 16h5 (public photos only; composites are NOT camera footage)."""
import sys, os, glob, json, subprocess, time
from multiprocessing import Pool
import numpy as np, cv2
ROB, AT, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
sys.path.insert(0, ROB); import nr60
a = cv2.aruco
BSDS = sorted(glob.glob('/home/claude/webdata/bsds/BSDS500/data/images/*/*.jpg'))
REAL = (sorted(glob.glob('/home/claude/webdata/pupil/test/*.png')) + sorted(glob.glob('/home/claude/tools/apriltag-src/v3.4.5/test/data/*.jpg'))
        + sorted(f for f in glob.glob('/home/claude/webdata/ocvx/testdata/cv/aruco/*') if f.endswith(('.jpg', '.png'))))
FAM = {'NR60': lambda: nr60.opencv_dictionary(), 'ArUco4x4_50': lambda: a.getPredefinedDictionary(a.DICT_4X4_50),
       'AprilTag16h5': lambda: a.getPredefinedDictionary(a.DICT_APRILTAG_16h5)}
RADII = {'NR60': (0, 1, 2), 'ArUco4x4_50': (0, 1), 'AprilTag16h5': (0, 1, 2)}
NATIVE = {'NR60': 'nr60', 'AprilTag16h5': '16h5'}
COND = ['clean', 'blur', 'noise', 'dim+shadow', 'jpeg20', 'inverted', 'combined']
G = {}
def init():
    cv2.setNumThreads(1)
    G['dict'] = {f: FAM[f]() for f in FAM}
    G['cv'] = {}
    for f, d in G['dict'].items():
        for r in RADII[f]:
            p = a.DetectorParameters(); p.errorCorrectionRate = 1.0
            G['cv'][(f, r)] = a.ArucoDetector(a.Dictionary(d.bytesList.copy(), 4, r), p)
    G['nat'] = {(f, b): subprocess.Popen([AT, str(b), NATIVE[f]], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
                for f in NATIVE for b in (0, 1, 2)}
    G['nat'][('AprilTag36h11', 2)] = subprocess.Popen([AT, '2', '36h11'], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
def cvdet(key, img):
    c, ids, _ = G['cv'][key].detectMarkers(img)
    return [] if ids is None else [(int(i), *c[k][0].mean(0)) for k, i in enumerate(ids.flatten())]
def natdet(key, img):
    p = G['nat'][key]; h, w = img.shape
    p.stdin.write(f'{w} {h}\n'.encode() + np.ascontiguousarray(img).tobytes()); p.stdin.flush()
    f = p.stdout.readline().split(); n = int(f[0])
    return [(int(f[1 + 4*k]), float(f[3 + 4*k]), float(f[4 + 4*k])) for k in range(n)]
def all_detectors(img):
    out = {}
    for f in FAM:
        for r in RADII[f]: out[f'{f} OpenCV r{r}'] = cvdet((f, r), img)
    for f in NATIVE:
        for b in (0, 1, 2): out[f'{f} native bits{b}'] = natdet((f, b), img)
    return out
def falsehits(path):
    g = cv2.imread(path, cv2.IMREAD_GRAYSCALE); res = {}
    for scale in (1, 2):
        im = g if scale == 1 else cv2.resize(g, None, fx=2, fy=2, interpolation=cv2.INTER_CUBIC)
        for k, v in all_detectors(im).items(): res[f'{k} x{scale}'] = len(v)
    return res
def realphoto(path):
    g = cv2.imread(path, cv2.IMREAD_GRAYSCALE)
    res = {k: len(v) for k, v in all_detectors(g).items()}
    res['sanity: native 36h11 bits2'] = len(natdet(('AprilTag36h11', 2), g))
    res['sanity: OpenCV 6x6_250'] = len(a.ArucoDetector(a.getPredefinedDictionary(a.DICT_6X6_250), a.DetectorParameters()).detectMarkers(g)[1] if True else []) if a.ArucoDetector(a.getPredefinedDictionary(a.DICT_6X6_250), a.DetectorParameters()).detectMarkers(g)[1] is not None else 0
    return os.path.basename(path), res
def marker_patch(f, mid, px):
    m = G['dict'][f].generateImageMarker(mid, 6 * 20)
    m = np.pad(m, 20, constant_values=255)                     # one-cell white quiet zone (8x8 cells)
    return cv2.resize(m, (px, px), interpolation=cv2.INTER_AREA)
def composite(bg, f, mid, place, cond, rng):
    px, quad = place['px'], np.float32(place['quad'])
    m = marker_patch(f, mid, px)
    if cond == 'inverted': m = 255 - m                        # negative print (quiet zone becomes black)
    src = np.float32([[0, 0], [px, 0], [px, px], [0, px]])
    H = cv2.getPerspectiveTransform(src, quad)
    h, w = bg.shape
    warped = cv2.warpPerspective(m, H, (w, h), flags=cv2.INTER_LINEAR)
    mask = cv2.warpPerspective(np.full((px, px), 255, np.uint8), H, (w, h), flags=cv2.INTER_LINEAR).astype(np.float32) / 255
    img = (bg.astype(np.float32) * (1 - mask) + warped.astype(np.float32) * mask)
    if cond in ('blur', 'combined'): img = cv2.GaussianBlur(img, (0, 0), 2.0 if cond == 'blur' else 1.2)
    if cond in ('dim+shadow', 'combined'):
        gx = np.linspace(1.0, 0.35, w)[None, :] if place['shadow_lr'] else np.linspace(0.35, 1.0, w)[None, :]
        img = img * (0.55 if cond == 'dim+shadow' else 0.6) * gx + 8
    if cond in ('noise', 'combined'): img = img + rng.normal(0, 15 if cond == 'noise' else 8, img.shape)
    img = np.clip(img, 0, 255).astype(np.uint8)
    if cond in ('jpeg20', 'combined'):
        img = cv2.imdecode(cv2.imencode('.jpg', img, [cv2.IMWRITE_JPEG_QUALITY, 20 if cond == 'jpeg20' else 40])[1], cv2.IMREAD_GRAYSCALE)
    return img
def comp_task(i):
    rng = np.random.default_rng(1000 + i)
    bg = cv2.imread(BSDS[i], cv2.IMREAD_GRAYSCALE); bg = cv2.resize(bg, None, fx=1.5, fy=1.5, interpolation=cv2.INTER_CUBIC)
    h, w = bg.shape
    px = int(rng.integers(70, 171)); cx, cy = rng.uniform(px, w - px), rng.uniform(px, h - px)
    ang = rng.uniform(0, 2 * np.pi); s = px / 2
    base = np.array([[-s, -s], [s, -s], [s, s], [-s, s]])
    R = np.array([[np.cos(ang), -np.sin(ang)], [np.sin(ang), np.cos(ang)]])
    quad = base @ R.T + rng.uniform(-0.18, 0.18, (4, 2)) * px + [cx, cy]   # rotation + perspective-like corner jitter
    place = {'px': px, 'quad': quad.tolist(), 'shadow_lr': bool(rng.integers(0, 2))}
    ids = {'NR60': int(rng.integers(0, 60)), 'ArUco4x4_50': int(rng.integers(0, 50)), 'AprilTag16h5': int(rng.integers(0, 30))}
    recs = []
    for f in FAM:
        for cond in COND:
            img = composite(bg, f, ids[f], place, cond, np.random.default_rng(i * 100 + COND.index(cond)))
            dets = {f'OpenCV r{r}': cvdet((f, r), img) for r in RADII[f]}
            if f in NATIVE:
                dets.update({f'native bits{b}': natdet((f, b), img) for b in (1, 2)})
            for dk, hits in dets.items():
                on = [hid for hid, x, y in hits if cv2.pointPolygonTest(np.float32(quad), (float(x), float(y)), True) > -5]
                off = len(hits) - len(on)
                recs.append({'fam': f, 'det': dk, 'cond': cond, 'correct': ids[f] in on, 'wrong_on_marker': any(h_ != ids[f] for h_ in on), 'off_marker': off})
    return recs
if __name__ == '__main__':
    t0 = time.time(); res = {'datasets': {}}
    res['datasets']['BSDS500'] = {'images': len(BSDS), 'source': 'github.com/BIDS/BSDS500 @ a04b7c6 (Jan 2013 BSDS500 mirror), train+val+test, 481x321 or 321x481'}
    res['datasets']['real_marker_photos'] = {'images': len(REAL), 'files': [os.path.basename(f) for f in REAL]}
    with Pool(4, initializer=init) as pool:
        fh = pool.map(falsehits, BSDS, chunksize=8)
        tot = {}; img_with = {}
        for r in fh:
            for k, v in r.items(): tot[k] = tot.get(k, 0) + v; img_with[k] = img_with.get(k, 0) + (v > 0)
        res['falsehits_BSDS500'] = {k: {'detections': tot[k], 'images_with_hit': img_with[k]} for k in sorted(tot)}
        print('test1 done', round(time.time() - t0), flush=True)
        res['real_marker_photos'] = dict(pool.map(realphoto, REAL))
        print('test2 done', round(time.time() - t0), flush=True)
        N = int(os.environ.get('NCOMP', '300'))
        allrecs = [r for rs in pool.map(comp_task, range(N), chunksize=4) for r in rs]
    agg = {}
    for r in allrecs:
        k = f"{r['fam']} | {r['det']} | {r['cond']}"
        s = agg.setdefault(k, {'n': 0, 'correct': 0, 'wrong_on_marker': 0, 'off_marker_hits': 0})
        s['n'] += 1; s['correct'] += r['correct']; s['wrong_on_marker'] += r['wrong_on_marker']; s['off_marker_hits'] += r['off_marker']
    res['composites'] = {'backgrounds': N, 'agg': agg}
    res['elapsed_s'] = round(time.time() - t0)
    json.dump(res, open(OUT, 'w'), indent=1)
    print('done', res['elapsed_s'])
