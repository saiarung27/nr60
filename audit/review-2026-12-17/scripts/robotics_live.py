"""Reviewer's own OpenCV + native AprilTag checks for NR60 (independent renderer; image rotations via numpy)."""
import sys, itertools, subprocess, time
import numpy as np, cv2
sys.path.insert(0, sys.argv[1]); import nr60
AT = sys.argv[2]
cv2.setNumThreads(1)
W = nr60.WORDS; S = 12
def render(word):
    g = np.full((10, 10), 255, np.uint8); g[2:8, 2:8] = 0
    for b in range(16):
        if not (word >> b) & 1: g[3 + b // 4, 3 + b % 4] = 255
    return np.repeat(np.repeat(g, S, 0), S, 1)
def cw(img, t): return np.ascontiguousarray(np.rot90(img, k=-t))
def quad(x, y): return {(0, 0): 'TL', (1, 0): 'TR', (1, 1): 'BR', (0, 1): 'BL'}[(int(x > 60), int(y > 60))]
CWQ = ['TL', 'TR', 'BR', 'BL']
def qrot(q, t): return CWQ[(CWQ.index(q) + t) % 4]
masks = {e: [sum(1 << k for k in p) for p in itertools.combinations(range(16), e)] for e in range(4)}
cases = [(i, t, e, m) for i in range(60) for t in range(4) for e in range(4) for m in masks[e]]
print('images:', len(cases), '(60 IDs x 4 clockwise image turns x all masks of weight 0..3)')
# ---- OpenCV generator vs witness (polarity, ID order)
d = nr60.opencv_dictionary()
gen_ok = all(np.array_equal(cv2.resize(d.generateImageMarker(i, 6), (6, 6), interpolation=cv2.INTER_NEAREST)[1:5, 1:5] == 0,
                            np.array([(W[i] >> b) & 1 for b in range(16)], bool).reshape(4, 4)) for i in range(60))
print('OpenCV generateImageMarker payload (black) == witness bits, ID order:', gen_ok)
# ---- native AprilTag, bits=2
t0 = time.time()
p = subprocess.Popen([AT, '2'], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
import threading
out = []
th = threading.Thread(target=lambda: out.extend(p.stdout.read().decode().splitlines())); th.start()
for i, t, e, m in cases:
    img = cw(render(W[i] ^ m), t); p.stdin.write(b'120 120\n' + img.tobytes())
p.stdin.close(); th.join(); p.wait()
at = {'ok': 0, 'bad': 0, 'w3_reject': 0, 'w3_wrong': 0, 'w3_other': 0}; corner = {}; badex = []
for (i, t, e, m), line in zip(cases, out):
    f = line.split(); n = int(f[0])
    if e <= 2:
        good = n == 1 and int(f[1]) == i and int(f[2]) == e
        at['ok' if good else 'bad'] += 1
        if not good and len(badex) < 3: badex.append((i, t, e, line))
        if good and e == 0: corner[(i, t)] = quad(float(f[3]), float(f[4]))
    else:
        if n == 0: at['w3_reject'] += 1
        elif any(int(f[1 + 4 * k]) != i for k in range(n)): at['w3_wrong'] += 1
        else: at['w3_other'] += 1
rot_ok = all(corner[(i, t)] == qrot(corner[(i, 0)], t) for i in range(60) for t in range(4))
print(f'AprilTag 3.4.5 bits=2: weight<=2 correct id+hamming {at["ok"]}/{at["ok"]+at["bad"]}; weight 3: rejected {at["w3_reject"]}, wrong id {at["w3_wrong"]}, other {at["w3_other"]}; corner p0 turns clockwise with the image: {rot_ok} ({len(out)} lines, {time.time()-t0:.0f}s)', badex)
# ---- Python decoder on sampled rotated images
def sample(img): return sum(int(img[S * (3 + b // 4) + S // 2, S * (3 + b % 4) + S // 2] < 128) << b for b in range(16))
py_ok = all(nr60.decode(sample(cw(render(W[i]), t)), 0) == (i, t, 0) for i in range(60) for t in range(4))
print('Package decode of a clockwise-turned image reports (id, turns, 0):', py_ok)
# ---- OpenCV detector radii 0/1/2
t0 = time.time()
for r in (0, 1, 2):
    det = nr60.opencv_detector(r); c = {'correct': 0, 'wrong': 0, 'reject': 0, 'expect_reject_but_hit': 0, 'miss': 0}; corner_ok = True
    for i, t, e, m in cases:
        if e == 3 and r < 2: continue
        corners, ids, _ = det.detectMarkers(cw(render(W[i] ^ m), t))
        if ids is None:
            c['reject' if e > r else 'miss'] += 1
        elif ids.flatten().tolist() == [i] and e <= r:
            c['correct'] += 1
            if e == 0:
                x, y = corners[0][0][0]; corner_ok &= quad(x, y) == qrot('TL', t)
        elif ids.flatten().tolist() == [i]: c['expect_reject_but_hit'] += 1
        else: c['wrong'] += 1
    print(f'OpenCV 4.11 radius {r}: {c}; corner 0 = marker top-left turns clockwise with the image: {corner_ok}')
print(f'  ({time.time()-t0:.0f}s)')
# ---- polarity: inverted print must not detect
inv_cv = sum(nr60.opencv_detector(2).detectMarkers(255 - render(w))[1] is not None for w in W)
p = subprocess.run([AT, '2'], input=b''.join(b'120 120\n' + (255 - render(w)).tobytes() for w in W), capture_output=True)
inv_at = sum(int(l.split()[0]) > 0 for l in p.stdout.decode().splitlines())
print('Inverted prints detected (should be 0): OpenCV', inv_cv, 'AprilTag', inv_at)
# ---- background acceptance, fresh seed
rng = np.random.default_rng(20261217); N = 20000
pay = [int(x) for x in rng.integers(0, 65536, N)]
exact = {0: 240, 1: 4080, 2: 32880}
for r in (0, 1, 2):
    det = nr60.opencv_detector(r)
    acc = sum(det.detectMarkers(render(w))[1] is not None for w in pay)
    print(f'random interiors, OpenCV radius {r}: accepted {acc}/{N} = {acc/N:.4f}; exact rate {exact[r]}/65536 = {exact[r]/65536:.4f}')
for b in (0, 1, 2):
    p = subprocess.run([AT, str(b)], input=b''.join(b'120 120\n' + render(w).tobytes() for w in pay), capture_output=True)
    acc = sum(int(l.split()[0]) > 0 for l in p.stdout.decode().splitlines())
    print(f'random interiors, AprilTag bits {b}: accepted {acc}/{N} = {acc/N:.4f}; exact rate {exact[b]/65536:.4f}')
# ---- synthetic clutter scenes (not camera images)
rng = np.random.default_rng(7)
scenes = []
for _ in range(300):
    img = rng.integers(90, 170, (480, 640)).astype(np.uint8)
    for _ in range(rng.integers(20, 60)):
        x, y = rng.integers(0, 600), rng.integers(0, 440); w, h = rng.integers(8, 120), rng.integers(8, 120)
        img[y:y + h, x:x + w] = 0 if rng.random() < .5 else 255
    for _ in range(rng.integers(3, 10)):   # tag-like blocks: black square, random 4x4 interior, white margin
        s = int(rng.integers(5, 14)); x, y = rng.integers(0, 640 - 10 * s), rng.integers(0, 480 - 10 * s)
        img[y:y + 10 * s, x:x + 10 * s] = cv2.resize(render(int(rng.integers(0, 65536))), (10 * s, 10 * s), interpolation=cv2.INTER_NEAREST)
    scenes.append(cv2.GaussianBlur(img, (3, 3), 0.8))
def count_cv(det): return sum(0 if (ids := det.detectMarkers(im)[1]) is None else len(ids) for im in scenes)
a = cv2.aruco
res = {f'NR60 OpenCV r{r}': count_cv(nr60.opencv_detector(r)) for r in (0, 1, 2)}
for name, dd in [('ArUco 4x4_50', a.DICT_4X4_50), ('AprilTag 16h5 (OpenCV)', a.DICT_APRILTAG_16h5)]:
    res[name + ' default params'] = count_cv(a.ArucoDetector(a.getPredefinedDictionary(dd), a.DetectorParameters()))
for b in (0, 1, 2):
    p = subprocess.run([AT, str(b)], input=b''.join(b'640 480\n' + im.tobytes() for im in scenes), capture_output=True)
    res[f'NR60 AprilTag bits {b}'] = sum(int(l.split()[0]) for l in p.stdout.decode().splitlines())
print('synthetic clutter, 300 scenes 640x480 with random blocks and random tag-shaped patches, detections:', res)
