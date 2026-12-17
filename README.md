# NR60

Private research on the maximum number of binary 4 × 4 markers with Hamming distance at least six between all rotated observations, including different rotations of the same marker.

## Current checkpoint

The [computer-assisted proof](evidence/NR60-Optimality.pdf) and exact Python and C++ verification are complete. Lean 4.19.0 checks the full optimality theorem in [NR60.lean](NR60.lean). It proves existence of a valid 60-marker dictionary and the bound for every valid list of binary grids. The earlier evidence folder is preserved exactly as supplied and predates the formalization. Clean-room testing and independent review are in progress.

## Continue locally

With Lean 4.19.0 and Python 3.10 or newer, run from the repository root.

    lake build
    python3 evidence/verify.py
    python3 -B evidence/audit.py

The last command also needs a C++17 compiler. No external Lean packages are required. The [original audit guide](evidence/README.md) describes the checks and the data files.

## Lean checks

    lake env lean -DwarningAsError=true audit/Axioms.lean
    lake env lean -DwarningAsError=true --run audit/Replay.lean

The build uses the Lean kernel for the finite checks. The second command replays logical declarations into a fresh environment containing Init and Std. No public release is authorized.
