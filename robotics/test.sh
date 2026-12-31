#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export PYTHONDONTWRITEBYTECODE=1
mkdir "$tmp/src"
cp -R pyproject.toml README.md nr60 "$tmp/src/"
python3 -m pip install --disable-pip-version-check --no-index --no-build-isolation \
    --no-deps --target "$tmp/pkg" "$tmp/src"
export PYTHONPATH="$tmp/pkg${PYTHONPATH:+:$PYTHONPATH}"
cmp nr60/markers.txt ../evidence/markers.txt
python3 export.py "$tmp/export"
for file in nr60.h nr60.yml NR60-A4.svg NR60-A4.pdf; do
    cmp "assets/$file" "$tmp/export/$file"
done
python3 tests/vision.py
python3 tests/guard.py
python3 tests/labels.py
python3 benchmark.py > "$tmp/results.csv"
diff -u benchmark.csv "$tmp/results.csv"
echo 'Synthetic image benchmark reproduced.'
args=(-lapriltag)
if [[ -n "${LIBDIR:-}" ]]; then args=(-L"$LIBDIR" -Wl,-rpath,"$LIBDIR" -lapriltag); fi
cc -std=gnu11 -O2 -Wall -Wextra -Werror -isystem "${HEADERS:-/usr/include/apriltag}" \
    tests/april.c "${args[@]}" -lm -pthread -o "$tmp/check"
"$tmp/check" < ../evidence/markers.txt
echo 'NR60 ROBOTICS PASS'
