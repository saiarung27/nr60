"""Reproducible synthetic ID benchmark. All families use the same OpenCV detector."""
import csv
from itertools import combinations
import sys

import cv2
import numpy as np
import nr60

cv2.setNumThreads(1)
a = cv2.aruco
S = 12
FRAME = 10*S
HALF = FRAME // 2


def generate(word, condition):
    small = np.zeros((6,6), dtype=np.uint8)
    small[1:5,1:5] = np.array([255*((word>>j)&1) for j in range(16)]).reshape(4,4)
    img = np.pad(np.repeat(np.repeat(small,S,0),S,1),2*S,constant_values=255)
    if condition=='blur':
        img = cv2.GaussianBlur(img,(31,31),4)
    if condition=='occlusion':
        img[HALF-S:HALF+S, HALF-S:HALF+S] = 255
    return img


def run(out, label, family):
    examples = []
    for idx in range(len(family.bytesList)):
        tile = family.generateImageMarker(idx,6)[1:5,1:5]
        for k in range(4):
            word = sum(int(x>0)<<i for i,x in enumerate(np.rot90(tile,k).flat))
            examples.append((idx,word))
    words = {w for _,w in examples}
    distance = min((x^y).bit_count() for (_,x),(_,y) in combinations(examples,2))
    for radius in sorted({1,(distance-1)//2}):
        # Same sampled radius for every detector in each comparison.
        custom = a.Dictionary(family.bytesList.copy(),4,radius)
        params = a.DetectorParameters()
        params.errorCorrectionRate = 1.0
        detector = a.ArucoDetector(custom,params)
        covered = len(words)*(1+16+(120 if radius==2 else 0))
        out.writerow([label, distance, radius, 'uniform-payload', 65536, '-', covered, 65536-covered])
        for condition in ['clean','two-flips','blur','occlusion','random-interior']:
            correct = wrong = missed = 0
            rng = np.random.default_rng(6016)
            if condition == 'random-interior':
                inputs = [(None, int(x)) for x in rng.integers(0,65536,size=2000)]
            else:
                inputs = examples
            for idx, word in inputs:
                if condition=='two-flips':
                    u,v = map(int, rng.choice(16,2,replace=False))
                    word ^= (1<<u) | (1<<v)
                ids = detector.detectMarkers(generate(word,condition))[1]
                if ids is None:
                    missed += 1
                elif idx is not None and ids.flatten().tolist()==[idx]:
                    correct += 1
                else:
                    wrong += 1
            if condition=='clean' and correct!=len(inputs):
                raise RuntimeError(f'clean failure {label}')
            out.writerow([label,distance,radius,condition,len(inputs),
                          correct if condition!='random-interior' else '-',wrong,missed])


if __name__=='__main__':
    out = csv.writer(sys.stdout, lineterminator='\n')
    out.writerow(['family','distance','radius','condition','trials','correct_id',
                  'wrong_id_or_background_accept','rejected'])
    run(out,'NR60',nr60.opencv_dictionary())
    run(out,'ArUco-4x4-50',a.getPredefinedDictionary(a.DICT_4X4_50))
    run(out,'AprilTag-16h5',a.getPredefinedDictionary(a.DICT_APRILTAG_16h5))
