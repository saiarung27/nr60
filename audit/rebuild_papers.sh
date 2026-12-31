#!/usr/bin/env bash
# Rebuild without modifying tracked files. The figure used by the article is tracked.
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export SOURCE_DATE_EPOCH=1798678800 FORCE_SOURCE_DATE=1 TZ=UTC
mkdir "$tmp/doc"
cp evidence/{markers.txt,weights.txt} "$tmp/"
cp paper/{nr60.tex,certificate.tex,markers.pdf} evidence/note/{proof.tex,graphics.py} "$tmp/doc/"
cd "$tmp/doc"
python3 -B graphics.py
for name in nr60 proof; do
    for i in 1 2; do
        pdflatex -no-shell-escape -halt-on-error -interaction=nonstopmode "$name.tex" >"$name.stdout" || {
            tail -25 "$name.stdout" >&2
            exit 1
        }
    done
    if grep -E 'Overfull|undefined references|Citation .* undefined' "$name.log"; then exit 1; fi
    ref="$root/paper/nr60.pdf"
    if [[ $name == proof ]]; then ref="$root/evidence/NR60-Optimality.pdf"; fi
    if cmp -s "$ref" "$name.pdf"; then echo "$name PDF byte-identical"; continue; fi
    if [[ ${STRICT_PDF:-0} == 1 ]]; then echo "$name PDF byte mismatch" >&2; exit 1; fi
    for file in "$ref" "$name.pdf"; do
        prefix=original
        if [[ $file == "$name.pdf" ]]; then prefix=rebuilt; fi
        pdftotext -layout "$file" "$prefix.txt"
        pdftoppm -r 144 -png "$file" "$prefix"
    done
    cmp original.txt rebuilt.txt
    for page in original-*.png; do cmp "$page" "rebuilt-${page#original-}"; done
    rm original-*.png rebuilt-*.png
    echo "$name PDF bytes differ. Extracted text and every rendered page match."
done
