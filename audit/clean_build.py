"""Build Lean from sources in an empty directory and test the audit itself."""
import os
import resource
import shutil
import subprocess
import time
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
LEAN = ['lake', 'env', 'lean', '-DwarningAsError=true']
ENV = dict(os.environ)
for key in ('LEAN_PATH', 'LEAN_SRC_PATH', 'LEAN_SYSROOT'):
    ENV.pop(key, None)
ENV.setdefault('LEAN_NUM_THREADS', '2')


def run(wd, args, *, expected=None, reject=None):
    print('$', ' '.join(args), flush=True)
    start = time.monotonic()
    result = subprocess.run(args, cwd=wd, env=ENV, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True)
    out = result.stdout
    print(out, end='', flush=True)
    peak = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss
    print(f'elapsed_s={time.monotonic()-start:.2f} cumulative_maxrss={peak} '
          f'status={result.returncode}', flush=True)
    if 'PANIC' in out or 'uncaught exception' in out:
        raise SystemExit('internal Lean failure')
    if reject is not None:
        if result.returncode != 1 or reject not in out or out.count('error:') != 1:
            raise SystemExit('negative control did not fail for the expected reason')
    elif result.returncode or 'warning:' in out or 'error:' in out:
        raise SystemExit('command failed or generated diagnostics')
    if expected is not None and out != expected:
        raise SystemExit('transcript mismatch')
    return out


def negative_controls(wd):
    # Require the actual compiler to *reject* invalid propositions, not just
    # return nonzero for any reason. The original .lean files are never edited.
    claims = {
        'BitFlip': 'separated ((views [fromHex 0x01d2, fromHex 0x025e]).map '
                   '(fun x => pack x cells)) = true',
        'MissingRow': '5760000 + total (rows.take 7 ++ rows.drop 8) '
                      '(fun r => r.eval ⟨1,1,2,2,0,2⟩) ≤ (0 : Int)',
    }
    for label, claim in claims.items():
        path = wd / f'{label}.lean'
        path.write_text(f'import NR60\nopen NR60\nexample : {claim} := by decide +kernel\n')
        out = run(wd, LEAN + [path.name], reject="tactic 'decide' proved that the proposition")
        if not out.strip().endswith('is false'):
            raise SystemExit('missing falsity diagnostic')
        print(f'EXPECTED REJECTION {label}')
    src = (wd / 'NR60.lean').read_text()
    if src.count('upper_given verified D h') != 1:
        raise SystemExit('missing upper-bound proof')
    (wd / 'Hole.lean').write_text(src.replace('upper_given verified D h', 'by sorry'))
    run(wd, LEAN + ['Hole.lean'], reject="declaration uses 'sorry'")
    print('EXPECTED REJECTION Hole')


def main():
    with TemporaryDirectory(prefix='nr60-clean-') as name:
        wd = Path(name)
        for filename in ['NR60.lean', 'lakefile.toml', 'lake-manifest.json', 'lean-toolchain']:
            shutil.copyfile(ROOT / filename, wd / filename)
        for folder in ['NR60', 'audit']:
            (wd / folder).mkdir()
            for path in sorted((ROOT / folder).glob('*.lean')):
                shutil.copyfile(path, wd / folder / path.name)
        if (wd / '.lake').exists():
            raise SystemExit('unexpected prior cache')
        if 'version 4.19.0,' not in run(wd, ['lean', '--version']):
            raise SystemExit('wrong Lean toolchain')
        run(wd, ['lake', 'build'])
        run(wd, LEAN + ['audit/Axioms.lean'], expected=(ROOT / 'audit/axioms.txt').read_text())
        replay = run(wd, LEAN + ['--run', 'audit/Replay.lean'])
        if 'kernel replay passed for NR60.optimal\n' not in replay:
            raise SystemExit('missing replay result')
        run(wd, LEAN + ['audit/Mutation.lean'])
        negative_controls(wd)
        print('FRESH BUILD AND REPLAY PASS')


if __name__ == '__main__':
    main()
