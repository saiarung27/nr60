# NR60

Private research on the maximum number of binary 4 × 4 markers with Hamming distance at least six between all rotated observations, including different rotations of the same marker.

## Current checkpoint

The [computer-assisted proof](evidence/NR60-Optimality.pdf) and exact Python and C++ verification are complete. The Lean formalization is in progress. Lean verifies the concrete witness, its size, the grid semantics, the sum-of-squares argument, the reduction to six counts and the upper bound conditional on the finite check allTests. The remaining task is to discharge that finite check inside the Lean kernel.

## Continue locally

With Lean 4.19.0 and Python 3.10 or newer, run from the repository root.

    lake build
    python3 evidence/verify.py
    python3 -B evidence/audit.py

The last command also needs a C++17 compiler. No external Lean packages are required. The [original audit guide](evidence/README.md) describes the checks and the data files.

## Remaining Lean work

1. Prove NR60.allTests = true with kernel reduction in bounded chunks.
2. Combine NR60.upper_given with NR60.witness_valid and NR60.witness_length.
3. Check theorem axioms, replay the kernel, run mutations and audit a clean build.
