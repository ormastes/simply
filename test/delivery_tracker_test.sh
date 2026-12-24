#!/bin/sh
# Contract tests for scripts/delivery_tracker_db.shs.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/scripts" "$tmp/data"
cp "$root/scripts/delivery_tracker_db.shs" "$tmp/scripts/"
cp "$root/data/software_catalog_seed.sql" "$root/data/software_implementation_progress_schema.sql" "$root/data/software_delivery_plan.sdn" "$tmp/data/"
gen="$tmp/scripts/delivery_tracker_db.shs"
tracker="$tmp/data/software_delivery_plan.sdn"
page="$tmp/docs/delivery/index.html"
cp "$tracker" "$tmp/valid"
fail() { echo "FAIL: $*" >&2; exit 1; }

# --- current data: the emitted SQL loads after the seed and schema ---
sh "$gen" sql > "$tmp/import.sql"
cat "$tmp/data/software_catalog_seed.sql" "$tmp/data/software_implementation_progress_schema.sql" "$tmp/import.sql" > "$tmp/load.sql"
(cd "$tmp" && sqlite3 -batch -bail db < load.sql) || fail 'import SQL did not load'
count() { (cd "$tmp" && sqlite3 -batch -list db "$1") | tr -d '\r'; }
grep -v '^#' "$tmp/valid" > "$tmp/rows"
total=$(grep -c . "$tmp/rows")
staged=$(awk -F'|' '$6 >= 3' "$tmp/rows" | grep -c . || true)
imported=$(count 'SELECT count(DISTINCT implementation_key) FROM software_implementations')
[ "$imported" -gt 0 ] && [ "$((imported + staged))" -eq "$total" ] || fail "imported $imported + staged $staged != $total rows"
[ "$(count 'SELECT count(*) FROM software_implementations WHERE quality_grade >= 3 OR evidence_scope IS NOT NULL')" = 0 ] || fail 'ungrounded evidence was imported'

# --- page counts equal database counts, and two runs are identical ---
sh "$gen" page > "$tmp/summary"
cp "$page" "$tmp/first"
sh "$gen" page > /dev/null
cmp "$tmp/first" "$page" || fail 'page is not deterministic'
count "SELECT '<tr><td><span class=\"st st-' || work_state || '\">' || work_state || '</span></td><td>E' || quality_grade || '</td><td>'
  || count(DISTINCT CASE target_key WHEN 'catalog' THEN kind_id END) || '</td><td>'
  || count(DISTINCT CASE target_key WHEN 'unspecified' THEN implementation_key END) || '</td></tr>'
  FROM software_implementations GROUP BY work_state, quality_grade ORDER BY quality_grade, work_state" > "$tmp/want"
sed -n '/<h2>Counts by state and grade/,/^<\/table>/p' "$page" | grep '^<tr>' > "$tmp/got"
cmp "$tmp/want" "$tmp/got" || fail 'page counts differ from the database'
section_rows() { sed -n "/<h2>$1/,/^<\/table>/p" "$page" | grep -c '^<tr><td' || true; }
[ "$(section_rows 'Work packages')" = "$(count "SELECT count(DISTINCT implementation_key) FROM software_implementations WHERE target_key='unspecified'")" ] || fail 'work package rows'
[ "$(section_rows 'Software kinds')" = "$(count "SELECT count(DISTINCT kind_id) FROM software_implementations WHERE target_key='catalog'")" ] || fail 'kind rows'
[ "$(section_rows 'Staged for review')" = "$staged" ] && [ "$(grep -c '^staged: ' "$tmp/summary")" = "$staged" ] || fail 'staged rows'

# --- each bad row fails, is named, and leaves the page alone ---
# Rows are appended, so tracker edits never invalidate these fixtures.
url=https://github.com/ormastes/simply
with() { { cat "$tmp/valid"; printf '%s\n' "$@"; } > "$tracker"; }
reject() { # reject NAME ROW EXPECTED-TEXT
  with "$2"
  if sh "$gen" page > /dev/null 2> "$tmp/err"; then fail "$1 was accepted"; fi
  grep -Fq "$3" "$tmp/err" || { cat "$tmp/err" >&2; fail "$1 did not report: $3"; }
  cmp -s "$tmp/first" "$page" || fail "$1 changed the page"
}
first_id=$(head -1 "$tmp/rows" | cut -d'|' -f1)
reject duplicate-id "$(head -1 "$tmp/rows")" ": $first_id: duplicate ID"
reject unknown-kind "T-1|work-package|browser,no-such-kind|T|planned|1|P1|simple|Next.|$url" ': T-1: unknown kind reference no-such-kind'
reject field-count "T-1|work-package|browser|T|planned|1|P1|simple|Next." ': T-1: expected 10 fields, found 9'
reject state-grade "T-1|work-package|browser|T|not_started|2|P1|simple|Next.|$url" ': T-1: schema rejects state not_started with grade 2'
reject staged-state-grade "T-1|work-package|browser|T|not_started|3|P1|simple|Next.|$url" ': T-1: schema rejects state not_started with grade 3'
reject unknown-state "T-1|work-package|browser|T|done|1|P1|simple|Next.|$url" ': T-1: schema rejects state done with grade 1'
reject grade-text "T-1|work-package|browser|T|planned|x|P1|simple|Next.|$url" ': T-1: schema rejects state planned with grade x'
reject unknown-area "T-1|package|browser|T|planned|1|P1|simple|Next.|$url" ': T-1: unknown area package'
reject unknown-owner "T-1|work-package|browser|T|planned|1|P1|simple-typo|Next.|$url" ': T-1: owner is not a known repository: simple-typo'

# --- owner mapping and escaping ---
with "T-1|work-package|browser|<b>\"A\" & B's|planned|1|P1|simple-os|Next.|$url" \
  "T-2|work-package|browser|T|planned|1|P1|simple / simple-os|Next.|$url" \
  "T-3|work-package|browser|T|planned|1|P1|simple-erp + engineering profile (proposed)|Next.|$url"
sh "$gen" sql > "$tmp/owners.sql"
grep "'T-1'" "$tmp/owners.sql" | grep -Fq "'existing', 'https://github.com/ormastes/simple-os'" || fail 'single owner mapping'
grep "'T-2'" "$tmp/owners.sql" | grep -Fq "'unassigned', NULL" || fail 'multi-owner mapping'
grep "'T-3'" "$tmp/owners.sql" | grep -Fq "'proposed', NULL" || fail 'proposed owner mapping'
sh "$gen" page > /dev/null
grep -Fq "&lt;b&gt;&quot;A&quot; &amp; B's" "$page" || fail 'label was not escaped'
if grep -Fq '<b>' "$page"; then fail 'raw markup reached the page'; fi

echo "PASS: delivery tracker validates, imports $imported rows, stages $staged and matches its page"
