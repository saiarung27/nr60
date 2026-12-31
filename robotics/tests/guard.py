"""Exercise full-frame polarity and conservative rejection with OpenCV."""
import cv2
import numpy as np
import nr60

cv2.setNumThreads(1)


def check(frame, expected, case, radius):
    corners, ids, _ = nr60.detect(frame, radius)
    actual = [] if ids is None else ids.ravel().tolist()
    if actual != expected or len(corners) != len(expected):
        raise AssertionError((case, radius, expected, actual))


def main():
    family = nr60.opencv_dictionary()
    src = np.float32([[0, 0], [119, 0], [119, 119], [0, 119]])
    dst = np.float32([[17, 12], [134, 23], [126, 139], [13, 125]])
    warp = cv2.getPerspectiveTransform(src, dst)
    for idx in range(60):
        tile = np.pad(family.generateImageMarker(idx, 72), 24, constant_values=255)
        for turn in range(4):
            image = np.ascontiguousarray(np.rot90(tile, turn))
            tilted = cv2.warpPerspective(image, warp, (150, 150), borderValue=255)
            tilted = cv2.GaussianBlur(tilted, (5, 5), 1)
            for radius in range(3):
                for frame in (image, tilted):
                    check(frame, [idx], 'normal', radius)
                    check(255 - frame, [], 'inverted', radius)
            check(image[21:, :], [], 'cropped margin', 1)
            noisy = image.copy()
            noisy[36:48, 36:60] ^= 255
            check(noisy, [idx], 'two flips', 2)
            check(noisy, [], 'two flips', 1)
    print('Guard passed 1440 normal and 1440 inverted trials, 240 crops and 480 noisy trials.')


if __name__ == '__main__':
    main()
