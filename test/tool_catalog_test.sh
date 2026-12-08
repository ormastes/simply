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
echo 'PASS: source tool identities, package hints, escaping, external adapter, duplicate rejection, route creation and retirement'
