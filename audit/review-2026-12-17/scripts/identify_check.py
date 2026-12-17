import sys, numpy as np
sys.path.insert(0, sys.argv[1]); import nr60
d = nr60.opencv_dictionary(); res = {}
for i in range(60):
    for t in range(4):
        w = nr60.encode(i, t)
        bits = np.array([1 - ((w >> b) & 1) for b in range(16)], np.uint8).reshape(4, 4)
        ok, idx, r = d.identify(bits, 0.0)
        res.setdefault(t, set()).add((bool(ok), int(idx) == i, int(r)))
print('identify on a clockwise-turned view -> (found, right id, rotation):', {t: sorted(v) for t, v in res.items()})
