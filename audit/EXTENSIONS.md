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
Hence N ≤ 112 and p ≤ 28. Attainment of 28 is a separate question.
