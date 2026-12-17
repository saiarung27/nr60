# Problem scope and attribution

Private check dated 17 December 2026. The result is phrased as a mathematical statement. Publication priority remains unverified.

## Exactly which problem

V. Quesada Conejero, R. Muñoz-Salinas, F. J. Romero-Ramirez and S. Garrido-Jurado, [Maximizing Inter-Marker Distance in Square Fiducial Marker Dictionary Generation](https://doi.org/10.3390/jimaging12110538), *Journal of Imaging* 12(11), 538 (2026).

- Section 3, equations (3)–(6) constrain the minimum over relative rotations both between IDs and within a single ID. The experiments in Section 6 use the rotation-only convention.
- Section 6.1 reports an exact search reaching 31 for distance six. Section 6.2 reports 34 from the heuristic and leaves the maximum undetermined. Treating 31 as an upper bound or as the paper’s best construction would be incorrect.
- Simultaneous rotation permutes cells, so comparing every pair of oriented views is equivalent to their relative-turn comparison. Different list positions retain duplicate patterns and thus catch all orientation ambiguities. Any valid list represents a set of the same size, and a finite valid set can be ordered as a list.
- The result here concerns the inverse extremal question at 4 × 4 and threshold six. It imposes no border, transition-count or parity constraint. With eight distinguishable orientations the argument gives only a bound of 30. This manuscript does not establish attainability in that variant.

## Origin and limits

The initial report attributed a 60-marker construction to OpenAI and described a reproduction by Muse. It supplied neither an original code list nor a citable primary source for that attribution. This project reconstructs one dictionary. No identity with the other lists, authorship of the first construction, or priority for the optimum is asserted.

The background identification of the 256-word code uses N. I. Gillespie and C. E. Praeger, [New characterisations of the Nordstrom–Robinson codes](https://doi.org/10.1112/blms.12016), *Bulletin of the London Mathematical Society* (2017), §2.1. The lower bound can be verified directly from the 60 grids, and the upper bound does not invoke that classification.

A limited public search used the marker paper title and combinations of fiducial dictionary generation, 4 × 4, distance six, rotational invariance and Nordstrom–Robinson. Searches included indexed web results for arXiv, GitHub and Zenodo. The results reviewed did not establish an earlier solution to the same extremal problem. Index coverage, alternate terminology, parallel work, unpublished research and changes after the search all limit that finding. A researcher should check the current citation trail and comparable coding-theory formulations before claiming priority.

## Research record

AI assistance contributed to the construction, certificate search, formalization, implementation and drafting. An initial private audit identified the replay issue described in [the response](audit/REVIEW.md). A corrected local run does not change that earlier reviewer’s verdict. This draft has no external sign-off or public submission.

The repository is private. Citation metadata identifies the project maintainer for review and is provisional. Authorship, license terms for any distribution, acknowledgment of the initial construction, public release and venue are decisions for the owner. No third-party datasets or compiled dependencies are distributed here.
