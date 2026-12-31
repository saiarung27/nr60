"""Score one known target per frame or negatives using a local CSV of labels."""
import argparse
import csv
from pathlib import Path
from collections import Counter
import cv2
import numpy as np
import nr60


def score(image, target=None, center=None, tolerance=None, radius=1):
    corners, ids, _ = nr60.detect(image, radius)
    found = [] if ids is None else ids.ravel().tolist()
    if target is None:
        return Counter(negatives=1, false_hits=len(found))
    if target not in range(60) or center is None or not np.isfinite(center).all():
        raise ValueError('invalid reference ID or location')
    if tolerance is None or not np.isfinite(tolerance) or tolerance <= 0:
        raise ValueError('invalid tolerance')
    # Match by location before consulting the ID. Never credit an ID elsewhere.
    near = [(np.linalg.norm(c.reshape(4, 2).mean(axis=0) - center), i)
            for i, c in enumerate(corners)]
    match = min(near, default=(float('inf'), None))
    if match[0] > tolerance:
        return Counter(targets=1, missed=1, extra=len(found))
    verdict = 'correct' if found[match[1]] == target else 'wrong'
    return Counter(targets=1, extra=len(found) - 1, **{verdict: 1})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('labels', type=Path)
    parser.add_argument('--radius', type=int, choices=(0, 1, 2), default=1)
    args = parser.parse_args()
    totals = Counter()
    with args.labels.open(newline='') as source:
        rows = csv.DictReader(source)
        if rows.fieldnames != ['image', 'id', 'x', 'y', 'tolerance']:
            raise ValueError('expected image,id,x,y,tolerance')
        for row in rows:
            path = args.labels.parent / row['image']
            gray = cv2.imread(str(path), cv2.IMREAD_GRAYSCALE | cv2.IMREAD_IGNORE_ORIENTATION)
            if gray is None:
                raise ValueError(f'unreadable frame {path}')
            if row['id'] == '-':
                result = score(gray, radius=args.radius)
            else:
                result = score(gray, int(row['id']), (float(row['x']), float(row['y'])),
                               float(row['tolerance']), args.radius)
            totals.update(result)
            print(row['image'], dict(result))
    if not totals:
        raise ValueError('no labeled frames')
    print('Totals', dict(totals))


if __name__ == '__main__':
    main()
