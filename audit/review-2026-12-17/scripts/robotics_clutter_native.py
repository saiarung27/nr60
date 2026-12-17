import sys, subprocess, numpy as np, cv2
AT = sys.argv[1]
rng = np.random.default_rng(11); scenes = []
for _ in range(300):
    img = rng.integers(90, 170, (480, 640)).astype(np.uint8)
    for _ in range(rng.integers(40, 120)):
        x, y = rng.integers(0, 620), rng.integers(0, 460); w, h = rng.integers(4, 90), rng.integers(4, 90)
        img[y:y+h, x:x+w] = 0 if rng.random() < .5 else 255
    scenes.append(cv2.GaussianBlur(img, (3, 3), 0.8))
data = b''.join(b'640 480\n' + im.tobytes() for im in scenes)
for fam, extra in [('NR60', []), ('tag16h5', ['x'])]:
    for b in (0, 1, 2):
        p = subprocess.run([AT, str(b)] + extra, input=data, capture_output=True)
        print(f'native AprilTag 3.4.5 {fam} bits {b}: {sum(int(l.split()[0]) for l in p.stdout.decode().splitlines())} detections in 300 random-block scenes')
