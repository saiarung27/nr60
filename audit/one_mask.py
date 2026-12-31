"""Optional slower search for a dictionary with exactly two translation masks."""
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess

def check(path):
    lines = path.read_text().splitlines()
    for line in lines:
        words = set(map(int, line.split()))
        if len(words) != 240:
            raise ValueError('wrong number of words')
        # Every translation maps the least word into this same set.
        base = min(words)
        size = sum(all((x ^ y ^ base) in words for x in words) for y in words)
        if size < 4:
            raise ValueError('candidate with fewer than four masks')
    return len(lines)


if __name__ == '__main__':
    with TemporaryDirectory() as tmp:
        exe = Path(tmp)/'one_mask'
        out = Path(tmp)/'output'
        subprocess.run(['c++', '-std=c++17', '-O3', Path(__file__).with_suffix('.cpp'),
                        '-o', exe], check=True)
        for mask in (65535, 63903, 53643):
            with out.open('w') as f:
                subprocess.run([exe], input=f'0 {mask}\n', text=True, stdout=f, check=True)
            print('mask, representatives checked:', mask, check(out), flush=True)
    print('NO OPTIMUM WITH EXACTLY TWO TRANSLATION MASKS')
