"""Exhaustive reference and OpenCV decoding. Run with the installed NR60 package."""
from itertools import combinations
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess
import xml.etree.ElementTree as ET
import cv2
import numpy as np
import nr60

ROOT = Path(__file__).resolve().parents[1]
cv2.setNumThreads(1)


def require(condition, message):
    if not condition:
        raise AssertionError(message)


def check_polarity(family):
    """Measure a failure mode. Correct orientation of a negative print is not promised."""
    complementary = {}
    for idx in range(60):
        for turn in range(4):
            other = nr60.decode(nr60.encode(idx, turn) ^ 0xffff, 0)
            require(other is not None, 'complement outside the exact dictionary')
            complementary[idx, turn] = other[0]
    changed = sum(other != idx for (idx, _), other in complementary.items())
    require(changed == 224, 'unexpected count of complementary views with a different ID')

    detector = nr60.opencv_detector(0)
    counts = dict(wrong=0, same=0, missed=0, multiple=0)
    for idx in range(60):
        tile = np.pad(family.generateImageMarker(idx, 72), 24, constant_values=255)
        for turn in range(4):
            clean = np.ascontiguousarray(np.rot90(tile, -turn))
            ids = detector.detectMarkers(clean)[1]
            require(ids is not None and ids.ravel().tolist() == [idx], 'polarity control failed')
            ids = detector.detectMarkers(255 - clean)[1]
            if ids is None:
                counts['missed'] += 1
            elif ids.size != 1:
                counts['multiple'] += 1
            else:
                counts['same' if ids.item() == idx else 'wrong'] += 1
    print(f'Negative prints in OpenCV {cv2.__version__} at radius zero — {counts}')
    # A detector improvement may reject negatives. Never require unsafe behavior to pass.
    if counts != dict(wrong=224, same=16, missed=0, multiple=0):
        print('Polarity behavior differs from the documented OpenCV 4.11 experiment.')


def main():
    words = tuple(int(x,16) for x in (ROOT.parent/'evidence/markers.txt').read_text().split())
    require(words == nr60.WORDS and len(words) == 60, 'installed table differs')
    src = cv2.FileStorage(str(ROOT/'assets/nr60.yml'), cv2.FILE_STORAGE_READ)
    family = cv2.aruco.Dictionary()
    require(family.readDictionary(src.root()), 'cannot load YAML')
    src.release()
    require((family.markerSize, family.maxCorrectionBits) == (4,2) and
            np.array_equal(family.bytesList, nr60.opencv_dictionary().bytesList), 'bad OpenCV export')
    check_polarity(family)
    expected = {}
    for idx, w in enumerate(words):
        vector = ET.fromstring(nr60.svg(idx))
        holes = {(int(n.attrib['y'])-2, int(n.attrib['x'])-2)
                 for n in vector.findall('{*}g/{*}rect')}
        require(holes == {divmod(i,4) for i in range(16) if not ((w >> i) & 1)}, 'SVG polarity')
        pixels = family.generateImageMarker(idx, 6)
        require(not pixels[[0,-1],:].any() and not pixels[:,[0,-1]].any(), 'border')
        for cw in range(4):
            rotated = np.rot90(pixels[1:-1,1:-1], -cw)
            observed = sum((int(x)==0) << i for i,x in enumerate(rotated.flat))
            require(observed == nr60.encode(idx,cw), 'packing or rotation mismatch')
            for e in range(3):
                for pos in combinations(range(16),e):
                    noisy = observed ^ sum(1 << i for i in pos)
                    require(noisy not in expected, 'collision')
                    expected[noisy] = (idx,cw,e)
    require(len(expected)==32880, 'incorrect acceptance volume')
    for w in range(65536):
        result = expected.get(w)
        for radius in (0,1,2):
            target = result if result is not None and result[2] <= radius else None
            require(nr60.decode(w, radius)==target, f'decoder mismatch {w} {radius}')
        grid = 1-np.unpackbits(np.array([w & 255,w>>8],np.uint8),bitorder='little').reshape(4,4)
        ok, idx, ccw = family.identify(grid,1.0)
        require((ok and result is not None and (idx,(-ccw)%4)==result[:2]) or
                (not ok and result is None), f'OpenCV mismatch {w}')
    print('65536 payloads, Python radii 0/1/2 and OpenCV radius 2 agree on ID, rotation or rejection.')
    for f, args in [(nr60.decode,(-1,)),(nr60.decode,(65536,)),(nr60.decode,(0,3)),
                    (nr60.encode,(-1,)),(nr60.encode,(60,)),(nr60.encode,(0,4)),(nr60.rotate,(True,))]:
        try:
            f(*args)
        except ValueError:
            continue
        raise AssertionError(f'accepted {f} {args}')
    with TemporaryDirectory() as tmp:
        path = str(Path(tmp)/'sheet')
        subprocess.run(['pdftoppm','-singlefile','-r','254','-gray',str(ROOT/'assets/NR60-A4.pdf'),path],
                       check=True)
        image = cv2.imread(path+'.pgm', 0)
        svg_render = str(Path(tmp)/'sheet.png')
        subprocess.run(['inkscape', str(ROOT/'assets/NR60-A4.svg'), '--export-dpi=254',
                        '--export-filename='+svg_render], check=True)
        for image in (image, cv2.imread(svg_render,0)):
            detector = nr60.opencv_detector(0)
            corners, ids, _ = detector.detectMarkers(image)
            require(ids is not None and sorted(ids.flatten())==list(range(60)), 'wrong printed IDs')
            for quad, idx in zip(corners,ids.flatten()):
                x,y = quad[0].mean(axis=0)
                require(abs(x-10*(25+32*(idx%6)))<=2 and abs(y-10*(25+27*(idx//6)))<=2,
                        'sheet label disagrees with payload')
    print('Reference API errors, 60 standalone SVGs and all 60 rasterized PDF and SVG positions passed.')


if __name__ == '__main__':
    main()
