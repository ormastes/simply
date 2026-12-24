#!/bin/sh
# Verifies split-ecosystem package catalog rendering and fail-closed validation.
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
split_file="$root/data/split_packages.sdn"
doc_file="$root/doc/plan/split_ecosystem_downloads.md"

expected_projects="simple-restaurant simple-payment simple.nvim simple-erp simple-browser simple-caret-suite simple-ide simple-os simple-media-editor"

count=$(grep -cv '^#' "$split_file")
[ "$count" -eq 9 ]

for id in $expected_projects; do
  url="https://github.com/ormastes/$id"
  cmd="spm install $id"
  pkg="@ormastes/$id"
  detail="$root/docs/projects/$id/index.html"

  grep -Fq "$id|$url|$cmd|available|" "$split_file"
  grep -Fq "$url" "$root/docs/projects.html"
  grep -Fq "$cmd" "$root/docs/projects.html"
  grep -Fq "$pkg" "$root/docs/projects.html"

  test -f "$detail"
  grep -Fq "$url" "$detail"
  grep -Fq "$cmd" "$detail"
  grep -Fq "$pkg" "$detail"
  grep -Fq "pending admission" "$detail"
  grep -Fq "No release-qualified SPM installation command is recorded for this page." "$detail"

  grep -Fq "$url" "$root/docs/downloads/index.html"
  grep -Fq "$cmd" "$root/docs/downloads/index.html"
  grep -Fq "$pkg" "$root/docs/downloads/index.html"

  grep -Fq "$url" "$doc_file"
  grep -Fq "$cmd" "$doc_file"
  grep -Fq "$pkg" "$doc_file"
done

# Verify each split package renders either an available release link or pending status
for id in $expected_projects; do
  detail="$root/docs/projects/$id/index.html"
  if grep -Fq "$id|https://github.com/ormastes/$id|spm install $id|available|available|" "$split_file"; then
    grep -Fq "Release available" "$root/docs/downloads/index.html"
    grep -Fq "/releases/tag/" "$detail"
  fi
done

# Negative test: downloads_page.sh rejects invalid split_packages.sdn and preserves last-good
tmp=$(mktemp -d "${TMPDIR:-/tmp}/split-pkg-test.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
printf 'bad-row|https://github.com/other/repo|spm install bad|available|pending_tag|none|@other/bad|pending_admission\n' > "$tmp/bad_split.sdn"
set +e
sh "$root/scripts/downloads_page.sh" \
  --manifest "$root/data/downloads_manifest.sdn" \
  --index "$root/data/downloads_index.sdn" \
  --split-packages "$tmp/bad_split.sdn" \
  --out "$tmp/out.html" >/dev/null 2>&1
rc=$?
set -e
test "$rc" -ne 0
test ! -e "$tmp/out.html"

echo "PASS: split_packages_catalog_test verified all 9 split repos across catalog, docs, projects, and downloads"
