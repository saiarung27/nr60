# NR60

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25845920.svg)](https://doi.org/10.5281/zenodo.25845920)

*This work was AI-assisted. The author is responsible for the final version.*

**The exact maximum is 60** for binary 4 × 4 markers at minimum Hamming distance six under quarter turns. All four orientations must be distinguishable, including different views of one marker. Every two of the 240 oriented grids differ in at least six cells. The upper bound allows arbitrary binary grids and mixed parity.

**Rotations only.** Including mirrors drops this dictionary’s minimum distance to two. The theorem concerns sampled cells. Camera detection, pose accuracy and pattern rejection require separate evaluation.

## Read the proof

- [Article](paper/nr60.pdf) and [additional certificates](audit/EXTENSIONS.md). Lean proves the main theorem, the fixed count, the exact two-position maximum of 120 and an eight-view construction of 22. Two exhaustive clique searches exclude 23, so the mirror maximum is 22.

- [Seven-page proof supplement](evidence/NR60-Optimality.pdf) with the construction, upper bound and all integer coefficients.
- [Formal statement](NR60.lean) and [precise definition](NR60/Spec.lean) in Lean 4.38.0-rc2.
- [Proof guide](GUIDE.md) with the correspondence between the note, source files and tests.
- [Audit results](audit/verified.txt), [theorem dependencies](audit/axioms.txt) and [response to the earlier review](audit/REVIEW.md).
- [Research scope and provenance](CLEARANCE.md).

## Try the dictionary

The [robotics package](robotics/README.md) includes a Python encoder and decoder, [OpenCV YAML](robotics/assets/nr60.yml), [AprilTag 3 C header](robotics/assets/nr60.h), [A4 PDF](robotics/assets/NR60-A4.pdf), [A4 SVG](robotics/assets/NR60-A4.svg) and a [synthetic comparison](robotics/benchmark.csv) with ArUco 4×4 50 and AprilTag 16h5. These optional files are tested separately with `bash robotics/test.sh`.

**Use positive prints with a black border.** Use the [guarded image detector](robotics/README.md#print-or-load) via `nr60.detect(gray)`. It rejected 1,440 fully inverted synthetic trials. Raw OpenCV returned a wrong ID for 224 of 240 inverted views with correction disabled. The raw factory, exported dictionaries and payload-only decoder do not enforce print polarity.

The [camera test guide](robotics/README.md#check-photographs-of-printed-markers) separates photo backgrounds and synthetic overlays from physical captures. No physical NR60 camera result is claimed.

The image detector defaults to one corrected cell. Allowing two accepts about half of all uniformly random 16-bit payloads once a border has been found. See the [test conditions](robotics/README.md#controlled-image-comparison) before choosing a threshold. On 500 photos without markers, NR60 without the guard gave more false detections than AprilTag 16h5 at every setting, and the guarded detector gave none. See the [counts](robotics/README.md#false-detections-in-photos-without-markers).

## Reproduce

From the repository root on Linux with Lean 4.38.0-rc2, Lake, Python 3.10+, a C++17 compiler, Bash and GNU coreutils, run

```bash
bash audit/verify.sh
```

The audit uses a temporary directory without a project build cache. It verifies file hashes, regenerated sources and integer coefficients, compares Python and C++, checks the exact theorem and axiom transcript, and replays the logical declarations into a fresh Lean kernel environment. The final negative controls deliberately produce compiler errors in temporary files. A successful run ends with `NR60 FULL AUDIT PASS`. No Mathlib, optimizer, remote runner or paid service is required.

For a quick check with just Python, run `python3 -B evidence/verify.py`. For interactive work, use `lake build`, then `lake env lean --run audit/Replay.lean`. See [the evidence guide](evidence/README.md) for the independent checks.

With Poppler installed, run `python3 -B audit/check_paper.py` to compare the 60 printed markers and all 47 certificate rows to the verified data. [The comparison instructions](CLEARANCE.md#published-examples) describe a separate check of both published baseline dictionaries.

An earlier review found a replay failure at `66155d6`. The corrected replay was rechecked on an earlier revision. This revision still needs independent review.

## Licensing

The software is distributed under the [MIT license](LICENSE). The article in
`paper/` carries its own [CC BY 4.0 license](paper/LICENSE).

## Rebuild the article and supplement

Run `bash audit/rebuild_papers.sh` with pdfLaTeX, the document fonts, ReportLab
and Poppler. It uses a temporary directory and a fixed build epoch. For the
same toolchain use `STRICT_PDF=1 bash audit/rebuild_papers.sh` to require identical
bytes. Otherwise any byte difference triggers a comparison of the extracted text
and every rendered page. The source for the article includes the tracked marker figure.
