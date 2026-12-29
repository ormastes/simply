#!/bin/sh
# scripts/update_ci_status.sh against a stand-in for the GitHub API.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $1" >&2; cat "$tmp/out/ci-status.json" >&2 2>/dev/null || true; exit 1; }
A=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
B=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb

# The stand-in: the last argument, without the query, names a file.
cat > "$tmp/api" <<'EOF'
#!/bin/sh
for last do :; done
echo "$last" >> "$API_DIR/log"
cat "$API_DIR/$(printf '%s' "${last%%\?*}" | tr '/' '_')"
EOF
chmod +x "$tmp/api"
export API_DIR="$tmp/github" CI_STATUS_API="$tmp/api"
export CI_STATUS_REPOSITORIES="$tmp/repositories.sdn" CI_STATUS_CHECKS="$tmp/checks.sdn"
cat > "$tmp/repositories.sdn" <<'EOF'
# id|repository_id|repository|former_names|visibility|default_branch|release_branch|connection
ide|7|o/ide|none|public|main|none|connected
office|7|o/ide|none|public|main|none|connected
secret|private|o/secret|none|private|main|none|connected
later|9|o/later|none|public|main|none|awaiting-connection
EOF
cat > "$tmp/checks.sdn" <<'EOF'
ide|.github/workflows/ci.yml|push|Build & <Test>|A build; no spec
office|.github/workflows/ci.yml|push|Office|An office build
secret|.github/workflows/ci.yml|push|Build|nothing
EOF

run_json() { # id run_number attempt status head event branch path
  printf '{"id":%s,"run_number":%s,"run_attempt":%s,"status":"%s","head_sha":"%s","event":"%s","head_branch":"%s","path":"%s"}' "$@"
}
job() { printf '{"name":"%s","status":"%s","conclusion":%s,"completed_at":"2026-12-29T01:00:00Z"}' "$1" "$2" "$3"; }
runs() { printf '[{"workflow_runs":[%s]}]' "$1" > "$API_DIR/repos_o_ide_actions_runs"; }
jobs() { printf '[{"jobs":[%s]}]' "$2" > "$API_DIR/repos_o_ide_actions_runs_$1_jobs"; }
github() {
  rm -rf "$API_DIR"; mkdir "$API_DIR"
  echo '{"id":7,"private":false,"default_branch":"main"}' > "$API_DIR/repos_o_ide"
  echo "{\"sha\":\"$A\"}" > "$API_DIR/repos_o_ide_commits_main"
}
W=.github/workflows/ci.yml
collect() { CI_STATUS_NOW=$1 sh "$root/scripts/update_ci_status.sh" "$tmp/out" > "$tmp/log" 2>&1; }
value() { jq -r --arg id "$1" '.projects[] | select(.id == $id) | '"$2" "$tmp/out/ci-status.json" | tr -d '\r'; }
is() { got=$(value "$1" "$2"); [ "$got" = "$3" ] || fail "$1 $2 is '$got', not '$3'"; }

# A passed and a failed job of one run; the repository is read once for both products.
github; runs "$(run_json 11 1 1 completed $A push main $W)"
jobs 11 "$(job 'Build & <Test>' completed '"success"'),$(job Office completed '"failure"'),$(job Optional completed '"skipped"')"
collect 2026-12-29T02:00:00Z || fail 'the first collection'
is ide '.checks[0].state' passed
is ide '.checks[0].run' https://github.com/o/ide/actions/runs/11
is ide '.checks[0].commit' $A
is office '.checks[0].state' failed
is later '.checks | length' 0
[ "$(grep -c '^repos/o/ide$' "$API_DIR/log")" -eq 1 ] || fail 'the shared repository was read twice'
# Private: never asked for, and only the published name is written.
! grep -q secret "$API_DIR/log" || fail 'a private repository was read'
[ "$(jq -c '.projects[] | select(.id == "secret")' "$tmp/out/ci-status.json" | tr -d '\r')" = '{"id":"secret","connection":"private","checks":[]}' ] || fail 'private fields were written'
grep -q 'Build &amp; &lt;Test&gt;' "$tmp/out/ci-status.html" || fail 'the page does not escape names'
grep -q 'A build; no spec' "$tmp/out/ci-status.html" || fail 'the page does not say what the job shows'

# A rerun of the same run: the newest attempt counts.
runs "$(run_json 11 1 2 completed $A push main $W)"
jobs 11 "$(job 'Build & <Test>' completed '"success"'),$(job Office completed '"success"')"
collect 2026-12-29T02:10:00Z || fail 'the rerun'
is office '.checks[0].state' passed; is office '.checks[0].attempt' 2

# Later runs of an older commit, another event, branch or workflow repaint nothing.
runs "$(run_json 11 1 2 completed $A push main $W),$(run_json 12 2 2 completed $B push main $W),$(run_json 13 3 1 completed $A schedule main $W),$(run_json 14 4 1 completed $A push topic $W),$(run_json 15 5 1 completed $A push main .github/workflows/x.yml)"
for id in 12 13 14 15; do jobs $id "$(job 'Build & <Test>' completed '"failure"')"; done
collect 2026-12-29T02:20:00Z || fail 'the unrelated runs'
is ide '.checks[0].state' passed; is ide '.checks[0].run' https://github.com/o/ide/actions/runs/11

# Two runs at the head: the newer one counts, in whatever order they are listed.
jobs 16 "$(job 'Build & <Test>' completed '"failure"')"
runs "$(run_json 11 1 2 completed $A push main $W),$(run_json 16 6 1 completed $A push main $W)"
collect 2026-12-29T02:25:00Z || fail 'the second run'
is ide '.checks[0].state' failed
runs "$(run_json 16 6 1 completed $A push main $W),$(run_json 11 1 2 completed $A push main $W)"
collect 2026-12-29T02:26:00Z || fail 'the second run, listed first'
is ide '.checks[0].state' failed

# A new head without a run is missing; the pass of the old head is gone.
echo "{\"sha\":\"$B\"}" > "$API_DIR/repos_o_ide_commits_main"
runs "$(run_json 11 1 2 completed $A push main $W)"
collect 2026-12-29T02:30:00Z || fail 'the new head'
is ide '.checks[0].state' missing; is ide '.checks[0].run' null; is ide '.checks[0].commit' $B

# Not finished, cancelled, skipped, and a job that a finished run does not have.
github; runs "$(run_json 11 1 1 in_progress $A push main $W)"
jobs 11 "$(job 'Build & <Test>' in_progress null)"
collect 2026-12-29T02:40:00Z || fail 'the unfinished run'
is ide '.checks[0].state' running; is office '.checks[0].state' queued
runs "$(run_json 11 1 1 completed $A push main $W)"
jobs 11 "$(job 'Build & <Test>' completed '"cancelled"')"
collect 2026-12-29T02:50:00Z || fail 'the cancelled run'
is ide '.checks[0].state' cancelled; is office '.checks[0].state' missing
jobs 11 "$(job 'Build & <Test>' completed '"skipped"'),$(job Office completed '"timed_out"')"
collect 2026-12-29T03:00:00Z || fail 'the skipped job'
is ide '.checks[0].state' skipped; is office '.checks[0].state' failed

# GitHub cannot be read: the last observation stays with its date, and the script fails.
rm "$API_DIR/repos_o_ide_actions_runs"
if collect 2026-12-29T04:00:00Z; then fail 'an unread result passed'; fi
is ide '.checks[0].state' skipped
is ide '.checks[0].observed_at' 2026-12-29T03:00:00Z
is ide '.checks[0].error' 'the workflow runs could not be read'
is ide '.checks[0].stale' false
if collect 2026-12-29T04:00:01Z; then fail 'an unread result passed'; fi
is ide '.checks[0].stale' true
grep -q '(stale)' "$tmp/out/ci-status.html" || fail 'the page does not mark a stale result'

# Another repository under the recorded name, or one that became private.
for answer in '{"id":8,"private":false,"default_branch":"main"}' '{"id":7,"private":true,"default_branch":"main"}'; do
  github; echo "$answer" > "$API_DIR/repos_o_ide"
  if collect 2026-12-29T05:00:00Z; then fail "accepted $answer"; fi
  ! grep -q actions "$API_DIR/log" || fail "read the runs of $answer"
done
# Two jobs of one name have no single result.
github; runs "$(run_json 11 1 1 completed $A push main $W)"
jobs 11 "$(job Office completed '"success"'),$(job Office completed '"failure"')"
if collect 2026-12-29T05:10:00Z; then fail 'two jobs of one name passed'; fi
is office '.checks[0].error' 'the run has two jobs of this name'

# An answer of another shape is a failed read, not a missing run.
for answer in '{}' '[{}]' '[]x' ''; do
  github; printf '%s' "$answer" > "$API_DIR/repos_o_ide_actions_runs"
  if collect 2026-12-29T05:12:00Z; then fail "accepted the runs '$answer'"; fi
  is office '.checks[0].error | startswith("the ")' true
  is office '.checks[0].observed_at' 2026-12-29T03:00:00Z
  is office '.checks[0].state' failed
done
github; runs "$(run_json 11 1 1 completed $A push main $W)"; echo '{}' > "$API_DIR/repos_o_ide_actions_runs_11_jobs"
if collect 2026-12-29T05:13:00Z; then fail 'accepted jobs of another shape'; fi
is office '.checks[0].error' 'the answer about the jobs is not understood'
github; echo '{"id":7,"private":false,"default_branch":"trunk"}' > "$API_DIR/repos_o_ide"
if collect 2026-12-29T05:14:00Z; then fail 'accepted another default branch'; fi
is office '.checks[0].error' 'the default branch is not the recorded one'

# The run and the job may be on a later page.
github
printf '[{"workflow_runs":[]},{"workflow_runs":[%s]}]' "$(run_json 11 1 1 completed $A push main $W)" > "$API_DIR/repos_o_ide_actions_runs"
printf '[{"jobs":[]},{"jobs":[%s,%s]}]' "$(job 'Build & <Test>' completed '"success"')" "$(job Office completed '"success"')" > "$API_DIR/repos_o_ide_actions_runs_11_jobs"
collect 2026-12-29T05:15:00Z || fail 'the later page'
is ide '.checks[0].state' passed

# A damaged snapshot is not overwritten.
echo broken > "$tmp/out/ci-status.json"
if collect 2026-12-29T05:20:00Z; then fail 'a damaged snapshot was accepted'; fi
[ "$(cat "$tmp/out/ci-status.json")" = broken ] || fail 'the damaged snapshot was overwritten'

# The tracked lists agree with the catalog.
cut -d'|' -f1 "$root/data/projects.sdn" | grep -v '^#' | grep . | sort > "$tmp/catalog"
cut -d'|' -f1 "$root/data/project_repositories.sdn" | grep -v '^#' | grep . | sort > "$tmp/mapped"
cmp "$tmp/catalog" "$tmp/mapped" || fail 'data/project_repositories.sdn does not list the projects of data/projects.sdn'
echo 'PASS: CI status counts only the named job at the current head and keeps the last result when GitHub cannot be read'
