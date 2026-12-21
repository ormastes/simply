#!/bin/sh
# Validate simple-downloads-v1 manifest + simple-downloads-index-v1 pointer
# offline and render docs/downloads/index.html.
#
# Usage:
#   sh scripts/downloads_page.sh [--manifest <file>] [--index <file>] [--out <file>] [--last-good <file>]
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd -P)

MANIFEST_FILE="$ROOT_DIR/data/downloads_manifest.sdn"
INDEX_FILE="$ROOT_DIR/data/downloads_index.sdn"
SPLIT_PACKAGES_FILE="$ROOT_DIR/data/split_packages.sdn"
OUT_FILE="$ROOT_DIR/docs/downloads/index.html"
LAST_GOOD_FILE=""

usage() {
  cat >&2 <<'EOF'
usage: downloads_page.sh [--manifest <file>] [--index <file>] [--split-packages <file>] [--out <file>] [--last-good <file>]
EOF
  exit 2
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --manifest)
      [ "$#" -ge 2 ] || usage
      MANIFEST_FILE=$2
      shift 2
      ;;
    --index)
      [ "$#" -ge 2 ] || usage
      INDEX_FILE=$2
      shift 2
      ;;
    --split-packages)
      [ "$#" -ge 2 ] || usage
      SPLIT_PACKAGES_FILE=$2
      shift 2
      ;;
    --out)
      [ "$#" -ge 2 ] || usage
      OUT_FILE=$2
      shift 2
      ;;
    --last-good)
      [ "$#" -ge 2 ] || usage
      LAST_GOOD_FILE=$2
      shift 2
      ;;
    -h|--help)
      usage
      ;;
    *)
      usage
      ;;
  esac
done

sha256_file() {
  _sf_path=$1
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$_sf_path" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$_sf_path" | awk '{print $1}'
  elif command -v sha256 >/dev/null 2>&1; then
    sha256 -q "$_sf_path"
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$_sf_path" | awk '{print $NF}'
  else
    echo "downloads_page: no sha256 tool found" >&2
    return 1
  fi
}

TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/downloads-page.XXXXXX")
trap 'rm -rf "$TMP_DIR"' EXIT HUP INT TERM

preserve_last_good() {
  _plg_reason=$1
  [ -n "$LAST_GOOD_FILE" ] || return 0
  if [ -L "$LAST_GOOD_FILE" ] || [ ! -f "$LAST_GOOD_FILE" ]; then
    echo "downloads_page: --last-good file missing or invalid: $LAST_GOOD_FILE" >&2
    return 0
  fi
  _plg_ver=$(sed -n 's/.*<meta name="downloads-snapshot-version" content="\([^"]*\)".*/\1/p' "$LAST_GOOD_FILE" | head -1)
  _plg_tag=$(sed -n 's/.*<meta name="downloads-snapshot-tag" content="\([^"]*\)".*/\1/p' "$LAST_GOOD_FILE" | head -1)
  _plg_date=$(sed -n 's/.*<meta name="downloads-snapshot-date" content="\([^"]*\)".*/\1/p' "$LAST_GOOD_FILE" | head -1)
  [ -n "${_plg_ver:-}" ] || _plg_ver="unknown"
  [ -n "${_plg_tag:-}" ] || _plg_tag="unknown"
  [ -n "${_plg_date:-}" ] || _plg_date="unknown"

  _plg_dir=$(dirname -- "$OUT_FILE")
  mkdir -p "$_plg_dir"

  awk -v VER="$_plg_ver" -v TAG="$_plg_tag" -v SDATE="$_plg_date" -v REASON="$_plg_reason" '
  function esc(s) {
    gsub(/&/, "\\&amp;", s)
    gsub(/</, "\\&lt;", s)
    gsub(/>/, "\\&gt;", s)
    gsub(/"/, "\\&quot;", s)
    return s
  }
  BEGIN {
    banner = "<section class=\"card stale\" id=\"retained-snapshot-banner\" role=\"status\">" \
      "<h2>&#9888; Retained snapshot — unverified update rejected</h2>" \
      "<p>Showing the last-validated downloads snapshot (version <code>" esc(VER) "</code>, release tag <code>" esc(TAG) "</code>, snapshot date <code>" esc(SDATE) "</code>).</p>" \
      "<p>Validation of the candidate manifest or index failed (<code>" esc(REASON) "</code>); unverified downloads were not promoted.</p>" \
      "</section>"
    injected = 0
  }
  {
    line = $0
    gsub(/<section class="card stale" id="retained-snapshot-banner" role="status">.*<\/section>/, "", line)
    if (!injected && index(line, "<main>") > 0) {
      sub(/<main>/, "<main>\n" banner, line)
      injected = 1
    }
    print line
  }
  ' "$LAST_GOOD_FILE" > "$TMP_DIR/retained.html"
  mv "$TMP_DIR/retained.html" "$OUT_FILE"
  echo "downloads_page: preserved last-good snapshot ($OUT_FILE) after failure: $_plg_reason" >&2
}

fail_with_retention() {
  _fwr_msg=$1
  echo "downloads_page: $_fwr_msg" >&2
  preserve_last_good "$_fwr_msg"
  exit 1
}

if [ -L "$MANIFEST_FILE" ] || [ ! -f "$MANIFEST_FILE" ]; then
  fail_with_retention "missing or invalid manifest file: $MANIFEST_FILE"
fi
if [ -L "$INDEX_FILE" ] || [ ! -f "$INDEX_FILE" ]; then
  fail_with_retention "missing or invalid index file: $INDEX_FILE"
fi
if [ -L "$SPLIT_PACKAGES_FILE" ] || [ ! -f "$SPLIT_PACKAGES_FILE" ]; then
  fail_with_retention "missing or invalid split packages catalog: $SPLIT_PACKAGES_FILE"
fi

ACTUAL_MANIFEST_SHA=$(sha256_file "$MANIFEST_FILE") || fail_with_retention "could not compute manifest sha256"

# ---- Validate & render split ecosystem package channels (shared by all states) ----
SPLIT_HTML_FILE="$TMP_DIR/split.html"
if ! awk -v OUT_HTML="$SPLIT_HTML_FILE" '
function esc(s) {
  gsub(/&/, "\\&amp;", s)
  gsub(/</, "\\&lt;", s)
  gsub(/>/, "\\&gt;", s)
  gsub(/"/, "\\&quot;", s)
  return s
}
function safe_href(u) {
  if (u ~ /^https:\/\//) return esc(u)
  return "#"
}
BEGIN { nsplit = 0; nsplit_rel = 0 }
{
  sub(/\r$/, "")
  if ($0 ~ /^[ \t]*$/ || $0 ~ /^[ \t]*#/) next
  nf_s = split($0, sa, "|")
  if (nf_s != 8 || sa[1] == "" || sa[2] !~ /^https:\/\/github\.com\/ormastes\// || sa[3] != ("spm install " sa[1]) || sa[4] != "available" || (sa[5] != "available" && sa[5] != "pending_tag" && sa[5] != "pending_release_assets") || (sa[5] == "available" && (sa[6] == "" || sa[6] == "none")) || sa[7] != ("@ormastes/" sa[1]) || sa[8] != "pending_admission" || seen_sp[sa[1]]++) {
    print "invalid split package catalog entry: " $0 > "/dev/stderr"
    exit 1
  }
  nsplit++
  if (sa[5] == "available") nsplit_rel++
  for (si = 1; si <= 8; si++) sp[nsplit, si] = sa[si]
}
END {
  if (nsplit < 1) {
    print "split package catalog contains zero rows" > "/dev/stderr"
    exit 1
  }
  print "<section class=\"card\" id=\"split-ecosystem-packages\">" > OUT_HTML
  printf "<h2>Split Ecosystem Packages <span class=\"pct\">%d Git-source available · %d / %d releases published</span></h2>\n", nsplit, nsplit_rel, nsplit > OUT_HTML
  print "<p>Split ecosystem projects live in canonical <code>ormastes/&lt;repo&gt;</code> repositories. Git source installation via <code>spm install &lt;name&gt;</code> is available today, published GitHub Releases (<code>.spk</code>/<code>.tar.gz</code>) link directly below, and <code>@ormastes/*</code> public registry installation awaits admission in <a href=\"https://github.com/ormastes/simple_registry\"><code>ormastes/simple_registry</code></a> (<code>public_install_enabled: false</code>).</p>" > OUT_HTML
  print "<div class=\"dl-rows\">" > OUT_HTML
  for (si = 1; si <= nsplit; si++) {
    sp_id = sp[si, 1]
    sp_repo = sp[si, 2]
    sp_cmd = sp[si, 3]
    sp_bin = sp[si, 5]
    sp_tag = sp[si, 6]
    sp_reg = sp[si, 7]
    if (sp_bin == "available") {
      rel_url = sp_repo "/releases/tag/" sp_tag
      bin_desc = "<a href=\"" safe_href(rel_url) "\"><code>" esc(sp_tag) "</code></a> (available via GitHub Releases &amp; <code>spm install</code>)"
      badge_html = "<span class=\"st st-sdk-qualified\">Release available</span>"
      dl_btn_html = "<p><a class=\"dl-btn dl-btn-bootstrap\" href=\"" safe_href(rel_url) "\">Download Release (" esc(sp_tag) ")</a></p>\n"
    } else if (sp_bin == "pending_release_assets") {
      bin_desc = "pending release assets (source tag <code>" esc(sp_tag) "</code>; no <code>.spk</code>/<code>.tar.gz</code> release yet)"
      badge_html = "<span class=\"st st-bootstrap-ready\">Git source available today</span>"
      dl_btn_html = ""
    } else {
      bin_desc = "pending tag (no <code>.spk</code>/<code>.tar.gz</code> release yet)"
      badge_html = "<span class=\"st st-bootstrap-ready\">Git source available today</span>"
      dl_btn_html = ""
    }
    printf "<article class=\"dl-split-row\" id=\"split-%s\" data-profile=\"split-source\" data-state=\"%s\">\n", esc(sp_id), esc(sp_bin == "available" ? "release_available" : "available") > OUT_HTML
    printf "<div class=\"dl-row-head\"><h3><a href=\"../projects/%s/\"><code>%s</code></a></h3>%s</div>\n", esc(sp_id), esc(sp_id), badge_html > OUT_HTML
    if (dl_btn_html != "") printf "%s", dl_btn_html > OUT_HTML
    printf "<p>Working install command:</p><code class=\"dl-cmd\">%s</code>\n", esc(sp_cmd) > OUT_HTML
    print "<dl class=\"dl-meta\">" > OUT_HTML
    printf "<dt>Canonical repository</dt><dd><a href=\"%s\"><code>%s</code></a></dd>\n", safe_href(sp_repo), esc(sp_repo) > OUT_HTML
    print "<dt>Git source (<code>main</code>)</dt><dd>available today via <code>spm install</code></dd>" > OUT_HTML
    printf "<dt>Binary release (<code>.spk</code>/<code>.tar.gz</code>)</dt><dd>%s</dd>\n", bin_desc > OUT_HTML
    printf "<dt>Public registry (<code>%s</code>)</dt><dd>pending admission (<code>simple_registry</code> <code>public_install_enabled: false</code>)</dd>\n", esc(sp_reg) > OUT_HTML
    print "</dl></article>" > OUT_HTML
  }
  print "</div></section>" > OUT_HTML
  close(OUT_HTML)
}
' "$SPLIT_PACKAGES_FILE" 2>"$TMP_DIR/split_err.log"; then
  _serr=$(cat "$TMP_DIR/split_err.log" 2>/dev/null || true)
  [ -n "$_serr" ] || _serr="split package catalog validation failed"
  fail_with_retention "$_serr"
fi

# ---- Explicit "no published release" state ----
# sync_downloads.sh writes release_status: no_release / release_tag: none with
# zero rows when ormastes/simple has no usable release. Render a notice with
# install instructions instead of download links (none exist).
if grep -q '^release_status:[[:space:]]*no_release[[:space:]]*$' "$MANIFEST_FILE"; then
  _nr_get() { sed -n "s/^$2:[[:space:]]*\\(.*[^[:space:]]\\)[[:space:]]*\$/\\1/p" "$1" | head -1 | tr -d '\r'; }
  _nr_esc() { printf '%s' "$1" | awk '{ gsub(/&/, "\\&amp;"); gsub(/</, "\\&lt;"); gsub(/>/, "\\&gt;"); gsub(/"/, "\\&quot;"); printf "%s", $0 }'; }
  [ "$(_nr_get "$MANIFEST_FILE" schema)" = "simple-downloads-v1" ] || fail_with_retention "invalid manifest schema in no_release manifest"
  [ "$(_nr_get "$MANIFEST_FILE" release_tag)" = "none" ] || fail_with_retention "no_release manifest must have release_tag: none"
  if grep -q '^  - ' "$MANIFEST_FILE"; then fail_with_retention "no_release manifest must not declare rows"; fi
  [ "$(_nr_get "$INDEX_FILE" schema)" = "simple-downloads-index-v1" ] || fail_with_retention "invalid index schema"
  [ "$(_nr_get "$INDEX_FILE" manifest_sha256)" = "$ACTUAL_MANIFEST_SHA" ] || fail_with_retention "stale or tampered index manifest_sha256"
  [ "$(_nr_get "$INDEX_FILE" release_tag)" = "none" ] || fail_with_retention "index release_tag mismatch against manifest"
  if grep -q '^  - ' "$INDEX_FILE"; then fail_with_retention "no_release index must not declare entries"; fi
  _nr_date=$(_nr_esc "$(_nr_get "$MANIFEST_FILE" generated_at)")
  mkdir -p "$(dirname -- "$OUT_FILE")"
  cat > "$TMP_DIR/index.html" <<EOF
<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="downloads-snapshot-version" content="none">
<meta name="downloads-snapshot-tag" content="none">
<meta name="downloads-snapshot-date" content="$_nr_date">
<title>simply — Simple Downloads</title>
<link rel="stylesheet" href="../glass.css">
</head><body class="detail"><main>
<nav aria-label="Breadcrumb"><a href="../index.html">Simply</a> / <a href="../projects.html">Projects</a> / <a href="../tools.html">Tools</a> / <span aria-current="page">Downloads</span></nav>
<header class="hero">
<p class="eyebrow">Simple Downloads Contract (<code>simple-downloads-v1</code>) · status: <code>no_release</code></p>
<h1>Simple Downloads</h1>
<p id="no-release-notice" class="noev" role="status"><strong>No Simple release is published yet</strong> — builds are in progress; see <a href="https://github.com/ormastes/simple/actions">https://github.com/ormastes/simple/actions</a>.</p>
<p>Manifest SHA-256: <code>$ACTUAL_MANIFEST_SHA</code> (generated_at: <code>$_nr_date</code>)</p>
</header>
<section class="card" id="planned-targets">
<h2>Planned targets</h2>
<p>No download links are shown because no release assets exist. Targets, Windows x64 first:</p>
<ul>
<li><code>windows-x86_64</code> · abi=gnu (Windows x64)</li>
<li><code>windows-x86_64-msvc</code> · abi=msvc (Windows x64, MSVC)</li>
<li><code>linux-x86_64</code> · abi=gnu</li>
<li><code>linux-aarch64</code> · abi=gnu</li>
<li><code>darwin-arm64</code> · abi=macho</li>
</ul>
</section>
<section class="card" id="install-when-published">
<h2>Install once published</h2>
<p>Developer SDK:</p>
<code class="dl-cmd">spm simple install --profile=sdk</code>
<p>For release candidates add <code>--channel=rc</code>:</p>
<code class="dl-cmd">spm simple install --profile=sdk --channel=rc</code>
<p>Windows MSVC: set the ABI first.</p>
<code class="dl-cmd">set SIMPLE_WINDOWS_ABI=msvc&#10;spm simple install --profile=sdk --channel=rc</code>
</section>
EOF
  cat "$SPLIT_HTML_FILE" >> "$TMP_DIR/index.html"
  cat >> "$TMP_DIR/index.html" <<'EOF'
<footer>Generated by <code>scripts/downloads_page.sh</code> from the no-release manifest. · <a href="../index.html">Capability dashboard</a></footer>
</main></body></html>
EOF
  mv "$TMP_DIR/index.html" "$OUT_FILE"
  echo "PASS: rendered $OUT_FILE (no_release state, manifest_sha256=$ACTUAL_MANIFEST_SHA)"
  exit 0
fi

if ! awk -v INDEX_FILE="$INDEX_FILE" -v SPLIT_HTML_FILE="$SPLIT_HTML_FILE" -v ACTUAL_SHA="$ACTUAL_MANIFEST_SHA" -v OUT_HTML="$TMP_DIR/index.html" '
function trim(s) {
  sub(/^[ \t\r]+/, "", s)
  sub(/[ \t\r]+$/, "", s)
  return s
}
function is_hex64(s) {
  return length(s) == 64 && s ~ /^[0-9a-f]+$/
}
function is_hex40(s) {
  return length(s) == 40 && s ~ /^[0-9a-f]+$/
}
function esc(s) {
  gsub(/&/, "\\&amp;", s)
  gsub(/</, "\\&lt;", s)
  gsub(/>/, "\\&gt;", s)
  gsub(/"/, "\\&quot;", s)
  return s
}
function safe_href(u) {
  if (u ~ /^https:\/\//) return esc(u)
  return "#"
}
function human_bytes(b,   mb) {
  b = b + 0
  if (b <= 0) return "0 B"
  if (b >= 1048576) {
    mb = b / 1048576.0
    return sprintf("%.1f MiB (%d bytes)", mb, b)
  }
  return sprintf("%d bytes", b)
}
function missing_caps_summary(r,   ci, cf, cv, out) {
  out = ""
  for (ci = 1; ci <= ncaps; ci++) {
    cf = cap_list[ci]
    cv = row[r, cf]
    if (cv == "" || cv == "none" || cv == "missing") {
      out = out (out == "" ? "" : ", ") cf
    }
  }
  return out
}
BEGIN {
  sec = "hdr"
  nr = 0
  nq = 0
  req_caps = "cap_compiler cap_interpreter cap_loader cap_runtime_stdlib cap_build_runner cap_test_runner cap_spm cap_scv_local cap_check_fmt_lint_doc cap_doctor"
  ncaps = split(req_caps, cap_list, " ")
  req_gates = "identity_cli spm_install scv_build_runner native_interp_loader test_runner_sspec artifact_compat"
  ngates = split(req_gates, gate_list, " ")
}
{
  line = $0
  sub(/\r$/, "", line)
  if (line ~ /^[ \t]*$/ || line ~ /^[ \t]*#/) next

  if (line == "rows:") { sec = "rows"; next }
  if (line == "receipts:") { sec = "receipts"; next }

  if (sec == "hdr") {
    pos = index(line, ":")
    if (pos == 0) next
    k = trim(substr(line, 1, pos - 1))
    v = trim(substr(line, pos + 1))
    hdr[k] = v
    next
  }

  if (sec == "rows") {
    if (line ~ /^  - /) {
      nr++
      sub(/^  - /, "", line)
    } else {
      sub(/^    /, "", line)
    }
    pos = index(line, ":")
    if (pos == 0 || nr == 0) next
    k = trim(substr(line, 1, pos - 1))
    v = trim(substr(line, pos + 1))
    row[nr, k] = v
    next
  }

  if (sec == "receipts") {
    if (line ~ /^  - /) {
      nq++
      sub(/^  - /, "", line)
    } else {
      sub(/^    /, "", line)
    }
    pos = index(line, ":")
    if (pos == 0 || nq == 0) next
    k = trim(substr(line, 1, pos - 1))
    v = trim(substr(line, pos + 1))
    rcp[nq, k] = v
    next
  }
}
END {
  # ---- Validate manifest ----
  if (hdr["schema"] != "simple-downloads-v1") {
    print "invalid manifest schema: " hdr["schema"] > "/dev/stderr"
    exit 1
  }
  if (hdr["channel"] != "stable" && hdr["channel"] != "rc") {
    print "invalid channel: " hdr["channel"] > "/dev/stderr"
    exit 1
  }
  if (!is_hex40(hdr["source_revision"])) {
    print "source_revision must be 40-hex: " hdr["source_revision"] > "/dev/stderr"
    exit 1
  }
  if (hdr["release_tag"] == "" || hdr["version"] == "" || hdr["generated_at"] == "") {
    print "missing header metadata (release_tag/version/generated_at)" > "/dev/stderr"
    exit 1
  }
  if (nr < 1) {
    print "manifest contains zero rows" > "/dev/stderr"
    exit 1
  }

  for (q = 1; q <= nq; q++) {
    key = rcp[q, "archive_sha256"] "|" rcp[q, "platform"] "|" rcp[q, "abi"] "|" rcp[q, "criterion"]
    rcp_result[key] = rcp[q, "result"]
    rcp_count[key] = rcp[q, "executed_count"] + 0
    rcp_rev[key] = rcp[q, "source_revision"]
    rcp_route[key] = rcp[q, "route"]
    rcp_env[key] = rcp[q, "environment"]
    rcp_ev[key] = rcp[q, "evidence_ref"]
    rcp_seen[key] = 1
  }

  for (r = 1; r <= nr; r++) {
    prof = row[r, "profile"]
    plat = row[r, "platform"]
    abi = row[r, "abi"]
    var = row[r, "variant"]
    prod = row[r, "product_id"]
    st = row[r, "state"]

    if (prof != "bootstrap" && prof != "sdk" && prof != "optional-tools") {
      print "invalid profile on row " r ": " prof > "/dev/stderr"
      exit 1
    }
    if (st != "qualified" && st != "unqualified" && st != "missing" && st != "withdrawn") {
      print "invalid state on row " r ": " st > "/dev/stderr"
      exit 1
    }
    if (plat == "" || abi == "" || prod == "" || var == "") {
      print "missing identity tuple field on row " r > "/dev/stderr"
      exit 1
    }
    tuple_key = prod "|" prof "|" plat "|" abi "|" var
    if (seen_tuple[tuple_key]++) {
      print "duplicate row identity tuple: " tuple_key > "/dev/stderr"
      exit 1
    }

    if (st == "withdrawn") {
      if (row[r, "withdrawn_reason"] == "" || row[r, "withdrawn_reason"] == "none") {
        print "withdrawn row missing withdrawn_reason: " tuple_key > "/dev/stderr"
        exit 1
      }
    }

    if (st == "qualified") {
      sha = row[r, "sha256"]
      blen = row[r, "byte_length"] + 0
      aname = row[r, "asset_name"]
      aurl = row[r, "asset_url"]
      if (!is_hex64(sha)) {
        print "invalid qualified sha256 on " tuple_key ": " sha > "/dev/stderr"
        exit 1
      }
      if (blen <= 0) {
        print "byte_length must be > 0 on " tuple_key > "/dev/stderr"
        exit 1
      }
      if (aname == "" || aname == "none") {
        print "missing asset_name on " tuple_key > "/dev/stderr"
        exit 1
      }
      if (index(aurl, "https://github.com/ormastes/simple/releases/download/") != 1) {
        print "invalid asset_url origin on " tuple_key ": " aurl > "/dev/stderr"
        exit 1
      }

      if (prof == "sdk") {
        ph = row[r, "phase"]
        if (ph == "" || ph == "none" || tolower(ph) ~ /seed/) {
          print "invalid phase for qualified SDK on " tuple_key ": " ph > "/dev/stderr"
          exit 1
        }
        for (ci = 1; ci <= ncaps; ci++) {
          cf = cap_list[ci]
          cv = row[r, cf]
          if (cv == "" || cv == "none" || cv == "missing") {
            print "qualified SDK missing capability " cf " on " tuple_key > "/dev/stderr"
            exit 1
          }
        }
        for (gi = 1; gi <= ngates; gi++) {
          crit = gate_list[gi]
          rk = sha "|" plat "|" abi "|" crit
          if (!rcp_seen[rk]) {
            print "qualified SDK missing receipt " crit " for " tuple_key > "/dev/stderr"
            exit 1
          }
          if (rcp_result[rk] != "pass") {
            print "receipt " crit " result=" rcp_result[rk] " on " tuple_key > "/dev/stderr"
            exit 1
          }
          if (rcp_count[rk] < 1) {
            print "receipt " crit " executed_count<1 on " tuple_key > "/dev/stderr"
            exit 1
          }
          if (rcp_rev[rk] != hdr["source_revision"]) {
            print "receipt " crit " source_revision mismatch on " tuple_key > "/dev/stderr"
            exit 1
          }
          if (tolower(rcp_route[rk]) ~ /seed/) {
            print "receipt " crit " used seed fallback on " tuple_key > "/dev/stderr"
            exit 1
          }
        }
      }
    }

    mk = plat "|" abi "|" prof "|" var
    msha[mk] = row[r, "sha256"]
    mst[mk] = st
    mka = mk "|" row[r, "asset_name"]
    msha_a[mka] = row[r, "sha256"]
    mst_a[mka] = st
    tk = plat "|" abi "|" row[r, "triple"] "|" row[r, "tier"]
    if (!seen_target[tk]++) {
      ntargets++
      targets[ntargets] = tk
    }
    if (prof == "sdk") {
      nsdk++
      if (st == "qualified") nsdk_qual++
    } else if (prof == "bootstrap") {
      nboot++
      if (st == "qualified") nboot_qual++
    } else if (prof == "optional-tools") {
      nopt++
      if (st == "qualified" && prod == "simple-sdk-installer") {
        ik = plat "|" abi "|" var
        inst_url[ik] = row[r, "asset_url"]
        inst_name[ik] = row[r, "asset_name"]
        inst_sha[ik] = row[r, "sha256"]
        inst_len[ik] = row[r, "byte_length"]
        inst_seen[ik] = 1
      }
    }
  }

  # ---- Validate index ----
  isec = "hdr"; ne = 0
  while ((getline iline < INDEX_FILE) > 0) {
    sub(/\r$/, "", iline)
    if (iline ~ /^[ \t]*$/ || iline ~ /^[ \t]*#/) continue
    if (iline == "entries:") { isec = "entries"; continue }
    if (isec == "hdr") {
      pos = index(iline, ":")
      if (pos > 0) ihdr[trim(substr(iline, 1, pos - 1))] = trim(substr(iline, pos + 1))
    } else if (isec == "entries") {
      if (iline ~ /^  - /) { ne++; sub(/^  - /, "", iline) } else { sub(/^    /, "", iline) }
      pos = index(iline, ":")
      if (pos > 0 && ne > 0) ient[ne, trim(substr(iline, 1, pos - 1))] = trim(substr(iline, pos + 1))
    }
  }
  close(INDEX_FILE)

  if (ihdr["schema"] != "simple-downloads-index-v1") {
    print "invalid index schema: " ihdr["schema"] > "/dev/stderr"
    exit 1
  }
  if (ihdr["manifest_sha256"] != ACTUAL_SHA) {
    print "stale or tampered index manifest_sha256=" ihdr["manifest_sha256"] " actual=" ACTUAL_SHA > "/dev/stderr"
    exit 1
  }
  if (ihdr["release_tag"] != hdr["release_tag"] || ihdr["channel"] != hdr["channel"]) {
    print "index release_tag/channel mismatch against manifest" > "/dev/stderr"
    exit 1
  }
  for (e = 1; e <= ne; e++) {
    ek = ient[e, "platform"] "|" ient[e, "abi"] "|" ient[e, "profile"] "|" ient[e, "variant"]
    eka = ek "|" ient[e, "asset_name"]
    if (ient[e, "asset_name"] != "" && (eka in mst_a)) {
      if (mst_a[eka] != ient[e, "state"] || msha_a[eka] != ient[e, "archive_sha256"]) {
        print "index entry stale for " eka > "/dev/stderr"
        exit 1
      }
    } else if (!(ek in mst)) {
      print "index entry missing in manifest: " ek > "/dev/stderr"
      exit 1
    } else if (mst[ek] != ient[e, "state"] || msha[ek] != ient[e, "archive_sha256"]) {
      print "index entry stale for " ek > "/dev/stderr"
      exit 1
    }
  }

  # ---- Render HTML ----
  print "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\">" > OUT_HTML
  print "<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">" > OUT_HTML
  printf "<meta name=\"downloads-snapshot-version\" content=\"%s\">\n", esc(hdr["version"]) > OUT_HTML
  printf "<meta name=\"downloads-snapshot-tag\" content=\"%s\">\n", esc(hdr["release_tag"]) > OUT_HTML
  printf "<meta name=\"downloads-snapshot-date\" content=\"%s\">\n", esc(hdr["generated_at"]) > OUT_HTML
  print "<title>simply — Simple Downloads</title>" > OUT_HTML
  print "<link rel=\"stylesheet\" href=\"../glass.css\">" > OUT_HTML
  print "<style>" > OUT_HTML
  print ".dl-summary { display: flex; flex-wrap: wrap; gap: 0.6rem; margin-top: 0.8rem; }" > OUT_HTML
  print ".dl-pill { padding: 0.25rem 0.65rem; border-radius: 999px; font-size: 0.82rem; background: var(--proof-bg); border: 1px solid var(--card-border); }" > OUT_HTML
  print ".dl-controls { display: flex; flex-wrap: wrap; gap: 0.8rem 1.2rem; align-items: end; margin: 0.8rem 0; }" > OUT_HTML
  print ".dl-control { display: flex; flex-direction: column; gap: 0.25rem; min-width: 12rem; flex: 1 1 12rem; }" > OUT_HTML
  print ".dl-control label { font-size: 0.82rem; font-weight: 600; color: var(--muted); }" > OUT_HTML
  print ".dl-control select { padding: 0.45rem 0.6rem; border-radius: 0.5rem; border: 1px solid var(--card-border); background: var(--proof-bg); color: var(--text); font: inherit; }" > OUT_HTML
  print ".dl-targets { display: flex; flex-wrap: wrap; gap: 0.45rem; margin-top: 0.6rem; }" > OUT_HTML
  print ".dl-target-chip { font-size: 0.78rem; padding: 0.2rem 0.55rem; border-radius: 0.45rem; border: 1px solid var(--card-border); background: var(--proof-bg); color: var(--text); text-decoration: none; }" > OUT_HTML
  print ".dl-rows { display: grid; gap: 1rem; margin-top: 0.8rem; }" > OUT_HTML
  print ".dl-row, .dl-split-row { padding: 1rem 1.1rem; border-radius: 14px; border: 1px solid var(--card-border); background: var(--proof-bg); }" > OUT_HTML
  print ".dl-row-head { display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: 0.5rem; margin-bottom: 0.6rem; }" > OUT_HTML
  print ".dl-row-head h3 { margin: 0; font-size: 1.05rem; }" > OUT_HTML
  print ".dl-meta { margin: 0.4rem 0; display: grid; grid-template-columns: minmax(9rem, 1fr) minmax(0, 3fr); gap: 0.35rem 0.9rem; font-size: 0.88rem; }" > OUT_HTML
  print ".dl-meta dt { color: var(--muted); font-weight: 600; }" > OUT_HTML
  print ".dl-meta dd { margin: 0; min-width: 0; overflow-wrap: anywhere; }" > OUT_HTML
  print ".dl-btn { display: inline-block; padding: 0.55rem 0.9rem; border-radius: 0.6rem; font-weight: 600; text-decoration: none; margin: 0.4rem 0.5rem 0.4rem 0; }" > OUT_HTML
  if ((nsdk_qual + 0) > 0) {
    print ".dl-btn-sdk-qualified { background: var(--ok); color: #ffffff; border: 1px solid var(--ok); }" > OUT_HTML
    print ".st-sdk-qualified { background: color-mix(in srgb, var(--ok) 18%, transparent); color: var(--ok); }" > OUT_HTML
  }
  print ".dl-btn-bootstrap { background: transparent; color: var(--accent); border: 1px solid var(--accent); }" > OUT_HTML
  print ".st-bootstrap-ready { background: color-mix(in srgb, var(--accent) 18%, transparent); color: var(--accent); }" > OUT_HTML
  print ".st-withdrawn { background: color-mix(in srgb, var(--bad) 18%, transparent); color: var(--bad); }" > OUT_HTML
  print ".dl-cmd { display: block; padding: 0.55rem 0.75rem; border-radius: 0.5rem; background: var(--card); border: 1px solid var(--card-border); font-family: ui-monospace, monospace; font-size: 0.84rem; margin: 0.4rem 0; }" > OUT_HTML
  print ".dl-hidden { display: none; }" > OUT_HTML
  print "@media (max-width: 40rem) { .dl-meta { grid-template-columns: minmax(0, 1fr); } }" > OUT_HTML
  print "</style></head><body class=\"detail\"><main>" > OUT_HTML

  print "<nav aria-label=\"Breadcrumb\"><a href=\"../index.html\">Simply</a> / <a href=\"../projects.html\">Projects</a> / <a href=\"../tools.html\">Tools</a> / <span aria-current=\"page\">Downloads</span></nav>" > OUT_HTML
  print "<header class=\"hero\">" > OUT_HTML
  printf "<p class=\"eyebrow\">Simple Downloads Contract (<code>%s</code>) · channel: <code>%s</code> · status: <code>%s</code></p>\n", esc(hdr["schema"]), esc(hdr["channel"]), esc(hdr["release_status"]) > OUT_HTML
  print "<h1>Simple Downloads</h1>" > OUT_HTML
  printf "<p>Release <code>%s</code> (version <code>%s</code>) at source revision <a href=\"https://github.com/ormastes/simple/commit/%s\"><code>%s</code></a>.</p>\n", esc(hdr["release_tag"]), esc(hdr["version"]), esc(hdr["source_revision"]), esc(hdr["source_revision"]) > OUT_HTML
  print "<p><strong>Developer SDK</strong> and <strong>Bootstrap RC</strong> are strictly separate profiles. A Bootstrap RC artifact is a compiler rebuild binary only and never substitutes for a qualified Developer SDK.</p>" > OUT_HTML
  printf "<div class=\"dl-summary\"><span class=\"dl-pill\">Qualified Developer SDK rows: <strong>%d</strong> / %d</span><span class=\"dl-pill\">Qualified Bootstrap RC rows: <strong>%d</strong> / %d</span><span class=\"dl-pill\">Manifest SHA-256: <code>%s</code></span></div>\n", (nsdk_qual + 0), (nsdk + 0), (nboot_qual + 0), (nboot + 0), esc(ACTUAL_SHA) > OUT_HTML
  print "</header>" > OUT_HTML

  # ---- Manual OS / arch / ABI target selector ----
  print "<section class=\"card\" id=\"target-selector\" aria-label=\"Manual OS, architecture, and ABI selector\">" > OUT_HTML
  print "<h2>Manual target selector <span class=\"pct\">No silent ABI or profile fallback</span></h2>" > OUT_HTML
  print "<p>Select an exact <code>(platform, abi)</code> and tier manually. Windows GNU (<code>windows-x86_64</code>, <code>abi: gnu</code>) and Windows MSVC (<code>windows-x86_64-msvc</code>, <code>abi: msvc</code>) are distinct targets with separate ABIs and receipts. Stable and experimental tiers are labeled explicitly.</p>" > OUT_HTML
  print "<div class=\"dl-controls\">" > OUT_HTML
  print "<div class=\"dl-control\"><label for=\"dl-target-select\">Target OS / Arch / ABI</label><select id=\"dl-target-select\">" > OUT_HTML
  print "<option value=\"all\">All targets (" ntargets ")</option>" > OUT_HTML
  for (t = 1; t <= ntargets; t++) {
    split(targets[t], tp, "|")
    printf "<option value=\"%s|%s\">%s · abi=%s · %s (%s)</option>\n", esc(tp[1]), esc(tp[2]), esc(tp[1]), esc(tp[2]), esc(tp[4]), esc(tp[3]) > OUT_HTML
  }
  print "</select></div>" > OUT_HTML
  print "<div class=\"dl-control\"><label for=\"dl-tier-select\">Support tier</label><select id=\"dl-tier-select\"><option value=\"all\">All tiers (stable + experimental)</option><option value=\"stable\">stable</option><option value=\"experimental\">experimental</option></select></div>" > OUT_HTML
  print "<div class=\"dl-control\"><label for=\"dl-profile-select\">Package profile</label><select id=\"dl-profile-select\"><option value=\"all\">All profiles</option><option value=\"sdk\">Developer SDK (sdk)</option><option value=\"bootstrap\">Bootstrap RC (bootstrap)</option></select></div>" > OUT_HTML
  print "</div>" > OUT_HTML
  print "<div class=\"dl-targets\" aria-label=\"Declared target inventory\">" > OUT_HTML
  for (t = 1; t <= ntargets; t++) {
    split(targets[t], tp, "|")
    printf "<span class=\"dl-target-chip\"><strong>%s</strong> · <code>%s</code> · %s</span>\n", esc(tp[1]), esc(tp[2]), esc(tp[4]) > OUT_HTML
  }
  print "</div></section>" > OUT_HTML

  # ---- Section 1: Developer SDK ----
  print "<section class=\"card\" id=\"developer-sdk\">" > OUT_HTML
  printf "<h2>Developer SDK <span class=\"pct\">%d qualified / %d declared</span></h2>\n", (nsdk_qual + 0), (nsdk + 0) > OUT_HTML
  print "<p>A Developer SDK row reaches <code>qualified</code> only when all 10 required capabilities (including <code>cap_scv_local</code>) are packaged and all 6 clean-install gates pass against that exact archive SHA-256 with no seed fallback or gateway requirement.</p>" > OUT_HTML
  if ((nsdk + 0) == 0) {
    print "<p class=\"noev\">No Developer SDK rows are declared in this manifest. Check the Bootstrap RC section below if you need a Phase Ladder compiler rebuild artifact.</p>" > OUT_HTML
  } else {
    print "<div class=\"dl-rows\">" > OUT_HTML
    for (r = 1; r <= nr; r++) {
      if (row[r, "profile"] != "sdk") continue
      st = row[r, "state"]
      plat = row[r, "platform"]
      abi = row[r, "abi"]
      tier = row[r, "tier"]
      triple = row[r, "triple"]
      sha = row[r, "sha256"]
      aurl = row[r, "asset_url"]
      aname = row[r, "asset_name"]
      qref = row[r, "qualification_ref"]
      printf "<article class=\"dl-row\" id=\"row-%s\" data-profile=\"sdk\" data-platform=\"%s\" data-abi=\"%s\" data-tier=\"%s\" data-state=\"%s\">\n", esc(row[r, "id"]), esc(plat), esc(abi), esc(tier), esc(st) > OUT_HTML
      printf "<div class=\"dl-row-head\"><h3><code>%s</code> · <code>abi=%s</code> · %s tier</h3>", esc(plat), esc(abi), esc(tier) > OUT_HTML
      ik = plat "|" abi "|" row[r, "variant"]
      if (st == "qualified") {
        print "<span class=\"st st-sdk-qualified\">qualified Developer SDK</span></div>" > OUT_HTML
        if (inst_seen[ik]) {
          printf "<p><a class=\"dl-btn dl-btn-sdk-qualified\" href=\"%s\">Download Developer SDK (%s)</a> <a class=\"dl-btn dl-btn-bootstrap\" href=\"%s\">Download Windows Installer (.msi)</a></p>\n", safe_href(aurl), esc(aname), safe_href(inst_url[ik]) > OUT_HTML
        } else {
          printf "<p><a class=\"dl-btn dl-btn-sdk-qualified\" href=\"%s\">Download Developer SDK (%s)</a></p>\n", safe_href(aurl), esc(aname) > OUT_HTML
        }
        printf "<p>Pinned SPM install command (exact target and ABI):</p><code class=\"dl-cmd\">spm simple install --profile=sdk --channel=%s --tag=%s --platform=%s --abi=%s</code>\n", esc(hdr["channel"]), esc(hdr["release_tag"]), esc(plat), esc(abi) > OUT_HTML
        if (plat == "windows-x86_64-msvc") {
          print "<p>Windows MSVC setup (requires Visual Studio Build Tools (MSVC) and Windows SDK):</p>" > OUT_HTML
          printf "<code class=\"dl-cmd\">call \"%%ProgramFiles(x86)%%\\Microsoft Visual Studio\\2022\\BuildTools\\VC\\Auxiliary\\Build\\vcvars64.bat\"&#10;certutil -hashfile %s SHA256&#10;simple doctor</code>\n", esc(aname) > OUT_HTML
        }
      } else if (st == "withdrawn") {
        print "<span class=\"st st-withdrawn\">withdrawn</span></div>" > OUT_HTML
        printf "<p><strong>Withdrawn — do not install.</strong> Reason: <code>%s</code>. Superseded by: <code>%s</code>.</p>\n", esc(row[r, "withdrawn_reason"]), esc(row[r, "superseded_by"]) > OUT_HTML
      } else if (st == "unqualified") {
        print "<span class=\"st st-source_present\">unqualified</span></div>" > OUT_HTML
        print "<p>Not qualified for Developer SDK installation yet.</p>" > OUT_HTML
      } else {
        print "<span class=\"st st-unproven\">missing</span></div>" > OUT_HTML
        print "<p>No qualified Developer SDK archive is published for this target/ABI yet.</p>" > OUT_HTML
      }
      print "<dl class=\"dl-meta\">" > OUT_HTML
      printf "<dt>Row ID</dt><dd><code>%s</code></dd>\n", esc(row[r, "id"]) > OUT_HTML
      printf "<dt>Target triple &amp; ABI</dt><dd><code>%s</code> (<code>abi=%s</code>, tier: <code>%s</code>, variant: <code>%s</code>)</dd>\n", esc(triple), esc(abi), esc(tier), esc(row[r, "variant"]) > OUT_HTML
      printf "<dt>Phase &amp; runtime ABI</dt><dd>phase <code>%s</code> · runtime ABI <code>%s</code> · stdlib <code>%s</code></dd>\n", esc(row[r, "phase"]), esc(row[r, "runtime_abi"]), esc(row[r, "stdlib_id"]) > OUT_HTML
      printf "<dt>Asset &amp; byte size</dt><dd><code>%s</code> · %s</dd>\n", esc(aname), esc(human_bytes(row[r, "byte_length"])) > OUT_HTML
      printf "<dt>SHA-256</dt><dd><code>%s</code></dd>\n", esc(sha) > OUT_HTML
      if (st == "qualified" && inst_seen[ik]) {
        printf "<dt>Windows Installer (.msi)</dt><dd><a href=\"%s\"><code>%s</code></a> · %s · SHA-256: <code>%s</code></dd>\n", safe_href(inst_url[ik]), esc(inst_name[ik]), esc(human_bytes(inst_len[ik])), esc(inst_sha[ik]) > OUT_HTML
      }
      printf "<dt>Host prerequisites</dt><dd><code>%s</code></dd>\n", esc(row[r, "host_prerequisites"]) > OUT_HTML
      if (qref ~ /^https:\/\//) {
        printf "<dt>Qualification ref</dt><dd><a href=\"%s\"><code>%s</code></a></dd>\n", safe_href(qref), esc(qref) > OUT_HTML
      } else {
        printf "<dt>Qualification ref</dt><dd><code>%s</code></dd>\n", esc(qref) > OUT_HTML
      }
      mcaps = missing_caps_summary(r)
      if (mcaps == "") {
        print "<dt>SDK capabilities</dt><dd>All 10 required capabilities packaged (including <code>cap_scv_local</code>)</dd>" > OUT_HTML
      } else {
        printf "<dt>Missing capabilities</dt><dd><code>%s</code></dd>\n", esc(mcaps) > OUT_HTML
      }
      if (st == "qualified") {
        printf "<dt>Clean-install receipts</dt><dd>" > OUT_HTML
        for (gi = 1; gi <= ngates; gi++) {
          crit = gate_list[gi]
          rk = sha "|" plat "|" abi "|" crit
          printf "%s<code>%s</code>=%s (%d checks, <a href=\"%s\">evidence</a>)", (gi > 1 ? " · " : ""), esc(crit), esc(rcp_result[rk]), rcp_count[rk], safe_href(rcp_ev[rk]) > OUT_HTML
        }
        print "</dd>" > OUT_HTML
      }
      print "</dl></article>" > OUT_HTML
    }
    print "</div>" > OUT_HTML
  }
  print "</section>" > OUT_HTML

  # ---- Section 2: Bootstrap RC (not the Developer SDK) ----
  print "<section class=\"card\" id=\"bootstrap-rc\">" > OUT_HTML
  printf "<h2>Bootstrap RC (not the Developer SDK) <span class=\"pct\">%d qualified / %d declared</span></h2>\n", (nboot_qual + 0), (nboot + 0) > OUT_HTML
  print "<p>Bootstrap RC packages contain a Phase Ladder compiler rebuild binary and core stdlib for compiler bring-up only. They are <strong>not</strong> the Developer SDK and do not provide packaged SPM, local SCV, build/test runners, interpreter, loader, or doctor tooling.</p>" > OUT_HTML
  if ((nboot + 0) == 0) {
    print "<p class=\"noev\">No Bootstrap RC rows are declared in this manifest.</p>" > OUT_HTML
  } else {
    print "<div class=\"dl-rows\">" > OUT_HTML
    for (r = 1; r <= nr; r++) {
      if (row[r, "profile"] != "bootstrap") continue
      st = row[r, "state"]
      plat = row[r, "platform"]
      abi = row[r, "abi"]
      tier = row[r, "tier"]
      triple = row[r, "triple"]
      sha = row[r, "sha256"]
      aurl = row[r, "asset_url"]
      aname = row[r, "asset_name"]
      qref = row[r, "qualification_ref"]
      printf "<article class=\"dl-row\" id=\"row-%s\" data-profile=\"bootstrap\" data-platform=\"%s\" data-abi=\"%s\" data-tier=\"%s\" data-state=\"%s\">\n", esc(row[r, "id"]), esc(plat), esc(abi), esc(tier), esc(st) > OUT_HTML
      printf "<div class=\"dl-row-head\"><h3><code>%s</code> · <code>abi=%s</code> · %s tier</h3>", esc(plat), esc(abi), esc(tier) > OUT_HTML
      if (st == "qualified") {
        print "<span class=\"st st-bootstrap-ready\">bootstrap RC (not Developer SDK)</span></div>" > OUT_HTML
        printf "<p><a class=\"dl-btn dl-btn-bootstrap\" href=\"%s\">Download Bootstrap RC (%s)</a></p>\n", safe_href(aurl), esc(aname) > OUT_HTML
      } else if (st == "withdrawn") {
        print "<span class=\"st st-withdrawn\">withdrawn</span></div>" > OUT_HTML
        printf "<p><strong>Withdrawn — do not install.</strong> Reason: <code>%s</code>. Superseded by: <code>%s</code>.</p>\n", esc(row[r, "withdrawn_reason"]), esc(row[r, "superseded_by"]) > OUT_HTML
      } else {
        print "<span class=\"st st-unproven\">missing</span></div>" > OUT_HTML
        print "<p>No Bootstrap RC archive is published for this target/ABI in this release.</p>" > OUT_HTML
      }
      print "<dl class=\"dl-meta\">" > OUT_HTML
      printf "<dt>Row ID</dt><dd><code>%s</code></dd>\n", esc(row[r, "id"]) > OUT_HTML
      printf "<dt>Target triple &amp; ABI</dt><dd><code>%s</code> (<code>abi=%s</code>, tier: <code>%s</code>, variant: <code>%s</code>)</dd>\n", esc(triple), esc(abi), esc(tier), esc(row[r, "variant"]) > OUT_HTML
      printf "<dt>Phase &amp; runtime ABI</dt><dd>phase <code>%s</code> · runtime ABI <code>%s</code> · stdlib <code>%s</code></dd>\n", esc(row[r, "phase"]), esc(row[r, "runtime_abi"]), esc(row[r, "stdlib_id"]) > OUT_HTML
      printf "<dt>Asset &amp; byte size</dt><dd><code>%s</code> · %s</dd>\n", esc(aname), esc(human_bytes(row[r, "byte_length"])) > OUT_HTML
      printf "<dt>SHA-256</dt><dd><code>%s</code></dd>\n", esc(sha) > OUT_HTML
      printf "<dt>Host prerequisites</dt><dd><code>%s</code></dd>\n", esc(row[r, "host_prerequisites"]) > OUT_HTML
      if (qref ~ /^https:\/\//) {
        printf "<dt>Qualification ref</dt><dd><a href=\"%s\"><code>%s</code></a></dd>\n", safe_href(qref), esc(qref) > OUT_HTML
      } else {
        printf "<dt>Qualification ref</dt><dd><code>%s</code></dd>\n", esc(qref) > OUT_HTML
      }
      mcaps = missing_caps_summary(r)
      printf "<dt>Missing SDK capabilities</dt><dd><code>%s</code></dd>\n", esc(mcaps == "" ? "none" : mcaps) > OUT_HTML
      print "</dl></article>" > OUT_HTML
    }
    print "</div>" > OUT_HTML
  }
  print "</section>" > OUT_HTML

  if ((nopt + 0) > 0) {
    print "<section class=\"card\" id=\"optional-tools\">" > OUT_HTML
    printf "<h2>Optional Tools <span class=\"pct\">%d declared</span></h2>\n", (nopt + 0) > OUT_HTML
    print "<div class=\"dl-rows\">" > OUT_HTML
    for (r = 1; r <= nr; r++) {
      if (row[r, "profile"] != "optional-tools") continue
      st = row[r, "state"]
      aurl = row[r, "asset_url"]
      aname = row[r, "asset_name"]
      printf "<article class=\"dl-row\" id=\"row-%s\" data-profile=\"optional-tools\" data-platform=\"%s\" data-abi=\"%s\" data-tier=\"%s\" data-state=\"%s\">\n", esc(row[r, "id"]), esc(row[r, "platform"]), esc(row[r, "abi"]), esc(row[r, "tier"]), esc(st) > OUT_HTML
      printf "<div class=\"dl-row-head\"><h3><code>%s</code> · <code>abi=%s</code></h3><span class=\"st st-declared\">%s</span></div>\n", esc(row[r, "platform"]), esc(row[r, "abi"]), esc(st) > OUT_HTML
      if (st == "qualified" && aurl ~ /^https:\/\//) {
        printf "<p><a class=\"dl-btn dl-btn-bootstrap\" href=\"%s\">Download (%s)</a></p>\n", safe_href(aurl), esc(aname) > OUT_HTML
      }
      printf "<p>Asset: <code>%s</code> · SHA-256: <code>%s</code></p></article>\n", esc(aname), esc(row[r, "sha256"]) > OUT_HTML
    }
    print "</div></section>" > OUT_HTML
  }

  # ---- Offline verification & simple doctor ----
  print "<section class=\"card\" id=\"verify-offline\">" > OUT_HTML
  print "<h2>Offline SHA-256 Verification &amp; <code>simple doctor</code></h2>" > OUT_HTML
  print "<p>Always verify the downloaded archive SHA-256 offline against the manifest digest above before extracting or executing:</p>" > OUT_HTML
  print "<code class=\"dl-cmd\"># Linux&#10;sha256sum &lt;asset_name&gt;&#10;&#10;# macOS&#10;shasum -a 256 &lt;asset_name&gt;&#10;&#10;# Windows (PowerShell)&#10;Get-FileHash &lt;asset_name&gt; -Algorithm SHA256</code>" > OUT_HTML
  print "<p>On a qualified Developer SDK installation, run <code>simple doctor</code> to verify the compiler, runtime/stdlib, host linker prerequisites, build/test runners, and local SCV inventory offline (no gateway server required).</p>" > OUT_HTML
  print "</section>" > OUT_HTML

  # ---- Split ecosystem package channels ----
  while ((getline shtml < SPLIT_HTML_FILE) > 0) {
    print shtml > OUT_HTML
  }
  close(SPLIT_HTML_FILE)

  printf "<footer>Generated by <code>scripts/downloads_page.sh</code> from <code>%s</code> (generated_at: <code>%s</code>, manifest_sha256: <code>%s</code>). · <a href=\"../index.html\">Capability dashboard</a> · <a href=\"../tools.html\">Source tool inventory</a></footer>\n", esc(hdr["schema"]), esc(hdr["generated_at"]), esc(ACTUAL_SHA) > OUT_HTML
  print "<script>(function(){" > OUT_HTML
  print "var ts=document.getElementById(\"dl-target-select\"),rs=document.getElementById(\"dl-tier-select\"),ps=document.getElementById(\"dl-profile-select\");" > OUT_HTML
  print "if(!ts||!rs||!ps)return;" > OUT_HTML
  print "function apply(){var tv=ts.value,rv=rs.value,pv=ps.value,rows=document.querySelectorAll(\".dl-row\");" > OUT_HTML
  print "for(var i=0;i<rows.length;i++){var el=rows[i],tp=el.getAttribute(\"data-platform\")+\"|\"+el.getAttribute(\"data-abi\"),tr=el.getAttribute(\"data-tier\"),pr=el.getAttribute(\"data-profile\");" > OUT_HTML
  print "var ok=(tv===\"all\"||tv===tp)&&(rv===\"all\"||rv===tr)&&(pv===\"all\"||pv===pr);el.classList.toggle(\"dl-hidden\",!ok);}}" > OUT_HTML
  print "ts.addEventListener(\"change\",apply);rs.addEventListener(\"change\",apply);ps.addEventListener(\"change\",apply);" > OUT_HTML
  print "})();</script>" > OUT_HTML
  print "</main></body></html>" > OUT_HTML
  close(OUT_HTML)
}
' "$MANIFEST_FILE" 2>"$TMP_DIR/err.log"; then
  _err=$(cat "$TMP_DIR/err.log" 2>/dev/null || true)
  [ -n "$_err" ] || _err="manifest or index validation failed"
  fail_with_retention "$_err"
fi

OUT_DIR=$(dirname -- "$OUT_FILE")
mkdir -p "$OUT_DIR"
mv "$TMP_DIR/index.html" "$OUT_FILE"
echo "PASS: rendered $OUT_FILE (manifest_sha256=$ACTUAL_MANIFEST_SHA)"
