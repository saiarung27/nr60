"""Exhaustive mirror dictionary search. No third-party dependencies."""
from itertools import combinations
from pathlib import Path

def turn(x):
    return sum((x >> i & 1) << (4*(i%4)+3-i//4) for i in range(16))

def transpose(x):
    return sum((x >> i & 1) << (4*(i%4)+i//4) for i in range(16))

def views(x):
    y = transpose(x)
    for _ in range(4):
        yield x
        yield y
        x, y = turn(x), turn(y)

def require(ok, why):
    if not ok:
        raise ValueError(why)

def vertices():
    # Keep precisely the least word of each valid orbit.
    seen = set()
    for x in range(65536):
        if x in seen:
            continue
        orbit = tuple(views(x))
        seen.update(orbit)
        if all((a ^ b).bit_count() >= 6 for a, b in combinations(orbit, 2)):
            yield orbit

def search(orbits, bound):
    # By simultaneous isometry, comparing a single orientation against
    # all eight versions of another ID tests every cross-ID distance.
    adj = [0]*len(orbits)
    for i, orbit in enumerate(orbits):
        x = orbit[0]
        for j in range(i):
            if all((x ^ y).bit_count() >= 6 for y in orbits[j]):
                adj[i] |= 1 << j
                adj[j] |= 1 << i

    nodes = 0
    def visit(candidates, need):
        nonlocal nodes
        nodes += 1
        require(need > 0, 'larger clique found')
        if candidates.bit_count() < need:
            return
        classes = []
        rest = candidates
        while rest:
            available = rest
            group = 0
            while available:
                bit = available & -available
                group |= bit
                rest ^= bit
                available = (available ^ bit) & ~adj[bit.bit_length()-1]
            classes.append(group)
        while len(classes) >= need:
            group = classes.pop()
            while group:
                bit = group & -group
                group ^= bit
                candidates ^= bit
                visit(candidates & adj[bit.bit_length()-1], need-1)

    # The smallest representative in any extremal clique can be minimized
    # further over simultaneous XOR by a mask fixed under the full group.
    masks = [x for x in range(65536) if x == turn(x) == transpose(x)]
    require(len(masks) == 8, 'mask count')
    for i, orbit in enumerate(orbits):
        if orbit[0] == min(x ^ m for m in masks for x in orbit):
            visit(adj[i] & (-1 << (i+1)), bound)
    return nodes

def main():
    data = Path(__file__).with_name('mirror22.txt').read_text().split()
    words = [v for w in data for v in views(int(w, 16))]
    require(len(words) == 176 and all(0 <= x < 65536 for x in words), 'size')
    require(min((x ^ y).bit_count() for x, y in combinations(words, 2)) == 6, 'distance')
    orbits = list(vertices())
    require(len(orbits) == 2172, 'orbit count')
    print('Mirror search nodes:', search(orbits, 22))
    print('MIRROR EXACT MAXIMUM 22 PASS')

if __name__ == '__main__':
    main()
