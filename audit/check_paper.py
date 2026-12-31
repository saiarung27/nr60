"""Check the final typeset tables and version with Poppler installed."""
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / 'evidence'


def require(test, message):
    if not test:
        raise SystemExit(message)


def main():
    text = subprocess.check_output(
        ['pdftotext', '-layout', DATA / 'NR60-Optimality.pdf', '-']).decode()
    pages = [s for s in text.split('\f') if s.strip()]
    require(len(pages) == 7, 'unexpected page count')
    for page, body in enumerate(pages, 1):
        require(re.search(rf'\b{page}\s*/\s*7\s*$', body), 'pagination mismatch')
    grids = pages[1].split('All 60 representatives')[-1].split('Distance checks')[0]
    expected = (DATA / 'markers.txt').read_text().upper().split()
    require(len(expected) == 60 and grids.split() == expected, 'printed witness mismatch')

    rows = {}
    for line in pages[5].replace('−', '-').splitlines():
        if not re.fullmatch(r'[-\d\s]+', line) or not line.strip():
            continue
        values = [int(v) for v in line.split()]
        require(len(values) in (11, 22), 'malformed printed row')
        for start in range(0, len(values), 11):
            number = values[start]
            require(number not in rows, 'duplicate printed row')
            rows[number] = values[start + 1:start + 11]
    weights = (DATA / 'weights.txt').read_text().splitlines()
    wanted = {i: list(map(int, line.split())) for i, line in enumerate(weights, 1)}
    require(len(wanted) == 47 and rows == wanted, 'printed certificate mismatch')

    pin = (ROOT / 'lean-toolchain').read_text().strip().split(':v')[-1]
    source = (DATA / 'note/proof.tex').read_text()
    for key, body in [('source', source), ('paper', text)]:
        versions = set(re.findall(r'Lean\s+([\d.]+(?:-rc\d+)?)\b', body))
        require(versions == {pin}, key + ' toolchain mismatch')
        require(body.count('AI' + '-assisted') == 0, key + ' disclosure count')
    article = ROOT / 'paper/nr60.pdf'
    props = subprocess.check_output(['pdfinfo', article]).decode()
    require('Sai Arun Gunuganti' in props and 'At most 60 square 4x4 markers' in props,
            'article properties')
    article_text = subprocess.check_output(['pdftotext', article, '-']).decode()
    for key in ["10.1016/j.patcog.2015.09.023", "10.3390/s22218548"]:
        require(key in "".join(article_text.split()), "missing article DOI " + key)
    mirror = (ROOT / "audit/mirror22.txt").read_text().split()
    require(" ".join(f"{int(x,16):04x}" for x in mirror) in " ".join(article_text.split()),
            "mirror witness mismatch")
    for body in [article.with_suffix('.tex').read_text(), article_text]:
        require(body.count('AI' + '-assisted') == 1, 'article disclosure count')
    print(f'Checked 60 printed markers, 47 rows, 7 pages and Lean {pin}.')
    print('NR60 MANUSCRIPT PASS')


if __name__ == '__main__':
    main()
