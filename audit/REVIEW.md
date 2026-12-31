# Historical response to the earlier audit

This account records the Lean 4.19 audit and repair. Its counts and comparison instructions refer to that revision. The current [toolchain](../lean-toolchain) uses Lean 4.38.0-rc2. Its [expected replay transcript](verified.txt) lists 1,259 checked declarations and nine excluded compiler declarations. The earlier verdict does not cover the current revision.

The original report examined commit `66155d6194cce1ee5cfdfc6d0914ac91951f575d`. It accepted the mathematics, the problem definition, the witness, the clean build and the two independent scoring checks. It blocked sign-off because the separate kernel replay failed. That finding was reproducible. The verdict applies to the exact revision it inspected.

## What failed

A single call to Lean 4.19’s `Environment.replay` grouped every module into one elaborator environment. The asynchronous declaration index normalizes module-local names with `privateToUserName`. In the compiled project, both Counts and Features contain generated `Hist.inc.match_1` equation lemmas and a splitter. The original procedure produced duplicate-name panics and ended with an unreplayed declaration.

## Correction

[Replay.lean](Replay.lean) groups the exact same set of declarations by originating module. It starts with Init and Std at the default trust level zero. It follows the import order supplied by Lean. After each module, it builds a fresh elaborator wrapper around the kernel environment just checked. This resets the asynchronous index and retains the checked constants. The target never receives the loaded project environment.

It checks each batch in the kernel map, compares the total with the number collected, and checks every original full name, type, universe parameters and available value against the final kernel map. This last check uses `Kernel.Environment.find?` because a new wrapper’s asynchronous lookup misses earlier local additions. All module-local equation lemmas and splitters remain in scope. Neither the theorem nor any of the eleven proof modules changed.

The replay excludes 719 compiler-generated unsafe or partial declarations, in line with Lean 4.19’s replay implementation. It rejects any theorem in the excluded set and any new axiom in the logical inputs. The ordinary build, the declaration scan and the axiom transcript provide separate checks. The kernel, installed Lean distribution and its standard library remain trusted. This is a second invocation of Lean’s own kernel, not an independently implemented type checker.

## Local verification

A new source-only build completed with warnings treated as errors. Kernel replay accepted 574 declarations across eleven modules, including the five named results in [verified.txt](verified.txt). The exact [axiom transcript](axioms.txt) is unchanged. The Lean checks also prove that corrupted observations are invalid and a damaged score is positive. Three further tests require the compiler to reject false or incomplete proofs with specific diagnostics.

The PDF, its source and the evidence README now describe the Lean result and its rotation-only scope. The earlier report’s novelty and publication questions remain separate from correctness.

## Repeat independently

Run `bash audit/verify.sh` from the repository root. To compare the original sources with the replay repair, run

```bash
git diff --exit-code 66155d6194cce1ee5cfdfc6d0914ac91951f575d 659c830 -- NR60.lean NR60/ evidence/markers.txt evidence/weights.txt evidence/cases.csv evidence/verify.py evidence/crosscheck.cpp
```

Independent sign-off on the revision remains with the reviewer.

## Scope of the follow-up review

The reviewer reported a successful clean audit and checked the original formal
statements at 271596a (820 declarations). The reviewer did not assess the
additional proofs for 120 and 28. The later three-case Lean proof of 120,
the 22-marker witness and both clique searches postdate that review.
