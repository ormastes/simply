#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/scripts" "$tmp/data" "$tmp/docs"
cp "$root/scripts/tool_catalog.sh" "$tmp/scripts/"
cp "$root/data/tools.sdn" "$tmp/data/"
renderer="$tmp/scripts/tool_catalog.sh"
catalog="$tmp/data/tools.sdn"
sh "$renderer" >/dev/null
expected=$(awk -F'"' '/^    / {print $2}' "$catalog" | sort)
actual=$(sort "$tmp/docs/tools/.generated-tool-ids")
test "$expected" = "$actual"
while IFS= read -r id; do
  test -f "$tmp/docs/tools/$id/index.html"
  grep -Fq 'Installed qualification unverified' "$tmp/docs/tools/$id/index.html"
  grep -Fq 'No release-qualified SPM installation command' "$tmp/docs/tools/$id/index.html"
  grep -Fq "href=\"tools/$id/\"" "$tmp/docs/tools.html"
done < "$tmp/docs/tools/.generated-tool-ids"
grep -Fq '@simple/test-runner' "$tmp/docs/tools/cli-test/index.html"
grep -Fq 'Source registry usage (not executed)' "$tmp/docs/tools/cli-test/index.html"
grep -Fq 'external SPipe adapter' "$tmp/docs/tools/spipe/index.html"
grep -Fq 'pinned gitlink' "$tmp/docs/tools/spipe/index.html"
grep -Fq '&lt;file.spl&gt;' "$tmp/docs/tools/cli-lex/index.html"
cp "$tmp/docs/tools.html" "$tmp/old-index"
cp "$catalog" "$tmp/catalog.valid"
# Duplicate rows fail without publishing a partial index.
awk '/^    "compiler"/ {print}' "$catalog" >> "$tmp/duplicate"
cat "$tmp/duplicate" >> "$catalog"
set +e
sh "$renderer" >/dev/null 2>&1; status=$?
set -e
test "$status" -eq 2
cmp "$tmp/old-index" "$tmp/docs/tools.html"
cp "$tmp/catalog.valid" "$catalog"
# A source-imported command enters the route queue and retirement only
# removes its generated page, not separately authored files.
sed -i '/^command_count: /s/[0-9][0-9]*$/999/' "$catalog"
count=$(awk '/^command_count:/ {print $2}' "$tmp/catalog.valid")
sed -i "s/^command_count: 999/command_count: $((count+1))/" "$catalog"
printf '%s\n' '    "cli-fixture-tool", "simple", "cli-command", "none", "simple fixture-tool", "Fixture only", "none", "installed_cli_registry_parity", "src/app/cli/command_registry.spl"' >> "$catalog"
sh "$renderer" >/dev/null
test -f "$tmp/docs/tools/cli-fixture-tool/index.html"
mkdir "$tmp/docs/tools/manual-note"
printf 'manual\n' > "$tmp/docs/tools/manual-note/index.html"
cp "$tmp/catalog.valid" "$catalog"
sh "$renderer" >/dev/null
test ! -e "$tmp/docs/tools/cli-fixture-tool/index.html"
test -f "$tmp/docs/tools/manual-note/index.html"
# A local standalone observation cannot promote the installed command.
mkdir -p "$tmp/data/tool_captures" "$tmp/docs/media"
cp "$root/data/tool_captures/cli-orchestrator.sdn" "$root/data/tool_captures/devhub.sdn" "$root/data/tool_captures/cli-caret.sdn" "$root/data/tool_captures/compiler.sdn" "$root/data/tool_captures/cli-spm.sdn" "$root/data/tool_captures/mcp-server.sdn" "$tmp/data/tool_captures/"
cp "$root/data/tool_captures/lsp-mcp-server.sdn" "$tmp/data/tool_captures/"
cp "$root/data/tool_captures/cli-scv.sdn" "$tmp/data/tool_captures/"
cp -R "$root/docs/media/tool-captures" "$tmp/docs/media/"
sh "$renderer" >/dev/null
page="$tmp/docs/tools/cli-orchestrator/index.html"
grep -Fq 'Related local standalone observation, not the installed command' "$page"
grep -Fq 'Installed qualification unverified' "$page"
grep -Fq 'No release-qualified SPM installation command' "$page"
grep -Fq 'Selectable transcript' "$page"
devhub_page="$tmp/docs/tools/devhub/index.html"
grep -Fq 'Actual local native-fixture browser observation' "$devhub_page"
grep -Fq 'Installed qualification unverified' "$devhub_page"
grep -Fq 'No release-qualified SPM installation command' "$devhub_page"
grep -Fq 'Selectable workflow observation' "$devhub_page"
mcp_page="$tmp/docs/tools/mcp-server/index.html"
grep -Fq 'No tool was invoked.' "$mcp_page"
grep -Fq 'Its build lineage, installed package and SDK remain unverified' "$mcp_page"
mcp_assets="$tmp/docs/media/tool-captures/mcp-server/1f24b72c2c55b7c64288eb8f8fb3a5b821e716bc"
python3 "$root/test/mcp_stdio_capture.py" "$mcp_assets"
lsp_page="$tmp/docs/tools/lsp-mcp-server/index.html"
grep -Fq 'returned 17 tool descriptions with input schemas' "$lsp_page"
grep -Fq 'No tool was invoked.' "$lsp_page"
grep -Fq 'Installed qualification unverified' "$lsp_page"
lsp_assets="$tmp/docs/media/tool-captures/lsp-mcp-server/13fc050ba8770c60c9942dc613281bbf843570d4"
python3 "$root/test/lsp_mcp_stdio_capture.py" "$lsp_assets"
scv_page="$tmp/docs/tools/cli-scv/index.html"
grep -Fq 'final rejected wrong-path control' "$scv_page"
grep -Fq 'no restore write, activation or remote publication occurred' "$scv_page"
grep -Fq 'not the installed SCV CLI or restore qualification' "$scv_page"
scv_receipt="$tmp/data/tool_captures/cli-scv.sdn"
cp "$scv_receipt" "$tmp/original-scv-receipt"
sed 's/^producer_sha256=.*/producer_sha256=0000000000000000000000000000000000000000000000000000000000000000/' "$tmp/original-scv-receipt" > "$scv_receipt"
if sh "$renderer" > "$tmp/scv-negative.log" 2>&1; then exit 1; fi
grep -Fq 'invalid tool observation capture cli-scv' "$tmp/scv-negative.log"
mv "$tmp/original-scv-receipt" "$scv_receipt"
spm_page="$tmp/docs/tools/cli-spm/index.html"
grep -Fq 'registry install handler shared with SPM' "$spm_page"
grep -Fq 'Frozen package activation from signed registry metadata' "$spm_page"
spm_template="$tmp/docs/media/tool-captures/cli-spm/672ea76abb3a4c2531b21dc091e57a93a2753301/capture-template.html.txt"
grep -Fq '<h1>Frozen package activation from signed registry metadata</h1>' "$spm_template"
grep -Fq 'Installed qualification unverified' "$spm_page"
grep -Fq 'Source registry usage (not executed)' "$spm_page"
grep -Fq 'The full package dispatcher failed to link' "$spm_page"
spm_receipt="$tmp/data/tool_captures/cli-spm.sdn"
cp "$spm_receipt" "$tmp/original-spm-receipt"
sed 's/^producer_sha256=.*/producer_sha256=0000000000000000000000000000000000000000000000000000000000000000/' "$tmp/original-spm-receipt" > "$spm_receipt"
if sh "$renderer" > "$tmp/spm-negative.log" 2>&1; then exit 1; fi
grep -Fq 'invalid tool observation capture cli-spm' "$tmp/spm-negative.log"
mv "$tmp/original-spm-receipt" "$spm_receipt"
compiler_page="$tmp/docs/tools/compiler/index.html"
grep -Fq 'using the admitted Stage 2 executable' "$compiler_page"
grep -Fq 'Installed qualification unverified' "$compiler_page"
grep -Fq 'Stage 2 admission receipt excerpt' "$compiler_page"
compiler_assets="$tmp/docs/media/tool-captures/compiler/d6e1edd777d2dba6f9c88d1170b7b8fcaa72ab3e"
for command in targets linkers; do
  printf '$ simple %s\n' "$command"
  cat "$compiler_assets/$command.stdout.txt"
  printf '[exit 0; stderr empty]\n'
  if [ "$command" = targets ]; then printf '\n'; fi
done > "$tmp/compiler-transcript"
cmp "$tmp/compiler-transcript" "$compiler_assets/workflow.txt"
caret_page="$tmp/docs/tools/cli-caret/index.html"
grep -Fq 'The native fixture returned the complete page HTML' "$caret_page"
grep -Fq 'Hosted Caret access, browser interaction and installed CLI execution remain unverified' "$caret_page"
grep -Fq 'Installed qualification unverified' "$caret_page"
grep -Fq 'Exact returned HTML (text)' "$caret_page"
cp "$caret_page" "$tmp/original-caret-page"
caret_assets="$tmp/docs/media/tool-captures/cli-caret/1ce0b7bf6ac45a11ff83a7c670f1666828ee8a3e"
cp "$caret_assets/admitted-page.html.txt" "$tmp/original-caret-html"
printf 'changed' >> "$caret_assets/admitted-page.html.txt"
set +e
sh "$renderer" >/dev/null 2>&1; status=$?
set -e
test "$status" -eq 2
cmp "$tmp/original-caret-page" "$caret_page"
cp "$tmp/original-caret-html" "$caret_assets/admitted-page.html.txt"
cp "$page" "$tmp/observed-page"
media="$tmp/docs/media/tool-captures/cli-orchestrator/1becf872baa1f738e77175b531c8bef239f25b7c/terminal.png"
printf 'tampered' >> "$media"
set +e
sh "$renderer" >/dev/null 2>&1; status=$?
set -e
test "$status" -eq 2
cmp "$tmp/observed-page" "$page"
echo 'PASS: source tool identities, package hints, escaping, external adapter, duplicate rejection, route creation and retirement'
