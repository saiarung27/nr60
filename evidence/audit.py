#!/usr/bin/env python3
"""Run both verification paths, compare every ordered type, and reject mutations."""
from pathlib import Path
from tempfile import TemporaryDirectory
from math import comb
from shutil import copyfile
import subprocess
import sys
import os

import verify

root = Path(__file__).resolve().parent


def run(args, wd, expect_failure=False):
    p = subprocess.run(args, cwd=wd, capture_output=True, text=True, timeout=120)
    if (p.returncode != 0) != expect_failure:
        raise RuntimeError(f'Unexpected status {p.returncode}: {args}\n{p.stdout}\n{p.stderr}')
    if expect_failure:
        if p.returncode != 1 or not p.stderr.strip():
            raise RuntimeError(f'Failed for an unexpected reason: {p.returncode} {p.stderr}')
        return p.stderr.strip().splitlines()[-1]
    return p.stdout


def audit(wd):
    check = verify.require
    diag, off = verify.upper()
    verify.full_size_check()
    verify.local_check(verify.lower())
    code = wd/'crosscheck'
    print('Compiling the independent C++17 verifier.')
    args = [os.getenv('CXX', 'c++'), '-std=c++17', '-O2', '-Wall', '-Wextra',
            '-pedantic', '-Werror', str(root/'crosscheck.cpp'), '-o', str(code)]
    run(args, wd)
    for filename in ['weights.txt', 'markers.txt', 'verify.py']:
        copyfile(root/filename, wd/filename)
    raw = run([str(code), '--dump'], wd)
    scores = {}
    checked = 0
    for line in raw.splitlines():
        if not line.startswith('CASE '):
            print('C++', line)
            continue
        a, b, c, d, i, j, score, mult = map(int, line.split()[1:])
        key = a,b,c,d,i,j
        check(key not in scores, 'repeated tuple')
        scores[key] = score
        # For a canonical first word, choose the overlap in both s classes.
        # Bits in the mixed classes have no effect on either cross-distance.
        expected = comb(a+b, a)*comb(c+d, c)*comb(a, i)*comb(d, j)*(1 << (b+c))
        check(mult == expected, f'wrong multiplicity for {key}')
        checked += mult
    check(checked == 263700 and len(scores) == 429 and scores == off, 'scores disagree')
    check(raw.splitlines()[0] == "Six diagonals: " + ' '.join(map(str, diag)), 'diagonals disagree')
    print(f'All six diagonal scores, all {len(scores)} off-diagonal scores and their multiplicities agree.')
    checks = [
        ('duplicate marker', 'markers.txt', '01d3', '025e', 'dictionary does not equal', 'bad lower'),
        ('one-cell error', 'markers.txt', '01d3', '01d2', 'dictionary does not equal', 'bad lower'),
        ('odd size for U', 'weights.txt', '2 0 0 2 0 1 -1', '1 0 0 2 0 1 -1', 'invalid term', 'invalid term'),
        ('negative scale', 'weights.txt', '0 1309\n', '0 -1309\n', 'invalid term', 'invalid term'),
        ('altered scale', 'weights.txt', '0 1309\n', '0 90000\n', 'positive entry', 'invalid upper'),
        ('missing row', 'weights.txt', '4 4 0 0 1 0 0 0 0 2232\n', '', 'malformed', 'bad file')
    ]
    for label, name, before, after, err_py, err_cpp in checks:
        orig = (root/name).read_text()
        check(orig.count(before) == 1, f'bad test input {label}')
        (wd/name).write_text(orig.replace(before, after))
        py = run([sys.executable, '-I', '-O', str(wd/'verify.py')], wd, True)
        cpp = run([str(code)], wd, True)
        check(err_py in py and err_cpp in cpp, f'{label}: {py} / {cpp}')
        (wd/name).write_text(orig)
        print(f'Both rejected {label}.')
    print('AUDIT PASS')


if __name__ == '__main__':
    with TemporaryDirectory(prefix='nr60-') as temp:
        audit(Path(temp))
