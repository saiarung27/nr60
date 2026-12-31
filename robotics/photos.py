#!/usr/bin/env python3
"""Count false detections in photos that contain no markers.

Usage: python3 robotics/photos.py PATH/TO/BSDS500/data/images [COMPILED tests/photos.c]
The 500 photos are from https://github.com/BIDS/BSDS500 at commit a04b7c6c3a9f0ace74bf205c72a43d32e1c72722.
Each photo is used at its own size and enlarged twice, so there are 1,000 passes per detector.
"""
from hashlib import sha256
from pathlib import Path
import subprocess
import sys

import cv2

sys.path.insert(0, str(Path(__file__).resolve().parent))
import nr60

SET = "e288e45551b99b0407258082b88c7ea95724d78b5fe46ab543fca37f08c6da4c"


def found(ids):
    return 0 if ids is None else len(ids)


def raw(dictionary, radius):
    params = cv2.aruco.DetectorParameters()
    params.errorCorrectionRate = 1.0
    detector = cv2.aruco.ArucoDetector(cv2.aruco.Dictionary(dictionary.bytesList.copy(), 4, radius), params)
    return lambda image: found(detector.detectMarkers(image)[1])


def guarded(radius):
    return lambda image: found(nr60.detect(image, max_errors=radius)[1])


def native(program, bits, family):
    p = subprocess.Popen([program, str(bits), family], stdin=subprocess.PIPE, stdout=subprocess.PIPE)

    def count(image):
        h, w = image.shape
        p.stdin.write(f"{w} {h}\n".encode() + image.tobytes())
        p.stdin.flush()
        return int(p.stdout.readline())
    return count


def main():
    files = sorted(Path(sys.argv[1]).glob("*/*.jpg"))
    digest = sha256("".join(sha256(f.read_bytes()).hexdigest() for f in files).encode()).hexdigest()
    if len(files) != 500 or digest != SET:
        raise SystemExit(f"not the expected 500 photos: {len(files)} files, digest {digest}")
    ours = nr60.opencv_dictionary()
    aruco = cv2.aruco.getPredefinedDictionary(cv2.aruco.DICT_4X4_50)
    april = cv2.aruco.getPredefinedDictionary(cv2.aruco.DICT_APRILTAG_16h5)
    tests = {}
    for r in range(3):
        tests[f"nr60.detect (guarded),{r},NR60"] = guarded(r)
        tests[f"OpenCV,{r},NR60"] = raw(ours, r)
        if r < 2:
            tests[f"OpenCV,{r},ArUco 4x4_50"] = raw(aruco, r)
        tests[f"OpenCV,{r},AprilTag 16h5"] = raw(april, r)
    if len(sys.argv) > 2:
        for bits in range(3):
            tests[f"AprilTag library,{bits},NR60"] = native(sys.argv[2], bits, "nr60")
            tests[f"AprilTag library,{bits},AprilTag 16h5"] = native(sys.argv[2], bits, "16h5")
    total = {name: [0, 0] for name in tests}
    for f in files:
        photo = cv2.imread(str(f), cv2.IMREAD_GRAYSCALE)
        for k, image in enumerate((photo, cv2.resize(photo, None, fx=2, fy=2, interpolation=cv2.INTER_CUBIC))):
            for name, count in tests.items():
                total[name][k] += count(image)
    print("detector,corrected cells,family,own size,twice the size,total")
    for name, (one, two) in sorted(total.items()):
        print(f"{name},{one},{two},{one + two}")


if __name__ == "__main__":
    main()
