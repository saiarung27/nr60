#!/usr/bin/env bash
# Run on Linux with Lean 4.38.0-rc2, Python 3.10+, a C++17 compiler and GNU coreutils.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export PYTHONDONTWRITEBYTECODE=1
sha256sum --strict --check SHA256SUMS
(cd evidence && sha256sum --strict --check SHA256SUMS)
python3 -B audit/check_sources.py
python3 -B evidence/verify.py
python3 -B audit/extensions.py
python3 -B audit/direct.py
python3 -B audit/cosets.py
python3 -B audit/mirror22.py
"${CXX:-c++}" -O3 -std=c++17 -Wall -Wextra -Werror audit/mirror_full.cpp -o "$tmp/mirror"
"$tmp/mirror"
python3 -B paper/check_paper.py
python3 -B evidence/audit.py | tee "$tmp/independent.txt"
diff -u evidence/audit.expected.txt "$tmp/independent.txt"
python3 -B audit/clean_build.py | tee "$tmp/lean.log"
# Freeze the semantic results but allow timing, build order and platform to vary.
sed -n -e '/^compiler-only declarations excluded:/,/^project declarations collected:/p' \
       -e '/^EXPECTED REJECTION /p' -e '/^FRESH BUILD AND REPLAY PASS$/p' \
       "$tmp/lean.log" > "$tmp/replay.txt"
diff -u audit/verified.txt "$tmp/replay.txt"
echo 'NR60 FULL AUDIT PASS'
