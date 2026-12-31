"""Enumerate features by deletion, without importing the closed formulas."""
from collections import Counter
from functools import cache
from itertools import combinations_with_replacement, product
from pathlib import Path

ROOT = Path(__file__).resolve().parent


@cache
def features(vertices):
    # A vertex is (s, s', sign of first-bit agreement). Process it once,
    # either skipping it, choosing it as a singleton, or matching it.
    if not vertices:
        return {(0, 0, 0): 1}
    (s, t, sign), tail = vertices[0], vertices[1:]
    counts = Counter(features(tail))
    if s == t:
        for (u, v, h), value in features(tail).items():
            counts[u+s, v+1-s, h] += sign*value
    for i, (x, y, _) in enumerate(tail):
        factor = (s-x)*(t-y)
        if factor:
            for (u, v, h), value in features(tail[:i]+tail[i+1:]).items():
                counts[u, v, h+1] += factor*value
    return counts


def samples(n):
    kinds = [(1, 1, 1), (1, 1, -1), (0, 0, 1), (0, 0, -1), (1, 0, 1), (0, 1, 1)]
    for vertices in combinations_with_replacement(kinds, n):
        k = sum(s for s, _, _ in vertices)
        l = sum(t for _, t, _ in vertices)
        if min(k, l) < 3:
            continue
        left = [(0, s) for s, _, _ in vertices]
        right = [(int(z < 0), int(z < 0) ^ t) for _, t, z in vertices]
        distances = [sum(a != c for x, y in zip(left, right)
                         for a, c in zip(x, y[::step])) for step in (1, -1)]
        fixed = 16-2*n
        for e in range(fixed+1):
            diagonal = distances[0]+e == 0
            if not diagonal and min(distances)+e < 6:
                continue
            signs = Counter()
            for subset in product(range(2), repeat=fixed):
                signs[sum(subset)] += (-1)**sum(subset[:e])
            yield k, l, diagonal, features(vertices), signs


def check():
    cases = {}
    for line in (ROOT/'two.txt').read_text().splitlines():
        data = list(map(int, line.split()))
        if len(data) == 9:
            cases[data[0]] = (data[1:], [])
            rows = cases[data[0]][1]
        else:
            rows.append(data)
    if sorted(cases) != list(range(15)):
        raise ValueError('case coverage')
    mirror = [list(map(int, line.split())) for line in (ROOT/'mirror.txt').read_text().splitlines()]
    for n in [6, 8]:
        seen = Counter()
        for k, l, diag, f, signs in samples(n):
            seen[diag] += 1
            if n == 6:
                value = 10**10 + sum(row[-1]*row[k+1]*row[l+1]*signs[row[3]]
                                     * f.get(tuple(row[:3]), 0) for row in mirror)
                if value > (113*10**10-1 if diag else 0):
                    raise ValueError('reflection')
                continue
            for m, (p, rows) in cases.items():
                value = 10**13 + sum(row[-1]*row[k]*row[l]*f.get(tuple(row[:3]), 0)
                                     for row in rows)
                value += p[k-2]*(121*(l == 8)-m) + p[l-2]*(121*(k == 8)-m)
                value += p[-1]*(k == l == 8)
                if diag:
                    value += p[0]*(121*(k == 8)-m) - p[-1]*m*(k == 8)
                if value > (121*10**13-1 if diag else 0):
                    raise ValueError(('two views', m))
        if (seen[False], seen[True]) != ((568, 4) if n == 6 else (429, 6)):
            raise ValueError('incomplete enumeration')
    print('DIRECT FEATURE ENUMERATION PASS')


if __name__ == '__main__':
    check()
