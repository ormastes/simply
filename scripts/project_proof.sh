#!/bin/sh
# Offline, fail-closed project-proof verifier and static Projects-page renderer.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
catalog="$root/data/projects.sdn"
receipts="$root/data/project_proofs"
observations="$root/data/project_observations.sdn"
split_packages="$root/data/split_packages.sdn"
release="$root/data/simple_release.sdn"
output="$root/docs/projects.html"
case "${1:-render}" in render) ;; *) echo "usage: $0 [render]" >&2; exit 2;; esac
field() { sed -n "s/^$2=//p" "$1"; }
# Command substitution discards trailing newlines, so count the source lines
# directly: duplicated keys must invalidate a receipt.
one() { [ "$(grep -c "^$2=" "$1" || true)" -eq 1 ] && field "$1" "$2"; }
safe_text() { printf '%s' "$1" | grep -Eq '^[[:alnum:]_./:=,@+ -]+$'; }
# Parse and round-trip a canonical UTC timestamp. A round-trip is required so
# date cannot silently normalize malformed calendar values such as 2026-02-30.
iso_epoch() {
  value=$1
  printf '%s' "$value" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$' || return 1
  parsed=$(date -u -d "$value" +%s 2>/dev/null) || return 1
  [ "$(date -u -d "@$parsed" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null)" = "$value" ] || return 1
  printf '%s' "$parsed"
}
release_repo=$(one "$release" repository); release_tag=$(one "$release" tag); release_commit=$(one "$release" commit)
[ "$release_repo" = https://github.com/ormastes/simple ] && [ "$release_tag" = rc-1.0.0-rc.84 ] && printf '%s' "$release_commit" | grep -Eq '^[0-9a-f]{40}$' || exit 2
proof_now=${PROOF_NOW:-$(date -u +%Y-%m-%dT%H:%M:%SZ)}
now_epoch=$(iso_epoch "$proof_now") || { echo "FAIL: invalid PROOF_NOW: $proof_now" >&2; exit 2; }
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fatal=0
rejected=0
# Validate identity/path fields before creating any route. The same verified
# receipt projection below serves index rows and detail pages.
if ! awk -F'|' '
  /^#/ || /^[[:space:]]*$/ { next }
  NF != 4 || $1 !~ /^[[:alnum:]][[:alnum:]_.-]*$/ ||
  $2 !~ /^https:\/\/github[.]com\/ormastes\/[[:alnum:]_.-]+$/ ||
  $3 !~ /^[[:alnum:]][[:alnum:]_.\/-]*$/ ||
  $4 !~ /^[A-Z][0-9][0-9](,[A-Z][0-9][0-9])*$/ || seen[$1]++ { bad=1 }
  { count++ }
  END { exit (bad || !count) }
' "$catalog"; then
  echo 'FAIL: invalid or duplicate project catalog identity' >&2
  exit 1
fi
if ! awk -F'|' 'NR==FNR { if ($1 !~ /^#/) known[$1]=1; next }
  /^#/ || /^[[:space:]]*$/ { next }
  { n=split($4,caps,","); for(i=1;i<=n;i++) if (!(caps[i] in known)) bad=1 }
  END { exit bad }
' "$root/data/registry.sdn" "$catalog"; then
  echo 'FAIL: unknown project capability identity' >&2
  exit 1
fi
groups="$root/data/project_groups.sdn"
# Every catalog project belongs to exactly one fixed group; fail closed otherwise.
if ! awk -F'|' 'NR==FNR { if ($1 !~ /^#/ && $1 !~ /^[[:space:]]*$/) cat[$1]=1; next }
  /^#/ || /^[[:space:]]*$/ { next }
  NF != 3 || !($1 in cat) || seen[$1]++ ||
  $2 !~ /^(language-sdk|developer-tools|systems-hardware|applications|libraries-examples)$/ ||
  ($3 != "-" && $3 !~ /^[[:alnum:]][[:alnum:]_.\/-]*$/) { bad=1 }
  { n++ }
  END { for (i in cat) if (!(i in seen)) bad=1; exit (bad || !n) }
' "$catalog" "$groups"; then
  echo 'FAIL: project groups must cover each catalog project exactly once' >&2
  exit 1
fi
if [ -L "$split_packages" ] || [ ! -f "$split_packages" ]; then
  echo 'FAIL: missing or invalid split package catalog' >&2
  exit 1
fi
if ! awk -F'|' 'NR==FNR { if ($1 !~ /^#/ && $1 !~ /^[[:space:]]*$/) cat[$1]=$2; next }
  /^#/ || /^[[:space:]]*$/ { next }
  NF != 8 || !($1 in cat) || seen[$1]++ || $2 != cat[$1] ||
  $3 != ("spm install " $1) || $4 != "available" ||
  ($5 != "available" && $5 != "pending_tag" && $5 != "pending_release_assets") ||
  ($5 == "available" && ($6 == "" || $6 == "none")) ||
  ($6 != "none" && $6 !~ /^[[:alnum:]][[:alnum:]._-]*$/) ||
  $7 != ("@ormastes/" $1) || $8 != "pending_admission" { bad=1 }
  { n++ }
  END { exit (bad || !n) }
' "$catalog" "$split_packages"; then
  echo 'FAIL: invalid split package catalog' >&2
  exit 1
fi
group_field() { awk -F'|' -v id="$1" -v n="$2" '$1 == id { print $n }' "$groups"; }
group_title() {
  case "$1" in
    language-sdk) printf '%s' 'Language &amp; SDK';; developer-tools) printf '%s' 'Developer Tools';;
    systems-hardware) printf '%s' 'Systems &amp; Hardware';; applications) printf '%s' 'Applications';;
    libraries-examples) printf '%s' 'Libraries &amp; Examples';;
  esac
}
simple_src=https://github.com/ormastes/simple/tree/main
mkdir -p "$tmp/projects"
: > "$tmp/project-ids"
html_text() { sed 's/\&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/"/\&quot;/g'; }
# Source-example evidence is independent of release proof/installation.
# Admit only fixed, versioned media paths and matched hashes; never promote state.
render_capture() {
  cap_receipt="$root/data/project_captures/$id.sdn"
  if [ -L "$root/data/project_captures" ] || [ ! -d "$root/data/project_captures" ] || [ -L "$cap_receipt" ] || [ ! -f "$cap_receipt" ]; then
    rejected=1
    printf '%s\n' '<p>Source capture rejected: receipt is not a regular non-symlink file. No release-qualified themed capture is recorded.</p>'
    return
  fi
  cap_valid=1
  for cap_key in schema project repository commit fixture fixture_kind fixture_sha256 workflow capture_kind platform producer sdk package artifact_kind artifact_sha256 theme_revision theme_sha256 theme viewport result exit checked_at media_sha256 transcript_sha256 raw_transcript_sha256 browser capture_template_sha256 alt command_configure command_build command_run; do
    if cap_value=$(one "$cap_receipt" "$cap_key") && [ -n "$cap_value" ]; then
      # Store only this fixed key set, never evaluate receipt text.
      case "$cap_key" in
        schema) cap_schema=$cap_value;; project) cap_project=$cap_value;; repository) cap_repo=$cap_value;;
        commit) cap_commit=$cap_value;; fixture) cap_fixture=$cap_value;;
        fixture_kind) cap_fixture_kind=$cap_value;; fixture_sha256) cap_fixture_digest=$cap_value;; workflow) cap_workflow=$cap_value;;
        capture_kind) cap_kind=$cap_value;; platform) cap_platform=$cap_value;; producer) cap_producer=$cap_value;;
        sdk) cap_sdk=$cap_value;; package) cap_package=$cap_value;; artifact_kind) cap_artifact_kind=$cap_value;; artifact_sha256) cap_artifact=$cap_value;;
        theme_revision) cap_theme_revision=$cap_value;; theme_sha256) cap_theme_digest=$cap_value;;
        theme) cap_theme=$cap_value;; viewport) cap_viewport=$cap_value;; result) cap_result=$cap_value;;
        exit) cap_exit=$cap_value;; checked_at) cap_checked=$cap_value;; media_sha256) cap_image_digest=$cap_value;;
        transcript_sha256) cap_text_digest=$cap_value;; raw_transcript_sha256) cap_raw_digest=$cap_value;;
        browser) cap_browser=$cap_value;; capture_template_sha256) cap_template_digest=$cap_value;;
        alt) cap_alt=$cap_value;; command_configure) cap_configure=$cap_value;;
        command_build) cap_build=$cap_value;; command_run) cap_run=$cap_value;;
      esac
    else cap_valid=0
    fi
  done
  if [ "$cap_valid" -eq 1 ]; then
    if [ "$visibility" != public ] || [ "$cap_schema" != project-source-capture-v1 ] ||
       [ "$cap_project" != "$id" ] || [ "$cap_repo" != "$repo" ] ||
       [ "$cap_sdk" != not-applicable ] ||
       [ "$cap_package" != source-example ] || [ "$cap_result" != passed ] || [ "$cap_exit" != 0 ] ||
       ! printf '%s' "$cap_commit" | grep -Eq '^[0-9a-f]{40}$' ||
       ! printf '%s' "$cap_theme_revision" | grep -Eq '^[0-9a-f]{40}$' ||
       ! printf '%s' "$cap_fixture" | grep -Eq '^[[:alnum:]_][[:alnum:]_.-]*(/[[:alnum:]_][[:alnum:]_.-]*)*$' ||
       [ "$cap_viewport" != 1280x900 ] ||
       ! iso_epoch "$cap_checked" >/dev/null; then cap_valid=0; fi
    case "$cap_theme" in light|dark) ;; *) cap_valid=0;; esac
    case "$cap_kind" in rendered-pty-transcript|rendered-pty-screen) ;; *) cap_valid=0;; esac
    if [ "$cap_kind" = rendered-pty-screen ]; then
      for cap_key in producer_binary_sha256 headless_raw_sha256; do
        if ! cap_value=$(one "$cap_receipt" "$cap_key") ||
           ! printf '%s' "$cap_value" | grep -Eq '^[0-9a-f]{64}$'; then cap_valid=0; fi
      done
    fi
    case "$cap_artifact_kind" in built-executable|source-archive) ;; *) cap_valid=0;; esac
    case "$cap_fixture_kind" in
      repository) [ "$cap_fixture_digest" = not-applicable ] || cap_valid=0;;
      synthetic) printf '%s' "$cap_fixture_digest" | grep -Eq '^[0-9a-f]{64}$' || cap_valid=0;;
      *) cap_valid=0;;
    esac
    for cap_digest in "$cap_artifact" "$cap_theme_digest" "$cap_image_digest" "$cap_text_digest" "$cap_raw_digest" "$cap_template_digest"; do
      printf '%s' "$cap_digest" | grep -Eq '^[0-9a-f]{64}$' || cap_valid=0
    done
    for cap_value in "$cap_fixture" "$cap_workflow" "$cap_platform" "$cap_producer" "$cap_browser" "$cap_alt" "$cap_configure" "$cap_build" "$cap_run"; do
      safe_text "$cap_value" || cap_valid=0
    done
  fi
  if [ "$cap_valid" -eq 1 ]; then
    cap_media="media/project-captures/$id/$cap_commit"
    cap_dir="$root/docs/$cap_media"
    if [ -L "$root/docs/media" ] || [ -L "$root/docs/media/project-captures" ] ||
       [ -L "$root/docs/media/project-captures/$id" ] || [ -L "$cap_dir" ] ||
       [ -L "$cap_dir/terminal.png" ] || [ -L "$cap_dir/workflow.txt" ] || [ -L "$cap_dir/glass.css" ] || [ -L "$cap_dir/capture-template.html.txt" ] ||
       [ ! -f "$cap_dir/terminal.png" ] || [ ! -f "$cap_dir/workflow.txt" ] || [ ! -f "$cap_dir/glass.css" ] || [ ! -f "$cap_dir/capture-template.html.txt" ] ||
       [ "$(sha256sum "$cap_dir/capture-template.html.txt" | cut -d' ' -f1)" != "$cap_template_digest" ] ||
       [ "$(sha256sum "$cap_dir/glass.css" | cut -d' ' -f1)" != "$cap_theme_digest" ] ||
       [ "$(od -An -tx1 -N24 "$cap_dir/terminal.png" | tr -d ' \n')" != 89504e470d0a1a0a0000000d494844520000050000000384 ] ||
       [ "$(sha256sum "$cap_dir/terminal.png" | cut -d' ' -f1)" != "$cap_image_digest" ] ||
       [ "$(sha256sum "$cap_dir/workflow.txt" | cut -d' ' -f1)" != "$cap_text_digest" ]; then cap_valid=0; fi
    if [ "$cap_fixture_kind" = synthetic ]; then
      if [ -L "$cap_dir/fixture.spl.txt" ] || [ ! -f "$cap_dir/fixture.spl.txt" ] ||
         [ "$(sha256sum "$cap_dir/fixture.spl.txt" | cut -d' ' -f1)" != "$cap_fixture_digest" ]; then cap_valid=0; fi
    fi
  fi
  if [ "$cap_valid" -ne 1 ]; then
    rejected=1
    printf '%s\n' '<p>Source capture rejected: provenance or media digest mismatch. No release-qualified themed capture is recorded.</p>'
    return
  fi
  printf '<p><strong>Executed source example</strong> · %s · %s · %s</p>\n' "$cap_platform" "$cap_producer" "$cap_checked"
  cap_caption='Rendered excerpt of actual PTY output, not an application GUI.'
  cap_transcript_label='Full captured transcript'
  if [ "$cap_kind" = rendered-pty-screen ]; then
    cap_caption='Decoded actual terminal screen, not a simulated interface.'
    cap_transcript_label='Headless checks and final terminal screen'
  fi
  printf '<figure style="margin:0"><img src="../../%s/terminal.png" alt="%s" loading="eager" width="1280" height="900" style="max-width:100%%;height:auto"><figcaption>%s <a href="../../%s/workflow.txt">%s</a>.</figcaption></figure>\n' "$cap_media" "$cap_alt" "$cap_caption" "$cap_media" "$cap_transcript_label"
  if [ "$cap_fixture_kind" = synthetic ]; then
    printf '<p>Fixture: <a href="../../%s/fixture.spl.txt">%s (synthetic)</a> · Source revision <a href="%s/commit/%s"><code>%s</code></a></p>\n' "$cap_media" "$cap_fixture" "$repo" "$cap_commit" "$cap_commit"
  else
    printf '<p>Fixture: <a href="%s/tree/%s/%s">%s</a> · Source revision <a href="%s/commit/%s"><code>%s</code></a></p>\n' "$repo" "$cap_commit" "$cap_fixture" "$cap_fixture" "$repo" "$cap_commit" "$cap_commit"
  fi
  printf '<p><code>%s</code><br><code>%s</code><br><code>%s</code></p>\n' "$cap_configure" "$cap_build" "$cap_run"
  printf '%s\n' '<p>Source-example execution is not Simple SDK or SPM installation qualification.</p>'
}
render_detail() {
  mkdir -p "$tmp/projects/$id"
  {
    printf '%s\n' '<!doctype html><!-- generated by scripts/project_proof.sh --><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
    printf '<title>%s — simply project</title><link rel="stylesheet" href="../../glass.css"></head><body class="detail"><main>\n' "$id"
    printf '%s\n' '<nav aria-label="Breadcrumb"><a href="../../index.html">Simply</a> / <a href="../../projects.html">Projects</a></nav>'
    group=$(group_field "$id" 2); src_dir=$(group_field "$id" 3)
    printf '<header class="hero"><p class="eyebrow">Project · %s · %s</p><h1>%s</h1><p>Capability registry: %s</p><p><span class="st st-%s">%s</span></p></header>\n' "$visibility" "$(group_title "$group")" "$id" "$caps" "$state" "$state"
    capture_present=0
    if [ -L "$root/data/project_captures" ] || { [ -e "$root/data/project_captures" ] && [ ! -d "$root/data/project_captures" ]; } ||
       [ -L "$root/data/project_captures/$id.sdn" ] || [ -e "$root/data/project_captures/$id.sdn" ]; then
      capture_present=1
      printf '%s\n' '<section class="card"><h2>Workflow capture</h2>'
      if [ "$visibility" = public ]; then
        printf '<p><a class="source-action" href="%s">View source repository</a></p>' "$repo"
      fi
      render_capture
      printf '%s\n' '</section>'
    fi
    if [ "$src_dir" != - ]; then
      printf '<p>In-tree source: <a href="%s/%s"><code>%s</code></a> in the Simple repository (path recorded in the ecosystem plan; not a build or install claim).</p>\n' "$simple_src" "$src_dir" "$src_dir"
    fi
    if [ "$id" = simple-browser ]; then
      printf '%s\n' '<section class="card" id="service"><h2>Service layer of Simple Browser</h2>'
      printf '<p>Source evidence: the browser application <a href="%s/src/app/browser"><code>src/app/browser</code></a> and its live service layer <a href="%s/src/app/browser/service"><code>src/app/browser/service</code></a> (broker, IPC authentication, CLI access, transport, session adapter). The root CLI command <code>simple browser &lt;sub&gt;</code> is a source declaration on the <a href="../../tools/cli-browser/">tool page</a>.</p>\n' "$simple_src" "$simple_src"
      printf '%s\n' '<p>Not evidenced: no headless or service-mode run, installation or capture receipt is recorded for it. Source declarations are not execution.</p></section>'
    fi
    printf '<section class="card"><h2>Purpose and capabilities</h2><ul>'
    awk -F'|' -v caps="$caps" 'BEGIN { n=split(caps, ids, ","); for(i=1;i<=n;i++) want[ids[i]]=1 } $1 in want { print $1 " — " $3 }' "$root/data/registry.sdn" | while IFS= read -r item; do
      printf '<li>%s</li>\n' "$(printf '%s' "$item" | html_text)"
    done
    printf '%s\n' '</ul>'
    if [ "$id" = simple ]; then printf '%s\n' '<p><a href="../../tools.html">Explore source-declared SDK tools and CLI commands</a></p>'; fi
    if [ "$capture_present" -eq 1 ]; then
      printf '%s\n' '</section><section class="card"><h2>Availability</h2>'
    else
      printf '%s\n' '</section><div class="detail-grid"><section class="card"><h2>Availability</h2>'
    fi
    if [ "$visibility" = public ]; then
      printf '<p><a class="source-action" href="%s">View source repository</a></p>' "$repo"
    else
      printf '%s' '<p>Source availability is private or unknown; no public install is claimed.</p>'
    fi
    split_row=$(awk -F'|' -v id="$id" '$1 == id { print }' "$split_packages")
    if [ -n "$split_row" ]; then
      IFS='|' read -r _sp_id _sp_repo _sp_cmd _sp_git _sp_bin _sp_tag _sp_reg _sp_reg_st <<EOF
$split_row
EOF
      if [ "$_sp_bin" = available ]; then
        _sp_bin_label="<a href=\"$_sp_repo/releases/tag/$_sp_tag\"><code>$_sp_tag</code></a> (available)"
      elif [ "$_sp_bin" = pending_release_assets ]; then
        _sp_bin_label="pending release assets (source tag <code>$_sp_tag</code>; no <code>.spk</code>/<code>.tar.gz</code> release yet)"
      else
        _sp_bin_label='pending tag (no <code>.spk</code>/<code>.tar.gz</code> release yet)'
      fi
      printf '<p><strong>Git source install (available today):</strong> <code>%s</code> (from canonical <a href="%s"><code>ormastes/%s</code></a>)</p>\n' "$_sp_cmd" "$_sp_repo" "$_sp_id"
      printf '<p><strong>Binary release (<code>.spk</code> / <code>.tar.gz</code>):</strong> %s</p>\n' "$_sp_bin_label"
      printf '<p><strong>Public registry (<code>%s</code>):</strong> pending admission in <a href="https://github.com/ormastes/simple_registry"><code>ormastes/simple_registry</code></a> (<code>public_install_enabled: false</code>)</p>\n' "$_sp_reg"
    fi
    if [ "$capture_present" -eq 1 ]; then
      printf '%s\n' '<p>No release-qualified SPM installation command is recorded for this page.</p></section>'
    else
      printf '%s\n' '<p>No release-qualified SPM installation command is recorded for this page.</p></section><section class="card"><h2>Workflow capture</h2><p>No release-qualified themed capture is recorded. Proof receipts and screenshots are separate evidence.</p></section></div>'
    fi
    printf '<section class="card"><h2>Revision and verification</h2><dl class="proof-details"><dt>Catalog branch</dt><dd>%s</dd><dt>Project revision</dt><dd>%s</dd><dt>Compatibility baseline</dt><dd><a href="%s/commit/%s">%s (%s)</a></dd><dt>Proof status</dt><dd><span class="st st-%s">%s</span></dd><dt>SSpec / test evidence</dt><dd>%s</dd><dt>Last checked</dt><dd>%s</dd><dt>Follow-up</dt><dd>%s</dd></dl></section>\n' "$branch" "$commit" "$release_repo" "$release_commit" "$release_tag" "$release_commit" "$state" "$state" "$evidence" "$checked" "$follow_display"
    printf '%s\n' '<footer><a href="../../projects.html">All projects</a> · Observed revisions are discovery, not proof.</footer></main></body></html>'
  } > "$tmp/projects/$id/index.html"
  printf '%s\n' "$id" >> "$tmp/project-ids"
}
{
  printf '%s\n' '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>simply — Project proofs</title><link rel="stylesheet" href="glass.css"></head><body>'
  printf '%s\n' '<header class="hero"><h1>Simple project propagation</h1><p>Immutable, offline proof receipts. Last-observed revisions aid discovery but never count as working evidence.</p>'
  printf '<p>Compatibility baseline: <a href="%s/tree/%s">%s</a> (<a href="%s/commit/%s"><code>%s</code></a>, release candidate).</p></header><main>' "$release_repo" "$release_tag" "$release_tag" "$release_repo" "$release_commit" "$release_commit"
  printf '%s\n' '<section class="card"><h2>Advertised projects</h2><div class="tblwrap" role="region" tabindex="0" aria-label="Advertised project proof records"><table><tr><th>project</th><th>branch</th><th>project revision</th><th>proof</th><th>SSpec / test</th><th>last known</th><th>follow-up</th></tr>'
  while IFS='|' read -r id repo branch caps; do
    case "$id" in ''|'#'*) continue;; esac
    proof="$receipts/$id.sdn"; state=unverified; commit='—'; evidence='—'; command='—'; checked='—'; follow='receipt required'; visibility=unknown; observation_ok=0
    observation=$(awk -F'|' -v id="$id" '$1 == id { print }' "$observations")
    if [ "$(printf '%s\n' "$observation" | grep -c .)" -ne 1 ]; then
      state=failed; fatal=1; follow='repair observation snapshot'
    else
      IFS='|' read -r oid obranch ocommit otag otag_commit visibility observed_at <<EOF
$observation
EOF
      if [ "$oid" = "$id" ] && [ "$obranch" = "$branch" ] && printf '%s' "$observed_at" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$'; then
        if [ "$visibility" = private ] && [ "$ocommit" = private ] && [ "$otag" = none ] && [ "$otag_commit" = none ]; then observation_ok=1; commit='private revision withheld'
        elif [ "$visibility" = public ] && printf '%s' "$ocommit" | grep -Eq '^[0-9a-f]{40}$'; then
          observation_ok=1; commit="<a href=\"$repo/commit/$ocommit\"><code>$ocommit</code></a><br><small>observed, not proof</small>"
          if [ "$otag" != none ]; then
            if safe_text "$otag" && printf '%s' "$otag_commit" | grep -Eq '^[0-9a-f]{40}$'; then commit="$commit<br><small><a href=\"$repo/tree/$otag\">$otag</a> at <a href=\"$repo/commit/$otag_commit\">$otag_commit</a></small>"
            else observation_ok=0; fi
          elif [ "$otag_commit" != none ]; then observation_ok=0; fi
        fi
      fi
      if [ "$observation_ok" -eq 1 ]; then checked="$observed_at (observation)"
      else state=failed; fatal=1; commit='invalid observation'; checked='—'; follow='repair observation snapshot'; visibility=unknown; fi
    fi
    if [ -L "$proof" ] && [ "${observation_ok:-0}" -eq 1 ]; then
      state=failed; rejected=1; commit='invalid receipt'; follow='receipt must be a regular file'
    elif [ -f "$proof" ] && [ "${observation_ok:-0}" -eq 1 ]; then
      project=$(one "$proof" project 2>/dev/null || true); prepo=$(one "$proof" repository 2>/dev/null || true); pbranch=$(one "$proof" branch 2>/dev/null || true)
      schema=$(one "$proof" schema 2>/dev/null || true); sha=$(one "$proof" commit 2>/dev/null || true); stag=$(one "$proof" simple_tag 2>/dev/null || true); ssha=$(one "$proof" simple_commit 2>/dev/null || true); sbinary=$(one "$proof" simple_binary_sha256 2>/dev/null || true); sversion=$(one "$proof" simple_version_sha256 2>/dev/null || true)
      tree=$(one "$proof" tree 2>/dev/null || true); result=$(one "$proof" test_result 2>/dev/null || true); phase=$(one "$proof" failure_phase 2>/dev/null || true); command=$(one "$proof" test_command 2>/dev/null || true); exit_code=$(one "$proof" test_exit 2>/dev/null || true); digest=$(one "$proof" test_output_sha256 2>/dev/null || true); specs=$(one "$proof" sspec_paths 2>/dev/null || true); review=$(one "$proof" sspec_review 2>/dev/null || true); checked=$(one "$proof" checked_at 2>/dev/null || true); valid_until=$(one "$proof" valid_until 2>/dev/null || true); follow=$(one "$proof" follow_up 2>/dev/null || true)
      tag_count=$(grep -c '^project_tag=' "$proof" || true); tag_commit_count=$(grep -c '^project_tag_commit=' "$proof" || true); tag_ok=0; project_tag=none
      if [ "$tag_count" -eq 0 ] && [ "$tag_commit_count" -eq 0 ]; then tag_ok=1
      elif [ "$tag_count" -eq 1 ] && [ "$tag_commit_count" -eq 1 ]; then
        project_tag=$(one "$proof" project_tag 2>/dev/null || true); project_tag_commit=$(one "$proof" project_tag_commit 2>/dev/null || true)
        [ "$project_tag_commit" = "$sha" ] && safe_text "$project_tag" && tag_ok=1
      fi
      specs_ok=1; old_ifs=$IFS; IFS=,
      for spec in $specs; do case "$spec" in test/*_spec.spl) ;; *) specs_ok=0;; esac; done
      IFS=$old_ifs
      identity_ok=0
      if [ "$schema" = project-proof-v1 ] && [ "$project" = "$id" ] && [ "$prepo" = "$repo" ] && [ "$pbranch" = "$branch" ] && printf '%s' "$sha" | grep -Eq '^[0-9a-f]{40}$' && [ "$stag" = "$release_tag" ] && [ "$ssha" = "$release_commit" ] && printf '%s' "$sbinary" | grep -Eq '^[0-9a-f]{64}$' && printf '%s' "$sversion" | grep -Eq '^[0-9a-f]{64}$' && [ "$tag_ok" -eq 1 ]; then identity_ok=1; fi
      evidence_core_ok=0; result_core_ok=0; evidence_ok=0
      timestamp_core_ok=0; freshness_ok=0
      if checked_epoch=$(iso_epoch "$checked") && valid_until_epoch=$(iso_epoch "$valid_until") && [ "$checked_epoch" -le "$now_epoch" ] && [ "$valid_until_epoch" -gt "$checked_epoch" ]; then
        timestamp_core_ok=1
        [ "$valid_until_epoch" -gt "$now_epoch" ] && freshness_ok=1
      fi
      if [ "$identity_ok" -eq 1 ] && [ "$tree" = clean ] && printf '%s' "$digest" | grep -Eq '^[0-9a-f]{64}$' && [ "$specs_ok" -eq 1 ] && [ -n "$specs" ] && [ "$review" = basic-static ] && safe_text "$command" && safe_text "$specs" && safe_text "$follow"; then evidence_core_ok=1; fi
      if [ "$result" = verified ] && [ "$exit_code" = 0 ] && [ "$phase" = none ]; then result_core_ok=1
      elif [ "$result" = failed ] && { [ "$phase" = simple-version ] || [ "$phase" = project-test ]; } && printf '%s' "$exit_code" | grep -Eq '^[1-9][0-9]*$'; then result_core_ok=1; fi
      if [ "$evidence_core_ok" -eq 1 ] && [ "$result_core_ok" -eq 1 ] && [ "$freshness_ok" -eq 1 ]; then evidence_ok=1; fi
      if [ "$evidence_ok" -eq 1 ] && [ "$result" = verified ] && [ "$exit_code" = 0 ] && [ "$phase" = none ]; then state=verified
      elif [ "$evidence_ok" -eq 1 ] && [ "$result" = failed ] && { [ "$phase" = simple-version ] || [ "$phase" = project-test ]; } && printf '%s' "$exit_code" | grep -Eq '^[1-9][0-9]*$'; then state=failed
      elif [ "$evidence_core_ok" -eq 1 ] && [ "$result_core_ok" -eq 1 ] && [ "$timestamp_core_ok" -eq 1 ] && [ "$freshness_ok" -eq 0 ]; then
        state=failed; rejected=1; command='—'; checked="$checked (expired $valid_until)"
      else state=failed; rejected=1; command='—'; checked='—'; follow='repair receipt or test'; fi
      if [ "$identity_ok" -eq 1 ]; then
        commit="<a href=\"$repo/commit/$sha\"><code>$sha</code></a>"
        [ "$project_tag" = none ] || commit="$commit<br><small>tag $project_tag</small>"
      else commit='invalid receipt'; fi
      if [ "$evidence_ok" -eq 1 ]; then
        evidence="<code>$command</code><br><small>review: $review</small>"
        old_ifs=$IFS; IFS=,
        for spec in $specs; do evidence="$evidence<br><a href=\"$repo/blob/$sha/$spec\">$spec</a>"; done
        IFS=$old_ifs
      fi
    fi
    follow_display=$follow
    case "$follow" in https://github.com/*) follow_display="<a href=\"$follow\">upstream blocker</a>";; esac
    render_detail
    printf '%s|%s
' "$id" "$state" >> "$tmp/states"
    printf '<tr><td><a href="projects/%s/">%s</a><br><small>%s · %s</small></td><td>%s</td><td>%s</td><td><span class="st st-%s">%s</span></td><td>%s</td><td>%s</td><td>%s</td></tr>\n' "$id" "$id" "$caps" "$visibility" "$branch" "$commit" "$state" "$state" "$evidence" "$checked" "$follow_display"
  done < "$catalog"
  printf '%s\n' '</table></div><footer>A project becomes verified only through a clean checkout, a pinned commit, the pinned Simple release-candidate tag/commit, and an explicit successful test receipt. Observations are maintenance-time discovery metadata only. This page never queries GitHub or runs projects.</footer></section>'
  printf '%s\n' '<section class="card" id="groups"><h2>Catalog groups</h2><p>Every catalog project in one group. Status is the proof state computed above from receipts (unverified means no accepted receipt); the evidence link is the project detail page. Source directories are in-tree paths recorded in the ecosystem plan.</p>'
  for g in language-sdk developer-tools systems-hardware applications libraries-examples; do
    printf '<h3>%s</h3><div class="tblwrap" role="region" tabindex="0" aria-label="%s projects"><table><tr><th>project</th><th>canonical repository</th><th>in-tree source</th><th>status</th><th>evidence</th></tr>\n' "$(group_title "$g")" "$(group_title "$g")"
    awk -F'|' -v g="$g" '$2 == g { print $1 "|" $3 }' "$groups" | while IFS='|' read -r gid gsrc; do
      grepo=$(awk -F'|' -v id="$gid" '$1 == id { print $2 }' "$catalog")
      gstate=$(awk -F'|' -v id="$gid" '$1 == id { print $2 }' "$tmp/states")
      if [ "$gsrc" = - ]; then gsrc_html='not recorded'; else gsrc_html="<a href=\"$simple_src/$gsrc\"><code>$gsrc</code></a>"; fi
      printf '<tr><td><a href="projects/%s/">%s</a></td><td><a href="%s">%s</a></td><td>%s</td><td><span class="st st-%s">%s</span></td><td><a href="projects/%s/">detail and receipts</a></td></tr>\n' "$gid" "$gid" "$grepo" "$grepo" "$gsrc_html" "$gstate" "$gstate" "$gid"
    done
    printf '%s\n' '</table></div>'
  done
  printf '%s\n' '<p>Simple Browser service layer: <a href="projects/simple-browser/#service">on the Browser page</a>. Tools: <a href="tools.html">source-declared SDK tools and CLI commands</a>. Downloads: <a href="downloads/">verified releases</a>.</p></section>'
  printf '%s\n' '<section class="card" id="split-ecosystem-packages"><h2>Split ecosystem package availability</h2><p>Git source installs via <code>spm install &lt;name&gt;</code> work today from each canonical <code>ormastes/&lt;repo&gt;</code> repository. Binary <code>.spk</code>/<code>.tar.gz</code> releases remain pending release tags, and <code>@ormastes/*</code> public registry installs remain pending admission in <a href="https://github.com/ormastes/simple_registry"><code>ormastes/simple_registry</code></a> (<code>public_install_enabled: false</code>).</p><div class="tblwrap" role="region" tabindex="0" aria-label="Split ecosystem package availability"><table><tr><th>project</th><th>canonical repository</th><th>Git source install (today)</th><th>binary release (.spk/.tar.gz)</th><th>@ormastes/* public registry</th></tr>'
  while IFS='|' read -r _sp_id _sp_repo _sp_cmd _sp_git _sp_bin _sp_tag _sp_reg _sp_reg_st; do
    case "$_sp_id" in ''|'#'*) continue;; esac
    if [ "$_sp_bin" = available ]; then
      _sp_bin_cell="<a href=\"$_sp_repo/releases/tag/$_sp_tag\"><code>$_sp_tag</code></a> (available)"
    elif [ "$_sp_bin" = pending_release_assets ]; then
      _sp_bin_cell="pending release assets (tag <code>$_sp_tag</code>)"
    else
      _sp_bin_cell='pending tag'
    fi
    printf '<tr><td><a href="projects/%s/">%s</a></td><td><a href="%s">%s</a></td><td><code>%s</code> (available)</td><td>%s</td><td><code>%s</code> (pending admission)</td></tr>\n' "$_sp_id" "$_sp_id" "$_sp_repo" "$_sp_repo" "$_sp_cmd" "$_sp_bin_cell" "$_sp_reg"
  done < "$split_packages"
  printf '%s\n' '</table></div></section><p><a href="index.html">Capability dashboard</a></p></main></body></html>'
} > "$tmp/projects.html"
# Publish only validated catalog IDs. Retire exclusively previously generated
# pages; never delete an unrelated manually authored directory or file.
detail_root="$root/docs/projects"
[ ! -L "$detail_root" ] || { echo 'FAIL: project detail root is a symlink' >&2; exit 2; }
mkdir -p "$detail_root"
[ ! -L "$detail_root/.generated-project-ids" ] || { echo 'FAIL: project manifest is a symlink' >&2; exit 2; }
while IFS= read -r route; do
  page="$detail_root/$route/index.html"
  [ ! -L "$detail_root/$route" ] && [ ! -L "$page" ] && [ ! -d "$page" ] ||
    { echo 'FAIL: project detail route is not an ordinary directory/file' >&2; exit 2; }
done < "$tmp/project-ids"
while IFS= read -r route; do
  mkdir -p "$detail_root/$route"
  mv "$tmp/projects/$route/index.html" "$detail_root/$route/index.html"
done < "$tmp/project-ids"
if [ -f "$detail_root/.generated-project-ids" ]; then
  while IFS= read -r route; do
    case "$route" in ''|*[!A-Za-z0-9_.-]*|.|..) continue;; esac
    if ! grep -Fxq "$route" "$tmp/project-ids" && [ ! -L "$detail_root/$route" ] &&
       [ ! -L "$detail_root/$route/index.html" ] && [ -f "$detail_root/$route/index.html" ] &&
       grep -Fq '<!-- generated by scripts/project_proof.sh -->' "$detail_root/$route/index.html"; then
      rm "$detail_root/$route/index.html"
      rmdir "$detail_root/$route" 2>/dev/null || true
    fi
  done < "$detail_root/.generated-project-ids"
fi
mv "$tmp/project-ids" "$detail_root/.generated-project-ids"
mv "$tmp/projects.html" "$output"
if [ "$fatal" -ne 0 ]; then echo 'FAIL: project catalog or observation data is structurally invalid' >&2; exit 1; fi
if [ "$rejected" -ne 0 ]; then echo 'REJECTED: page rendered, but one or more receipts were not accepted as proof' >&2; exit 3; fi
echo "PASS: rendered $output"
