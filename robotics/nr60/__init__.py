"""NR60 reference implementation. Bit 4*r+c is 1 for a black payload cell."""
from functools import lru_cache
from importlib.resources import files
from itertools import combinations
from typing import NamedTuple

WORDS = tuple(int(s, 16) for s in files(__package__).joinpath("markers.txt").read_text().split())
if len(WORDS) != 60 or any(not 0 <= w < 65536 for w in WORDS):
    raise ValueError("unexpected NR60 marker table")


class Hit(NamedTuple):
    marker_id: int
    clockwise_turns: int
    errors: int


def _integer(x, limit, name):
    if type(x) is not int or not 0 <= x < limit:
        raise ValueError(f"{name} must be an integer in 0..{limit - 1}")


def rotate(word: int) -> int:
    """Rotate a sampled 16-bit grid 90 degrees clockwise."""
    _integer(word, 65536, 'word')
    return sum(((word >> i) & 1) << (4*(i % 4) + 3 - i//4) for i in range(16))


def encode(marker_id: int, clockwise_turns: int = 0) -> int:
    _integer(marker_id, len(WORDS), 'marker_id')
    _integer(clockwise_turns, 4, 'clockwise_turns')
    word = WORDS[marker_id]
    for _ in range(clockwise_turns):
        word = rotate(word)
    return word


@lru_cache(maxsize=1)
def _lookup():
    entries = {}
    errors = [(sum(1 << k for k in pos), e) for e in range(3)
              for pos in combinations(range(16), e)]
    for idx in range(len(WORDS)):
        for turn in range(4):
            word = encode(idx, turn)
            for mask, count in errors:
                key = word ^ mask
                if key in entries:
                    raise ValueError("inconsistent dictionary, overlapping correction regions")
                entries[key] = Hit(idx, turn, count)
    return entries


def decode(word: int, max_errors: int = 2) -> Hit | None:
    """Decode a 4×4 sample. The rotation is measured clockwise from the master."""
    _integer(word, 65536, 'word')
    _integer(max_errors, 3, 'max_errors')
    result = _lookup().get(word)
    return result if result is not None and result.errors <= max_errors else None


def svg(marker_id: int) -> str:
    """Standalone vector marker with a black border and a white quiet zone."""
    word = encode(marker_id)
    holes = ''.join(f'<rect x="{2+i%4}" y="{2+i//4}" width="1" height="1"/>'
                    for i in range(16) if not ((word >> i) & 1))
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 8 8" '
            'width="56mm" height="56mm" shape-rendering="crispEdges">'
            f'<title>NR60 ID {marker_id}</title><rect width="8" height="8" fill="white"/>'
            '<rect x="1" y="1" width="6" height="6" fill="black"/>'
            f'<g fill="white">{holes}</g></svg>\n')


def opencv_dictionary():
    """OpenCV uses 1 for white. Convert directly from the proof's black-bit list."""
    import cv2
    import numpy as np
    bits = np.array([[1-((w >> i) & 1) for i in range(16)] for w in WORDS],
                    dtype=np.uint8).reshape((-1, 4, 4))
    encoded = np.concatenate([cv2.aruco.Dictionary_getByteListFromBits(m) for m in bits])
    return cv2.aruco.Dictionary(encoded, 4, 2)


def opencv_detector(max_errors: int = 1):
    """Configure the accepted radius explicitly. A smaller radius rejects more clutter."""
    import cv2
    _integer(max_errors, 3, 'max_errors')
    params = cv2.aruco.DetectorParameters()
    params.errorCorrectionRate = max_errors / 2
    return cv2.aruco.ArucoDetector(opencv_dictionary(), params)


def _positive_print(gray, quad, marker_id, radius):
    """Validate the physical border, surrounding margin and oriented payload."""
    import cv2
    import numpy as np
    # The six-cell marker occupies [1,7] in an eight-cell square.
    corners = np.asarray(quad, np.float32).reshape(4, 2)
    if not np.isfinite(corners).all() or not cv2.isContourConvex(corners):
        return False
    if np.min(np.linalg.norm(corners - np.roll(corners, 1, axis=0), axis=1)) < 24:
        return False
    target = np.float32([[8, 8], [56, 8], [56, 56], [8, 56]])
    transform = cv2.getPerspectiveTransform(target, corners)
    # Sample the central half of each cell. Never synthesize a missing margin.
    centers = np.arange(8, dtype=np.float32) * 8 + 4
    axis = (centers[:, None] + np.float32([-2, 0, 2])).ravel()
    points = np.stack(np.meshgrid(axis, axis), axis=-1)
    xy = cv2.perspectiveTransform(points, transform)
    h, w = gray.shape
    if not (np.isfinite(xy).all() and (xy >= 0).all()
            and (xy[..., 0] < w - 1).all() and (xy[..., 1] < h - 1).all()):
        return False
    samples = cv2.remap(gray, xy, None, cv2.INTER_LINEAR)
    cells = np.median(samples.reshape(8, 3, 8, 3), axis=(1, 3))

    def ring(m):
        return np.concatenate((m[0], m[-1], m[1:-1, 0], m[1:-1, -1]))

    light = ring(cells)
    dark = ring(cells[1:-1, 1:-1])
    if light.min() - dark.max() < 32:
        return False
    threshold = (np.median(light) + np.median(dark)) / 2
    if light.min() <= threshold or dark.max() >= threshold:
        return False
    word = sum(int(v < threshold) << i for i, v in enumerate(cells[2:6, 2:6].flat))
    hit = decode(word, radius)
    return hit is not None and hit.marker_id == marker_id and hit.clockwise_turns == 0


def detect(gray, max_errors: int = 1):
    """Return accepted corners, IDs and rejected quads for uint8 grayscale images.

    Requires a visible white margin and black border. Keep opencv_detector()
    for raw OpenCV behavior. This filter cannot detect mirrored video or a
    complemented payload printed inside an otherwise normal border.
    """
    import numpy as np
    if not isinstance(gray, np.ndarray) or gray.ndim != 2 or gray.dtype != np.uint8 or not gray.size:
        raise ValueError('expected a nonempty uint8 grayscale image')
    raw, ids, rejected = opencv_detector(max_errors).detectMarkers(gray)
    if ids is None:
        return (), None, tuple(rejected)
    kept, dropped = [], list(rejected)
    for i, quad in enumerate(raw):
        if _positive_print(gray, quad, int(ids[i, 0]), max_errors):
            kept.append(i)
        else:
            dropped.append(quad)
    return tuple(raw[i] for i in kept), ids[kept] if kept else None, tuple(dropped)
