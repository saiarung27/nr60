# How to check the maximum

A robot needs both the marker ID and its orientation. If two orientations of one marker coincide, the camera cannot tell them apart even with a perfect sample. The four rotations therefore count as four separate observations. Each marker contributes two pairs of opposite views.

## Lower bound

The 60 hexadecimal words in [markers.txt](evidence/markers.txt) specify the witness. Word 0 is 01D3. Bit zero is the top-left cell and bit 15 is the bottom-right cell. A one represents a filled cell in the mathematical note. The rotation action is clockwise.

The sorted list of distances over the 28,680 unordered pairs of observations has this histogram.

| Distance | Pairs |
| ---: | ---: |
| 6 | 12,544 |
| 8 | 3,472 |
| 10 | 12,544 |
| 16 | 120 |

Up to two mistaken cells can be corrected after the grid is sampled. If a sample lay within two bits of two observations, those observations would be at most four bits apart. Three errors cannot lead to a different answer within radius two, though larger errors can. A high density of valid samples may also increase false positives when detection passes a background patch to the decoder.

## Upper bound

Suppose there are $p$ markers and $N=2p$ half-turn pairs. Choose one representative per pair. In each of its eight opposite positions record the first bit and whether the two bits disagree. The half-turn distance is twice the disagreement count, so that count must be at least three.

Comparing two representatives partitions the positions into six classes. They record equal or differing first bits where both positions disagree, the two mixed cases, and equal or differing first bits where both positions agree. In the note’s notation the six counts are $(a-i,i,b,c,d-j,j)$. The two necessary cross-distances are $b+c+2(i+j)$ and $b+c+2(a-i+j)$. Enumerating all six nonnegative counts summing to eight gives 1,287 histograms, including 429 compatible ordered types and six possible diagonal types.

The certificate assigns a score to each pair. The sum over every ordered pair is at least $10{,}000N^2$ because the nonconstant part is a sum of weighted squares. The diagonal maximum is 1,219,325 and the off-diagonal maximum is −6. Consequently $10{,}000N^2$ is at most $1{,}219{,}325N$. For $N>0$ this gives $N\le121.9325$. The integer $N$ is even, so $p\le60$. The empty list satisfies the same bound directly.

Lean selects ordered positions and directed edges. A row therefore counts each choice $u!v!2^h h!$ times. Dividing the row scale by that multiplicity after multiplying by 576 keeps the scales integral. For the rescaled score, Lean proves the weaker sufficient bounds of zero off the diagonal and 702,719,999 on it. This cap is one less than $122\cdot5{,}760{,}000$. The actual scaled diagonal maximum is 702,331,200. A 61st marker would already require 122 pairs.

## Proof map

| File | What to inspect |
| --- | --- |
| [Spec](NR60/Spec.lean) | Every cell occurs once. The four views retain duplicates. Validity compares list positions. |
| [Packed](NR60/Packed.lean) | Packed XOR population count computes the defined grid distance. |
| [Witness](NR60/Witness.lean) | Fifteen batches cover every oriented comparison. The packed list itself is checked against the grid rotations. |
| [Gram](NR60/Gram.lean) | Sums of squares, closure operations, the energy inequality and rounding. |
| [Counts](NR60/Counts.lean) and [Geometry](NR60/Geometry.lean) | Counts, both distances, the diagonal and the consequences of validity. |
| [Features](NR60/Features.lean) | Positive kernels for signed choices and matched edges. The optimized edge formula is proved equal to the direct choice. |
| [Certificate](NR60/Certificate.lean) | Forty-six nonconstant rows with natural scales and a constant of 5,760,000. |
| [Enumeration](NR60/Enumeration.lean) and [Checks](NR60/Checks.lean) | Completeness of the loops and kernel evaluation of all 45 outer batches. |
| [NR60](NR60.lean) | Existence and the universal bound are joined as `NR60.optimal`. The final theorem has no external hypothesis. |

The Python generators suggest data and proof splits. The kernel verifies the supplied data against the definitions, so a generator error cannot justify a false theorem. The Python and C++ checks additionally evaluate the tighter numerical bounds printed in the note. The audit compares the generators, marker list, certificate rows, CSV scores, axiom report and replay transcript.

The separate proof about 16 forced half-turn fixed words on page 5 is supplementary. The universal bound does not need code classification, symmetry of the dictionary beyond rotations, a particular construction, linearity, or parity. Neither the minimum outside conflict count nor any camera benchmark serves as an upper bound.

## Supplementary results

[Moments](NR60/Moments.lean) proves the fixed count in Proposition 2.
The table stores the residual polynomial after removing the constant term.
The recurrence splits subsets according to whether they contain the next cell.
At zero remaining cells the terms are nonnegative multiples of squares.
Equality forces the distance restrictions and the vanishing second and fourth
moments used in the article. The Boolean fixed test is proved equivalent to
equality under a half turn. The separate corollary is `NR60.no64`.

[Layouts](NR60/Layouts.lean) uses a bijection and a commuting turn to express
four cycles of four or eight transpositions. The statements are
`Layout.optimal`, `HalfLayout.bounds`, `two_lower`, `two_upper` and `mirror_upper`
in the NR60 namespace. Reflection adds four more views per ID before the
pairwise test. Duplicates cannot disappear.

The audit replays seventeen named theorems among 1,259 declarations. See
[additional checks](audit/EXTENSIONS.md) for what the two independent
integer computations establish beyond these Lean statements.

[Sharper](NR60/Sharper.lean) checks three finite tables. [TwoExact](NR60/TwoExact.lean)
uses their energy bounds to prove `NR60.two_optimal` for all eight-transposition
layouts. [MirrorWitness](NR60/MirrorWitness.lean) checks the 22-marker lower bound.
The full graph exclusion of 23 is computational and outside Lean.
