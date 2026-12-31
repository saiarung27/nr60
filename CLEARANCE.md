# Problem scope and attribution

Check updated 31 December 2026. The result is phrased as a mathematical statement. Publication priority remains unverified.

## Exactly which problem

V. Quesada Conejero, R. Muñoz-Salinas, F. J. Romero-Ramirez and S. Garrido-Jurado, [Maximizing Inter-Marker Distance in Square Fiducial Marker Dictionary Generation](https://doi.org/10.3390/jimaging12110538), *Journal of Imaging* 12(11), 538 (2026).

- Section 3, equations (3)–(6) constrain the minimum over relative rotations both between IDs and within a single ID. The experiments in Section 6 use the rotation-only convention.
- Section 6.1 reports an exact search reaching 31 for distance six. Section 6.2 reports 34 from the heuristic and leaves the maximum undetermined. Treating 31 as an upper bound or as the paper’s best construction would be incorrect.
- Simultaneous rotation permutes cells, so comparing every pair of oriented views is equivalent to their relative-turn comparison. Different list positions retain duplicate patterns and thus catch all orientation ambiguities. Any valid list represents a set of the same size, and a finite valid set can be ordered as a list.
- The result here concerns the inverse extremal question at 4 × 4 and threshold six. It imposes no border, transition-count or parity constraint. With eight distinguishable orientations the same argument gives only a bound of 30. The manuscript treats that variant separately and finds a maximum of 22. The upper bound of 22 rests on computer searches outside Lean.

## Published examples

The authors published [their implementation and data](https://github.com/sergarrido/marker-dictionary-optimization/tree/b0a00f27a0e612e5f0b360c3ab4fbaa7131d2652). Two original files were checked at that revision. The second example is from run 5. The third row below uses this repository's reconstructed dictionary.

| Input | IDs | Oriented grids | Unordered comparisons | Minimum distance |
| --- | ---: | ---: | ---: | ---: |
| [Exact search incumbent](https://github.com/sergarrido/marker-dictionary-optimization/blob/b0a00f27a0e612e5f0b360c3ab4fbaa7131d2652/paper_results/proposed_optimal/4x4/run1/dict_d6_incumbent.set) | 31 | 124 | 7,626 | 6 |
| [Heuristic](https://github.com/sergarrido/marker-dictionary-optimization/blob/b0a00f27a0e612e5f0b360c3ab4fbaa7131d2652/paper_results/proposed_suboptimal/4x4/run5/dict_d6_n34.set) | 34 | 136 | 9,180 | 6 |
| [Reconstruction](evidence/markers.txt) | 60 | 240 | 28,680 | 6 |

With the two raw files saved locally, pass their paths to `python3 -B audit/compare_examples.py dict_d6_incumbent.set dict_d6_n34.set`. It checks their SHA-256 digests and directly compares every pair of rotated grids, retaining repeated observations. This reproduces the dictionaries' parameters without rerunning the authors' optimizers. The two external files are optional and are not redistributed.

## Origin and limits

A preliminary report described a 60-marker construction and a separate reproduction. The earliest accessible dated mention was a quotation on 17 December 2026. The original report may predate that mention. It supplied neither the original list nor a primary source for the attribution. The dictionary here was reconstructed from a rotation-invariant code. Whether it matches the earlier construction is unknown. No priority is claimed for either the construction or the optimum.

[Nordstrom and Robinson](https://doi.org/10.1016/S0019-9958(67)90835-2) gave a 15-bit nonlinear code of size 256 and distance five. The identification of the extended 16-bit code uses N. I. Gillespie and C. E. Praeger, [New characterisations of the Nordstrom–Robinson codes](https://doi.org/10.1112/blms.12016), *Bulletin of the London Mathematical Society* (2017), §2.1. The lower bound can be verified directly from the 60 grids, and the upper bound does not invoke that classification.

A limited public search used the marker paper title and combinations of fiducial dictionary generation, 4 × 4, distance six, rotational invariance and Nordstrom–Robinson. Searches included indexed web results for arXiv, GitHub and Zenodo. The results reviewed did not establish an earlier solution to the same extremal problem. Index coverage, alternate terminology, parallel work, unpublished research and changes after the search all limit that finding. A researcher should check the current citation trail and comparable coding-theory formulations before claiming priority.

## Research record

The follow-up search on 30 December checked the source paper, its repository, indexed citations, and queries using terms including `16h6`, `60 markers`, `distance 6`, `4x4`, `fiducial`, `rotation-invariant` and `Nordstrom-Robinson`. We found no earlier published solution to the same rotation-only problem in the sources examined. No verified source for the preliminary claim emerged. This is a limited search. It leaves attribution unresolved. Further leads should be checked for the construction and the universal upper certificate separately. The [quadruple-distance bounds](https://doi.org/10.1109/TIT.2012.2184845) concern unrestricted codes and provide context for the method.

The first audit found a [kernel replay issue](audit/REVIEW.md). A subsequent review of `ade964b` accepted the replay repair and reported a polarity hazard. An independent rendering check reproduced that hazard. The [robotics guide](robotics/README.md) and [test](robotics/tests/vision.py) now document it. The older review applies to its own revision. The current candidate still needs external review.

The software uses MIT and the article uses CC BY 4.0. No third-party datasets or compiled dependencies are distributed here.

## Follow-up on 31 December 2026

The [Crossref record](https://api.crossref.org/works/10.3390/jimaging12110538) and [OpenAlex record](https://openalex.org/W7224209091) each showed zero indexed citations of the source article at the time of checking. Direct Zenodo searches for the phrase pairs [fiducial markers and Nordstrom](https://zenodo.org/api/records?q=%22fiducial%20markers%22%20AND%20%22Nordstrom%22) and [marker dictionary and Hamming](https://zenodo.org/api/records?q=%22marker%20dictionary%22%20AND%20%22Hamming%22) returned no records. Further indexed searches combined 16h6, square marker dictionaries, distance six, 60 markers and rotation. These checks yielded no verified source for the preliminary attribution. An uncited or independently described solution could be missed. Priority remains unresolved.

The search was repeated later on 31 December, before release, with web, arXiv and alphaXiv queries and the OpenAlex citation count. It found no earlier solution and no citation of the source article.
