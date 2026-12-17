import sys, numpy as np, cv2
sys.path.insert(0, sys.argv[1]); import nr60
d = nr60.opencv_dictionary(); a = cv2.aruco
def det(r):
    p = a.DetectorParameters(); p.errorCorrectionRate = 1.0
    return a.ArucoDetector(a.Dictionary(d.bytesList.copy(), 4, r), p)
D0 = det(0)
def run(name, mk):
    hits = wrong = 0
    for i in range(60):
        ids = D0.detectMarkers(mk(i))[1]
        if ids is not None: hits += 1; wrong += ids.flatten().tolist() != [i]
    print(f'{name}: detected {hits}/60, wrong ID {wrong}')
def neg(i, cell=12): return 255 - cv2.resize(d.generateImageMarker(i, 6), (6*cell, 6*cell), interpolation=cv2.INTER_NEAREST)
run('negative tag, black surround to image edge (white tag on black material)', lambda i: np.pad(neg(i), 48, constant_values=0))
run('negative tag, 1-cell black ring, then white page', lambda i: np.pad(np.pad(neg(i), 12, constant_values=0), 36, constant_values=255))
run('negative tag, 2-cell black ring, then white page', lambda i: np.pad(np.pad(neg(i), 24, constant_values=0), 24, constant_values=255))
run('negative tag, 1-cell black ring, then mid gray', lambda i: np.pad(np.pad(neg(i), 12, constant_values=0), 36, constant_values=128))
run('negative tag alone on mid gray', lambda i: np.pad(neg(i), 48, constant_values=128))
run('negative tag, black surround, 1.5x blur', lambda i: cv2.GaussianBlur(np.pad(neg(i), 48, constant_values=0), (0, 0), 1.5))
