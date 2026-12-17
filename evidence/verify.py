#!/usr/bin/env python3
"""Exact NR60 audit. Python >= 3.10. No packages or optimization solver required."""
from collections import Counter
from itertools import combinations, product
from math import comb, factorial
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def require(ok, message):
    if not ok:
        raise ValueError(message)


def K(n, m, i):
    """Coefficient of z^m in (1-z)^i (1+z)^(n-i)."""
    return sum((-1)**r * comb(i, r) * comb(n-i, m-r) for r in range(m+1))


def matching(A, B, C, D, h):
    """Signed sum over h disjoint edges on the remaining positions."""
    return sum((-1)**r * factorial(r) * factorial(h-r)
               * comb(A, h-r) * comb(D, h-r) * comb(B, r) * comb(C, r)
               for r in range(h+1))


def kernel(rows, a, b, c, d, i, j):
    value = 0
    for u, v, h, *w, scale in rows:
        if u <= a and v <= d:
            value += (scale * w[a+b-3] * w[a+c-3] * K(a, u, i) * K(d, v, j)
                      * matching(a-u, b, c, d-v, h))
    return value


def upper():
    rows = [tuple(map(int, r.split())) for r in (ROOT/'weights.txt').read_text().splitlines()]
    require(len(rows) == 47 and rows[0] == (0, 0, 0, 1, 1, 1, 1, 1, 1, 10000),
            'missing or malformed constant term')
    for row in rows:
        require(len(row) == 10 and min(row[:3]) >= 0 and row[0] % 2 == 0
                and sum(row[:3])+row[2] <= 8 and row[-1] > 0, f'invalid term {row}')
    diag = [kernel(rows, k, 0, 0, 8-k, 0, 0) for k in range(3, 9)]
    off = {}
    for a, b, c in product(range(9), repeat=3):
        d = 8-a-b-c
        if d < 0 or min(a+b, a+c) < 3:
            continue
        for i, j in product(range(a+1), range(d+1)):
            if b+c+2*(i+j) >= 6 and b+c+2*(a-i+j) >= 6:
                t = a, b, c, d, i, j
                off[t] = kernel(rows, *t)
    require(max(off.values()) <= 0, f'positive entry at {max(off, key=off.get)}')
    require(max(diag) < 122 * rows[0][-1], 'diagonal too large to exclude 61')
    print('Terms including constant:', len(rows))
    print('Diagonals k=3..8:', *diag)
    print('Admissible ordered off-diagonal types:', len(off), 'maximum:', max(off.values()))
    print('Upper bound on half-turn pairs:', max(diag)//rows[0][-1])
    print('Upper bound on markers:', max(diag)//(2*rows[0][-1]))
    return diag, off


def full_size_check():
    # Walsh-square argument in the accompanying note for ALL size-256 codes.
    weights = {0:560, 1:560, 2:168, 3:96, 4:15, 12:13, 13:16}
    f = [sum(w*K(16, j, d) for j, w in weights.items()) for d in range(17)]
    require(f[0] == 256*weights[0] and max(f[6:]) == 0
            and [d for d in range(6,17) if f[d] == 0] == [6,8,10,16],
            'full-size LP polynomial fails')
    print('Full-size LP values at 0 and 6..16:', f[0], *f[6:])


def rotate(x):
    # Bit 4*r+c is row r, column c, indexed from the top left. Clockwise.
    return sum(((x >> (4*r+c)) & 1) << (4*c+3-r)
               for r, c in product(range(4), repeat=2))


def rotations(x):
    turn = rotate(x)
    half = rotate(turn)
    return (x, turn, half, rotate(half))


def histogram(xs):
    return Counter((x ^ y).bit_count() for x, y in combinations(xs, 2))


def lower():
    base = {0}
    for generator in [0xffff, 0xf710, 0x4db2, 0x1bd8, 0x2e74]:
        base |= {x ^ generator for x in base}
    offsets = [0x0000, 0x55c0, 0x66a0, 0x29e0, 0x1f20, 0x7a40, 0x4370, 0x3c90]
    code = {x ^ q for x in base for q in offsets}
    require(len(code) == 256 and {rotate(x) for x in code} == code, 'bad full code')
    require(histogram(code) == {6:14336, 8:3840, 10:14336, 16:128}, 'bad full distances')
    fixed = {x for x in code if rotate(rotate(x)) == x}
    require(len(fixed) == 16, 'bad half-turn fixed count')
    markers = [int(w, 16) for w in (ROOT/'markers.txt').read_text().split()]
    require(len(markers) == 60 and markers == sorted({min(rotations(x)) for x in code-fixed}),
            'dictionary does not equal the stated construction')
    observations = [y for x in markers for y in rotations(x)]
    require(len(set(observations)) == 240 and set(observations) == code-fixed,
            'bad oriented patterns')
    distances = histogram(observations)
    require(distances == {6:12544, 8:3472, 10:12544, 16:120}, 'bad pair distances')
    print('Full code:', len(code), 'fixed by half-turn:', len(fixed))
    print('Markers:', len(markers), 'oriented words:', len(observations))
    print('Distances over', sum(distances.values()), 'pairs:', dict(sorted(distances.items())))
    # A unique lookup for every pattern with 0, 1, or 2 flipped cells.
    masks = [0] + [1 << i for i in range(16)]
    masks += [(1 << i) | (1 << j) for i, j in combinations(range(16), 2)]
    ball = {x ^ e for x in observations for e in masks}
    require(len(ball) == 240*137, 'two-error decoding collision')
    print('Distinct received words with up to two errors:', len(ball))
    return markers


def local_check(markers):
    existing = [rotations(m) for m in markers]
    counts = Counter()
    for x in range(1 << 16):
        obs = rotations(x)
        if min(obs) != x or x in markers or min(histogram(obs)) < 6:
            continue
        # Rotating both words preserves distance, so compare one outer orientation.
        count = sum(any((x ^ y).bit_count() < 6 for y in orbit) for orbit in existing)
        counts[count] += 1
    require(sum(counts.values()) == 13476 and min(counts) == 11 and counts[11] == 32,
            'unexpected outside conflict counts')
    print('Eligible outside markers:', sum(counts.values()), 'fewest conflicts:', min(counts),
          'attained by:', counts[min(counts)])


if __name__ == '__main__':
    upper()
    full_size_check()
    local_check(lower())
    print('PASS')
