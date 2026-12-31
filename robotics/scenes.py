"""Reproduce the calibration-photo experiment without downloading any data."""
from collections import Counter
from hashlib import sha256
from pathlib import Path
import sys
import cv2
import numpy as np
import nr60
from camera_check import score


def main(folder):
    cv2.setNumThreads(1)
    family = nr60.opencv_dictionary()
    reference = np.float32([[0, 0], [127, 0], [127, 127], [0, 127]])
    total = Counter()
    for entry in Path(__file__).with_name('scenes.sha256').read_text().splitlines():
        digest, name = entry.split()
        path = folder / name
        if sha256(path.read_bytes()).hexdigest() != digest:
            raise ValueError(f'unexpected photo {name}')
        image = cv2.imread(str(path), cv2.IMREAD_GRAYSCALE)
        result = score(image)
        ok, points = cv2.findChessboardCorners(image, (9, 6))
        if not ok:
            raise ValueError(f'grid not found in {name}')
        grid = points.reshape(6, 9, 2)
        dst = grid[[1, 1, 5, 5], [2, 6, 6, 2]]
        transform = cv2.getPerspectiveTransform(reference, dst)
        center = dst.mean(axis=0)
        tolerance = 0.2 * np.linalg.norm(dst[1] - dst[0])
        for idx in range(60):
            tile = np.pad(family.generateImageMarker(idx, 96), 16, constant_values=255)
            for turn in range(4):
                frame = image.copy()
                cv2.warpPerspective(np.rot90(tile, turn), transform, image.shape[::-1],
                                    dst=frame, borderMode=cv2.BORDER_TRANSPARENT)
                result.update(score(frame, idx, center, tolerance))
        print(name, dict(result))
        total.update(result)
    print('Totals', dict(total))


if __name__ == '__main__':
    main(Path(sys.argv[1]))
