# NR60 adversarial re-review, commit ade964b

Reviewer: Claude (AI), working privately and read-only for the repository owner. Date: 17 December 2026.
Nothing was pushed, published, sent to another service, or run on paid CI. All edits were made only in throwaway copies on my own cloud machine.

## Verdicts

| Part | Verdict | One line |
| --- | --- | --- |
| Replay issue (former blocker) | **PASS** | The panic is gone. All 574 logical declarations, including both copies of every colliding private lemma, are replayed and match a separate kernel-only replay I wrote. |
| Mathematical theorem | **PASS** | The statement matches the paper's rotation-only definition. I recomputed the witness, the certificate and the bound in my own code, and the Lean kernel accepts the proof with only the three standard axioms. |
| Reproducibility | **PASS** (one machine) | `audit/verify.sh` exits 0 from a clean checkout. Tampered copies fail it, and none of them prints the PASS line. |
| Robotics package | **PASS on synthetic tests, with one undisclosed hazard** | `robotics/test.sh` exits 0 and my own OpenCV and AprilTag checks agree. However, every NR60 view's bitwise complement is also a view, so OpenCV 4.11 at default settings reads a **negative (inverted) print as a different marker ID with zero errors**. The README doesn't mention this. There is no physical camera evidence at all. |

**Can the original BLOCK be closed? Yes.** The blocker was the panic in `audit/Replay.lean`. Without the fix I still reproduce that panic, and with the fix it is gone. I found no private theorem dropped, no bypass, no missing body, no extra axiom and no false success.

Correctness says nothing about novelty. Priority is not established (see the end of this report).

## Exact revision

- Repository: github.com/saiarung27/nr60 (private), cloned read-only.
- `git rev-parse HEAD` = `ade964bce4b8106d271019cfd4d409089d17a6b0` (matches).
- `git rev-parse 'HEAD^{tree}'` = `5e5106c23ae0936b52689e03e023e4c1482dfa26` (matches). Working tree clean.
- Note: `main` has moved on to `8eb02dd` ("Consolidate the contribution disclosure..."). Its diffstat touches only CLEARANCE.md, the PDF, proof.tex and two SHA256SUMS files. I did not review it.

## Toolchain

- Lean 4.19.0 (commit 6caaee842e94, Release) and Lake 5.0.0, from the official GitHub release zip. My sha256 of the zip is 4e09ca16ff782f51f58b409e7bf983591a3fa17b85aa18d56feddca4398b7f29, but I could not compare it with an officially published checksum. I did not use elan.
- Python 3.13.18 for the audit. Python 3.12.3 in a separate venv for robotics.
- g++ 13.3.0, cc (gcc 13.3), Linux x86_64.
- Robotics only: numpy 2.3.5, opencv-contrib-python-headless 4.11.0.86 and reportlab 4.4.10, all pinned from PyPI. Inkscape 1.2.2 from Ubuntu apt. AprilTag v3.4.5, built from the official AprilRobotics repository (commit 94be783968e5) into my workspace. The README's original native run used libapriltag 3.1.0, so my version differs.

## Commands actually run, with exit codes

| # | Command (in a clean checkout unless noted) | Exit |
| --- | --- | --- |
| 1 | `git rev-parse HEAD`, `git rev-parse 'HEAD^{tree}'` | 0 |
| 2 | `git diff --exit-code 66155d6… HEAD -- NR60.lean NR60/ evidence/markers.txt evidence/weights.txt evidence/cases.csv evidence/verify.py evidence/crosscheck.cpp evidence/audit.py` | 0 (no diff) |
| 3 | `git diff --exit-code 659c830… HEAD -- NR60.lean NR60/ audit/ tools/ evidence/ lakefile.toml lake-manifest.json lean-toolchain` | 0 (no diff) |
| 4 | `LEAN_NUM_THREADS=1 bash audit/verify.sh` (first attempt wrapped in `/usr/bin/time`, which is not installed: 127; the script never ran) | 127, then **0** (155 s; ends "NR60 FULL AUDIT PASS") |
| 5 | My census script (`IndepReplay.lean census`) | 0 |
| 6 | My naive single-pass `Lean.Environment.replay` of all 574 (`single`) | 0, but prints the original **PANIC** |
| 7 | My kernel-only replay (`kernel`), using `Kernel.Environment.addDeclCore` only | 0 |
| 8 | My in-memory corruption tests (`corrupt`, then `corrupt2` with first-error reporting) | 1 by design (see below) |
| 9 | Copy with the upper-bound proof replaced by `sorry`: `lake build`, `lake env lean --run audit/Replay.lean`, `audit/Axioms.lean` | 0 / **0** / shows `sorryAx` |
| 10 | Copy with `axiom cheat` used for `upper`: build, Replay | 0 / **1** ("unexpected axiom NR60.cheat") |
| 11 | Copy with an added `native_decide` theorem: build, Replay | 0 / **1** (kernel interpreter: unknown declaration `…_nativeDecide_1`) |
| 12 | Copy with one marker changed (0x01d3 to 0x01d2) and both SHA256SUMS recomputed: `bash audit/verify.sh` | **1** ("NR60/Witness.lean differs"; no PASS line) |
| 13 | My independent mathematics script (`witness_and_scores.py`) | 0 |
| 14 | My static robotics checks (`robotics_check.py`, no OpenCV needed) | 0 |
| 15 | `HEADERS=… LIBDIR=… bash robotics/test.sh` (venv Python 3.12) | **0** (11 s; ends "NR60 ROBOTICS PASS") |
| 16 | My OpenCV and native AprilTag checks (`robotics_live.py`, `robotics_inv.py`, `robotics_inv2.py`, `robotics_clutter_native.py`, `identify_check.py`) | 0 |

I did not run GitHub Actions or any remote runner.

## Part 1: diffs

- Both pinned diffs are empty. NR60.lean, the NR60/ modules, the evidence tables and the original Python and C++ checkers are byte-identical to the previous audit 66155d6. All proof and audit code is byte-identical to the replay-fix commit 659c830.
- `659c830..ade964b` changes only `.gitattributes`, `README.md` (+6 lines), `SHA256SUMS` and `robotics/*`. README.md and SHA256SUMS fall outside the brief's path list, and I read them: nothing in them affects the proof or the audit.
- `66155d6..ade964b`: `audit/Replay.lean` gains 39 lines. New audit files: Mutation.lean, REVIEW.md, check_sources.py, clean_build.py, verified.txt and verify.sh. The PDF and proof.tex change, and robotics/ is added.

## Part 2: the audit script

I read every script before running it. None of them accesses the network, and all of them write only to temporary directories. `verify.sh` uses `set -euo pipefail` and checks sha256 sums. It runs check_sources.py, which does the banned-token scan, regenerates Witness.lean and Checks.lean byte for byte, checks the tables (rows times multiplicity equals 576 times weights, 429 cases, 263,700 comparisons) and runs a mirror control. It then runs evidence/verify.py and audit.py (output diffed against the expected transcript) and the C++ check. Finally clean_build.py builds in a temporary copy and runs four steps:

1. Axioms.lean, as an exact transcript match.
2. Replay.lean.
3. Mutation.lean.
4. Three negative controls (BitFlip, MissingRow, Hole). Each must exit 1 with exactly one `error:` and a specific message.

Any "PANIC" or "uncaught exception" fails the run.

Repository output from my run: 31/35/92/28/97/85/36/34/27/105/4 = 574 replayed, 719 excluded, all 5 named theorems passed, the axiom transcript matched, and all three negative controls were rejected with their own diagnostics. A grep of the full log for panic, uncaught or warning gives 0 hits.

Telling success from the expected rejections is unambiguous. The PASS line is printed only at the end under `set -e`, and each negative control must fail with its exact message. A tampered copy (command 12) exited 1 without the PASS line.

## Part 3: the former blocker, tested independently

**The original bug, reproduced.** A naive single `Lean.Environment.replay` of all 574 declarations prints:
`PANIC at _private.Lean.Environment.0.Lean.AsyncConsts.add Lean.Environment:436:4: duplicate normalized declaration name _private.NR60.Features.0.NR60.Hist.inc.match_1.eq_1 vs. _private.NR60.Counts.0.NR60.Hist.inc.match_1.eq_1`.
The process still exits 0 and the kernel map holds all 574. The panic therefore lives in the elaborator's name index (`AsyncConsts`), not in kernel checking, but it made the transcript untrustworthy. The fix replays one module at a time and rebuilds the elaborator environment from the kernel state after each module (`checked := ofKernelEnv next.toKernelEnv`). This sidesteps an upstream Lean 4.19 issue rather than fixing it, which is acceptable because the final comparison uses `Kernel.Environment.find?` (Replay.lean line 49), not the elaborator lookup.

**Census, by full name, my own code.**
- The base environment (Init + Std) has 106,505 constants and the proof environment 107,798. That leaves 1,293 project constants, all with distinct full names, all under NR60, and no other imports.
- 574 are logical: 169 defs, 391 theorems, 3 inductives, 8 constructors, 3 recursors.
- 719 are excluded. 703 are unsafe compiler defs (583 `_cstage2`, 120 `_cstage1`). 7 are `partial` `_unsafe_rec` defs (front, pop, separated, pack, edges, slots, count). 9 are unsafe `_spec` compiler axioms such as `List.mapTR.loop._at.NR60.dist._spec_1`.
- **No excluded declaration is a theorem, and no logical declaration references an excluded one.** The excluded ones are compiled code, never used by the proof.
- 178 logical declarations are private, 132 of them theorems.
- 7 user-facing names collide: `NR60.Hist.inc.match_1.eq_1` to `eq_6` and the splitter. Both copies of each (`_private.NR60.Counts.0…` and `_private.NR60.Features.0…`) are in the logical set and present after replay.

**Kernel-only replay, my own code.** Starting from a fresh Init + Std kernel environment, I added all 574 declarations with `Kernel.Environment.addDeclCore` in dependency order, with no elaborator index involved. All 574 were accepted and are identical in type, universe parameters and value to the originals. My own axiom traversal over the kernel map gives `NR60.optimal`: propext, Quot.sound, Classical.choice. `NR60.verified` needs only propext and Quot.sound. The stated type of `NR60.optimal` printed from the kernel is exactly the theorem in NR60.lean.

**Module order and trust.** Replay.lean imports `Init`, `Std` and `NR60` with the default trust level, collects declarations by originating module, and replays them in `header.moduleNames` order. Each module starts from the previous module's checked kernel state. It refuses any project axiom, and any unsafe or partial theorem. It checks that the replayed count equals the collected count, and compares every declaration and the five named theorems against the kernel map. Nothing from NR60 enters the target environment except through the kernel.

**Corruptions (in-memory, fed to the kernel):**
- Proof of `NR60.verified` swapped for another theorem's: rejected at `NR60.verified` (type mismatch).
- `NR60.upper` restated with bound 59: rejected at `NR60.upper` (type mismatch).
- Witness code 0x01d3 changed to 466: rejected at `NR60.witness_valid._proof_1`.
- One certificate scale multiplied by 1000: rejected at `NR60.cell23._proof_1`.
- One certificate scale changed by +1: **accepted**, and correctly so. The certificate has slack (see Part 4), so the altered table is still a valid proof. The published table itself is pinned by the Python check (rows times multiplicity equals 576 times weights) and by the hashes.
- One copy of the private `Hist.inc.match_1.eq_3` deleted: **the kernel accepts the rest**, because no logical declaration uses that lemma. The kernel alone therefore cannot catch a silently dropped unused lemma. What does catch it is Replay.lean's count and per-name checks, and my census independently confirms that all 574, both copies included, are present. No private theorem is dropped.

**Source-level controls (built copies):**
- `sorry`: Replay.lean alone exits 0 (sorryAx lives in Init, and Replay only refuses project axioms). The full audit still catches it in two places: the exact axiom transcript and the banned-token scan.
- A project `axiom`: Replay exits 1.
- `native_decide`: Replay exits 1, through a kernel interpreter error rather than a named message. The token scan also bans it.

**Trust boundary.** You must trust:
- the Lean 4.19.0 binary, its C++ kernel included, with its built-in Nat literal arithmetic that `decide +kernel` relies on;
- the Init and Std .olean files, which are imported, not re-checked;
- the three standard axioms;
- a human reading of Spec.lean (I did one: see Part 4).

Both the repository's replay and mine use the same kernel binary, so neither is an independent checker. A kernel bug would affect both. I did not run an external checker such as lean4lean or nanoda.

## Part 4: mathematics

**Definitions against the paper.** Quesada Conejero, Muñoz-Salinas, Romero-Ramirez and Garrido-Jurado, J. Imaging 12(11) 538 (29 October 2026), DOI 10.3390/jimaging12110538. In §3 the marker distance is the minimum Hamming distance over the analogous set (the rotations), the self-distance is the minimum over non-identity transforms, and τ(D) is the minimum of all of these. Reflections are optional. The §6 experiments use rotations only. For 4×4 at τ = 6, the exact method was stuck at 31 after more than 4 days, the heuristic found 34, and the maximum is stated to be unknown.

Spec.lean's `Valid D` requires every pair among all 4 rotated views of all markers to differ in at least 6 cells. Because rotations are isometries, this is equivalent to the paper's τ(D) ≥ 6. Duplicate or rotation-symmetric markers fail automatically. `rot` is a clockwise quarter turn (I checked that top-left goes to top-right), `cells` covers all 16 cells exactly once, and `fromHex` uses bit 4r + c. I found no gap between the formal statement and the paper's rotation-only problem.

**Independent calculations (my own code, not repository output):**
- evidence/markers.txt equals the 60 codes in Witness.lean, and my packing equals the packed list in Witness.lean.
- 240 distinct views, 28,680 pairs, minimum distance 6. Distribution: 6: 12,544; 8: 3,472; 10: 12,544; 16: 120. Pairs within one marker: 360 (6: 64, 8: 224, 10: 64, 16: 8). Direct evaluation of `Valid` on the witness is true.
- 1,287 histograms (P, Q, B, C, R, S) of the 8 opposite-cell pairs, of which 429 are admissible types. The maximum admissible score is −3,456 = −6 × 576, at (1, 1, 2, 2, 0, 2). All 429 scores in cases.csv, times 576, equal my transcription of the Lean scoring.
- Six diagonals (k = 3 to 8): 702,288,000; 702,331,200; 702,314,496; 678,926,592; 686,998,656; 691,869,312. These equal the repository transcript times 576. The largest is 702,331,200. Since 122 × 5,760,000 = 702,720,000, the slack is 388,799.
- Half-turn bound: N = 2p and 5,760,000 N² ≤ 702,719,999 N give N ≤ 121, so p ≤ 60 and 61 is excluded. The PDF's 10,000 N² ≤ 1,219,325 N is the same ratio (702,331,200 / 5,760,000 = 121.9325).
- On 20,000 random pairs, the histogram formulas d1 = b + c + 2(q + s) and d2 = b + c + 2(p + s) agree with direct distances.
- Three 400-grid samples of the kernel matrix are numerically positive semidefinite (relative minimum eigenvalue about −1.6e-16).

**Points challenged.** In each case the Lean kernel proves it, and my checks agree.
- Half-turn reduction (valid_pairs gives level ≥ 3 and both pair conditions on representatives).
- All six counts and mixed parity.
- Positive kernels (Gram.energy_le).
- Matching signs in fastEdge.
- The ordered multiplicities u!v!2^h h! and the common factor 576.
- The 429 types and six diagonals.
- The integer rounding.

One harmless oddity: `Row.w` maps levels below 3 to x8, but only positivity matters there and real levels are always 3 or more.

**PDF and README.** Both say the formal result is rotation-only, with factor 576 and cap 122 × 5,760,000 − 1, matching the code. The reflection variant (p ≤ 30) and the page 5 structural argument are marked as not formalized. I checked both by hand and they are correct. "Adds 26 markers" compares 60 with the paper's heuristic 34, which is fair as long as 34 is described as a heuristic result.

## Part 5: robotics

**Repository suite.** `robotics/test.sh` exited 0 with Python 3.12.3, OpenCV 4.11.0, ReportLab 4.4.10, Inkscape 1.2.2 and AprilTag 3.4.5. In that run:
- export.py regenerates nr60.h, nr60.yml, NR60-A4.svg and NR60-A4.pdf byte for byte;
- tests/vision.py checks all 65,536 payloads, the 60 standalone SVGs and all PDF and SVG positions;
- benchmark.py reproduces benchmark.csv exactly;
- tests/april.c passes 32,880 native checks.

**My own checks.** These use an independent renderer, and rotations are applied to the image (numpy), not to the word.
- **ID order:** the package table, the YAML, the AprilTag header, OpenCV's generated markers, the A4 SVG (parsed) and the A4 PDF (rendered at 254 dpi and sampled) all match evidence/markers.txt in ID order.
- **Polarity:** the package uses 1 = black. The YAML and OpenCV use 1 = white. The AprilTag header codes are (1 = white) bits read at (bit_x, bit_y), most significant bit first. All are consistent.
- **Rotation:** the package's `rotate` equals a clockwise turn on all 65,536 words. Decoding a sampled image turned clockwise t times returns turns = t. In both OpenCV and native AprilTag, the first reported corner moves clockwise with the image. OpenCV's `identify` reports the inverse turn, as the README says. The AprilTag 4-bit code shift is a grid quarter turn, and the 240 AprilTag-side codes are distinct with minimum distance 6.
- **Error masks:** I tested 167,280 images (60 IDs × 4 turns × all masks of weight 0 to 3).
  - Native AprilTag (2 correction bits): 32,880 of 32,880 correct ID and Hamming count, and all 134,400 weight-3 images rejected with 0 wrong IDs.
  - OpenCV at radius 0, 1 and 2: exactly the expected acceptances (240, 4,080 and 32,880), with 0 wrong IDs, 0 misses, and all weight-3 images rejected.
  - The native test in the repository checks ID and Hamming count but not the reported rotation. My corner check covers that gap.
- **Benchmark controls:** all families use the same OpenCV detector, the same image geometry, the same seed and the same radius in each comparison. ArUco 4×4_50 is compared only at radius 1, its maximum. This is fair.
- **Background acceptance (fresh seed, 20,000 random tag-shaped interiors):**
  - Radius 0: 0.43% against an exact 0.37%.
  - Radius 1: 6.31% against 6.23%.
  - Radius 2: 50.4% against 50.2%.
  - The figures are the same for OpenCV and native AprilTag. NR60 accepts more background than ArUco 4×4_50 or AprilTag 16h5 at the same radius, simply because it has more codewords (6.2% against 5.2% and 3.1% at radius 1; 50% against 25% for 16h5 at radius 2).
  - On 300 synthetic random-block clutter scenes (not camera images):
    - OpenCV NR60 found 0 / 1 / 85 at radius 0 / 1 / 2, against ArUco 0 / 8 and 16h5 0 / 2 / 16.
    - Native AprilTag NR60 found 16 / 186 / 2,148 at bits 0 / 1 / 2, against native tag16h5 5 / 95 / 867.
  - The README's radius 1 default and its bits = 1 C example are sensible. Note that AprilTag's own `apriltag_detector_add_family` defaults to 2 bits, which accepts half of all tag-shaped noise.
- **Hazard found (not disclosed):** all 240 NR60 views are closed under bitwise complement. ArUco 4×4_50 has 0 of 200 such views and AprilTag 16h5 has 0 of 120. With OpenCV 4.11 at default parameters (`detectInvertedMarker` = false), a **negative print of any NR60 marker is detected at radius 0, and 56 of 60 come back as a different ID**: exactly the ID of the complementary marker, with zero errors. The other 4 markers are their own complements up to rotation. The same test gives 0 detections for ArUco 4×4_50 and AprilTag 16h5. Native AprilTag detected 1 of 60 negatives (ID 41 read as 27 with 2 errors). This is a property of the code, since the Nordstrom–Robinson code contains the all-ones word, so it cannot be fixed without dropping markers. Polarity mistakes do happen in practice (dark materials, laser etching, inverted displays, some IR imaging), and a confident wrong ID is the worst failure for a robot. The README should state it plainly.
- **Physical evidence:** none exists in the repository, and I made none. All robotics results here are synthetic.

**Smallest reproducer for the hazard** (Python 3.12, opencv-contrib-python-headless 4.11.0.86, from the repository's robotics/ folder):

```python
import numpy as np, nr60
w = nr60.WORDS[0]
g = np.full((10, 10), 255, np.uint8); g[2:8, 2:8] = 0
for b in range(16):
    if not (w >> b) & 1: g[3 + b//4, 3 + b%4] = 255
img = 255 - np.repeat(np.repeat(g, 12, 0), 12, 1)   # negative print of ID 0
print(nr60.opencv_detector(0).detectMarkers(img)[1])  # [[35]], not 0
```

## Defects and notes, by severity

1. **Robotics, medium: undisclosed complement closure.** Inverted prints decode as other valid IDs with zero errors in OpenCV. Location: inherent to the family, nothing in robotics/README.md. Reproducer above.
2. **Audit, low: Replay.lean alone accepts `sorryAx`.** Reproducer: replace the proof of `upper` with `sorry`, set warningAsError false, run `lake build` and then `lake env lean --run audit/Replay.lean`: exit 0. It is caught by the axiom transcript and the token scan, so the full audit is sound. A hardening fix would be for Replay.lean to reject any axiom reachable from NR60.optimal other than propext, Classical.choice and Quot.sound. Location: audit/Replay.lean, lines 15 to 19.
3. **Audit, low: native_decide is rejected through an opaque interpreter error** rather than a named check. It is still rejected, and the token scan bans it.
4. **Upstream note:** the single-pass replay panic still exists in Lean 4.19.0. The fix works around it. Any future script that replays in one pass would need clean_build's PANIC grep.
5. **Process notes:** the toolchain hash was not checked against an official checksum. Commit 8eb02dd on main is newer than the target and was not reviewed.

No defect was found in the proof, the witness, the certificate or the theorem statement.

## Checks not run

- An external kernel checker (lean4lean, nanoda).
- Other operating systems, CPU architectures or Lean builds. Multi-threaded Lean (only LEAN_NUM_THREADS=1).
- AprilTag 3.1.0, the version used in the README's original run (I used 3.4.5).
- Any physical camera test.
- Rebuilding the PDF from proof.tex.
- A priority or literature search beyond the cited paper.
- Commit 8eb02dd.
- GitHub Actions (deliberately not run).

## Priority and publication readiness (judged separately from correctness)

**Priority.** Not established. CLEARANCE.md says the 60-marker construction was first attributed to OpenAI with a reproduction by Muse, that no primary source was supplied, and that AI assistance contributed to the construction, certificate, formalization and drafting. It records only a limited search. The construction is a rotation-invariant copy of the Nordstrom–Robinson (16, 256, 6) code from 1967 with the 16 half-turn-fixed words removed. That code is classical, and someone may already have used it for 4×4 marker dictionaries. The October 2026 paper reports 34 as best known and the maximum as unknown, which suggests its authors were not aware of 60. That is not proof of novelty.

**Publication readiness.**
- Mathematics and formal proof: ready on correctness, in my judgment.
- Before submission:
  1. Do a real literature search (fiducial-marker dictionary papers, including Garrido-Jurado et al.'s mixed-integer linear programming work, and coding-theory work on rotation-invariant codes).
  2. Settle the provenance and attribution in CLEARANCE.md.
  3. Keep the AI-assistance disclosure.
- Robotics package: fine as a synthetic reference implementation once the complement hazard is disclosed. It needs physical camera tests before any field-performance claim.


## Addendum (17 December 2026, later): camera-realism tests on free public data

The owner asked for these tests before taking any photos of their own. Everything ran on my own cloud machine. I used only photos I could download freely from GitHub, and nothing was uploaded anywhere. **None of the composite images are camera footage.** They are real photos with markers pasted in digitally. **No photo anywhere in this review shows a real printed NR60 marker.**

**Datasets actually used**

- **BSDS500**: 500 natural photos (481×321) from the Berkeley Segmentation Data Set, GitHub mirror BIDS/BSDS500 at commit a04b7c6 (January 2013 data). They contain no fiducial markers, so any detection is a false hit. I tested each photo at native size and at 2× upscale.
- **Real photos of printed markers from other families**: 38 images. 26 come from the pupil-apriltags test set (pupil-labs/apriltags @ f5334c6, real camera photos of AprilTag 36h11 signs; 15 of them are one scene at different rotations, so they are correlated). 3 come from the AprilTag repository's test data (v3.4.5, 36h11). 9 come from OpenCV's ArUco test images (opencv/opencv_extra @ 30f72c2, mostly 6×6 markers and boards; I did not label each one). As a sanity check, native 36h11 found 117 tags and OpenCV 6×6_250 found 36 markers in this set.
- **Not found**: I could not find a freely downloadable set of real photos of printed ArUco 4×4 or AprilTag 16h5 markers on a source this machine can reach (the COCO image host is blocked here). So the confusion check uses real photos of other marker families as hard negatives. It does not use photos of 4×4 or 16h5 markers.

**Detectors**: OpenCV 4.11 with each family's own dictionary, at radius 0, 1 and 2 (radius 1 is the package default), with errorCorrectionRate 1.0 as in the repository benchmark. ArUco 4×4_50 is capped at radius 1. Native AprilTag 3.4.5 at 0, 1 and 2 correction bits for NR60 (the repository's nr60.h) and for tag16h5. The README's C example uses 1 bit, and AprilTag's own `add_family` defaults to 2 bits.

**Test 1: false hits on 500 marker-free photos** (total detections, native size + 2× upscale, 1,000 image passes)

| Detector | NR60 | ArUco 4×4_50 | AprilTag 16h5 |
| --- | ---: | ---: | ---: |
| OpenCV radius 0 | 6 | 7 | 0 |
| OpenCV radius 1 (default) | 43 | 68 | 6 |
| OpenCV radius 2 | 402 | n/a | 89 |
| Native AprilTag, 0 bits | 36 | n/a | 9 |
| Native AprilTag, 1 bit | 572 | n/a | 188 |
| Native AprilTag, 2 bits | 6,329 | n/a | 2,246 |

**Test 2: false hits on 38 real photos of other families' printed markers** (OpenCV r0 / r1 / r2; native 1 / 2 bits)

- NR60: 2 / 21 / 189; native 55 / 481.
- ArUco 4×4_50: 4 / 33 / n/a.
- AprilTag 16h5: 0 / 17 / 95; native 19 / 207.

**Test 3: markers pasted into 500 BSDS500 photos (1.5× upscaled)**

Each family got the same 500 placements. Marker sides ranged from 70 to 170 px, each marker had a white quiet zone of one cell, and each was randomly rotated and warped in perspective (corner jitter up to 18%). Seven conditions were tested:

- clean;
- blur (σ 2);
- noise (σ 15);
- dim with a shadow gradient;
- JPEG quality 20;
- inverted (negative print, so the quiet zone also turns black);
- combined (blur σ 1.2, noise σ 8, dim with shadow, JPEG 40).

Results, as correct ID found out of 500:

- **Detection**: every non-inverted condition gives 495 to 500 of 500 at radius 0 and 1 for all three families. NR60 at radius 2 drops to 489 of 500 under JPEG 20. At these sizes the composites do not separate the families on detection.
- **Wrong ID on the marker, total over the six non-inverted conditions (3,000 trials per row)**:
  - OpenCV r1: NR60 3, ArUco 1, 16h5 0.
  - OpenCV r2: NR60 28, 16h5 3.
  - Native 1 bit: NR60 20, 16h5 3.
  - Native 2 bits: NR60 150, 16h5 57.
- **Background false detections elsewhere in the same composites, OpenCV r1, six conditions**: NR60 80, ArUco 130, 16h5 18.
- **Negative prints, by surround** (wrong ID on the marker, out of 500):

| Surround of the negative print | NR60 r0 | NR60 r1 | NR60 r2 | ArUco r0 / r1 | 16h5 r0 / r1 / r2 | NR60 native 1 / 2 bits | 16h5 native 1 / 2 bits |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1-cell black quiet zone | 0 | 6 | 67 | 0 / 6 | 0 / 0 / 64 | 3 / 32 | 0 / 14 |
| Dark card (2-cell black surround) | **63** | **118** | **240** | 0 / 13 | 1 / 6 / 109 | 1 / 17 | 1 / 5 |
| No quiet zone | 0 | 0 | 7 | 0 / 0 | 0 / 0 / 5 | 4 / 14 | 0 / 3 |

On plain uniform backgrounds the complement effect from the main report is total: a negative print on black material or mid-gray gives 56 wrong IDs out of 60 at radius 0. With only a one-cell black ring and then white paper, it gives none (log: inv-surround.log).

**What this shows, plainly**

1. At the package default (OpenCV radius 1), NR60's false-hit rate on real photos is in the same range as ArUco 4×4_50 (43 against 68 on marker-free photos), but about 7 times that of AprilTag 16h5 (43 against 6). Its wrong-ID rate on pasted markers is low (3 in 3,000).
2. At radius 2, and in native AprilTag at any setting, NR60 accepts roughly 3 to 5 times more background than tag16h5. With 2 bits (AprilTag's own default) it is not usable on real photos: 4,928 false detections on the 500 upscaled photos, about 10 per photo. The README's 1-bit C example is the right choice, but it still gave 572 false hits on 1,000 photo passes.
3. The negative-print hazard is real in photos too. A white-on-black NR60 marker on a dark card gave a wrong ID in 13% of trials at radius 0 and 24% at radius 1. ArUco 4×4_50 and AprilTag 16h5 gave 0% and about 1 to 3% under the same conditions. Native AprilTag is mostly unaffected.
4. None of this replaces a physical test. Real printing, glare, motion blur, rolling shutter and lens effects were not tested. The pasted composites are optimistic about detection.

**Verdict for robotics after these tests**: unchanged in kind. PASS for what the package claims synthetically. The negative-print hazard is now confirmed on real photo backgrounds, and the README should also say that native AprilTag with NR60 needs 0 or 1 correction bits. There is still no physical camera evidence.

Scripts: reviewer-scripts/webtests.py, inv_composite.py, inv_surround.py, atdet3.c. Raw results: reviewer-logs/web-results.json, web-inverted.txt and inv-surround.log. Runtime: 207 s for tests 1 to 3, plus about 3 minutes for the negative-print runs.

## Reviewer files

The reviewer's scripts are in [scripts](scripts) and the run logs in [logs](logs). They were added to the repository after the review, unchanged. The scripts use absolute paths from the reviewer's machine (`/home/claude/...`), so edit the paths before running them. Downloaded photo datasets are not included; the commits are listed in the addendum.
