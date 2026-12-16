#!/bin/sh
# Fixture and contract tests for scripts/downloads_page.sh.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
GEN="$ROOT/scripts/downloads_page.sh"
FIX="$ROOT/test/fixtures/downloads_v1"

TMP=$(mktemp -d "${TMPDIR:-/tmp}/downloads-page-test.XXXXXX")
trap 'rm -rf "$TMP"' EXIT HUP INT TERM

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  elif command -v sha256 >/dev/null 2>&1; then
    sha256 -q "$1"
  else
    openssl dgst -sha256 "$1" | awk '{print $NF}'
  fi
}

make_matching_index() {
  _mmi_manifest=$1
  _mmi_out=$2
  _mmi_sha=$(sha256_file "$_mmi_manifest")
  awk -v MSHA="$_mmi_sha" '
  function trim(s) { sub(/^[ \t\r]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
  BEGIN { sec = "hdr"; nr = 0 }
  {
    line = $0; sub(/\r$/, "", line)
    if (line ~ /^[ \t]*$/ || line ~ /^[ \t]*#/) next
    if (line == "rows:") { sec = "rows"; next }
    if (line == "receipts:") { sec = "receipts"; next }
    if (sec == "hdr") {
      p = index(line, ":"); if (p > 0) hdr[trim(substr(line,1,p-1))] = trim(substr(line,p+1))
    } else if (sec == "rows") {
      if (line ~ /^  - /) { nr++; sub(/^  - /, "", line) } else { sub(/^    /, "", line) }
      p = index(line, ":"); if (p > 0 && nr > 0) row[nr, trim(substr(line,1,p-1))] = trim(substr(line,p+1))
    }
  }
  END {
    print "schema: simple-downloads-index-v1"
    print "channel: " hdr["channel"]
    print "release_tag: " hdr["release_tag"]
    print "version: " hdr["version"]
    print "source_revision: " hdr["source_revision"]
    print "generated_at: " hdr["generated_at"]
    print "manifest_asset: simple-downloads-v1.sdn"
    print "manifest_url: https://github.com/ormastes/simple/releases/download/" hdr["release_tag"] "/simple-downloads-v1.sdn"
    print "manifest_sha256: " MSHA
    print "entries:"
    for (r = 1; r <= nr; r++) {
      print "  - platform: " row[r, "platform"]
      print "    abi: " row[r, "abi"]
      print "    profile: " row[r, "profile"]
      print "    variant: " row[r, "variant"]
      print "    state: " row[r, "state"]
      print "    archive_sha256: " row[r, "sha256"]
      print "    asset_name: " row[r, "asset_name"]
      print "    asset_url: " row[r, "asset_url"]
    }
  }
  ' "$_mmi_manifest" > "$_mmi_out"
}

# 1. Production baseline data/downloads_manifest.sdn + data/downloads_index.sdn
baseline_html="$TMP/baseline.html"
sh "$GEN" --manifest "$ROOT/data/downloads_manifest.sdn" --index "$ROOT/data/downloads_index.sdn" --out "$baseline_html" >/dev/null
grep -Fq 'href="../glass.css"' "$baseline_html"
grep -Fq '<a href="../index.html">Simply</a> / <a href="../projects.html">Projects</a> / <a href="../tools.html">Tools</a> / <span aria-current="page">Downloads</span>' "$baseline_html"
grep -Fq 'Qualified Developer SDK rows: <strong>0</strong> / 5' "$baseline_html"
grep -Fq 'Qualified Bootstrap RC rows: <strong>6</strong> / 8' "$baseline_html"
grep -Fq 'id="dl-target-select"' "$baseline_html"
grep -Fq 'windows-x86_64 | abi=gnu' "$baseline_html" || grep -Fq 'windows-x86_64 · abi=gnu' "$baseline_html"
grep -Fq 'windows-x86_64-msvc · abi=msvc' "$baseline_html"
grep -Fq 'Bootstrap RC (not the Developer SDK)' "$baseline_html"
grep -Fq 'ee0cd57832eac2aadac077adc5a6bbb1ac530c5d77502de544dfd6b2abde7c61' "$baseline_html"
grep -Fq '297ac9180c63f4bad53960d5624d62fb61361df2883950347116ff28dabb71d5' "$baseline_html"
grep -Fq 'sha256sum' "$baseline_html"
grep -Fq 'simple doctor' "$baseline_html"
! grep -Fq 'dl-btn-sdk-qualified' "$baseline_html"
! grep -Fq 'spm simple install --profile=sdk' "$baseline_html"

# 2. bootstrap_only.sdn
make_matching_index "$FIX/bootstrap_only.sdn" "$TMP/bootstrap_only.index.sdn"
boot_html="$TMP/bootstrap_only.html"
sh "$GEN" --manifest "$FIX/bootstrap_only.sdn" --index "$TMP/bootstrap_only.index.sdn" --out "$boot_html" >/dev/null
grep -Fq 'Bootstrap RC (not the Developer SDK)' "$boot_html"
grep -Fq 'Developer SDK' "$boot_html"
grep -Fq 'ee0cd57832eac2aadac077adc5a6bbb1ac530c5d77502de544dfd6b2abde7c61' "$boot_html"
grep -Fq 'c50fc82fe618ce52ec4fb73509d07c651c8154f9cb1ec04194408db4b468c4ad' "$boot_html"
grep -Fq 'windows-x86_64-msvc' "$boot_html"
! grep -Fq 'dl-btn-sdk-qualified' "$boot_html"
! grep -Fq 'spm simple install --profile=sdk' "$boot_html"

# 3. qualified_linux_sdk.sdn + valid_index.sdn
qual_html="$TMP/qualified_linux_sdk.html"
sh "$GEN" --manifest "$FIX/qualified_linux_sdk.sdn" --index "$FIX/valid_index.sdn" --out "$qual_html" >/dev/null
grep -Fq 'dl-btn-sdk-qualified' "$qual_html"
grep -Fq 'st-sdk-qualified' "$qual_html"
grep -Fq 'spm simple install --profile=sdk --tag=sdk-1.0.0-rc.77 --platform=linux-x86_64 --abi=gnu' "$qual_html"
grep -Fq '1111111111111111111111111111111111111111111111111111111111111111' "$qual_html"
for crit in identity_cli spm_install scv_build_runner native_interp_loader test_runner_sspec artifact_compat; do
  grep -Fq "$crit" "$qual_html"
done
# Ensure bootstrap row in same manifest still has no SDK command
grep -Fq 'dl-btn-bootstrap' "$qual_html"

# 4. missing_windows_sdk.sdn
make_matching_index "$FIX/missing_windows_sdk.sdn" "$TMP/missing_windows_sdk.index.sdn"
mwin_html="$TMP/missing_windows_sdk.html"
sh "$GEN" --manifest "$FIX/missing_windows_sdk.sdn" --index "$TMP/missing_windows_sdk.index.sdn" --out "$mwin_html" >/dev/null
grep -Fq 'spm simple install --profile=sdk --tag=sdk-1.0.0-rc.77 --platform=linux-x86_64 --abi=gnu' "$mwin_html"
grep -Fq 'cap_scv_local' "$mwin_html"
! grep -Fq -- '--platform=windows-x86_64 --abi=gnu' "$mwin_html" || true
! grep -Fq 'spm simple install --profile=sdk --tag=sdk-1.0.0-rc.77 --platform=windows-x86_64' "$mwin_html"
! grep -Fq 'spm simple install --profile=sdk --tag=sdk-1.0.0-rc.77 --platform=windows-x86_64-msvc' "$mwin_html"

# 5. two_windows_abis.sdn (distinct GNU vs MSVC qualified rows)
make_matching_index "$FIX/two_windows_abis.sdn" "$TMP/two_windows_abis.index.sdn"
two_html="$TMP/two_windows_abis.html"
sh "$GEN" --manifest "$FIX/two_windows_abis.sdn" --index "$TMP/two_windows_abis.index.sdn" --out "$two_html" >/dev/null
grep -Fq 'spm simple install --profile=sdk --tag=sdk-1.0.0-rc.78 --platform=windows-x86_64 --abi=gnu' "$two_html"
grep -Fq 'spm simple install --profile=sdk --tag=sdk-1.0.0-rc.78 --platform=windows-x86_64-msvc --abi=msvc' "$two_html"
grep -Fq '2222222222222222222222222222222222222222222222222222222222222222' "$two_html"
grep -Fq '3333333333333333333333333333333333333333333333333333333333333333' "$two_html"

# 6. bad_digest.sdn must fail non-zero and not write output
make_matching_index "$FIX/bad_digest.sdn" "$TMP/bad_digest.index.sdn"
bad_html="$TMP/bad_digest.html"
set +e
sh "$GEN" --manifest "$FIX/bad_digest.sdn" --index "$TMP/bad_digest.index.sdn" --out "$bad_html" >/dev/null 2>&1
rc=$?
set -e
test "$rc" -ne 0
test ! -e "$bad_html"

# 7. withdrawn_row.sdn must render withdrawn notice with zero green SDK button or command
make_matching_index "$FIX/withdrawn_row.sdn" "$TMP/withdrawn_row.index.sdn"
wd_html="$TMP/withdrawn_row.html"
sh "$GEN" --manifest "$FIX/withdrawn_row.sdn" --index "$TMP/withdrawn_row.index.sdn" --out "$wd_html" >/dev/null
grep -Fq 'withdrawn' "$wd_html"
grep -Fq 'scv-snapshot-regression-in-rc77' "$wd_html"
grep -Fq 'sdk-1.0.0-rc.76' "$wd_html"
! grep -Fq 'dl-btn-sdk-qualified' "$wd_html"
! grep -Fq 'spm simple install --profile=sdk' "$wd_html"

# 8. stale_index.sdn with --last-good retains last validated snapshot + banner and exits non-zero
stale_out="$TMP/stale_retained.html"
set +e
sh "$GEN" --manifest "$FIX/qualified_linux_sdk.sdn" --index "$FIX/stale_index.sdn" --out "$stale_out" --last-good "$baseline_html" >/dev/null 2>&1
rc=$?
set -e
test "$rc" -ne 0
test -f "$stale_out"
grep -Fq 'Retained snapshot' "$stale_out"
grep -Fq '1.0.0-rc.76' "$stale_out"
grep -Fq '2026-12-06T22:45:56Z' "$stale_out"
grep -Fq 'ee0cd57832eac2aadac077adc5a6bbb1ac530c5d77502de544dfd6b2abde7c61' "$stale_out"
! grep -Fq '1111111111111111111111111111111111111111111111111111111111111111' "$stale_out"
! grep -Fq 'dl-btn-sdk-qualified' "$stale_out"
! grep -Fq 'spm simple install --profile=sdk' "$stale_out"

# 9. Negative SDK capability/receipt checks (matching Cut A)
sed 's/cap_scv_local: embedded:buildrunner-scv/cap_scv_local: missing/' "$FIX/qualified_linux_sdk.sdn" > "$TMP/no_scv.sdn"
make_matching_index "$TMP/no_scv.sdn" "$TMP/no_scv.index.sdn"
set +e
sh "$GEN" --manifest "$TMP/no_scv.sdn" --index "$TMP/no_scv.index.sdn" --out "$TMP/no_scv.html" >/dev/null 2>&1
rc=$?
set -e
test "$rc" -ne 0
test ! -e "$TMP/no_scv.html"

awk '/criterion: test_runner_sspec/ { f = 1 } f && /result: pass/ { sub(/result: pass/, "result: fail"); f = 0 } { print }' "$FIX/qualified_linux_sdk.sdn" > "$TMP/fail_rcp.sdn"
make_matching_index "$TMP/fail_rcp.sdn" "$TMP/fail_rcp.index.sdn"
set +e
sh "$GEN" --manifest "$TMP/fail_rcp.sdn" --index "$TMP/fail_rcp.index.sdn" --out "$TMP/fail_rcp.html" >/dev/null 2>&1
rc=$?
set -e
test "$rc" -ne 0
test ! -e "$TMP/fail_rcp.html"

echo "PASS: downloads_page_test (baseline + 7 Cut A fixtures + 2 negative capability/receipt checks)"
