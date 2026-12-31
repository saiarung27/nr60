"""Optional check of the two published examples linked in CLEARANCE.md."""
from hashlib import sha256
from itertools import combinations
from pathlib import Path
import re
import sys


def rotations(bits):
    grid = [bits[i:i + 4] for i in range(0, 16, 4)]
    for _ in range(4):
        yield ''.join(map(''.join, grid))
        grid = list(zip(*grid[::-1]))


def check(words, size):
    views = [v for bits in words for v in rotations(bits)]
    if len(views) != 4 * size or len(set(views)) != len(views):
        raise SystemExit('incorrect number of distinct observations')
    pairs = list(combinations(views, 2))
    minimum = min(sum(a != b for a, b in zip(x, y, strict=True)) for x, y in pairs)
    if minimum != 6:
        raise SystemExit(f'unexpected minimum {minimum}')
    print(f'{size} markers, {len(views)} views, {len(pairs)} pairs, minimum {minimum}')


def baseline(path, size, expected_hash):
    data = Path(path).read_bytes()
    if sha256(data).hexdigest() != expected_hash:
        raise SystemExit(f'wrong input version for {path}')
    rows = re.findall(r'^marker_(\d+): "([01]{16})"$', data.decode(), re.M)
    if [int(i) for i, _ in rows] != list(range(size)):
        raise SystemExit('missing or reordered marker')
    check([bits for _, bits in rows], size)


if __name__ == '__main__':
    if len(sys.argv) != 3:
        raise SystemExit('Supply the original 31-marker and 34-marker .set files in that order')
    baseline(sys.argv[1], 31, '599d7d451ec87120764b1068997f4e2cb19d95ed1bc6b630f3272565b9a37de1')
    baseline(sys.argv[2], 34, 'cdb77c1d9dc823dd38b024a220542621645031af32aa26f627dcaa4546265d59')
    grids = (Path(__file__).resolve().parent.parent / 'evidence/markers.txt').read_text().split()
    check([f'{int(h, 16):016b}'[::-1] for h in grids], 60)
