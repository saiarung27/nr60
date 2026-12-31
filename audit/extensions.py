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


def two():
    constant = 10**13
    types = []
    for a, b, c in product(range(9), repeat=3):
        d = 8-a-b-c
        if d < 0 or min(a+b, a+c) < 3:
            continue
        for i, j in product(range(a+1), range(d+1)):
            if b+c+2*(min(i, a-i)+j) >= 6:
                types.append((a, b, c, d, i, j))
    require(len(types) == 429, 'type count')
    cases = {}
    for line in (HERE / 'two.txt').read_text().splitlines():
        row = tuple(map(int, line.split()))
        if len(row) == 9:
            m, beta, *gamma, eta = row
            require(m not in cases, 'duplicate case')
            rows = []
            cases[m] = beta, gamma, eta, rows
        else:
            u, v, h, *w, scale = row
            require(len(w) == 6 and min(u, v, h) >= 0 and u % 2 == 0
                    and u+v+2*h <= 8 and scale > 0, 'invalid feature')
            rows.append(row)
    require(set(cases) == set(range(15)), 'missing case')
    for m, (beta, gamma, eta, rows) in cases.items():
        def score(t, diagonal):
            a, b, c, *_ = t
            k, l = a+b, a+c
            z = lambda r: 121*(r == 8)-m
            return (constant + kernel(rows, *t) + gamma[k-3]*z(l)
                    + gamma[l-3]*z(k) + eta*((k == l == 8) - m*(diagonal and k == 8))
                    + (beta*z(k) if diagonal else 0))

        diag = max(score((k, 0, 0, 8-k, 0, 0), True) for k in range(3, 9))
        off = max(score(t, False) for t in types)
        require(diag < 121*constant and off <= 0, f'case {m}: {diag}, {off}')
        print('m, max diagonal, max off:', m, diag, off)
    print('121 half-turn pairs excluded in every case.')


def corners():
    from verify import rotations, histogram
    original = [int(w, 16) for w in (HERE.parent/'evidence/markers.txt').read_text().split()]
    require(len(original) == 60, 'dictionary size')
    for mask, minimum in [(0, 6), (0x9009, 4)]:
        require(len(set(rotations(mask))) == 1, 'mask must commute with rotation')
        views = [y for x in original for y in rotations(x ^ mask)]
        require(min(histogram(views)) == 6, 'invalid dictionary')
        require(min(min(x.bit_count(), 16-x.bit_count()) for x in views) == minimum,
                'weight invariant')
    print('Corner flip distinguishes dictionaries under cell permutations and global inversion.')


if __name__ == '__main__':
    mirror()
    two()
    corners()
