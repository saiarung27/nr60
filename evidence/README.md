# NR60 verification package

In the rotation-only setting, this private package proves that **60** is the exact maximum for binary 4 × 4 fiducial markers at Hamming distance at least six, with all four rotations individually distinguishable. The rule includes distinct orientations of the same marker. The PDF contains a self-contained argument, witness and certificate.

## Verify in one command

With Python 3.10 or newer, run from this folder.

    python3 verify.py

The standard library suffices. This reconstructs the full code, compares the supplied list with its 60 valid orbits, verifies the distance histogram, tests radius-two decoding, exhausts the eligible outside candidates, and checks the two upper-bound calculations.

With a C++17 compiler available as c++ or selected via CXX, the full cross-check is

    python3 -B audit.py

This builds an independent executable in a temporary directory and compares all six diagonal entries, all 429 off-diagonal entries and all 429 multiplicities. It checks six corruptions on temporary copies. The expected console output appears in audit.expected.txt. The C++ program can also be run on its own.

    c++ -std=c++17 -O2 crosscheck.cpp -o crosscheck
    ./crosscheck
    ./crosscheck --dump

To verify the distributed file hashes on a system with GNU coreutils, use

    sha256sum -c SHA256SUMS

## How to read the evidence

- NR60-Optimality.pdf states the precise problem and proves the result. The certificate covers mixed parities and arbitrary nonlinear codes. It does not assume an embedding into Nordstrom–Robinson.
- markers.txt contains the 60 representatives in hexadecimal, row by row. Cell (r,c) is bit 4r+c, indexed from zero at the top left. Reading bit 15 first instead amounts to a half-turn of every marker. A printed border plays no role in the proof.
- weights.txt contains every integer of the sum-of-squares certificate. Each line gives u, v, h, w3, w4, w5, w6, w7, w8, scale. The first line is the positive constant. No optimizer is used during verification.
- cases.csv lists a, b, c, d, i, j, the exact score, and the number of compatible normalized comparisons for each tuple. It is an output for inspection. It is never trusted by either checker.
- verify.py uses the counting formula in the PDF and Python's arbitrary-precision integers. Its checks remain active with python3 -O.
- crosscheck.cpp independently enumerates actual subsets and matchings, evaluates them on normalized words, and rotates literal grids. It does not use Krawtchouk polynomials or the matching-count formula. It uses signed 64-bit arithmetic. With the supplied input limits, even a loose absolute bound of 47 × 100000 × 4 × 256 × 210 on a single score fits in 64 bits. Here 256 bounds the subset choices per word pair, and there are at most 210 matchings for each allowed size.
- audit.py compares both implementations and verifies rejection of a duplicate marker, a one-cell edit, odd u, a negative scale, a damaging change to a positive scale, and a missing row.

## How the certificate was found

The eight pairs of opposite cells make half-turn invariance explicit. The features in the proof use parity signs on selected positions and products of differences on matched positions. Their inner products automatically give positive semidefinite matrices. A weighted combination is sought with a positive constant, nonpositive off-diagonal scores on every admissible tuple, and small diagonal scores.

A numerical search considered the possible layers k from 3 through 8. For a fixed feature shape (u,v,h), one can vary the six layer coefficients w. The search first used eigenvectors of small blocks to suggest weights. Restricting w to values in {-2,-1,0,1,2} with h at most two also sufficed. Taking nonnegative combinations of the resulting rows is a linear program. Reweighted minimization reduced the support to 46 nonconstant rows. Fixing the constant at 10,000 and finding integer scales with strict slack produced the table in the proof. The discovery procedure is optional background. The displayed integer coefficients alone reproduce the proof.

## Scope and provenance

The 60 representatives were reconstructed independently from a rotation-invariant code. The original comparison message supplied no marker list for byte-level comparison. The local conflict count concerns the specific reconstructed dictionary. The upper bound applies to every dictionary under the stated rules. In the reflection-aware version with eight distinguishable views the proof yields an upper bound of 30, with no matching construction claimed here.

The result concerns bit errors after successful grid sampling. It does not measure camera performance, practical false positives, motion blur, or ease of detection. Lean 4.38.0-rc2 checks the rotation-only maximum in [NR60.optimal](../NR60.lean). The additional structural argument on page 5, the local conflict count, the decoding experiments and the reflection variant are outside that formal theorem. Under all eight views this particular dictionary has minimum distance two. See the [review guide](../GUIDE.md) for the precise verification scope. The project remains a private draft. No public release or priority claim is implied.

The manuscript cites [the 2026 marker paper](https://doi.org/10.3390/jimaging12110538), [the original nonlinear code](https://doi.org/10.1016/S0019-9958(67)90835-2), [the code classification discussion](https://doi.org/10.1112/blms.12016) and [related coding bounds](https://doi.org/10.1109/TIT.2012.2184845).

To rebuild, enter `evidence/note` from the project root. Run `python3 graphics.py` with ReportLab installed and `pdflatex proof.tex` twice with TeX Live. This writes `proof.pdf` locally. PDF bytes can vary with build metadata. After an intentional replacement of the distributed PDF, run `python3 -B audit/check_paper.py` from the root with Poppler installed, inspect the output visually and update both manifests. The theorem audit uses the distributed files and needs no TeX installation.
