# Use the NR60 dictionary

There are 60 IDs, numbered 0 through 59 in [witness order](../evidence/markers.txt). The top-left payload cell is bit zero. A set bit means black. Each print has a one-cell black border with a white margin. The payload alone is 4 × 4.

## Print or load

- [A4 PDF](assets/NR60-A4.pdf) and [A4 SVG](assets/NR60-A4.svg) contain all 60 markers. Print at 100% and check the 20 mm scale. The outside edge of the black square measures 18 mm. Leave at least 3 mm of white space around it.
- [OpenCV YAML](assets/nr60.yml) uses white bits as OpenCV expects. Use the custom dictionary via `readDictionary(storage.root())`, or let the Python package construct it.
- [AprilTag 3 family](assets/nr60.h) includes the 60 codes in the bit order of the 16-bit family. It is a custom family. Existing tag16h5 detectors need to register NR60 explicitly.

Do not mirror the image. The eight-view minimum is only two. Detection in real scenes still requires calibration and testing.

## Python 3.10+

From the repository root, install with `python3 -m pip install ./robotics`. The core decoder has no third-party dependencies. For OpenCV in a new environment, use `python3 -m pip install './robotics[vision]'`. Use only one OpenCV wheel in that environment.

```python
from pathlib import Path
import nr60

word = nr60.encode(0, clockwise_turns=1)
assert nr60.decode(word ^ 3) == nr60.Hit(0, 1, 2)
Path('marker-00.svg').write_text(nr60.svg(0))
```

The standalone SVG prints a 42 mm black square with a 7 mm margin at its intrinsic size. `decode` takes a 16-bit integer and returns an ID, a count of clockwise quarter turns from the master, and an error count. It returns `None` when the sample is outside the chosen radius. The mathematical decoder defaults to two corrections.

```python
import cv2
import nr60

gray = cv2.imread('frame.png', cv2.IMREAD_GRAYSCALE)
detector = nr60.opencv_detector(max_errors=1)
corners, ids, rejected = detector.detectMarkers(gray)
```

The image detector defaults to one correction. Its radius can be 0, 1 or 2. A radius of two accepts 32,880 of the 65,536 possible payloads, including valid words. A radius of one accepts 4,080. Choose it with the cost of false positives in mind. OpenCV’s low-level `identify` reports the corrective turn, the inverse of the observed clockwise rotation in this package.

## AprilTag 3 in C

Include the directory containing `apriltag.h` on the compiler search path, and link against libapriltag. Allocate a separate family for each detector.

```c
#include "assets/nr60.h"

int example(void) {
    apriltag_family_t *family = nr60_create();
    if (!family) return 1;
    apriltag_detector_t *detector = apriltag_detector_create();
    if (!detector) { nr60_destroy(family); return 1; }
    apriltag_detector_add_family_bits(detector, family, 1);
    /* Detect grayscale frames and destroy each array of detections here. */
    apriltag_detector_destroy(detector);
    nr60_destroy(family);
    return 0;
}
```

Use 0 or 1 correction bits, as in this example. `apriltag_detector_add_family` defaults to 2 bits, and at 2 bits NR60 found about 10 false markers per marker-free photo in the [review tests](#hazards-found-in-review).

## Reproduce the integration checks

The mathematics has its own independent [test command](../README.md). To repeat the optional integration suite on Linux, install Python 3.12, setuptools, wheel, NumPy 2.3.5, opencv-contrib-python-headless 4.11.0.86, ReportLab 4.4.10, Poppler, Inkscape, a C compiler and AprilTag 3 development files. Run from the repository root.

```bash
bash robotics/test.sh
```

The script accepts `HEADERS` and `LIBDIR` for nonstandard AprilTag locations. Its original native run used libapriltag.so.3.1.0 and the corresponding headers from pupil-apriltags 1.0.4.post11. It installs a copy in a temporary location and checks that the table and exports agree with the mathematical witness. The native test renders each ID at every rotation with every error mask of weight zero, one or two. All 32,880 must decode to the correct ID with the correct Hamming count. The OpenCV test examines all 65,536 payloads, including rejections and rotations. It also reads back the printed sheets by ID and location.

## Controlled image comparison

[Raw counts](benchmark.csv) come from [benchmark.py](benchmark.py). Each family uses the OpenCV 4.11 detector with the radius set explicitly. The AprilTag column uses OpenCV’s 16h5 dictionary. The native C detector is tested separately. Trials use 120 × 120 grayscale images with a 72-pixel black square and 12-pixel cells. All IDs and all four rotations are included. The four conditions are clean, two distinct flipped cells, Gaussian blur with a 31-pixel kernel and sigma four, and a white 24-pixel square covering the four center cells. The image benchmark scores correct ID only. The first three conditions had no wrong IDs.

| Family | Radius | Clean | Two flips | Blur | Center covered | Wrong IDs with cover | Random interiors accepted |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| NR60 | 1 | 240/240 | 0/240 | 240/240 | 76/240 | 0 | 126/2,000 |
| NR60 | 2 | 240/240 | 240/240 | 240/240 | 164/240 | 0 | 1,011/2,000 |
| ArUco 4×4 50 | 1 | 200/200 | 0/200 | 200/200 | 76/200 | 8 | 102/2,000 |
| AprilTag 16h5 | 1 | 120/120 | 0/120 | 120/120 | 44/120 | 0 | 58/2,000 |
| AprilTag 16h5 | 2 | 120/120 | 120/120 | 120/120 | 80/120 | 12 | 500/2,000 |

Random interiors use identical uniformly sampled 16-bit payloads within a perfect black border and white margin, including any incidental valid words. These are deliberately tag-shaped negatives. Rows labeled `uniform-payload` in the CSV count the exact correction region using disjoint Hamming balls. The maximum unique decoding radii follow from the measured distances 6, 4 and 5. The random seed is 6016. The test has no physical camera, scene clutter, lens or lighting variation. These results cannot establish field performance or a real-world false-positive rate.

## Hazards found in review

An [independent review](../audit/review-2026-12-17/REPORT.md) on 17 December 2026 found two hazards that the comparison above does not show. All of its image tests used synthetic markers, or markers pasted digitally into real photos, on one Linux machine with OpenCV 4.11 and AprilTag 3.4.5. No photo showed a printed NR60 marker, and no camera footage was used. Physical tests are still needed.

**Negative prints.** The dictionary is closed under complement: for every view of every marker, the inverted pattern is a view of another marker. ArUco 4×4 50 and AprilTag 16h5 have no such pairs. A white-on-black NR60 print can therefore decode as a different, valid ID. On a plain black or mid-gray background, OpenCV at radius 0 reported a wrong ID for 56 of 60 inverted markers. On a dark card in real photos, it reported a wrong ID in 63 of 500 trials at radius 0, 118 at radius 1 and 240 at radius 2. ArUco 4×4 50 gave 0 and 13, and AprilTag 16h5 gave 1, 6 and 109. With a one-cell black ring and then white paper, NR60 gave 0, 6 and 67. On the dark card the native AprilTag detector was mostly unaffected, with 1 wrong ID at 1 bit and 17 at 2 bits. Print NR60 dark on light only. The review did not test OpenCV's `detectInvertedMarker` option with this dictionary.

**False detections in real photos.** The test used 500 photos from BSDS500 that contain no markers, each at native size and at 2× (1,000 passes). The table gives total false detections.

| Detector | NR60 | ArUco 4×4 50 | AprilTag 16h5 |
| --- | ---: | ---: | ---: |
| OpenCV radius 0 | 6 | 7 | 0 |
| OpenCV radius 1 (default) | 43 | 68 | 6 |
| OpenCV radius 2 | 402 | n/a | 89 |
| Native AprilTag, 0 bits | 36 | n/a | 9 |
| Native AprilTag, 1 bit | 572 | n/a | 188 |
| Native AprilTag, 2 bits | 6,329 | n/a | 2,246 |

At the default radius NR60 is close to ArUco 4×4 50 and about seven times AprilTag 16h5. At radius 2, and in native AprilTag at any setting, it accepts about three to five times as much background as 16h5. On 38 real photos of other families' printed markers, NR60 gave 2, 21 and 189 false detections at OpenCV radius 0, 1 and 2, against 0, 17 and 95 for 16h5. These are small public datasets with no NR60 prints in them, so treat the numbers as an indication, not a field rate.
