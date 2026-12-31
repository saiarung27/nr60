# Use the NR60 dictionary

There are 60 IDs, numbered 0 through 59 in [witness order](../evidence/markers.txt). The top-left payload cell is bit zero. A set bit means black. Each print has a one-cell black border with a white margin. The payload alone is 4 × 4.

## Print or load

- [A4 PDF](assets/NR60-A4.pdf) and [A4 SVG](assets/NR60-A4.svg) contain all 60 markers. Print at 100% and check the 20 mm scale. The outside edge of the black square measures 18 mm. Leave at least 3 mm of white space around it.
- [OpenCV YAML](assets/nr60.yml) uses white bits as OpenCV expects. Use the custom dictionary via `readDictionary(storage.root())`, or let the Python package construct it.
- [AprilTag 3 family](assets/nr60.h) includes the 60 codes in the bit order of the 16-bit family. It is a custom family. Existing tag16h5 detectors need to register NR60 explicitly.

**Keep the black border and white margin in their original polarity.** An inverted image can produce a different valid ID even with error correction disabled. All 240 complemented payloads are valid views. Of those, 224 belong to a different ID. A payload decoder alone cannot distinguish inversion from a genuine message.

The polarity test renders each ID at all four orientations as a 72-pixel square with a 24-pixel white margin on each side. OpenCV 4.11.0 at radius zero returned all 240 correct IDs on the normal images. After inverting every pixel it returned 224 wrong IDs and 16 unchanged IDs. This is a controlled failure case. The rates do not estimate how often inversion occurs in a camera stream.

Avoid mirrors too. The eight-view minimum is only two. Check the camera path, print polarity and geometry on the intended hardware before relying on IDs.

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
corners, ids, rejected = nr60.detect(gray, max_errors=1)
```

Use `nr60.detect` for full images. It checks a black border, a visible white margin and a second reading of the oriented payload against each candidate. It returns corners, IDs (or `None`) and rejected quadrilaterals. The older `opencv_detector()` factory exposes raw OpenCV. It bypasses these checks, as do standalone YAML and AprilTag consumers.

The guard samples nine points per cell after perspective correction. It needs edges at least 24 pixels long and enough room to sample a one-cell margin. Every sampled margin cell median must exceed every border cell median by at least 32 grayscale levels. The medians must also lie on the correct side of the midpoint of the two ring medians. A crop, low contrast or uneven lighting can therefore lose a genuine detection. A mirror or a complemented payload inside an otherwise normal border remains ambiguous.

On OpenCV 4.11.0 the guard accepted the correct ID in 1,440 normal trials and rejected all 1,440 full inversions. The test covers 60 IDs, four turns, three correction radii and two renders (straight and tilted with blur). These are repeated synthetic conditions. Raw OpenCV results in the comparison table below remain a separate baseline.

The image detector defaults to one correction. Its radius can be 0, 1 or 2. A radius of two accepts 32,880 of the 65,536 possible payloads, including valid words. A radius of one accepts 4,080. Choose it with the cost of false positives in mind. OpenCV’s low-level `identify` reports the corrective turn, the inverse of the observed clockwise rotation in this package.

## AprilTag 3 in C

The integration test first links libapriltag alone and retries with libapriltag-utils for split installations. It compares the A4 page size and full rendered print at 254 dpi. PDF metadata and compression may vary.

Include the directory containing `apriltag.h` on the compiler search path, and link against libapriltag. Allocate a separate family for each detector.

```c
#include "assets/nr60.h"

int example(void) {
    apriltag_family_t *family = nr60_create();
    if (!family) return 1;
    apriltag_detector_t *detector = apriltag_detector_create();
    if (!detector) { nr60_destroy(family); return 1; }
    /* Never use 2 here. See "False detections in photos without markers". */
    apriltag_detector_add_family_bits(detector, family, 1);
    /* Detect grayscale frames and destroy each array of detections here. */
    apriltag_detector_destroy(detector);
    nr60_destroy(family);
    return 0;
}
```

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


## Checks on photographed backgrounds

The 13 [OpenCV calibration photos](https://github.com/opencv/opencv/tree/4.11.0/samples/data) named in [scenes.sha256](scenes.sha256) yielded no detections without added targets. Four rotations of 60 digitally placed markers in each scene gave 3,120 correct IDs, zero wrong IDs, zero misses and zero extra detections at radius one. The 13 backgrounds are closely related, so these counts have limited scope.

To reproduce from the repository root, put the original JPEGs from OpenCV tag 4.11.0 into a local directory. Run `python3 robotics/scenes.py /path/to/photos` with the vision dependencies installed. The script checks each digest and fits a quadrilateral to four checkerboard corners. It projects a positive marker with a white margin onto that quadrilateral. Matching uses the nearest detected center within 20% of the top edge length before comparing IDs. No NR60 target was physically photographed in this experiment.

## False detections in photos without markers

The 13 scenes above are a small sample. A larger test uses the 500 photos of [BSDS500](https://github.com/BIDS/BSDS500), which contain no markers. Each photo is used at its own size and enlarged twice, 1,000 passes in all. Every detection is false.

| Detector | Corrected cells | NR60 | ArUco 4×4 50 | AprilTag 16h5 |
| --- | ---: | ---: | ---: | ---: |
| `nr60.detect` (guarded) | 0, 1 or 2 | 0 | | |
| OpenCV | 0 | 6 | 7 | 0 |
| OpenCV | 1 | 43 | 68 | 6 |
| OpenCV | 2 | 402 | | 89 |
| AprilTag library | 0 | 34 | | 8 |
| AprilTag library | 1 | 618 | | 183 |
| AprilTag library | 2 | 6,324 | | 2,230 |

**Without the guard, NR60 gives more false detections than AprilTag 16h5 at every setting.** At one corrected cell in OpenCV it is about seven times as many. In the AprilTag library it is about three to four times as many.

**In the AprilTag library, set the number of corrected cells to 0 or 1.** `apriltag_detector_add_family` uses 2 by default, and that gave about six false markers per pass. Use `apriltag_detector_add_family_bits` as in the example above. Even with 1 there was more than one false marker for every two passes.

The guard gave no false detections here, but it can also lose genuine markers in low contrast, uneven light or tight crops. This test contains no NR60 markers, so it does not measure that. The photos are a public research set, not camera footage from a robot.

The counts are in [photos.csv](photos.csv), from OpenCV 4.11.0 and AprilTag 3.3.0 with `quad_decimate` 1. An earlier run on 17 December 2026 gave the same OpenCV counts. With AprilTag 3.4.5 it gave 36, 572 and 6,329 for NR60 and 9, 188 and 2,246 for 16h5. To repeat the test, download the photos, compile [tests/photos.c](tests/photos.c) like the AprilTag test and run `python3 robotics/photos.py BSDS500/data/images ./photos`. The script checks that the photos are the same.

## Check photographs of printed markers

Print the sheet at actual size and check the scale bar. Use one marker per image and keep an unmodified copy of each frame. Vary angle, range, focus and lighting. Include scenes without a marker and separate negative prints. Label before detection. Record the camera settings, conditions and original file hashes alongside the frames. A small set can expose a failure but cannot establish a deployment error rate.

Create a CSV next to the images. Coordinates refer to the original stored pixels, ignoring EXIF rotation. Use the mean of the four independently labeled corners. Fix a tolerance in pixels in advance. For an image where every detection should be rejected, use a dash as the ID.

```csv
image,id,x,y,tolerance
normal.png,17,320,240,12
background.png,-,,,
inverted.png,-,,,
```

Run `python3 robotics/camera_check.py labels.csv --radius 1`. The script reports the nearest target's ID result, missed targets, extra detections and false hits on negatives. It measures ID and center location only. Use separate runs for different conditions. Retain every failure and report the denominators.
