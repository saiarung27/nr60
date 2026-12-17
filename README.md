# NR60

**The exact maximum is 60** for binary 4 × 4 markers at minimum Hamming distance six under quarter turns. All four orientations must be distinguishable, including different views of one marker. Every two of the 240 oriented grids differ in at least six cells. The upper bound allows arbitrary binary grids and mixed parity.

**Rotations only.** Including mirrors drops this dictionary’s minimum distance to two. The theorem concerns sampled cells. Camera detection, pose accuracy and pattern rejection require separate evaluation.

## Read the proof

- [Six-page mathematical note](evidence/NR60-Optimality.pdf) with the construction, upper bound and all integer coefficients.
- [Formal statement](NR60.lean) and [precise definition](NR60/Spec.lean) in Lean 4.19.0.
- [Proof guide](GUIDE.md) with the correspondence between the note, source files and tests.
- [Audit results](audit/verified.txt), [theorem dependencies](audit/axioms.txt) and [response to the private review](audit/REVIEW.md).
- [Research scope and provenance](CLEARANCE.md).

## Reproduce

From the repository root on Linux with Lean 4.19.0, Lake, Python 3.10+, a C++17 compiler, Bash and GNU coreutils, run

```bash
bash audit/verify.sh
```

The audit uses a temporary directory without a project build cache. It verifies file hashes, regenerated sources and integer coefficients, compares Python and C++, checks the exact theorem and axiom transcript, and replays the logical declarations into a fresh Lean kernel environment. The final negative controls deliberately produce compiler errors in temporary files. A successful run ends with `NR60 FULL AUDIT PASS`. No Mathlib, optimizer, remote runner or paid service is required.

For a quick check with just Python, run `python3 -B evidence/verify.py`. For interactive work, use `lake build`, then `lake env lean --run audit/Replay.lean`. See [the evidence guide](evidence/README.md) for the independent checks.

This is a private research draft. A prior review found a replay failure at commit `66155d6`. The correction is documented and tested locally. Independent review of the corrected revision is pending.
