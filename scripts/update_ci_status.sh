#!/bin/sh
# Reads the CI result of every connected project from GitHub and writes one dated
# snapshot: ci-status.json and ci-status.html. It publishes nothing.
#
# usage: sh scripts/update_ci_status.sh <output directory>
#
# What counts is in data/project_repositories.sdn and data/project_ci_checks.sdn:
# the named job, in the newest run of its workflow and event, at the current head
# of the default branch. A private repository is never read.
# When GitHub cannot be read, the last observation in <output directory> stays with
# its own date, and the script exits 1 after writing the snapshot.
#
# CI_STATUS_API (default "gh api") and CI_STATUS_NOW replace GitHub and the clock in
# test/ci_status_test.sh.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
repositories=${CI_STATUS_REPOSITORIES:-$root/data/project_repositories.sdn}
checks=${CI_STATUS_CHECKS:-$root/data/project_ci_checks.sdn}
api=${CI_STATUS_API:-gh api}
now=${CI_STATUS_NOW:-$(date -u '+%Y-%m-%dT%H:%M:%SZ')}
[ $# -eq 1 ] || { echo 'usage: update_ci_status.sh <output directory>' >&2; exit 2; }
out=$1; mkdir -p "$out"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
# Not a pipe: a pipe would hide that jq failed.
jq() { command jq "$@" > "$tmp/jq" || return 1; tr -d '\r' < "$tmp/jq"; }

tr -d '\r' < "$repositories" > "$tmp/repositories"
tr -d '\r' < "$checks" > "$tmp/all-checks"
previous=$out/ci-status.json
if [ -f "$previous" ]; then
  command jq -e '.schema == "simply/ci-status/1"' "$previous" >/dev/null 2>&1 ||
    { echo "FAIL: $previous is not a CI status snapshot" >&2; exit 2; }
  cp "$previous" "$tmp/previous.json"
else
  echo '{"projects":[]}' > "$tmp/previous.json"
fi

# The answer must be a list of pages that all have the field; anything else is an error.
pages='def pages(f): if type == "array" and length > 0 and all(.[]; type == "object" and (f | type) == "array") then .[] | f[] else error("not pages") end;'

# get <file> <api arguments>: one request per file, so that a repository with two
# products is read once.
get() {
  file=$1; shift
  [ ! -f "$file.failed" ] || return 1
  [ -s "$file" ] && return 0
  if $api "$@" > "$file" 2> "$file.error" && command jq -e . "$file" >/dev/null 2>&1; then return 0; fi
  rm -f "$file"; : > "$file.failed"; return 1
}

# read_repository <id> <owner/name> <branch>: leaves $dir/head.json and $dir/runs.json,
# or sets $problem.
read_repository() {
  dir=$tmp/$1; mkdir -p "$dir"
  get "$dir/repository.json" "repos/$2" || { problem='the repository could not be read'; return 1; }
  command jq -e --argjson id "$1" '.id == $id' "$dir/repository.json" >/dev/null ||
    { problem='the repository id is not the recorded one'; return 1; }
  command jq -e '.private == false' "$dir/repository.json" >/dev/null ||
    { problem='the repository is not public'; return 1; }
  command jq -e --arg b "$3" '.default_branch == $b' "$dir/repository.json" >/dev/null ||
    { problem='the default branch is not the recorded one'; return 1; }
  get "$dir/head.json" "repos/$2/commits/$3" || { problem='the branch head could not be read'; return 1; }
  head=$(jq -r '.sha // ""' "$dir/head.json")
  printf '%s' "$head" | grep -Eq '^[0-9a-f]{40}$' || { problem='the branch head is not a commit'; return 1; }
  get "$dir/runs.json" --paginate --slurp "repos/$2/actions/runs?head_sha=$head&per_page=100" ||
    { problem='the workflow runs could not be read'; return 1; }
}

# observe <repository id> <owner/name> <branch> <workflow> <event> <job>: prints the
# observation, or sets $problem.
observe() {
  read_repository "$1" "$2" "$3" || return 1
  # The query is not trusted to filter: another commit, event or branch never counts.
  jq -c --arg head "$head" --arg branch "$3" --arg workflow "$4" --arg event "$5" "$pages"'
    [pages(.workflow_runs) | select(.head_sha == $head and .head_branch == $branch
      and .event == $event and .path == $workflow)] | max_by(.run_number) // empty
    | {id, run_attempt, status}' "$dir/runs.json" 2>/dev/null > "$tmp/run" ||
    { problem='the answer about the workflow runs is not understood'; return 1; }
  if [ ! -s "$tmp/run" ]; then
    jq -nc --arg head "$head" '{state: "missing", commit: $head, run: null, completed_at: null}'
    return 0
  fi
  run=$(jq -r '.id' "$tmp/run")
  case $run in ''|*[!0-9]*) problem='the run has no id'; return 1;; esac
  get "$dir/jobs-$run.json" --paginate --slurp "repos/$2/actions/runs/$run/jobs?filter=latest&per_page=100" ||
    { problem='the jobs of the run could not be read'; return 1; }
  jq -c --arg head "$head" --arg job "$6" --arg base "https://github.com/$2/actions/runs/$run" --slurpfile run "$tmp/run" "$pages"'
    [pages(.jobs) | select(.name == $job)] as $found
    | if ($found | length) > 1 then {two: true} else
      ($found[0] // null) as $j
    | (if $j == null then (if $run[0].status == "completed" then "missing" else "queued" end)
       elif $j.status == "in_progress" then "running"
       elif $j.status != "completed" then "queued"
       elif $j.conclusion == "success" then "passed"
       elif $j.conclusion == "cancelled" then "cancelled"
       elif $j.conclusion == "skipped" then "skipped"
       else "failed" end) as $state
    | {state: $state, commit: $head, run: $base, attempt: $run[0].run_attempt,
       completed_at: (if $j == null then null else $j.completed_at end)} end' "$dir/jobs-$run.json" 2>/dev/null > "$tmp/observation" ||
    { problem='the answer about the jobs is not understood'; return 1; }
  ! grep -q '"two":true' "$tmp/observation" || { problem='the run has two jobs of this name'; return 1; }
  cat "$tmp/observation"
}

failures=0
: > "$tmp/rows"
while IFS='|' read -r id repository_id repository former visibility branch release connection; do
  case $id in ''|'#'*) continue;; esac
  if [ "$visibility" != public ]; then
    # Only what data/projects.sdn already publishes.
    jq -nc --arg id "$id" '{id: $id, connection: "private", checks: []}' >> "$tmp/rows"
    continue
  fi
  : > "$tmp/checks"
  if [ "$connection" = connected ]; then
    grep -F "$id|" "$tmp/all-checks" > "$tmp/listed" || true
    while IFS='|' read -r check_id workflow event job proves; do
      [ "$check_id" = "$id" ] || continue
      problem=''
      # Not in $( ): observe reports its problem in a variable.
      if observe "$repository_id" "$repository" "$branch" "$workflow" "$event" "$job" > "$tmp/new"; then
        jq -c --arg now "$now" '. + {observed_at: $now, error: null}' "$tmp/new" > "$tmp/result"
      else
        failures=$((failures + 1))
        echo "WARN: $id, $job: $problem" >&2
        jq -c --arg id "$id" --arg w "$workflow" --arg j "$job" --arg problem "$problem" '
          ([.projects[] | select(.id == $id) | .checks[] | select(.workflow == $w and .job == $j)][0]
           // {state: "unknown", commit: null, run: null, completed_at: null, observed_at: null})
          + {error: $problem}' "$tmp/previous.json" > "$tmp/result"
      fi
      # Two missed collections, 30 minutes apart, make an observation stale.
      jq -c --arg w "$workflow" --arg e "$event" --arg j "$job" --arg proves "$proves" --arg now "$now" '
        . + {workflow: $w, event: $e, job: $j, proves: $proves,
             stale: (.observed_at == null or (($now | fromdateiso8601) - (.observed_at | fromdateiso8601)) > 3600)}' \
        "$tmp/result" >> "$tmp/checks"
    done < "$tmp/listed"
    [ -s "$tmp/checks" ] || { echo "FAIL: $id is connected, but no job is listed for it" >&2; exit 2; }
  fi
  jq -sc --arg id "$id" --arg repository "$repository" --arg branch "$branch" --arg connection "$connection" \
    '{id: $id, repository: $repository, branch: $branch, connection: $connection, checks: .}' "$tmp/checks" >> "$tmp/rows"
done < "$tmp/repositories"
[ "$(wc -l < "$tmp/rows")" -eq "$(grep -Evc '^(#|$)' "$tmp/repositories")" ] || { echo 'FAIL: a project has no row' >&2; exit 2; }

jq -s --arg now "$now" '{schema: "simply/ci-status/1", collected_at: $now, projects: .}' "$tmp/rows" > "$tmp/ci-status.json"
[ -s "$tmp/ci-status.json" ] || { echo 'FAIL: no snapshot' >&2; exit 2; }
jq -r '
  def cell: tostring | @html;
  "<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content=\"width=device-width\"><title>CI status</title>",
  "<h1>CI status</h1><p>Collected \(.collected_at | cell). A passed job is no proof that the product works; the last column says what it shows.</p>",
  "<table><tr><th>Project<th>Branch<th>Job<th>Result<th>Commit<th>Observed<th>What the job shows</tr>",
  (.projects[] | . as $p | .checks[] |
    "<tr><td>\($p.id | cell)<td>\($p.branch | cell)<td>\(.job | cell)<td>"
    + (if .run then "<a href=\"\(.run | cell)\">\(.state | cell)</a>" else (.state | cell) end)
    + (if .stale then " (stale)" else "" end)
    + (if .error then "<br>\(.error | cell)" else "" end)
    + "<td>\((.commit // "none")[0:10] | cell)<td>\(.observed_at // "never" | cell)<td>\(.proves | cell)</tr>"),
  "</table><p>CI is not read for: \([.projects[] | select(.checks == []) | .id] | join(", ") | cell).</p></html>"
' "$tmp/ci-status.json" > "$tmp/ci-status.html"
mv "$tmp/ci-status.html" "$out/ci-status.html"
mv "$tmp/ci-status.json" "$out/ci-status.json"
jq -r '"collected \(.collected_at)", (.projects[] | .id as $p | .checks[] | "\($p): \(.job): \(.state)\(if .stale then " (stale)" else "" end)")' "$out/ci-status.json"
[ "$failures" -eq 0 ] || { echo "FAIL: $failures result(s) could not be read" >&2; exit 1; }
