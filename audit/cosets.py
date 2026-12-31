"""Classify optima with at least four translations. No assumption on the remaining optima."""
from itertools import combinations, permutations, product
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
CYCLES = ((0,3,15,12), (1,7,14,8), (2,11,13,4), (5,6,10,9))


def turn(x):
    return sum(((x >> i) & 1) << (4*(i%4)+3-i//4) for i in range(16))


def permutations_of_cells():
    for perm in permutations(CYCLES):
        for offsets in product(range(4), repeat=4):
            yield tuple((i, v[(j+s)%4]) for c, v, s in zip(CYCLES, perm, offsets)
                        for j, i in enumerate(c))


def transform(x, p):
    return sum(((x >> i) & 1) << j for i, j in p)


def subgroups():
    # Extend an invariant flag by one fixed vector in the quotient.
    groups = {frozenset([0])}
    rotations = [turn(i) for i in range(65536)]
    for _ in range(2):
        groups = {h | frozenset(x ^ y for y in h)
                  for h in groups for x, r in enumerate(rotations)
                  if x ^ r in h and all((x ^ y).bit_count() >= 6 for y in h)}
    todo = {tuple(sorted(h)) for h in groups}
    if len(todo) != 89:
        raise ValueError('subgroup coverage')
    while todo:
        h = min(todo)
        yield h
        for p in permutations_of_cells():
            todo.discard(tuple(sorted(transform(x, p) for x in h)))


def main():
    groups = list(subgroups())
    if len(groups) != 8:
        raise ValueError('group reduction')
    data = ''.join(' '.join(map(str, h)) + '\n' for h in groups)
    with tempfile.TemporaryDirectory() as tmp:
        exe = Path(tmp)/'search'
        subprocess.run(['c++', '-O3', '-std=c++17', ROOT/'cosets.cpp', '-o', exe], check=True)
        result = subprocess.run([exe], input=data, capture_output=True, text=True, check=True)
    candidates = {frozenset(map(int, line.split())) for line in result.stdout.splitlines()}
    if len(candidates) != 512 or len(result.stdout.splitlines()) != 576:
        raise ValueError('search count')
    markers = (ROOT.parent/'evidence/markers.txt').read_text().split()
    witness = set()
    for token in markers:
        x = int(token, 16)
        for _ in range(4):
            witness.add(x)
            x = turn(x)
    masks = [sum(1 << j for cycle in cycles for j in cycle)
             for n in range(5) for cycles in combinations(CYCLES, n)]
    for p in permutations_of_cells():
        v = [transform(x, p) for x in witness]
        for mask in masks:
            candidates.discard(frozenset(x ^ mask for x in v))
        if not candidates:
            print('ONE CLASS WITH AT LEAST FOUR TRANSLATIONS')
            return
    raise ValueError('unmatched candidate')


if __name__ == '__main__':
    main()
