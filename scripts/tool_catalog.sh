#!/bin/sh
# Render source-declared tools without inventing installed package receipts.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
catalog="$root/data/tools.sdn"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
revision=$(sed -n 's/^source_revision: "\([0-9a-f]*\)"$/\1/p' "$catalog")
printf '%s' "$revision" | grep -Eq '^[0-9a-f]{40}$' || exit 2
repo=https://github.com/ormastes/simple
# All rows in this imported SDN table have nine quoted cells. Convert them
# into a tab-separated internal stream; no empty cell is permitted.
awk -F'"' '
  /^product_count: / { products=$0;sub(/^product_count: /,"",products);next }
  /^command_count: / { commands=$0;sub(/^command_count: /,"",commands);next }
  /^wrapper_count: / { wrappers=$0;sub(/^wrapper_count: /,"",wrappers);next }
  /^    / {
    if(NF!=19 || $2 !~ /^[a-z0-9][a-z0-9-]*$/ || seen[$2]++ ||
       $4!="simple" || $6 !~ /^(compiler|tool|adapter|cli-command|source-wrapper)$/ ||
       $8 !~ /^(none|@simple\/[a-z0-9-]+)$/ || $14 !~ /^(none|[[:alnum:]_.\/-]+)$/ ||
       $16 !~ /^[[:alnum:]_]+$/ || $18 !~ /^(config\/tools\/products[.]sdn|src\/app\/cli\/command_registry[.]spl|bin\/devhub)$/) {bad=1;next}
    for(i=2;i<=18;i+=2) if($i=="" || $i~/[\t\r\n]/) bad=1
    if($6=="cli-command") c++; else if($6=="source-wrapper") w++; else p++
    for(i=2;i<=18;i+=2) printf "%s%s",$i,(i==18?"\n":"\t")
  }
  END { if(bad || p!=products || c!=commands || w!=wrappers || !p || !c) exit 1 }
' "$catalog" > "$tmp/rows" || { echo 'FAIL: invalid source tool inventory' >&2; exit 2; }
tab=$(printf '\t')
html_text() { sed 's/\&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/"/\&quot;/g'; }
# Optional observed workflow evidence. It never promotes installation or product
# qualification. Receipt fields are data only, and assets must match hashes.
cap_one() {
  awk -v k="$1" 'index($0,k "=")==1 {n++;v=substr($0,length(k)+2)} END {if(n!=1||v==""||v~/[\t\r]/)exit 1;print v}' "$cap_receipt"
}
render_tool_capture() {
  [ ! -L "$root/data/tool_captures" ] && [ ! -L "$cap_receipt" ] && [ -f "$cap_receipt" ] || return 2
  [ "$(cap_one schema)" = tool-observation-capture-v1 ] && [ "$(cap_one tool)" = "$id" ] &&
    [ "$(cap_one result)" = observed-not-qualified ] && [ "$(cap_one sdk)" = unverified ] &&
    [ "$(cap_one package)" = unverified ] || return 2
  cap_kind=$(cap_one capture_kind) || return 2
  cap_lineage=$(cap_one producer_lineage) || return 2
  cap_theme=$(cap_one theme) || return 2
  case "$cap_kind:$cap_lineage:$cap_theme" in
    rendered-stdout:unverified:dark) cap_pairs="theme_sha256:glass.css media_sha256:terminal.png transcript_sha256:workflow.txt template_sha256:capture-template.html.txt";;
    rendered-compiler-discovery:stage2-admitted:dark)
      [ "$id" = compiler ] || return 2
      cap_pairs="theme_sha256:glass.css media_sha256:terminal.png transcript_sha256:workflow.txt template_sha256:capture-template.html.txt targets_sha256:targets.stdout.txt linkers_sha256:linkers.stdout.txt admission_excerpt_sha256:admission.env.txt";;
    rendered-mcp-stdio:unverified:dark)
      [ "$id" = mcp-server ] || return 2
      cap_pairs="theme_sha256:glass.css media_sha256:terminal.png transcript_sha256:workflow.txt template_sha256:capture-template.html.txt sidecar_sha256:binary.sha256.txt requests_sha256:requests.wire responses_sha256:responses.wire exit_sha256:process.exit stderr_sha256:stderr.txt";;
    rendered-lsp-mcp-stdio:unverified:dark)
      [ "$id" = lsp-mcp-server ] || return 2
      cap_pairs="theme_sha256:glass.css media_sha256:terminal.png transcript_sha256:workflow.txt template_sha256:capture-template.html.txt sidecar_sha256:binary.sha256.txt requests_sha256:requests.wire responses_sha256:responses.wire exit_sha256:process.exit stderr_sha256:stderr.txt";;
    rendered-scv-checkpoint-owner:native-fixture:dark)
      [ "$id" = cli-scv ] || return 2
      cap_pairs="theme_sha256:glass.css media_sha256:terminal.png template_sha256:capture-template.html.txt transcript_sha256:workflow.txt receipt_sha256:owner-receipt.sdn stdout_sha256:fixture.stdout.txt build_exit_sha256:build.exit run_exit_sha256:run.exit sentinel_sha256:active-sentinel.txt";;
    rendered-package-owner:native-fixture:dark)
      [ "$id" = cli-spm ] || return 2
      cap_pairs="theme_sha256:glass.css media_sha256:terminal.png template_sha256:capture-template.html.txt receipt_sha256:owner-receipt.sdn frozen_sha256:frozen-harness.txt verify_sha256:managed-verify.txt refusal_sha256:stale-generation.txt";;
    browser-local-ui:native-fixture:light)
      cap_pairs="theme_sha256:theme.css media_sha256:dashboard.png transcript_sha256:workflow.txt dom_sha256:rendered-dom.html.txt";;
    native-returned-html:native-fixture:dark)
      cap_fixture_path=$(cap_one fixture_path) || return 2
      printf '%s' "$cap_fixture_path" | grep -Eq '^test/fixtures/([a-z0-9_]+/)+[a-z0-9_]+[.]spl$' || return 2
      cap_pairs="theme_sha256:theme.css media_sha256:admitted-page.png html_sha256:admitted-page.html.txt receipt_sha256:receipt.sdn";;
    *) return 2;;
  esac
  if [ "$cap_lineage" = native-fixture ]; then
    cap_compiler=$(cap_one compiler_sha256) || return 2
    printf '%s' "$cap_compiler" | grep -Eq '^[0-9a-f]{64}$' || return 2
  fi
  cap_fixture=$(cap_one fixture_revision) || return 2
  cap_evidence=$(cap_one evidence_revision) || return 2
  cap_producer=$(cap_one producer_sha256) || return 2
  cap_theme_revision=$(cap_one theme_revision) || return 2
  cap_checked=$(cap_one checked_at) || return 2
  cap_captured=$(cap_one captured_at) || return 2
  cap_alt=$(cap_one alt) || return 2
  cap_platform=$(cap_one platform) || return 2
  cap_workflow=$(cap_one workflow) || return 2
  cap_browser=$(cap_one browser) || return 2
  [ "$(cap_one viewport)" = 1280x900 ] || return 2
  for cap_revision in "$cap_fixture" "$cap_evidence" "$cap_theme_revision"; do
    printf '%s' "$cap_revision" | grep -Eq '^[0-9a-f]{40}$' || return 2
  done
  printf '%s' "$cap_producer" | grep -Eq '^[0-9a-f]{64}$' || return 2
  for cap_time in "$cap_checked" "$cap_captured"; do
    printf '%s' "$cap_time" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$' || return 2
  done
  cap_rel="media/tool-captures/$id/$cap_fixture"
  cap_dir="$root/docs/$cap_rel"
  [ ! -L "$root/docs/media" ] && [ ! -L "$root/docs/media/tool-captures" ] &&
    [ ! -L "$root/docs/media/tool-captures/$id" ] && [ ! -L "$cap_dir" ] && [ -d "$cap_dir" ] || return 2
  for cap_pair in $cap_pairs; do
    cap_key=${cap_pair%%:*}
    cap_file=${cap_pair#*:}
    cap_hash=$(cap_one "$cap_key") || return 2
    printf '%s' "$cap_hash" | grep -Eq '^[0-9a-f]{64}$' || return 2
    [ ! -L "$cap_dir/$cap_file" ] && [ -f "$cap_dir/$cap_file" ] && [ "$(sha256sum "$cap_dir/$cap_file" | cut -d' ' -f1)" = "$cap_hash" ] || return 2
  done
  if [ "$cap_kind" = rendered-stdout ]; then
    printf '<p>Related local standalone observation, not the installed command or a release-qualified capture. %s · %s · %s.</p>\n' "$(printf '%s' "$cap_workflow" | html_text)" "$(printf '%s' "$cap_platform" | html_text)" "$cap_checked"
    printf '<figure style="margin:0"><img src="../../%s/terminal.png" alt="%s" loading="eager" width="1280" height="900" style="max-width:100%%;height:auto"><figcaption>Rendered retained stdout; not a live terminal screenshot. %s, dark 1280×900, %s.</figcaption></figure>\n' "$cap_rel" "$(printf '%s' "$cap_alt" | html_text)" "$(printf '%s' "$cap_browser" | html_text)" "$cap_captured"
    printf '<p><a href="../../%s/workflow.txt">Selectable transcript</a> · <a href="%s/tree/%s">Evidence revision</a> · <a href="%s/tree/%s">Fixture revision</a></p><p>Producer SHA-256: <code>%s</code>. Source lineage, SDK and package unverified.</p>\n' "$cap_rel" "$repo" "$cap_evidence" "$repo" "$cap_fixture" "$cap_producer"
  elif [ "$cap_kind" = rendered-compiler-discovery ]; then
    grep -Fxq "candidate_sha256=$cap_producer" "$cap_dir/admission.env.txt" &&
      grep -Fxq 'status=admitted' "$cap_dir/admission.env.txt" || return 2
    printf '<p>Run <code>simple targets</code> to see the target names and <code>simple linkers</code> to see which linkers the compiler detects on the current host. Both commands exited 0 on %s using the admitted Stage 2 executable. The printed compile commands are usage examples.</p>\n' "$(printf '%s' "$cap_platform" | html_text)"
    printf '<figure style="margin:0"><img src="../../%s/terminal.png" alt="%s" loading="eager" width="1280" height="900" style="max-width:100%%;height:auto"><figcaption>Rendered stdout from both commands, %s, dark 1280×900, %s.</figcaption></figure>\n' "$cap_rel" "$(printf '%s' "$cap_alt" | html_text)" "$(printf '%s' "$cap_browser" | html_text)" "$cap_captured"
    printf '<p><a href="../../%s/workflow.txt">Selectable transcript</a> · <a href="../../%s/admission.env.txt">Stage 2 admission receipt excerpt</a> · <a href="%s/tree/%s">Source checkout revision</a> · <a href="%s/blob/%s/doc/03_plan/release/1.0.0/completion_c4_stage2_startup_baseline_2026-12-09.md">Prior compiler identity evidence</a></p><p>Producer SHA-256: <code>%s</code>. Installed SDK and package qualification remain unverified.</p>\n' "$cap_rel" "$cap_rel" "$repo" "$cap_fixture" "$repo" "$cap_evidence" "$cap_producer"
  elif [ "$cap_kind" = rendered-mcp-stdio ]; then
    [ "$(cat "$cap_dir/binary.sha256.txt")" = "$cap_producer  simple_mcp_server" ] &&
      [ "$(cap_one process_exit)" = 0 ] && [ "$(cat "$cap_dir/process.exit")" = 0 ] &&
      [ "$(cap_one stderr_bytes)" = 0 ] && [ ! -s "$cap_dir/stderr.txt" ] &&
      [ "$(cap_one request_bytes)" -eq "$(wc -c < "$cap_dir/requests.wire")" ] &&
      [ "$(cap_one response_bytes)" -eq "$(wc -c < "$cap_dir/responses.wire")" ] || return 2
    printf '<p>A standalone local <code>simple_mcp_server</code> received <code>initialize</code>, <code>notifications/initialized</code> and <code>tools/list</code> over stdio in a network-isolated process. It reported protocol version <code>2025-06-18</code> and returned 20 tool descriptions with input schemas. The process exited 0 with empty stderr. No tool was invoked.</p>\n'
    printf '<figure style="margin:0"><img src="../../%s/terminal.png" alt="%s" loading="eager" width="1280" height="900" style="max-width:100%%;height:auto"><figcaption>Decoded fields from the observed JSON-RPC frames, rendered in %s at 1280×900, %s.</figcaption></figure>\n' "$cap_rel" "$(printf '%s' "$cap_alt" | html_text)" "$(printf '%s' "$cap_browser" | html_text)" "$cap_captured"
    printf '<p><a href="../../%s/workflow.txt">Selectable protocol summary</a> · <a href="../../%s/requests.wire" download>Request frames</a> · <a href="../../%s/responses.wire" download>Complete response frames</a> · <a href="../../%s/binary.sha256.txt">Local binary checksum</a></p>\n' "$cap_rel" "$cap_rel" "$cap_rel" "$cap_rel"
    printf '<p><a href="%s/blob/%s/scripts/check/check-mcp-native-smoke.shs">Framed request sequence</a> · <a href="%s/blob/%s/test/02_integration/app/mcp_stdio_integration_spec.spl">Protocol specification</a></p><p>Local executable SHA-256: <code>%s</code>. The sidecar matched this binary. Its build lineage, installed package and SDK remain unverified.</p>\n' "$repo" "$cap_fixture" "$repo" "$cap_evidence" "$cap_producer"
  elif [ "$cap_kind" = rendered-lsp-mcp-stdio ]; then
    [ "$(cat "$cap_dir/binary.sha256.txt")" = "$cap_producer  simple_lsp_mcp_server" ] &&
      [ "$(cap_one process_exit)" = 0 ] && [ "$(cat "$cap_dir/process.exit")" = 0 ] &&
      [ "$(cap_one stderr_bytes)" = 0 ] && [ ! -s "$cap_dir/stderr.txt" ] &&
      [ "$(cap_one request_bytes)" -eq "$(wc -c < "$cap_dir/requests.wire")" ] &&
      [ "$(cap_one response_bytes)" -eq "$(wc -c < "$cap_dir/responses.wire")" ] || return 2
    printf '<p>A standalone local <code>simple_lsp_mcp_server</code> received <code>initialize</code>, <code>notifications/initialized</code> and <code>tools/list</code> over stdio using a launcher requesting network isolation. It reported protocol version <code>2025-06-18</code> and returned 17 tool descriptions with input schemas. The process exited 0 with empty stderr. No tool was invoked.</p>\n'
    printf '<figure style="margin:0"><img src="../../%s/terminal.png" alt="%s" loading="eager" width="1280" height="900" style="max-width:100%%;height:auto"><figcaption>Decoded fields from the observed JSON-RPC frames, rendered in %s at 1280×900, %s.</figcaption></figure>\n' "$cap_rel" "$(printf '%s' "$cap_alt" | html_text)" "$(printf '%s' "$cap_browser" | html_text)" "$cap_captured"
    printf '<p><a href="../../%s/workflow.txt">Selectable protocol summary</a> · <a href="../../%s/requests.wire" download>Request frames</a> · <a href="../../%s/responses.wire" download>Complete response frames</a> · <a href="../../%s/binary.sha256.txt">Local binary checksum</a></p>\n' "$cap_rel" "$cap_rel" "$cap_rel" "$cap_rel"
    printf '<p><a href="%s/blob/%s/scripts/check/check-mcp-native-smoke.shs">Framed request sequence</a> · <a href="%s/blob/%s/src/app/simple_lsp_mcp/main.spl">LSP MCP source entry</a></p><p>Local executable SHA-256: <code>%s</code>. The sidecar matched this binary. Its build lineage, installed package and SDK remain unverified.</p>\n' "$repo" "$cap_fixture" "$repo" "$cap_evidence" "$cap_producer"
  elif [ "$cap_kind" = rendered-scv-checkpoint-owner ]; then
    cap_upstream="$cap_dir/owner-receipt.sdn"
    cap_compiler=$(cap_one compiler_sha256) || return 2
    grep -Fxq "source_revision: \"$cap_fixture\"" "$cap_upstream" &&
      grep -Fxq "probe_sha256: \"$cap_producer\"" "$cap_upstream" &&
      grep -Fxq "compiler_sha256: \"$cap_compiler\"" "$cap_upstream" &&
      grep -Fxq 'attempt5_build_exit: 0' "$cap_upstream" && grep -Fxq 'attempt5_run_exit: 0' "$cap_upstream" &&
      grep -Fq 'retained_archive_role: "final rejected wrong-path control;' "$cap_upstream" &&
      grep -Fq "$(cap_one stdout_sha256)" "$cap_upstream" && grep -Fq "$(cap_one sentinel_sha256)" "$cap_upstream" &&
      [ "$(cap_one build_exit)" = 0 ] && [ "$(cat "$cap_dir/build.exit")" = 0 ] &&
      [ "$(cap_one run_exit)" = 0 ] && [ "$(cat "$cap_dir/run.exit")" = 0 ] &&
      [ "$(cat "$cap_dir/active-sentinel.txt")" = prior-owner-generation ] &&
      grep -Fxq 'PASS exact signed SCV checkpoint bytes prepared; private owner generation stayed intact' "$cap_dir/fixture.stdout.txt" || return 2
    printf '<p>A private native fixture called the SCV signed checkpoint preparation owner. It checked the exact envelope bytes and revisions in memory and preserved the prior private owner generation. The retained outer archive is the final rejected wrong-path control. The build and fixture exited 0; no restore write, activation or remote publication occurred.</p>\n'
    printf '<figure style="margin:0"><img src="../../%s/terminal.png" alt="%s" loading="eager" width="1280" height="900" style="max-width:100%%;height:auto"><figcaption>Rendered exact fixture output and retained sentinel, %s, dark 1280×900, %s.</figcaption></figure>\n' "$cap_rel" "$(printf '%s' "$cap_alt" | html_text)" "$(printf '%s' "$cap_browser" | html_text)" "$cap_captured"
    printf '<p><a href="../../%s/workflow.txt">Selectable observation</a> · <a href="../../%s/fixture.stdout.txt">Actual fixture stdout</a> · <a href="../../%s/owner-receipt.sdn">Exact upstream receipt</a></p>\n' "$cap_rel" "$cap_rel" "$cap_rel"
    printf '<p><a href="%s/blob/%s/test/fixtures/devhub/checkpoint_scv_prepare/main.spl">Native fixture entry</a> · <a href="%s/blob/%s/doc/03_plan/release/1.0.0/completion_a11_scv_checkpoint_preparation_tmpfs_2026-12-09.sdn">Release evidence</a></p><p>Native fixture SHA-256: <code>%s</code>. This is not the installed SCV CLI or restore qualification.</p>\n' "$repo" "$cap_fixture" "$repo" "$cap_evidence" "$cap_producer"
  elif [ "$cap_kind" = rendered-package-owner ]; then
    cap_upstream="$cap_dir/owner-receipt.sdn"
    grep -Fxq "tested_source: \"$cap_fixture\"" "$cap_upstream" &&
      grep -Fxq "owner_sha256: \"$cap_producer\"" "$cap_upstream" &&
      grep -Fxq "compiler_sha256: \"$cap_compiler\"" "$cap_upstream" &&
      grep -Fxq 'entry: "test/fixtures/pkg/offline_locked_activation/main.spl"' "$cap_upstream" &&
      grep -Fxq 'installed_cli_qualified: false' "$cap_upstream" &&
      grep -Fxq 'managed_verify_exit: 0' "$cap_upstream" &&
      grep -Fxq 'older_generation_exit: 1' "$cap_upstream" &&
      grep -Fxq "    \"signed_frozen_harness\", \"$(cap_one frozen_sha256)\"" "$cap_upstream" &&
      grep -Fxq "    \"managed_verification\", \"$(cap_one verify_sha256)\"" "$cap_upstream" &&
      grep -Fxq "    \"signed_generation_refusal\", \"$(cap_one refusal_sha256)\"" "$cap_upstream" || return 2
    printf '<p>A local native fixture called the registry install handler shared with SPM. A frozen install used signed registry metadata to activate four packages from a private registry. A subsequent install using the same lock without the frozen flag reported <code>already_active</code>. The managed verifier checked 12 files totaling 2,966 bytes. A subsequent request using older signed metadata exited 1 and preserved the active pointer.</p>\n'
    printf '<figure style="margin:0"><img src="../../%s/terminal.png" alt="%s" loading="eager" width="1280" height="900" style="max-width:100%%;height:auto"><figcaption>Rendered excerpts from retained fixture output. %s, dark 1280×900, %s.</figcaption></figure>\n' "$cap_rel" "$(printf '%s' "$cap_alt" | html_text)" "$(printf '%s' "$cap_browser" | html_text)" "$cap_captured"
    printf '<p><a href="../../%s/frozen-harness.txt">Frozen install harness output</a> · <a href="../../%s/managed-verify.txt">Managed verification JSON</a> · <a href="../../%s/stale-generation.txt">Stale generation refusal</a> · <a href="../../%s/owner-receipt.sdn">Native execution receipt</a></p>\n' "$cap_rel" "$cap_rel" "$cap_rel" "$cap_rel"
    printf '<p><a href="%s/blob/%s/src/app/spm/cmd_install.spl">SPM install source</a> · <a href="%s/blob/%s/test/fixtures/pkg/offline_locked_activation/main.spl">Native fixture entry</a> · <a href="%s/blob/%s/test/fixtures/pkg/offline_locked_activation/check_retained.py">Verification commands and assertions</a></p><p>Fixture SHA-256: <code>%s</code>. Compiler SHA-256: <code>%s</code>. The full package dispatcher failed to link. Installed SPM, connected registry access and payload rollback remain unverified.</p>\n' "$repo" "$cap_fixture" "$repo" "$cap_fixture" "$repo" "$cap_evidence" "$cap_producer" "$cap_compiler"
  elif [ "$cap_kind" = browser-local-ui ]; then
    printf '<p>Actual local native-fixture browser observation, not installed or authenticated team-server qualification. %s · %s · %s.</p>\n' "$(printf '%s' "$cap_workflow" | html_text)" "$(printf '%s' "$cap_platform" | html_text)" "$cap_checked"
    printf '<figure style="margin:0"><img src="../../%s/dashboard.png" alt="%s" loading="eager" width="1280" height="900" style="max-width:100%%;height:auto"><figcaption>Actual browser screenshot of the local fixture UI. %s, light 1280×900, %s.</figcaption></figure>\n' "$cap_rel" "$(printf '%s' "$cap_alt" | html_text)" "$(printf '%s' "$cap_browser" | html_text)" "$cap_captured"
    printf '<p><a href="../../%s/workflow.txt">Selectable workflow observation</a> · <a href="%s/tree/%s">Prior fixture evidence</a> · <a href="%s/tree/%s">Fixture revision</a></p><p>Producer SHA-256: <code>%s</code>. Compiler SHA-256: <code>%s</code>. Installed SDK and package unverified.</p>\n' "$cap_rel" "$repo" "$cap_evidence" "$repo" "$cap_fixture" "$cap_producer" "$cap_compiler"
  else
    cap_upstream="$cap_dir/receipt.sdn"
    [ "$cap_theme_revision" = "$cap_fixture" ] &&
      grep -Fxq "source_revision: \"$cap_fixture\"" "$cap_upstream" &&
      grep -Fxq "fixture: \"$cap_fixture_path\"" "$cap_upstream" &&
      grep -Fxq "compiler_sha256: \"$cap_compiler\"" "$cap_upstream" &&
      grep -Fxq "probe_sha256: \"$cap_producer\"" "$cap_upstream" &&
      grep -Fxq "browser: \"$cap_browser\"" "$cap_upstream" &&
      grep -Fxq "\"admitted\", \"admitted-page.html\", \"$(cap_one html_sha256)\", \"admitted-page.png\", \"$(cap_one media_sha256)\", 0" "$cap_upstream" || return 2
    printf '<p>%s. The native fixture returned the complete page HTML. %s opened the saved file locally. Hosted Caret access, browser interaction and installed CLI execution remain unverified.</p>\n' "$(printf '%s' "$cap_workflow" | html_text)" "$(printf '%s' "$cap_browser" | html_text)"
    printf '<figure style="margin:0"><img src="../../%s/admitted-page.png" alt="%s" loading="eager" width="1280" height="900" style="max-width:100%%;height:auto"><figcaption>Local rendering of the admitted fixture page in the dark workbench theme, 1280×900.</figcaption></figure>\n' "$cap_rel" "$(printf '%s' "$cap_alt" | html_text)"
    printf '<p><a href="../../%s/admitted-page.html.txt">Exact returned HTML (text)</a> · <a href="../../%s/receipt.sdn">Capture receipt</a> · <a href="%s/blob/%s/%s">Native fixture source</a> · <a href="%s/tree/%s">Evidence revision</a></p><p>Producer SHA-256: <code>%s</code>. Compiler SHA-256: <code>%s</code>. Installed SDK and package unverified.</p>\n' "$cap_rel" "$cap_rel" "$repo" "$cap_fixture" "$cap_fixture_path" "$repo" "$cap_evidence" "$cap_producer" "$cap_compiler"
  fi
}
[ ! -L "$root/data/tool_captures" ] || exit 2
mkdir "$tmp/tools"
: > "$tmp/ids"
{
  printf '%s\n' '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>simply — Tools</title><link rel="stylesheet" href="glass.css"></head><body class="detail"><main><nav aria-label="Breadcrumb"><a href="index.html">Simply</a> / <a href="projects.html">Projects</a> / <a href="downloads/">Downloads</a></nav><header class="hero"><h1>Tools</h1><p>Source-declared products and root CLI commands. Installed entrypoints, package compatibility and workflow captures require separate release receipts.</p></header>'
  printf '<section class="card"><p>Source inventory: <a href="%s/tree/%s"><code>%s</code></a></p><div class="tblwrap" role="region" tabindex="0" aria-label="Source tool inventory"><table><tr><th>Tool</th><th>Kind</th><th>Source package identity</th><th>Qualification</th></tr>\n' "$repo" "$revision" "$revision"
  while IFS="$tab" read -r id project kind package usage purpose entry qualification owner; do
    title=$id
    [ "$kind" != cli-command ] || title=${id#cli-}
    display_purpose=$(printf '%s' "$purpose" | html_text)
    display_usage=$(printf '%s' "$usage" | html_text)
    mkdir "$tmp/tools/$id"
    {
      printf '%s\n' '<!doctype html><!-- generated by scripts/tool_catalog.sh --><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
      printf '<title>%s — simply tool</title><link rel="stylesheet" href="../../glass.css"></head><body class="detail"><main><nav aria-label="Breadcrumb"><a href="../../index.html">Simply</a> / <a href="../../tools.html">Tools</a> / <a href="../../projects/simple/">Simple</a></nav>\n' "$title"
      printf '<header class="hero"><p class="eyebrow">Source-declared %s</p><h1>%s</h1><p>%s</p><p><span class="st st-unverified">Installed qualification unverified</span></p></header>\n' "$kind" "$title" "$display_purpose"
      printf '<div class="detail-grid"><section class="card"><h2>Usage and installation</h2>'
      if [ "$usage" = none ]; then printf '%s' '<p>No installed invocation has been validated.</p>'
      else printf '<p>Source registry usage (not executed): <code>%s</code></p>' "$display_usage"; fi
      cap_receipt="$root/data/tool_captures/$id.sdn"
      if [ -e "$cap_receipt" ] || [ -L "$cap_receipt" ]; then
        printf '%s\n' '<p>No release-qualified SPM installation command is recorded.</p></section><section class="card"><h2>Workflow capture</h2>'
        render_tool_capture || { echo "FAIL: invalid tool observation capture $id" >&2; exit 2; }
        printf '%s\n' '</section></div>'
      else
        printf '%s\n' '<p>No release-qualified SPM installation command is recorded.</p></section><section class="card"><h2>Workflow capture</h2><p>No release-qualified themed product capture is recorded.</p></section></div>'
      fi
      printf '<section class="card"><h2>Source and evidence</h2><dl class="proof-details"><dt>Parent project</dt><dd><a href="../../projects/simple/">Simple</a></dd><dt>Source revision</dt><dd><a href="%s/tree/%s"><code>%s</code></a></dd><dt>Source package identity</dt><dd>' "$repo" "$revision" "$revision"
      if [ "$package" = none ]; then printf 'Not resolved'; else printf '<code>%s</code> (not an installed package receipt)' "$package"; fi
      printf '</dd><dt>Source declaration</dt><dd><a href="%s/blob/%s/%s"><code>%s</code></a></dd><dt>Entrypoint</dt><dd>' "$repo" "$revision" "$owner" "$owner"
      case "$entry" in
        none) printf 'Root CLI handler; no separate source entrypoint declared' ;;
        .spipe/spipe/*) printf '<code>%s</code> — external SPipe adapter; see the <a href="%s/tree/%s/.spipe/spipe">pinned gitlink</a>' "$entry" "$repo" "$revision" ;;
        *) printf '<a href="%s/blob/%s/%s"><code>%s</code></a>' "$repo" "$revision" "$entry" "$entry" ;;
      esac
      printf '</dd><dt>Required qualification</dt><dd><code>%s</code> — pending</dd></dl></section><footer><a href="../../tools.html">All tools</a> · Source declarations do not establish availability.</footer></main></body></html>\n' "$qualification"
    } > "$tmp/tools/$id/index.html"
    printf '%s\n' "$id" >> "$tmp/ids"
    printf '<tr><td><a href="tools/%s/">%s</a></td><td>%s</td><td>%s</td><td><span class="st st-unverified">unverified</span></td></tr>\n' "$id" "$title" "$kind" "$package"
  done < "$tmp/rows"
  printf '%s\n' '</table></div></section></main></body></html>'
} > "$tmp/tools.html"
output="$root/docs/tools"
[ ! -L "$output" ] || exit 2
mkdir -p "$output"
[ ! -L "$output/.generated-tool-ids" ] || exit 2
while IFS= read -r id; do
  page="$output/$id/index.html"
  [ ! -L "$output/$id" ] && [ ! -L "$page" ] && [ ! -d "$page" ] || exit 2
done < "$tmp/ids"
while IFS= read -r id; do
  mkdir -p "$output/$id"
  mv "$tmp/tools/$id/index.html" "$output/$id/index.html"
done < "$tmp/ids"
if [ -f "$output/.generated-tool-ids" ]; then
  while IFS= read -r id; do
    case "$id" in ''|*[!a-z0-9-]*) continue;; esac
    if ! grep -Fxq "$id" "$tmp/ids" && [ ! -L "$output/$id" ] &&
       [ ! -L "$output/$id/index.html" ] && [ -f "$output/$id/index.html" ] &&
       grep -Fq '<!-- generated by scripts/tool_catalog.sh -->' "$output/$id/index.html"; then
      rm "$output/$id/index.html"
      rmdir "$output/$id" 2>/dev/null || true
    fi
  done < "$output/.generated-tool-ids"
fi
mv "$tmp/ids" "$output/.generated-tool-ids"
mv "$tmp/tools.html" "$root/docs/tools.html"
echo "PASS: rendered $(wc -l < "$output/.generated-tool-ids" | tr -d ' ') source tool routes"
