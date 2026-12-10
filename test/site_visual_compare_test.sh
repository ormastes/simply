#!/bin/sh
# Portable receipt/byte checks. This is not a browser execution test.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
baseline="$root/test/site_visual_baseline_2026-12-08_full"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/a" "$tmp/b"
for dir in a b; do
  awk '/^    / {if(once++)next} {print}' "$baseline/site-visual-receipt.sdn" > "$tmp/$dir/site-visual-receipt.sdn"
  cp "$baseline/index.html-1280-900-light.png" "$tmp/$dir/"
done
compare="$root/scripts/compare_site_visual.sh"
sh "$compare" "$tmp/a" "$tmp/b" >/dev/null
# The manifest must bind the actual bytes.
printf 'changed' >> "$tmp/b/index.html-1280-900-light.png"
set +e; sh "$compare" "$tmp/a" "$tmp/b" >/dev/null 2>&1; rc=$?; set -e
test "$rc" -eq 2
cp "$tmp/a/index.html-1280-900-light.png" "$tmp/b/"
# A changed renderer environment requires review, even when bytes agree.
sed -i 's/^browser: .*/browser: "different renderer"/' "$tmp/b/site-visual-receipt.sdn"
set +e; sh "$compare" "$tmp/a" "$tmp/b" >/dev/null 2>&1; rc=$?; set -e
test "$rc" -eq 1
cp "$tmp/a/site-visual-receipt.sdn" "$tmp/b/"
grep '^    ' "$tmp/a/site-visual-receipt.sdn" >> "$tmp/b/site-visual-receipt.sdn"
set +e; sh "$compare" "$tmp/a" "$tmp/b" >/dev/null 2>&1; rc=$?; set -e
test "$rc" -eq 2
echo 'PASS: visual receipt comparator rejects changed bytes, duplicate rows, and mismatched environment'
