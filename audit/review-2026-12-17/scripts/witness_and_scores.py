"""Independent checks for NR60 written by the reviewer.

Reads only data files (markers.txt, Witness.lean, Certificate.lean) from the
checkout given as argv[1]. Every definition below is re-derived from the
problem statement or transcribed from the Lean definitions, not imported
from the repository's Python or C++.
"""
import itertools
import random
import re
import sys
from collections import Counter
from pathlib import Path

import numpy as np

ROOT = Path(sys.argv[1])

# ---------------------------------------------------------------- grids
# Lean: fromHex n p = n.testBit (4*row + col); rot x (r,c) = x (3-c, r).
CELLS = [(r, c) for r in range(4) for c in range(4)]


def from_hex(n):
    return {(r, c): (n >> (4 * r + c)) & 1 for r, c in CELLS}


def rot(g):
    return {(r, c): g[(3 - c, r)] for r, c in CELLS}


def dist(a, b):
    return sum(a[p] != b[p] for p in CELLS)


def key(g):
    return sum(g[(r, c)] << (4 * r + c) for r, c in CELLS)


markers = [int(t, 16) for t in (ROOT / 'evidence/markers.txt').read_text().split()]
lean_w = (ROOT / 'NR60/Witness.lean').read_text()
codes_block = lean_w.split('def codes : List Nat := [', 1)[1].split(']', 1)[0]
codes = [int(t, 16) for t in re.findall(r'0x[0-9a-f]+', codes_block)]
print('markers.txt words:', len(markers), ' Witness.lean codes:', len(codes),
      ' identical lists:', markers == codes)

# Clockwise check of the Lean rot on a single lit cell: (0,0) should go to (0,3).
g = {p: int(p == (0, 0)) for p in CELLS}
print('rot sends cell (0,0) to', [p for p in CELLS if rot(g)[p]], '(clockwise if (0,3))')
assert all(rot(rot(rot(rot(from_hex(m))))) == from_hex(m) for m in markers)

views = []
for m in markers:
    x = from_hex(m)
    views += [x, rot(x), rot(rot(x)), rot(rot(rot(x)))]
pairs = list(itertools.combinations(range(len(views)), 2))
hist = Counter(dist(views[i], views[j]) for i, j in pairs)
print('views:', len(views), 'distinct:', len({key(v) for v in views}),
      'pairs:', len(pairs), 'min distance:', min(hist), 'histogram:', dict(sorted(hist.items())))
same = Counter(dist(views[i], views[j]) for i, j in pairs if i // 4 == j // 4)
print('within-marker pairs:', sum(same.values()), dict(sorted(same.items())))

# Lean's packed order: cells = top ++ map opposite top, views order x, half x, rot x, half(rot x).
top = [(0, 0), (0, 1), (0, 2), (0, 3), (1, 0), (1, 1), (1, 2), (1, 3)]
order = top + [(3 - r, 3 - c) for r, c in top]


def pack(gr):
    return sum(gr[p] << i for i, p in enumerate(order))


packed = []
for m in markers:
    x = from_hex(m)
    packed += [pack(v) for v in (x, rot(rot(x)), rot(x), rot(rot(rot(x))))]
batches = re.findall(r'private def batch(\d+) : List Nat := \[(.*?)\]', lean_w, re.S)
lean_rest = []
for _, body in sorted(batches, key=lambda b: int(b[0])):
    lean_rest += [int(t, 16) for t in re.findall(r'0x[0-9a-f]+', body)]
print('Witness.lean packed list equals reviewer packing:', lean_rest == packed, len(lean_rest))

# ---------------------------------------------------------------- scores
# Transcription of Counts/Features/Certificate. Hist = (p,q,b,c,r,s).
P, Q, B, C, R, S = range(6)


def drop(h, col):
    h = list(h)
    h[col] = max(0, h[col] - 1)
    return tuple(h)


def times(n, a):
    return 0 if n == 0 else n * a()


def select(one, f, h):
    p, q, b, c, r, s = h
    if one:
        return times(p, lambda: f(drop(h, P))) - times(q, lambda: f(drop(h, Q)))
    return times(r, lambda: f(drop(h, R))) - times(s, lambda: f(drop(h, S)))


def fast_edge(f, t):
    p, q, b, c, r, s = t
    return 2 * (times(p * r, lambda: f(drop(drop(t, P), R)))
                + times(p * s, lambda: f(drop(drop(t, P), S)))
                + times(q * r, lambda: f(drop(drop(t, Q), R)))
                + times(q * s, lambda: f(drop(drop(t, Q), S)))
                - times(b * c, lambda: f(drop(drop(t, B), C))))


def edges(n):
    if n == 0:
        return lambda t: 1
    inner = edges(n - 1)
    return lambda t: fast_edge(inner, t)


def slots(one, f, n):
    for _ in range(n):
        f = (lambda g: (lambda t: select(one, g, t)))(f)
    return f


def basis(u, v, h):
    return slots(True, slots(False, edges(h), v), u)


cert = (ROOT / 'NR60/Certificate.lean').read_text()
body = cert.split('def rows : List Row := [', 1)[1].split(']', 1)[0]
rows = [tuple(map(int, e.split(','))) for e in re.findall(r'⟨([^⟩]+)⟩', body)]
print('certificate rows:', len(rows))


def w(row, n):
    x3, x4, x5, x6, x7, x8 = row[3:9]
    return {4: x4, 3: x3, 5: x5, 6: x6, 7: x7}.get(n, x8)


fns = [basis(r[0], r[1], r[2]) for r in rows]


def residual(t):
    p, q, b, c, r_, s = t
    k, m = p + q + b, p + q + c
    return sum(row[9] * (w(row, k) * w(row, m)) * f(t) for row, f in zip(rows, fns))


def score(t):
    return 5760000 + residual(t)


allh = [h for h in itertools.product(range(9), repeat=6) if sum(h) == 8]
adm, diag = {}, {}
for h in allh:
    p, q, b, c, r, s = h
    k, m, d1, d2 = p + q + b, p + q + c, b + c + 2 * (q + s), b + c + 2 * (p + s)
    if k >= 3 and m >= 3 and d1 >= 6 and d2 >= 6:
        adm[h] = score(h)
    if k >= 3 and q == b == c == s == 0:
        diag[h] = score(h)
print('histograms of size 8:', len(allh), ' admissible:', len(adm), ' diagonal:', len(diag))
print('max admissible score:', max(adm.values()), 'at', max(adm, key=adm.get))
print('diagonal scores:', [diag[h] for h in sorted(diag, reverse=True)])
mx = max(diag.values())
print('max diagonal:', mx, ' 122*5760000 =', 122 * 5760000, ' slack =', 122 * 5760000 - 1 - mx,
      ' implied bound on 2|D|:', mx // 5760000)
assert max(adm.values()) <= 0 and mx <= 702719999

# Relation to evidence/cases.csv, weights.txt (factor 576) and audit.expected diagonals.
import csv
cases = list(csv.reader((ROOT / 'evidence/cases.csv').read_text().splitlines()))[1:]
print('cases.csv rows:', len(cases), 'sum of multiplicities:', sum(int(r[7]) for r in cases))
print('expected-transcript diagonals x 576:',
      [v * 576 for v in [1219250, 1219325, 1219296, 1178692, 1192706, 1201162]])
print('reviewer diagonals for k=3..8:', [diag[(k, 0, 0, 0, 8 - k, 0)] for k in range(3, 9)])
# Map each admissible Lean histogram to the (a,b,c,d,i,j) type used in cases.csv.
# a = pairs unequal in both (P+Q), b = only first (B), c = only second (C), d = equal in both (R+S),
# i = Q count, j = S count.
case_scores = {tuple(map(int, r[:6])): int(r[6]) for r in cases}
mism = 0
for h, sc in adm.items():
    p, q, b, c, r, s = h
    t = (p + q, b, c, r + s, q, s)
    if t not in case_scores or case_scores[t] * 576 != sc:
        mism += 1
print('admissible histograms not matching cases.csv x 576:', mism)

# ---------------------------------------------------------------- semantic checks
random.seed(20261217)


def hist_of(x, y):
    cnt = [0] * 6
    for p in top:
        op = (3 - p[0], 3 - p[1])
        a, bb = (x[p], x[op]), (y[p], y[op])
        ua, ub = a[0] ^ a[1], bb[0] ^ bb[1]
        if ua and ub:
            cnt[P if a[0] == bb[0] else Q] += 1
        elif ua:
            cnt[B] += 1
        elif ub:
            cnt[C] += 1
        else:
            cnt[R if a[0] == bb[0] else S] += 1
    return tuple(cnt)


bad = 0
for _ in range(20000):
    x, y = from_hex(random.randrange(1 << 16)), from_hex(random.randrange(1 << 16))
    p, q, b, c, r, s = hist_of(x, y)
    lev = lambda g: sum(g[p_] != g[(3 - p_[0], 3 - p_[1])] for p_ in top)
    if (b + c + 2 * (q + s), b + c + 2 * (p + s), p + q + b, p + q + c) != (
            dist(x, y), dist(x, rot(rot(y))), lev(x), lev(y)):
        bad += 1
print('random pairs where histogram metrics disagree with direct distances:', bad)

cache = {}


def K(h):
    if h not in cache:
        cache[h] = residual(h)
    return cache[h]


for trial in range(3):
    pts = [from_hex(random.randrange(1 << 16)) for _ in range(400)]
    G = np.array([[K(hist_of(a, b)) for b in pts] for a in pts], dtype=float)
    ev = np.linalg.eigvalsh(G)
    print(f'PSD sample {trial}: n=400 symmetric={np.allclose(G, G.T)} '
          f'min eigenvalue={ev.min():.3e} max={ev.max():.3e} rel={ev.min()/ev.max():.2e}')

# Lean Valid on the witness, computed directly from the Valid definition.
lean_views = []
for m in markers:
    x = from_hex(m)
    lean_views += [x, rot(rot(x)), rot(x), rot(rot(rot(x)))]
ok = all(dist(lean_views[i], lean_views[j]) >= 6
         for i, j in itertools.combinations(range(240), 2))
print('Valid(witness) by direct evaluation of the Lean definition:', ok)
