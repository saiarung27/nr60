"""Run a step and report elapsed time and peak RSS (largest child on Linux)."""
import resource
import subprocess
import sys
import time

t = time.monotonic()
res = subprocess.run(sys.argv[1:])
usage = resource.getrusage(resource.RUSAGE_CHILDREN)
print(f"elapsed_s={time.monotonic()-t:.2f} maxrss={usage.ru_maxrss} status={res.returncode}",
      file=sys.stderr,flush=True)
sys.exit(res.returncode)
