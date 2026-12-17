# NR60

Private research on the maximum number of binary 4 × 4 markers with Hamming distance at least six between all rotated observations, including different rotations of the same marker.

## Current checkpoint

The [computer-assisted proof](evidence/NR60-Optimality.pdf) and exact Python and C++ verification are complete. The Lean formalization is in progress. The pinned project builds the grid specification, including the cell enumeration, rotation conventions and the size of the half-turn representative list.

## Continue locally

With Lean 4.19.0 and Python 3.10 or newer, run from the repository root.

    lake build
    python3 evidence/verify.py
    python3 -B evidence/audit.py

The last command also needs a C++17 compiler. No external Lean packages are required. The [original audit guide](evidence/README.md) describes the checks and the data files.

## Remaining Lean work

1. Check the concrete 60-marker witness against NR60.Valid.
2. Prove the positive kernel bound using a sum of squares.
3. Reduce comparisons of half-turn pairs to six counts, verify all admissible counts by kernel reduction, and deduce the bound for arbitrary dictionaries.
4. Combine the results and check theorem axioms on a clean build.
