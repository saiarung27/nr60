"""Supplementary integer certificates, separate from the Lean results."""
from itertools import product
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'evidence'))
from verify import K, kernel, require


def mirror():
    rows = [tuple(map(int, line.split())) for line in
            (HERE / 'mirror.txt').read_text().splitlines()]
    constant = 10**10
    for row in rows:
        u, v, h, r, *w, scale = row
        require(len(w) == 4 and min(u, v, h, r) >= 0 and u % 2 == 0
                and u + v + 2*h <= 6 and r <= 4 and scale > 0, 'invalid row')

    def score(a, b, c, d, i, j, e):
        return constant + sum(
            K(4, r, e)*kernel([(u, v, h, *w, scale)], a, b, c, d, i, j)
            for u, v, h, r, *w, scale in rows)

    diag = [score(k, 0, 0, 6-k, 0, 0, 0) for k in range(3, 7)]
    off = []
    for a, b, c in product(range(7), repeat=3):
        d = 6-a-b-c
        if d < 0 or min(a+b, a+c) < 3:
            continue
        for i, j, e in product(range(a+1), range(d+1), range(5)):
            if b+c+2*(min(i, a-i)+j)+e >= 6:
                off.append(score(a, b, c, d, i, j, e))
    require(max(off) <= 0 and max(diag) < 113*constant, 'mirror bound failed')
    print('Mirror types, max off, max diagonal:', len(off), max(off), max(diag))
    print('At most 112 diagonal-reflection pairs, hence at most 28 markers.')


if __name__ == '__main__':
    mirror()
