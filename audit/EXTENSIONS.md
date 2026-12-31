# Additional results checked with exact integers

Run `python3 -B audit/extensions.py`. These arguments are separate from the Lean proofs.

## Mirror images

Take reflection in the main diagonal. It exchanges six pairs of cells and fixes four cells.
In a dictionary with all eight views separated, this involution partitions the views into
N = 4p distinct pairs, since a fixed view would violate separation. Use the proof in the
companion note on the six exchanged positions. A representative has k = 3 through 6
unequal positions. Write e for the distance on the four fixed cells. Both distance
formulas acquire an extra e, so the minimum is b+c+2(min(i,a−i)+j)+e.

Each line of `mirror.txt` gives u, v, h, r, four weights indexed by k, and a positive
multiplier. For each original feature on the six positions and each r-subset of the
fixed cells, multiply the feature by the sign (−1) raised to the sum of bits on that
subset. This is still invariant under reflection. Summing products over the subsets
multiplies the original kernel by K(4,r,e). Add a constant kernel of 10^10.
Consequently the sum over all ordered representative pairs is at least 10^10 N²
by the sum of squares argument. The verifier enumerates all 568 admissible ordered
off-diagonal types, with maximum −9884, and all four diagonals, with maximum
1120001110390. Thus for N positive, 10^10 N ≤ 1120001110390 < 113 × 10^10.
Hence N ≤ 112 and p ≤ 28. The exhaustive search below sharpens this to 22.

## Two positions have exact maximum 120

Suppose there are 121 pairs (take a subset if necessary). Let m count the pairs
with k = 8. In each such pair both words have unequal bits in every opposite
position. Keeping the first bit in each position gives 2m length-eight words
whose distances are half their original distances, hence at least three.
Their disjoint radius-one balls occupy 18m ≤ 256 points. Thus 0 ≤ m ≤ 14.

For each m the nine entries of a header in `two.txt` are m, β, γ₃ through γ₈
and η. Each following ten-entry row has the format of `evidence/weights.txt`.
Use the companion note's sum of positive multiples of feature products, plus
the constant C = 10^13. For a pair representative x put A(x) = 1 if k(x) = 8
and 0 otherwise, and z(x) = 121 A(x) − m. Add to entry (x,y) the correction

    γ[k(x)] z(y) + γ[k(y)] z(x) + β [x=y] z(x)
      + η (A(x) A(y) − m [x=y] A(x)).

Its sum over all ordered pairs is zero. Indeed Σz = 121m − 121m = 0 and
the last term sums to η(m² − m²). Thus the corrected sum is at least C × 121²,
even though individual correction terms can be negative. For each of the 15
cases the program checks all 429 off-diagonal types and all six diagonals.
The largest off-diagonal is −9991718 and the largest diagonal is
1209786548100651 < 121 C. Summing gives a strict contradiction.
The 120-pair construction is `NR60.two_lower`. The separate Lean proof uses
three tables, described below.

## What counts as symmetry?

Flip the four corner bits of each representative (XOR with 0x9009).
This commutes with rotation and preserves all distances. The minimum of
min(weight, 16 − weight) over the 240 views changes from six to four.
Thus uniqueness fails under arbitrary relabelling of cells, global black/white
exchange, changing representative orientations, and reordering IDs, even in
combination. If coordinate-wise bit flips are allowed, the exhibited map
itself is a symmetry. Uniqueness under this larger group remains unresolved here.

## Independent arithmetic check

`audit/direct.py` builds the signed sums by deleting one position at a time,
using each position as unused, a singleton, or an endpoint of one edge.
It enumerates fixed-cell subsets literally and measures both distances on bit
pairs. This cross-check uses the same certificate data without evaluating the
binomial or matching formulas. Both programs run in the full audit.

## Exact reflection maximum by exhaustive search

The 22 hexadecimal representatives in `audit/mirror22.txt` use the article's bit order.
The verifier compares all 15,400 unordered pairs among 176 views. It groups all 65,536
words under the eight symmetries, retaining the 2,172 orbits whose internal distances
are at least six. Two vertices are adjacent exactly when their orbits can coexist.
It suffices to compare one word to the other orbit, since applying the inverse of
any view to both words preserves distance and permutes the second orbit.

To exclude a clique of 23, minimize its smallest representative over all such cliques.
XOR with any of the eight masks fixed by the whole group preserves feasibility and
commutes with every view. The smallest word must therefore be minimal over these
masks and its own orbit. For every eligible first word search its higher neighbours
for a clique of 22. At each recursive step partition the candidates into independent
sets greedily. A clique uses at most one vertex per set. Either include the next
vertex and restrict to its remaining neighbours, or exclude it. When fewer sets
remain than vertices required the branch is impossible. The executable search
in `audit/mirror22.py` stops with an error if a clique reaches the target.

The C++ cross-check in `audit/mirror_full.cpp` enumerates orbits by rotation
and horizontal coordinate reversal. It tests every cross-view distance,
uses no symmetry reduction on the first vertex and searches the entire graph.
It shares the independent-set coloring argument with the Python search.

## Three cases in the Lean proof

The conclusion `NR60.two_optimal` holds for every half-turn layout supplied
with a bijection to eight transpositions. The tables in `NR60/Sharper.lean`
use ordered features as in the main theorem. With 121 representatives, write
A(x) for the indicator of level eight and m for its sum. In the three cases
m ≤ 5, m = 6 and m ≥ 7, set z to 5 − 121A, 121A − 6 and 121A − 7 respectively.
Add g(x)z(y) + z(x)g(y) to the positive kernel. Its sum is twice the product
of the sums of g and z. This is nonnegative because g is nonnegative in
the outer cases and the sum of z vanishes in the middle case. Each finite
table has off-diagonals at most zero after adding the constant C and
diagonals strictly below 121C. The contradiction and transport to arbitrary
layouts are in `NR60/TwoExact.lean`. Lean also checks the 22-marker construction.
The proof that 23 is impossible uses the two executable graph searches.

## Restricted uniqueness check

For a set X of 240 views, its translation group consists of all bit masks h
with X XOR h = X. The following computational classification assumes this
group has at least four elements. It does not impose this condition on the
main theorem. Run `python3 -B audit/cosets.py` with a C++17 compiler.

The group is binary linear, is stable under the quarter turn R, and every
nonzero mask has weight at least six by separation. It contains an invariant
subspace of dimension two. Indeed, R acts on the odd number of nonzero
vectors with orbit sizes 1, 2 or 4, so it fixes one. Quotient by the line it
spans and repeat. The program enumerates all such flags by adjoining x when
R(x) XOR x lies in the previous space and every new mask has weight at least
six. The 89 possible subspaces reduce to eight representatives by permuting
the four four-cycles and shifting their origins independently.

For each subspace H the program partitions the words into rotation orbits of
H-cosets. A part with a word fixed by a half turn or a distance below six is
discarded. Distances between two cosets are tested by minimizing over their
relative XOR mask in H. A single coset from the first part suffices since
simultaneous rotations preserve distances. Give each part weight equal to its
number of cosets. The target weight is 60 because 240 views comprise 60
cosets of four. Search as in the mirror problem, bounding each color class
by its largest remaining weight. Every solution of weight 60 is enumerated.

The eight searches produce 576 sets, 512 distinct before restoring coordinate
symmetries. Each equals the article's witness under a permutation commuting
with R and XOR by a rotation-invariant mask. Thus any inequivalent optimum
must have only one or two translations, counting the identity. This computation
is separate from the Lean proof. It does not settle unrestricted uniqueness.

## Exactly two translations are impossible

This separate, slower check runs with `python3 -B audit/one_mask.py`.
If the only nonzero translation is h, rotation must fix h. Its support is a
union of the four cell cycles. Since the weight is at least six, h covers
two, three or four cycles. After permuting cycles, one representative per
case suffices. The three decimal masks are 53643, 63903 and 65535.

With H = {0,h}, use the preceding weighted search with target 120 cosets.
To reduce the first vertex, classify each of its four bit cycles up to
cyclic shift and bit complement. The possibilities are constant, one minority
bit, two adjacent ones or alternating. Sort these types separately inside and
outside the support of h. Equal keys are equivalent under shifts, flips of
entire cycles and permutations preserving the two groups of cycles. These
operations commute with rotation and preserve h, so the key is constant on
each vertex and all vertices of a fixed key are interchangeable as the first
choice. In a solution choose a vertex of minimum key and send it to the
first vertex of that key. All other vertices still have that key or a higher
one. The search retains every such neighbour, including equal-key neighbours.

The searches return 8, 0 and 8 candidate sets respectively. Each returned
set has 16 translations, as checked by trying every possible image of the
smallest word. Thus all optima with any nonzero translation fall under
the preceding classification. **An inequivalent optimum would have to
have trivial translation group.** Existence of such an optimum is open here.
