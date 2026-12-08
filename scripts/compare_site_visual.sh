#!/bin/sh
# Compare actual captures only when browser, font, stylesheet, HTML and
# viewport inputs match. A change requires review; it is never auto-approved.
set -eu
[ "$#" -eq 2 ] || { echo "usage: $0 BASELINE_DIRECTORY OBSERVED_DIRECTORY" >&2; exit 2; }
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
validate() {
  dir=$1; prefix=$2; receipt="$dir/site-visual-receipt.sdn"
  test -f "$receipt" || return 1
  test "$(grep -c '^schema: "simply.site-visual-capture/v1"$' "$receipt")" -eq 1 || return 1
  grep -E '^(browser|stylesheet_sha256|system_ui_font_sha256): ' "$receipt" | sort > "$prefix.environment"
  test "$(wc -l < "$prefix.environment")" -eq 3 || return 1
  test "$(grep -c '^browser: ' "$prefix.environment")" -eq 1 || return 1
  grep -Eq '^stylesheet_sha256: "[0-9a-f]{64}"$' "$prefix.environment" || return 1
  grep -Eq '^system_ui_font_sha256: "[0-9a-f]{64}"$' "$prefix.environment" || return 1
  awk -F'"' '
    /^    / {
      if(NF!=11 || $2 !~ /^(index[.]html|projects[.]html|tools[.]html|projects\/[A-Za-z0-9_.-]+\/index[.]html|tools\/[a-z0-9-]+\/index[.]html)$/ ||
         $4 !~ /^(light|dark)$/ || $6 !~ /^[0-9a-f]+$/ || length($6)!=64 ||
         $8 !~ /^[0-9a-f]+$/ || length($8)!=64 ||
         $10 !~ /^[A-Za-z0-9_.-]+[.]png$/ || files[$10]++) {bad=1;next}
      split($5,n,","); gsub(/[[:space:]]/,"",n[2]);gsub(/[[:space:]]/,"",n[3])
      if(n[2] !~ /^[0-9]+$/ || n[3] !~ /^[0-9]+$/ || n[2]+0<1 || n[3]+0<1 || n[2]+0>16384 || n[3]+0>16384) {bad=1;next}
      key=$2 "|" $4 "|" n[2] "|" n[3]
      if(keys[key]++) {bad=1;next}
      print key "|" $6 "|" $8 "|" $10
      count++
    }
    END {if(bad || !count) exit 1}
  ' "$receipt" > "$prefix.unsorted" || return 1
  sort "$prefix.unsorted" > "$prefix.rows"
  if ! awk -F'|' 'NF!=7 {bad=1} END {if(bad || !NR)exit 1}' "$prefix.rows"; then return 1; fi
  test "$(grep -c '^    ' "$receipt")" -eq "$(wc -l < "$prefix.rows")" || return 1
  while IFS='|' read -r route theme width height htmlhash imagehash name; do
    image="$dir/$name"
    test -f "$image" && test ! -L "$image" || return 1
    test "$(sha256sum "$image" | cut -d' ' -f1)" = "$imagehash" || return 1
    test "$(od -An -tx1 -N8 "$image" | tr -d ' \n')" = 89504e470d0a1a0a || return 1
    set -- $(od -An -tu1 -j16 -N8 "$image")
    test "$#" -eq 8 || return 1
    test "$(( $1*16777216 + $2*65536 + $3*256 + $4 ))" -eq "$width" || return 1
    test "$(( $5*16777216 + $6*65536 + $7*256 + $8 ))" -eq "$height" || return 1
  done < "$prefix.rows"
}
validate "$1" "$tmp/baseline" || { echo 'FAIL: invalid baseline receipt or image bytes' >&2; exit 2; }
validate "$2" "$tmp/observed" || { echo 'FAIL: invalid observed receipt or image bytes' >&2; exit 2; }
if ! cmp -s "$tmp/baseline.environment" "$tmp/observed.environment"; then
  echo 'REVIEW REQUIRED: browser/font/stylesheet identity changed' >&2; exit 1
fi
if ! cmp -s "$tmp/baseline.rows" "$tmp/observed.rows"; then
  echo 'REVIEW REQUIRED: route, viewport, HTML or image identity differs' >&2
  diff -u "$tmp/baseline.rows" "$tmp/observed.rows" | head -12 >&2 || true
  exit 1
fi
printf 'PASS: %s equivalent site captures match exact baseline bytes\n' "$(wc -l < "$tmp/baseline.rows" | tr -d ' ')"
