"""Smoke-test labeled frame scoring on a real detector and synthetic fixtures."""
from pathlib import Path
import subprocess
import sys
import tempfile
import cv2
import numpy as np
import nr60

with tempfile.TemporaryDirectory() as name:
    root = Path(name)
    img = np.pad(nr60.opencv_dictionary().generateImageMarker(17, 72), 24, constant_values=255)
    if not cv2.imwrite(str(root / 'tag.png'), img):
        raise RuntimeError('cannot write fixture')
    manifest = root / 'labels.csv'
    manifest.write_text('image,id,x,y,tolerance\n'
                        'tag.png,17,60,60,5\n'
                        'tag.png,18,60,60,5\n'
                        'tag.png,17,20,20,5\n'
                        'tag.png,-,,,\n')
    cmd = [sys.executable, str(Path(__file__).resolve().parents[1] / 'camera_check.py'), str(manifest)]
    out = subprocess.check_output(cmd, text=True)
    import ast
    counts = ast.literal_eval(out.splitlines()[-1].removeprefix('Totals '))
    if counts != dict(targets=3, correct=1, wrong=1, missed=1, extra=1, negatives=1, false_hits=1):
        raise RuntimeError(out)
    manifest.write_text('image,id,x,y,tolerance\ntag.png,17,60,60,-5\n')
    rejected = subprocess.run(cmd, capture_output=True, text=True)
    if not rejected.returncode or 'invalid tolerance' not in rejected.stderr:
        raise RuntimeError('invalid label accepted or unexpected diagnostic')
    print('Labeled-frame controls passed.')
