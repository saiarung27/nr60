"""Draw the 60 markers of evidence/markers.txt (black = 1, bit 4r+c in row r, column c). Usage: python3 figure.py"""
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle

HERE = Path(__file__).resolve().parent
codes = (HERE.parent / "evidence/markers.txt").read_text().split()
assert len(codes) == 60
plt.rcParams.update({"font.family": "monospace", "font.size": 7, "pdf.fonttype": 42})
fig = plt.figure(figsize=(6.4, 4.05))
ax = fig.add_axes((0, 0, 1, 1)); ax.set_axis_off()
W, H = 6.4, 6.75                       # spacing in cells
for n, code in enumerate(codes):
    x, row0 = int(code, 16), n // 10
    X, Y = (n % 10) * W, -row0 * H
    for r in range(4):
        for c in range(4):
            if x >> (4 * r + c) & 1:
                ax.add_patch(Rectangle((X + c, Y - r - 1), 1, 1, facecolor="black", edgecolor="black", linewidth=0.2))
    ax.add_patch(Rectangle((X, Y - 4), 4, 4, fill=False, edgecolor="0.45", linewidth=0.5))
    ax.text(X + 2, Y - 4.35, code, ha="center", va="top")
ax.set_xlim(-0.3, 9 * W + 4.3); ax.set_ylim(-5 * H - 5.9, 0.3); ax.set_aspect("equal")
fig.savefig(HERE / "markers.pdf", metadata={"CreationDate": None})
fig.savefig("/tmp/markers.png", dpi=200)
