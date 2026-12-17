import sys, subprocess, numpy as np, cv2
sys.path.insert(0, sys.argv[1]); import nr60
AT = sys.argv[2]; W = nr60.WORDS; S = 12
def render(word, margin=2):
    n = 6 + 2*margin; g = np.full((n, n), 255, np.uint8); g[margin:margin+6, margin:margin+6] = 0
    for b in range(16):
        if not (word >> b) & 1: g[margin+1 + b//4, margin+1 + b%4] = 255
    return np.repeat(np.repeat(g, S, 0), S, 1)
a = cv2.aruco
print('detectInvertedMarker default:', a.DetectorParameters().detectInvertedMarker)
for r in (0, 1, 2):
    det = nr60.opencv_detector(r)
    res = [det.detectMarkers(255 - render(w)) for w in W]
    hits = [(i, ids.flatten().tolist()) for i, (c, ids, _) in enumerate(res) if ids is not None]
    same = sum(1 for i, ids in hits if ids == [i])
    print(f'radius {r}: inverted prints detected {len(hits)}/60, as their own ID {same}; first: {hits[:4]}')
# where is the detected quad?
c, ids, _ = nr60.opencv_detector(0).detectMarkers(255 - render(W[0]))
print('quad for inverted ID0:', None if ids is None else c[0][0].round(1).tolist())
# inverted print on a large white page (margin 6 cells): does it still detect?
det = nr60.opencv_detector(2)
big = [det.detectMarkers(np.pad(255 - render(w), 48, constant_values=255))[1] for w in W]
print('inverted print padded with white page:', sum(x is not None for x in big), 'detected')
p = subprocess.run([AT, '2'], input=b''.join(b'120 120\n' + (255 - render(w)).tobytes() for w in W), capture_output=True)
print('AprilTag inverted lines with hits:', [(i, l) for i, l in enumerate(p.stdout.decode().splitlines()) if l != '0'])
# clutter with no tag-shaped patches; fair radius-1 comparison with custom dictionaries
rng = np.random.default_rng(11); scenes = []
for _ in range(300):
    img = rng.integers(90, 170, (480, 640)).astype(np.uint8)
    for _ in range(rng.integers(40, 120)):
        x, y = rng.integers(0, 620), rng.integers(0, 460); w, h = rng.integers(4, 90), rng.integers(4, 90)
        img[y:y+h, x:x+w] = 0 if rng.random() < .5 else 255
    scenes.append(cv2.GaussianBlur(img, (3, 3), 0.8))
def cnt(det): return sum(0 if (ids := det.detectMarkers(im)[1]) is None else len(ids) for im in scenes)
out = {}
for name, d in [('NR60', nr60.opencv_dictionary()), ('ArUco 4x4_50', a.getPredefinedDictionary(a.DICT_4X4_50)),
                ('AprilTag 16h5', a.getPredefinedDictionary(a.DICT_APRILTAG_16h5))]:
    for r in (0, 1, 2):
        if name == 'ArUco 4x4_50' and r == 2: continue
        pr = a.DetectorParameters(); pr.errorCorrectionRate = 1.0
        out[f'{name} r{r}'] = cnt(a.ArucoDetector(a.Dictionary(d.bytesList.copy(), 4, r), pr))
for b in (0, 1, 2):
    p = subprocess.run([AT, str(b)], input=b''.join(b'640 480\n' + im.tobytes() for im in scenes), capture_output=True)
    out[f'NR60 native AprilTag bits {b}'] = sum(int(l.split()[0]) for l in p.stdout.decode().splitlines())
print('random-block clutter (no tag-shaped patches), 300 scenes, total detections:', out)
