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
for file in nr60.h nr60.yml NR60-A4.svg; do
    cmp "assets/$file" "$tmp/export/$file"
done
# PDF producer metadata and compression can differ across ReportLab builds.
# Check every page at a common print resolution, including its physical size.
for source in assets "$tmp/export"; do
    pdf="$source/NR60-A4.pdf"
    LC_ALL=C pdfinfo "$pdf" | awk '/^Pages:/ {n=$2} /^Page size:/ {w=$3; h=$5}
      END {exit !(n==1 && w>595 && w<596 && h>841 && h<842)}'
    pdftoppm -r 254 -singlefile "$pdf" "$tmp/${source##*/}"
done
cmp "$tmp/assets.ppm" "$tmp/export.ppm"
python3 tests/vision.py
python3 tests/guard.py
python3 tests/labels.py
python3 benchmark.py > "$tmp/results.csv"
diff -u benchmark.csv "$tmp/results.csv"
echo 'Synthetic image benchmark reproduced.'
args=(-lapriltag)
if [[ -n "${LIBDIR:-}" ]]; then args=(-L"$LIBDIR" -Wl,-rpath,"$LIBDIR" -lapriltag); fi
compile_check() {
    cc -std=gnu11 -O2 -Wall -Wextra -Werror -isystem "${HEADERS:-/usr/include/apriltag}" \
            tests/april.c "${args[@]}" "$@" -lm -pthread -o "$tmp/check"
}
# Some distributions split image_u8 helpers into libapriltag-utils.
if ! compile_check 2>"$tmp/first-link.log"; then
    compile_check -lapriltag-utils || { cat "$tmp/first-link.log" >&2; exit 1; }
    echo 'Linked with separate AprilTag utilities.'
fi
"$tmp/check" < ../evidence/markers.txt
echo 'NR60 ROBOTICS PASS'
