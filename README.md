# NR60

**The exact maximum is 60** for binary 4 × 4 markers at minimum Hamming distance six under quarter turns. All four orientations must be distinguishable, including different views of one marker. Every two of the 240 oriented grids differ in at least six cells. The upper bound allows arbitrary binary grids and mixed parity.

**Rotations only.** Including mirrors drops this dictionary’s minimum distance to two. The theorem concerns sampled cells. Camera detection, pose accuracy and pattern rejection require separate evaluation.

## Read the proof

- [Six-page mathematical note](evidence/NR60-Optimality.pdf) with the construction, upper bound and all integer coefficients.
- [Formal statement](NR60.lean) and [precise definition](NR60/Spec.lean) in Lean 4.19.0.
- [Proof guide](GUIDE.md) with the correspondence between the note, source files and tests.
- [Audit results](audit/verified.txt), [theorem dependencies](audit/axioms.txt) and [response to the private review](audit/REVIEW.md).
- [Research scope and provenance](CLEARANCE.md).

## Try the dictionary

The [robotics package](robotics/README.md) includes a Python encoder and decoder, [OpenCV YAML](robotics/assets/nr60.yml), [AprilTag 3 C header](robotics/assets/nr60.h), [A4 PDF](robotics/assets/NR60-A4.pdf), [A4 SVG](robotics/assets/NR60-A4.svg) and a [synthetic comparison](robotics/benchmark.csv) with ArUco 4×4 50 and AprilTag 16h5. These optional files are tested separately with `bash robotics/test.sh`.

The image detector defaults to one corrected cell. Allowing two accepts about half of all uniformly random 16-bit payloads once a border has been found. See the [test conditions](robotics/README.md#controlled-image-comparison) before choosing a threshold.

An independent review found that an inverted (white-on-black) print can decode as a different ID, and that NR60 accepts more background in real photos than AprilTag 16h5. See the [hazards](robotics/README.md#hazards-found-in-review) before printing or deploying.

## Reproduce

From the repository root on Linux with Lean 4.19.0, Lake, Python 3.10+, a C++17 compiler, Bash and GNU coreutils, run

```bash
bash audit/verify.sh
```

The audit uses a temporary directory without a project build cache. It verifies file hashes, regenerated sources and integer coefficients, compares Python and C++, checks the exact theorem and axiom transcript, and replays the logical declarations into a fresh Lean kernel environment. The final negative controls deliberately produce compiler errors in temporary files. A successful run ends with `NR60 FULL AUDIT PASS`. No Mathlib, optimizer, remote runner or paid service is required.

For a quick check with just Python, run `python3 -B evidence/verify.py`. For interactive work, use `lake build`, then `lake env lean --run audit/Replay.lean`. See [the evidence guide](evidence/README.md) for the independent checks.

This is a private research draft. A prior review found a replay failure at commit `66155d6`. The correction is documented and tested locally. Independent review of the corrected revision is pending.
