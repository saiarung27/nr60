import sys, numpy as np, cv2
sys.path.insert(0, sys.argv[1]); import nr60
a = cv2.aruco; S = 12
def rot(w): return sum(((w >> i) & 1) << (4*(i % 4) + 3 - i//4) for i in range(16))
def views_from_dict(d):
    out = {}
    for i in range(len(d.bytesList)):
        t = d.generateImageMarker(i, 6)[1:5, 1:5]
        w = sum(int(x == 0) << k for k, x in enumerate(t.flat))   # black = 1
        for k in range(4): out[w] = (i, k); w = rot(w)
    return out
def render(word):
    g = np.full((10, 10), 255, np.uint8); g[2:8, 2:8] = 0
    for b in range(16):
        if not (word >> b) & 1: g[3 + b//4, 3 + b%4] = 255
    return np.repeat(np.repeat(g, S, 0), S, 1)
for name, d in [('NR60', nr60.opencv_dictionary()), ('ArUco 4x4_50', a.getPredefinedDictionary(a.DICT_4X4_50)),
                ('AprilTag 16h5', a.getPredefinedDictionary(a.DICT_APRILTAG_16h5))]:
    v = views_from_dict(d)
    comp = sum(1 for w in v if (w ^ 0xffff) in v)
    n = len(d.bytesList); masters = [w for w, (i, k) in v.items() if k == 0]
    pr = a.DetectorParameters(); pr.errorCorrectionRate = 0.0
    det = a.ArucoDetector(a.Dictionary(d.bytesList.copy(), 4, 0), pr)
    hits = own = compmatch = 0
    for w in masters:
        i = v[w][0]; ids = det.detectMarkers(255 - render(w))[1]
        if ids is not None:
            hits += 1; got = ids.flatten().tolist()
            own += got == [i]; compmatch += (w ^ 0xffff) in v and got == [v[w ^ 0xffff][0]]
    print(f'{name}: views whose bitwise complement is also a view: {comp}/{len(v)}; inverted prints read at radius 0: {hits}/{n}, as own ID {own}, as the complement\'s ID {compmatch}')
