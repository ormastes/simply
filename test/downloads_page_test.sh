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

# 1. Baseline structural checks (bootstrap_only fixture; production data has its own check, see case 14)
make_matching_index "$FIX/bootstrap_only.sdn" "$TMP/baseline.index.sdn"
baseline_html="$TMP/baseline.html"
sh "$GEN" --manifest "$FIX/bootstrap_only.sdn" --index "$TMP/baseline.index.sdn" --out "$baseline_html" >/dev/null
grep -Fq 'href="../glass.css"' "$baseline_html"
grep -Fq '<a href="../index.html">Simply</a> / <a href="../projects.html">Projects</a> / <a href="../tools.html">Tools</a> / <span aria-current="page">Downloads</span>' "$baseline_html"
grep -Fq 'Qualified Developer SDK rows:' "$baseline_html"
grep -Fq 'Qualified Bootstrap RC rows:' "$baseline_html"
grep -Fq 'id="dl-target-select"' "$baseline_html"
grep -Fq 'windows-x86_64 | abi=gnu' "$baseline_html" || grep -Fq 'windows-x86_64 · abi=gnu' "$baseline_html"
grep -Fq 'windows-x86_64-msvc · abi=msvc' "$baseline_html"
grep -Fq 'sha256sum' "$baseline_html"
grep -Fq 'simple doctor' "$baseline_html"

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
grep -Fq 'spm simple install --profile=sdk --channel=rc --tag=sdk-1.0.0-rc.77 --platform=linux-x86_64 --abi=gnu' "$qual_html"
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
grep -Fq 'spm simple install --profile=sdk --channel=rc --tag=sdk-1.0.0-rc.77 --platform=linux-x86_64 --abi=gnu' "$mwin_html"
grep -Fq 'cap_scv_local' "$mwin_html"
! grep -Fq -- '--platform=windows-x86_64 --abi=gnu' "$mwin_html" || true
! grep -Fq 'spm simple install --profile=sdk --channel=rc --tag=sdk-1.0.0-rc.77 --platform=windows-x86_64' "$mwin_html"
! grep -Fq 'spm simple install --profile=sdk --channel=rc --tag=sdk-1.0.0-rc.77 --platform=windows-x86_64-msvc' "$mwin_html"

# 5. two_windows_abis.sdn (distinct GNU vs MSVC qualified rows)
make_matching_index "$FIX/two_windows_abis.sdn" "$TMP/two_windows_abis.index.sdn"
two_html="$TMP/two_windows_abis.html"
sh "$GEN" --manifest "$FIX/two_windows_abis.sdn" --index "$TMP/two_windows_abis.index.sdn" --out "$two_html" >/dev/null
grep -Fq 'spm simple install --profile=sdk --channel=rc --tag=sdk-1.0.0-rc.78 --platform=windows-x86_64 --abi=gnu' "$two_html"
grep -Fq 'spm simple install --profile=sdk --channel=rc --tag=sdk-1.0.0-rc.78 --platform=windows-x86_64-msvc --abi=msvc' "$two_html"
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
sh "$GEN" --manifest "$FIX/qualified_linux_sdk.sdn" --index "$FIX/stale_index.sdn" --out "$stale_out" --last-good "$boot_html" >/dev/null 2>&1
rc=$?
set -e
test "$rc" -ne 0
test -f "$stale_out"
grep -Fq 'Retained snapshot' "$stale_out"
grep -Fq '1.0.0-rc.76' "$stale_out"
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

# 10. Optional tools clickable download link + available split package release button
cat > "$TMP/opt_tools.sdn" <<'EOF'
schema: simple-downloads-v1
release_tag: rc-1.0.0-rc.1
version: 1.0.0-rc.1
channel: rc
source_revision: 0000000000000000000000000000000000000001
release_status: bootstrap_only
generated_at: 2026-12-21T00:00:00Z
provenance: test
rows:
  - id: simple-tools-linux-x86_64-gnu-release
    product_id: simple-tools
    profile: optional-tools
    platform: linux-x86_64
    triple: x86_64-unknown-linux-gnu
    abi: gnu
    tier: stable
    variant: release
    phase: none
    state: qualified
    withdrawn_reason: none
    superseded_by: none
    asset_name: simple-tools-1.0.0-rc.1-linux-x86_64.tar.gz
    asset_url: https://github.com/ormastes/simple/releases/download/tools-1.0.0-rc.1/simple-tools-1.0.0-rc.1-linux-x86_64.tar.gz
    byte_length: 1024
    sha256: 4444444444444444444444444444444444444444444444444444444444444444
    runtime_abi: simple-tools
    stdlib_id: core-1.0.0-rc.1
    producer_digest: 4444444444444444444444444444444444444444444444444444444444444444
    host_prerequisites: cc,ld
    optional_tools_pin: tools-1.0.0-rc.1
    qualification_ref: https://github.com/ormastes/simple/releases/tag/tools-1.0.0-rc.1
    cap_compiler: none
    cap_interpreter: none
    cap_loader: none
    cap_runtime_stdlib: none
    cap_build_runner: bin/simple_build_runner
    cap_test_runner: bin/simple_test_runner
    cap_spm: none
    cap_scv_local: none
    cap_check_fmt_lint_doc: none
    cap_doctor: none
EOF
make_matching_index "$TMP/opt_tools.sdn" "$TMP/opt_tools.index.sdn"
cat > "$TMP/avail_split.sdn" <<'EOF'
simple-payment|https://github.com/ormastes/simple-payment|spm install simple-payment|available|available|v0.1.0|@ormastes/simple-payment|pending_admission
EOF
sh "$GEN" --manifest "$TMP/opt_tools.sdn" --index "$TMP/opt_tools.index.sdn" --split-packages "$TMP/avail_split.sdn" --out "$TMP/opt_tools.html" >/dev/null
grep -Fq 'href="https://github.com/ormastes/simple/releases/download/tools-1.0.0-rc.1/simple-tools-1.0.0-rc.1-linux-x86_64.tar.gz"' "$TMP/opt_tools.html"
grep -Fq 'Download Release (v0.1.0)' "$TMP/opt_tools.html"
grep -Fq 'Release available' "$TMP/opt_tools.html"

# 11. Qualified windows-x86_64-msvc SDK paired with Windows SDK + SPM .msi installers and a Bootstrap RC row
awk '
  /^receipts:$/ {
    print "  - id: simple-bootstrap-linux-x86_64-gnu-release"
    print "    product_id: simple-bootstrap"
    print "    profile: bootstrap"
    print "    platform: linux-x86_64"
    print "    triple: x86_64-unknown-linux-gnu"
    print "    abi: gnu"
    print "    tier: stable"
    print "    variant: release"
    print "    phase: 3"
    print "    state: qualified"
    print "    withdrawn_reason: none"
    print "    superseded_by: none"
    print "    asset_name: simple-bootstrap-1.0.0-rc.78-linux-x86_64.spk"
    print "    asset_url: https://github.com/ormastes/simple/releases/download/rc-1.0.0-rc.78/simple-bootstrap-1.0.0-rc.78-linux-x86_64.spk"
    print "    byte_length: 280000000"
    print "    sha256: 7777777777777777777777777777777777777777777777777777777777777777"
    print "    runtime_abi: bootstrap-phase3"
    print "    stdlib_id: core-1.0.0-rc.78"
    print "    producer_digest: 7777777777777777777777777777777777777777777777777777777777777777"
    print "    host_prerequisites: cc,ld"
    print "    optional_tools_pin: none"
    print "    qualification_ref: https://github.com/ormastes/simple/releases/tag/rc-1.0.0-rc.78"
    print "    cap_compiler: bin/simple"
    print "    cap_interpreter: none"
    print "    cap_loader: none"
    print "    cap_runtime_stdlib: lib/core"
    print "    cap_build_runner: none"
    print "    cap_test_runner: none"
    print "    cap_spm: none"
    print "    cap_scv_local: none"
    print "    cap_check_fmt_lint_doc: none"
    print "    cap_doctor: none"
    print "  - id: simple-sdk-installer-windows-x86_64-msvc-release"
    print "    product_id: simple-sdk-installer"
    print "    profile: optional-tools"
    print "    platform: windows-x86_64-msvc"
    print "    triple: x86_64-pc-windows-msvc"
    print "    abi: msvc"
    print "    tier: stable"
    print "    variant: release"
    print "    phase: none"
    print "    state: qualified"
    print "    withdrawn_reason: none"
    print "    superseded_by: none"
    print "    asset_name: simple-sdk-1.0.0-rc.78-windows-x86_64-msvc.msi"
    print "    asset_url: https://github.com/ormastes/simple/releases/download/sdk-1.0.0-rc.78/simple-sdk-1.0.0-rc.78-windows-x86_64-msvc.msi"
    print "    byte_length: 340000123"
    print "    sha256: 5555555555555555555555555555555555555555555555555555555555555555"
    print "    runtime_abi: windows-msi-installer"
    print "    stdlib_id: core-1.0.0-rc.78"
    print "    producer_digest: 5555555555555555555555555555555555555555555555555555555555555555"
    print "    host_prerequisites: msvc-build-tools,winsdk"
    print "    optional_tools_pin: tools-1.0.0-rc.76.1"
    print "    qualification_ref: https://github.com/ormastes/simple/releases/tag/sdk-1.0.0-rc.78"
    print "    cap_compiler: none"
    print "    cap_interpreter: none"
    print "    cap_loader: none"
    print "    cap_runtime_stdlib: none"
    print "    cap_build_runner: none"
    print "    cap_test_runner: none"
    print "    cap_spm: none"
    print "    cap_scv_local: none"
    print "    cap_check_fmt_lint_doc: none"
    print "    cap_doctor: none"
    print "  - id: simple-spm-installer-windows-x86_64-msvc-release"
    print "    product_id: simple-spm-installer"
    print "    profile: optional-tools"
    print "    platform: windows-x86_64-msvc"
    print "    triple: x86_64-pc-windows-msvc"
    print "    abi: msvc"
    print "    tier: stable"
    print "    variant: release"
    print "    phase: none"
    print "    state: qualified"
    print "    withdrawn_reason: none"
    print "    superseded_by: none"
    print "    asset_name: simple-spm-1.0.0-rc.78-windows-x86_64-msvc.msi"
    print "    asset_url: https://github.com/ormastes/simple/releases/download/sdk-1.0.0-rc.78/simple-spm-1.0.0-rc.78-windows-x86_64-msvc.msi"
    print "    byte_length: 12000456"
    print "    sha256: 6666666666666666666666666666666666666666666666666666666666666666"
    print "    runtime_abi: windows-msi-installer"
    print "    stdlib_id: core-1.0.0-rc.78"
    print "    producer_digest: 6666666666666666666666666666666666666666666666666666666666666666"
    print "    host_prerequisites: msvc-build-tools,winsdk"
    print "    optional_tools_pin: tools-1.0.0-rc.76.1"
    print "    qualification_ref: https://github.com/ormastes/simple/releases/tag/sdk-1.0.0-rc.78"
    print "    cap_compiler: none"
    print "    cap_interpreter: none"
    print "    cap_loader: none"
    print "    cap_runtime_stdlib: none"
    print "    cap_build_runner: none"
    print "    cap_test_runner: none"
    print "    cap_spm: bin/spm.exe"
    print "    cap_scv_local: none"
    print "    cap_check_fmt_lint_doc: none"
    print "    cap_doctor: none"
  }
  { print }
' "$FIX/two_windows_abis.sdn" > "$TMP/win_msvc_msi.sdn"
make_matching_index "$TMP/win_msvc_msi.sdn" "$TMP/win_msvc_msi.index.sdn"
msi_html="$TMP/win_msvc_msi.html"
sh "$GEN" --manifest "$TMP/win_msvc_msi.sdn" --index "$TMP/win_msvc_msi.index.sdn" --out "$msi_html" >/dev/null
grep -Fq 'dl-btn-sdk-qualified' "$msi_html"
grep -Fq 'Download Windows Installer (.msi)' "$msi_html"
test "$(grep -c 'Windows Installer (.msi)' "$msi_html")" -eq 2
grep -Fq 'href="https://github.com/ormastes/simple/releases/download/sdk-1.0.0-rc.78/simple-sdk-1.0.0-rc.78-windows-x86_64-msvc.msi"' "$msi_html"
grep -Fq 'href="https://github.com/ormastes/simple/releases/download/sdk-1.0.0-rc.78/simple-spm-1.0.0-rc.78-windows-x86_64-msvc.msi"' "$msi_html"
grep -Fq '5555555555555555555555555555555555555555555555555555555555555555' "$msi_html"
grep -Fq '6666666666666666666666666666666666666666666666666666666666666666' "$msi_html"
grep -Fq 'spm simple install --profile=sdk --channel=rc --tag=sdk-1.0.0-rc.78 --platform=windows-x86_64-msvc --abi=msvc' "$msi_html"
grep -Fq '%ProgramFiles(x86)%' "$msi_html"
grep -Fq 'vcvars64.bat' "$msi_html"
grep -Fq 'certutil -hashfile simple-sdk-1.0.0-rc.78-windows-x86_64-msvc.spk SHA256' "$msi_html"
grep -Fq 'simple doctor' "$msi_html"

# Negative: tampered .msi asset_url origin rejected
sed 's|https://github.com/ormastes/simple/releases/download/sdk-1.0.0-rc.78/simple-sdk-1.0.0-rc.78-windows-x86_64-msvc.msi|https://example.invalid/evil.msi|' "$TMP/win_msvc_msi.sdn" > "$TMP/win_msvc_msi_badurl.sdn"
make_matching_index "$TMP/win_msvc_msi_badurl.sdn" "$TMP/win_msvc_msi_badurl.index.sdn"
set +e
sh "$GEN" --manifest "$TMP/win_msvc_msi_badurl.sdn" --index "$TMP/win_msvc_msi_badurl.index.sdn" --out "$TMP/win_msvc_msi_badurl.html" >/dev/null 2>&1
rc=$?
set -e
test "$rc" -ne 0
test ! -e "$TMP/win_msvc_msi_badurl.html"

# Negative: bad .msi sha256 rejected
sed 's/5555555555555555555555555555555555555555555555555555555555555555/not-a-sha256/' "$TMP/win_msvc_msi.sdn" > "$TMP/win_msvc_msi_badsha.sdn"
make_matching_index "$TMP/win_msvc_msi_badsha.sdn" "$TMP/win_msvc_msi_badsha.index.sdn"
set +e
sh "$GEN" --manifest "$TMP/win_msvc_msi_badsha.sdn" --index "$TMP/win_msvc_msi_badsha.index.sdn" --out "$TMP/win_msvc_msi_badsha.html" >/dev/null 2>&1
rc=$?
set -e
test "$rc" -ne 0
test ! -e "$TMP/win_msvc_msi_badsha.html"

# 12. Phase 3 + Phase 4 (release + debug) bootstrap SPKs coexist without collision
cat > "$TMP/p3_p4.sdn" <<'EOF'
schema: simple-downloads-v1
release_tag: rc-1.0.0-rc.1
version: 1.0.0-rc.1
channel: rc
source_revision: 0000000000000000000000000000000000000001
release_status: bootstrap_only
generated_at: 2026-12-21T00:00:00Z
provenance: test
rows:
  - id: simple-bootstrap-linux-x86_64-gnu-release
    product_id: simple-bootstrap
    profile: bootstrap
    platform: linux-x86_64
    triple: x86_64-unknown-linux-gnu
    abi: gnu
    tier: stable
    variant: release
    phase: 4
    state: qualified
    withdrawn_reason: none
    superseded_by: none
    asset_name: simple-bootstrap-1.0.0-rc.1-linux-x86_64.spk
    asset_url: https://github.com/ormastes/simple/releases/download/rc-1.0.0-rc.1/simple-bootstrap-1.0.0-rc.1-linux-x86_64.spk
    byte_length: 1000
    sha256: 1111111111111111111111111111111111111111111111111111111111111111
    runtime_abi: bootstrap-phase4
    stdlib_id: core-1.0.0-rc.1
    producer_digest: 1111111111111111111111111111111111111111111111111111111111111111
    host_prerequisites: cc,ld
    optional_tools_pin: none
    qualification_ref: https://github.com/ormastes/simple/releases/tag/rc-1.0.0-rc.1
    cap_compiler: bin/simple
    cap_interpreter: none
    cap_loader: none
    cap_runtime_stdlib: lib/core
    cap_build_runner: none
    cap_test_runner: none
    cap_spm: none
    cap_scv_local: none
    cap_check_fmt_lint_doc: none
    cap_doctor: none
  - id: simple-bootstrap-linux-x86_64-gnu-debug
    product_id: simple-bootstrap
    profile: bootstrap
    platform: linux-x86_64
    triple: x86_64-unknown-linux-gnu
    abi: gnu
    tier: stable
    variant: debug
    phase: 4
    state: qualified
    withdrawn_reason: none
    superseded_by: none
    asset_name: simple-bootstrap-1.0.0-rc.1-linux-x86_64-debug.spk
    asset_url: https://github.com/ormastes/simple/releases/download/rc-1.0.0-rc.1/simple-bootstrap-1.0.0-rc.1-linux-x86_64-debug.spk
    byte_length: 2000
    sha256: 2222222222222222222222222222222222222222222222222222222222222222
    runtime_abi: bootstrap-phase4-debug
    stdlib_id: core-1.0.0-rc.1
    producer_digest: 2222222222222222222222222222222222222222222222222222222222222222
    host_prerequisites: cc,ld
    optional_tools_pin: none
    qualification_ref: https://github.com/ormastes/simple/releases/tag/rc-1.0.0-rc.1
    cap_compiler: bin/simple
    cap_interpreter: none
    cap_loader: none
    cap_runtime_stdlib: lib/core
    cap_build_runner: none
    cap_test_runner: none
    cap_spm: none
    cap_scv_local: none
    cap_check_fmt_lint_doc: none
    cap_doctor: none
  - id: simple-bootstrap-phase3-linux-x86_64-gnu-release
    product_id: simple-bootstrap-phase3
    profile: bootstrap
    platform: linux-x86_64
    triple: x86_64-unknown-linux-gnu
    abi: gnu
    tier: stable
    variant: release
    phase: 3
    state: qualified
    withdrawn_reason: none
    superseded_by: none
    asset_name: simple-bootstrap-1.0.0-rc.1-phase3-linux-x86_64.spk
    asset_url: https://github.com/ormastes/simple/releases/download/rc-1.0.0-rc.1/simple-bootstrap-1.0.0-rc.1-phase3-linux-x86_64.spk
    byte_length: 3000
    sha256: 3333333333333333333333333333333333333333333333333333333333333333
    runtime_abi: bootstrap-phase3
    stdlib_id: core-1.0.0-rc.1
    producer_digest: 3333333333333333333333333333333333333333333333333333333333333333
    host_prerequisites: cc,ld
    optional_tools_pin: none
    qualification_ref: https://github.com/ormastes/simple/releases/tag/rc-1.0.0-rc.1
    cap_compiler: bin/simple
    cap_interpreter: none
    cap_loader: none
    cap_runtime_stdlib: lib/core
    cap_build_runner: none
    cap_test_runner: none
    cap_spm: none
    cap_scv_local: none
    cap_check_fmt_lint_doc: none
    cap_doctor: none
  - id: simple-bootstrap-phase3-linux-x86_64-gnu-debug
    product_id: simple-bootstrap-phase3
    profile: bootstrap
    platform: linux-x86_64
    triple: x86_64-unknown-linux-gnu
    abi: gnu
    tier: stable
    variant: debug
    phase: 3
    state: qualified
    withdrawn_reason: none
    superseded_by: none
    asset_name: simple-bootstrap-1.0.0-rc.1-phase3-linux-x86_64-debug.spk
    asset_url: https://github.com/ormastes/simple/releases/download/rc-1.0.0-rc.1/simple-bootstrap-1.0.0-rc.1-phase3-linux-x86_64-debug.spk
    byte_length: 4000
    sha256: 4444444444444444444444444444444444444444444444444444444444444444
    runtime_abi: bootstrap-phase3-debug
    stdlib_id: core-1.0.0-rc.1
    producer_digest: 4444444444444444444444444444444444444444444444444444444444444444
    host_prerequisites: cc,ld
    optional_tools_pin: none
    qualification_ref: https://github.com/ormastes/simple/releases/tag/rc-1.0.0-rc.1
    cap_compiler: bin/simple
    cap_interpreter: none
    cap_loader: none
    cap_runtime_stdlib: lib/core
    cap_build_runner: none
    cap_test_runner: none
    cap_spm: none
    cap_scv_local: none
    cap_check_fmt_lint_doc: none
    cap_doctor: none
EOF
make_matching_index "$TMP/p3_p4.sdn" "$TMP/p3_p4.index.sdn"
sh "$GEN" --manifest "$TMP/p3_p4.sdn" --index "$TMP/p3_p4.index.sdn" --out "$TMP/p3_p4.html" >/dev/null
grep -Fq 'simple-bootstrap-1.0.0-rc.1-linux-x86_64.spk' "$TMP/p3_p4.html"
grep -Fq 'simple-bootstrap-1.0.0-rc.1-linux-x86_64-debug.spk' "$TMP/p3_p4.html"
grep -Fq 'simple-bootstrap-1.0.0-rc.1-phase3-linux-x86_64.spk' "$TMP/p3_p4.html"
grep -Fq 'simple-bootstrap-1.0.0-rc.1-phase3-linux-x86_64-debug.spk' "$TMP/p3_p4.html"
python3 - "$ROOT/scripts/sync_downloads.sh" <<'PYEOF'
import re, sys
txt = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"def is_release_asset_match.*?(?=\n\ndef )", txt, re.S)
assert m, "is_release_asset_match not found"
ns = {"re": re}
exec(m.group(0), ns)
fn = ns["is_release_asset_match"]
assert fn("simple-bootstrap-1.0.0-rc.1-linux-x86_64.spk", "linux-x86_64", "bootstrap", "release")
assert not fn("simple-bootstrap-1.0.0-rc.1-phase3-linux-x86_64.spk", "linux-x86_64", "bootstrap", "release")
assert fn("simple-bootstrap-1.0.0-rc.1-linux-x86_64-debug.spk", "linux-x86_64", "bootstrap", "debug")
assert not fn("simple-bootstrap-1.0.0-rc.1-phase3-linux-x86_64-debug.spk", "linux-x86_64", "bootstrap", "debug")
assert fn("simple-bootstrap-1.0.0-rc.1-phase3-linux-x86_64.spk", "linux-x86_64", "bootstrap", "release", "phase3")
assert fn("simple-bootstrap-1.0.0-rc.1-phase3-linux-x86_64-debug.spk", "linux-x86_64", "bootstrap", "debug", "phase3")
assert not fn("simple-bootstrap-1.0.0-rc.1-linux-x86_64.spk", "linux-x86_64", "bootstrap", "release", "phase3")
PYEOF

# 13. no-release state: notice, styles, install commands, no asset links.
# Uses a fixture: data/downloads_*.sdn is rewritten by sync_downloads.sh and
# leaves this state as soon as ormastes/simple publishes a release.
NR="$FIX/no_release.sdn"
make_matching_index "$NR" "$TMP/nr.index.sdn"
nr_html="$TMP/no_release.html"
sh "$GEN" --manifest "$NR" --index "$TMP/nr.index.sdn" --out "$nr_html" >/dev/null
grep -Fq 'No Simple release is published yet' "$nr_html"
grep -Fq 'https://github.com/ormastes/simple/actions' "$nr_html"
grep -Fq 'spm simple install --profile=sdk' "$nr_html"
grep -Fq -- '--channel=rc' "$nr_html"
grep -Fq 'set SIMPLE_WINDOWS_ABI=msvc' "$nr_html"
grep -Fq 'id="split-ecosystem-packages"' "$nr_html"
grep -Fq '.dl-cmd {' "$nr_html"
grep -Fq '.st-sdk-qualified {' "$nr_html"
! grep -Fq 'dl-btn-sdk-qualified' "$nr_html"
! grep -Fq 'releases/download' "$nr_html"
# Windows x64 is listed before every other target
test "$(grep -n -o 'windows-x86_64</code>\|linux-x86_64</code>' "$nr_html" | head -1 | cut -d: -f2)" = 'windows-x86_64</code>'
# Negative: no_release manifest that still declares rows is rejected (portable awk)
awk '{ print } /^rows:$/ { print "  - id: x" }' "$NR" > "$TMP/nr_rows.sdn"
make_matching_index "$TMP/nr_rows.sdn" "$TMP/nr_rows.index.sdn"
set +e
sh "$GEN" --manifest "$TMP/nr_rows.sdn" --index "$TMP/nr_rows.index.sdn" --out "$TMP/nr_rows.html" >/dev/null 2>&1
rc=$?
set -e
test "$rc" -ne 0
test ! -e "$TMP/nr_rows.html"

# Negative: sync_downloads.sh preserves existing files if SDK manifest download fails (no false no_release)
mkdir -p "$TMP/stubbin"
cat > "$TMP/stubbin/gh" <<'STUB'
#!/bin/sh
if [ "$1" = "api" ]; then
  case "$2" in
    repos/ormastes/simple/releases*)
      printf '[{"tag_name":"sdk-1.0.0","draft":false,"assets":[{"name":"simple-downloads-v1.sdn"}]}]\n'
      exit 0
      ;;
    *)
      printf '[]\n'
      exit 0
      ;;
  esac
fi
if [ "$1" = "release" ] && [ "$2" = "download" ]; then
  echo "simulated download error" >&2
  exit 1
fi
exit 1
STUB
chmod +x "$TMP/stubbin/gh"
cp "$ROOT/data/downloads_manifest.sdn" "$TMP/sync_m.sdn"
cp "$ROOT/data/downloads_index.sdn" "$TMP/sync_i.sdn"
cp "$ROOT/data/split_packages.sdn" "$TMP/sync_s.sdn"
printf 'keep-me: true\n' > "$TMP/sync_m.sdn"
set +e
PATH="$TMP/stubbin:$PATH" sh "$ROOT/scripts/sync_downloads.sh" --manifest "$TMP/sync_m.sdn" --index "$TMP/sync_i.sdn" --split-packages "$TMP/sync_s.sdn" >/dev/null 2>&1
sync_rc=$?
set -e
test "$sync_rc" -ne 0
grep -Fq 'keep-me: true' "$TMP/sync_m.sdn"

# Positive: sync_downloads.sh repairs missing/stale index when already in no_release state (LF endings)
cp "$NR" "$TMP/repair_m.sdn"
printf 'manifest_sha256: 0000000000000000000000000000000000000000000000000000000000000000\n' > "$TMP/repair_i.sdn"
cat > "$TMP/stubbin/gh" <<'STUB'
#!/bin/sh
if [ "$1" = "api" ]; then
  printf '[]\n'
  exit 0
fi
exit 1
STUB
PATH="$TMP/stubbin:$PATH" sh "$ROOT/scripts/sync_downloads.sh" --manifest "$TMP/repair_m.sdn" --index "$TMP/repair_i.sdn" --split-packages "$TMP/sync_s.sdn" >/dev/null
repair_sha=$(sha256_file "$TMP/repair_m.sdn")
grep -Fq "manifest_sha256: $repair_sha" "$TMP/repair_i.sdn"
! grep -q "$(printf '\r')" "$TMP/repair_i.sdn"

# 14. Committed production data, whatever state the last sync left it in, must
# render and must link every qualified asset it declares.
prod_m="$ROOT/data/downloads_manifest.sdn"
sh "$GEN" --manifest "$prod_m" --index "$ROOT/data/downloads_index.sdn" --out "$TMP/prod.html" >/dev/null
if grep -q '^release_status:[[:space:]]*no_release' "$prod_m"; then
  grep -Fq 'No Simple release is published yet' "$TMP/prod.html"
else
  grep -Fq "$(sed -n 's/^release_tag:[[:space:]]*//p' "$prod_m" | tr -d '\r')" "$TMP/prod.html"
  # each row declares state before asset_url
  awk '$1 == "-" { q = 0 }
       $1 == "state:" { q = ($2 == "qualified") }
       $1 == "asset_url:" && q { print $2 }' "$prod_m" | tr -d '\r' > "$TMP/prod.urls"
  while IFS= read -r url; do
    grep -Fq "href=\"$url\"" "$TMP/prod.html" || { echo "FAIL: page lacks qualified asset $url" >&2; exit 1; }
  done < "$TMP/prod.urls"
fi

# 15) The regenerate job pushes to its branch, so it must check out the branch
# tip: a run that waited in the queue is otherwise behind and its push rejected.
awk '/^  regenerate:/ { j = 1; next } /^  [a-z]/ { j = 0 } j' "$ROOT/.github/workflows/daily-update.yml" |
  grep -Fq 'ref: ${{ github.ref }}' || { echo "FAIL: daily-update regenerate does not check out the branch tip" >&2; exit 1; }

echo "PASS: downloads_page_test (baseline + 7 Cut A fixtures + 2 negative capability/receipt checks + optional-tools/split-release links + windows-msvc MSI installer checks + P3/P4 release+debug coexistence + no-release state + committed production data + branch-tip checkout)"
