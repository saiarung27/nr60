#!/usr/bin/env python3
"""Recompute the numbers of paper/nr60.tex. The certificate is read from the table of the paper. Standard library only."""
from itertools import combinations, product
from math import comb, factorial
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent
tex = (HERE / "nr60.tex").read_text()


def need(ok, what):
    if not ok:
        raise SystemExit("FAILED: " + what)
    print("ok:", what)


def printed(n):
    return f"{n:,}".replace(",", "{,}") in tex


# the certificate, as printed
rows = {}
for line in (HERE / "certificate.tex").read_text().splitlines()[1:]:
    cells = [c.replace("$-$", "-").strip() for c in line.removesuffix(r"\\").split("&")]
    for part in (cells[:11], cells[11:]):
        if part[0]:
            rows[int(part[0])] = tuple(map(int, part[1:]))
R = [rows[i] for i in range(1, 48)]
need(len(rows) == 47 and R == [tuple(map(int, l.split())) for l in (HERE.parent / "evidence/weights.txt").read_text().splitlines()],
     "the table in the paper is evidence/weights.txt")
need(R[0] == (0, 0, 0, 1, 1, 1, 1, 1, 1, 10000) and all(q[0] % 2 == 0 and q[-1] > 0 and q[0] + q[1] + 2 * q[2] <= 8 for q in R),
     "form of the rows")

kappa = lambda m, n, e: sum((-1)**r * comb(e, r) * comb(n - e, m - r) for r in range(m + 1))
mu = lambda h, a, b, c, d: sum((-1)**r * factorial(r) * factorial(h - r) * comb(a, h - r) * comb(d, h - r) * comb(b, r) * comb(c, r) for r in range(h + 1))


def F(a, b, c, d, i, j):
    return sum(q[9] * q[a + b] * q[a + c] * kappa(q[0], a, i) * kappa(q[1], d, j) * mu(q[2], a - q[0], b, c, d - q[1])
               for q in R if q[0] <= a and q[1] <= d)          # q[k] is w_k for k = 3..8


diag = [F(k, 0, 0, 8 - k, 0, 0) for k in range(3, 9)]
types = [(a, b, c, 8 - a - b - c, i, j) for a, b, c in product(range(9), repeat=3) if a + b + c <= 8 and a + b >= 3 and a + c >= 3
         for i in range(a + 1) for j in range(9 - a - b - c) if b + c + 2 * (i + j) >= 6 and b + c + 2 * (a - i + j) >= 6]
need(len(types) == 429 and max(F(*t) for t in types) == -6, "429 admissible types, largest value -6")
need(all(map(printed, diag)) and max(diag) == 1219325 and max(diag) // 10000 == 121, "six diagonal values as printed, N <= 121")

# F from its definition, on random words (independent of Lemma 3)
import random
rnd = random.Random(60)


def direct(s, t, s2, t2):
    S, S2, out = {i for i in range(8) if s >> i & 1}, {i for i in range(8) if s2 >> i & 1}, 0
    for q in R:
        u, v, h = q[:3]
        for U in combinations(sorted(S & S2), u):
            for V in combinations([i for i in range(8) if i not in S | S2], v):
                sign = (-1)**sum((t ^ t2) >> r & 1 for r in U + V)
                rest = [i for i in range(8) if i not in U + V]

                def match(left, k):
                    if k == 0:
                        return 1
                    total = 0
                    for x, r in enumerate(left):          # r is the smallest position used by the remaining edges
                        for z in left[x + 1:]:
                            f = ((r in S) - (z in S)) * ((r in S2) - (z in S2))
                            if f:
                                total += f * match([y for y in left[x + 1:] if y != z], k - 1)
                    return total
                out += q[9] * q[len(S)] * q[len(S2)] * sign * match(rest, h)
    return out


n = 0
while n < 300:
    s, s2, t, t2 = (rnd.randrange(256) for _ in range(4))
    if min(s.bit_count(), s2.bit_count()) < 3:
        continue
    a, d = s & s2, 255 ^ (s | s2)
    ty = (a.bit_count(), (s & ~s2).bit_count(), (s2 & ~s).bit_count(), d.bit_count(), (a & (t ^ t2)).bit_count(), (d & (t ^ t2)).bit_count())
    if direct(s, t, s2, t2) != F(*ty):
        raise SystemExit("FAILED: Lemma 3")
    n += 1
print("ok: Lemma 3 agrees with the definition of F on 300 random pairs")

# the 60 markers
perm = lambda x, f: sum((x >> i & 1) << f(i) for i in range(16))
turn = lambda i: 4 * (i % 4) + 3 - i // 4
flip = lambda i: i // 4 * 4 + 3 - i % 4
def orbit(x, g=turn):
    out = [x]
    for _ in range(3):
        out.append(perm(out[-1], g))
    return out
need([turn(0), turn(3), turn(15), turn(12)] == [3, 15, 12, 0], "the turn is clockwise")
D = [int(w, 16) for w in (HERE.parent / "evidence/markers.txt").read_text().split()]
views = [y for x in D for y in orbit(x)]
hist = {}
for x, y in combinations(views, 2):
    k = (x ^ y).bit_count(); hist[k] = hist.get(k, 0) + 1
need(len(D) == 60 and hist == {6: 12544, 8: 3472, 10: 12544, 16: 120} and sum(hist.values()) == 28680 and all(map(printed, [12544, 3472, 28680])), "60 markers and their distances")
B = {0}
for g in re.findall(r"\\code\{([0-9a-f]{4})\}", tex.split("subsets of")[1].split(r"\]")[0]):
    B |= {b ^ int(g, 16) for b in B}
Q = [int(q, 16) for q in re.findall(r"\\code\{([0-9a-f]{4})\}", tex.split("let $Q=")[1].split("$, and")[0])]
C = {b ^ q for b in B for q in Q}
fixed = {x for x in C if orbit(x)[2] == x}
need(len(B) == 32 and len(C) == 256 and {perm(x, turn) for x in C} == C and len(fixed) == 16 and set(views) == C - fixed, "construction as printed")
need({(x ^ y).bit_count() for x, y in combinations(C, 2)} == {6, 8, 10, 16}, "distances of the code")

# Section 3
K = lambda j, d: sum((-1)**r * comb(d, r) * comb(16 - d, j - r) for r in range(j + 1))
P = [sum(w * K(j, d) for j, w in {0: 560, 1: 560, 2: 168, 3: 96, 4: 15, 12: 13, 13: 16}.items()) for d in range(17)]
need(P[0] == 143360 == 560 * 256 and all(P[d] == 0 if d in (6, 8, 10, 16) else P[d] < 0 for d in range(6, 17)), "polynomial P")

# Sections 6 and 7
ring = lambda i: (i + 4) % 16                              # 16 cells on a ring, quarter turn = shift by four
name, seen = {}, 0
for i in range(16):
    if i not in name:
        c, e = i, seen
        for _ in range(4):
            name[c] = e; c, e = turn(c), ring(e)
        seen += 1
V = [y for x in D for y in orbit(perm(x, name.get), ring)]
need(sorted(name.values()) == list(range(16)) and min((x ^ y).bit_count() for x, y in combinations(V, 2)) == 6, "60 markers on a ring of 16 cells")
E8 = views + [perm(x, flip) for x in views]
low = [(i, j) for i, j in combinations(range(480), 2) if (E8[i] ^ E8[j]).bit_count() == min(2, 16)]
need(min((x ^ y).bit_count() for x, y in combinations(E8, 2)) == 2, "with mirror images the distance is 2")
print("   closest pairs with mirror images: same marker", sum(i % 240 // 4 == j % 240 // 4 for i, j in low), "different markers", sum(i % 240 // 4 != j % 240 // 4 for i, j in low))
need(121 // 4 == 30 and 240 * 137 == 32880 and 240 * 17 == 4080 and printed(32880) and printed(4080), "remaining numbers")
print("PAPER CHECK PASS")
