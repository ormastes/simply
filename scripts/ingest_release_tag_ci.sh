#!/bin/sh
# Ingests one validated `simple-ci-release-tag` event payload into
# data/release_tag_ci_status.sdn (one row per repository + release_line).
#
# usage:
#   sh scripts/ingest_release_tag_ci.sh \
#     --payload <file> \
#     [--store <file>] \
#     [--repositories <file>] \
#     [--out-json <file>] \
#     [--github-output <file>]
#
# Fail-closed: any validation, repository policy, SemVer ordering, or store
# integrity error exits non-zero without mutating --store or --out-json.
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
payload=""
store="$root/data/release_tag_ci_status.sdn"
repositories="$root/data/project_repositories.sdn"
out_json=""
github_output=""
header="# repository|repository_id|release_line|tag|commit|result_digest|idempotency_key|run_ids|platforms|profiles|signing_state|artifact_links|check_counts|durations|recorded_at"

usage() {
  echo "usage: ingest_release_tag_ci.sh --payload <file> [--store <file>] [--repositories <file>] [--out-json <file>] [--github-output <file>]" >&2
  exit 2
}

die() {
  echo "FAIL: $1" >&2
  exit "${2:-1}"
}

now_ms() {
  ms=$(date +%s%3N 2>/dev/null || true)
  case $ms in
    ''|*[!0-9]*)
      printf '%s000\n' "$(date +%s)"
      ;;
    *)
      printf '%s\n' "$ms"
      ;;
  esac
}

start_ms=$(now_ms)

while [ $# -gt 0 ]; do
  case $1 in
    --payload)
      [ $# -ge 2 ] || usage
      payload=$2; shift 2 ;;
    --store)
      [ $# -ge 2 ] || usage
      store=$2; shift 2 ;;
    --repositories)
      [ $# -ge 2 ] || usage
      repositories=$2; shift 2 ;;
    --out-json)
      [ $# -ge 2 ] || usage
      out_json=$2; shift 2 ;;
    --github-output)
      [ $# -ge 2 ] || usage
      github_output=$2; shift 2 ;;
    -h|--help)
      usage ;;
    *)
      echo "FAIL: unknown argument: $1" >&2
      usage ;;
  esac
done

[ -n "$payload" ] || usage
[ -f "$payload" ] && [ -s "$payload" ] || die "payload file is missing or empty: $payload" 2
[ -f "$repositories" ] && [ -s "$repositories" ] || die "repositories file is missing or empty: $repositories" 2

tmp=$(mktemp -d)
store_tmp=""
out_tmp=""
cleanup() {
  rm -rf "$tmp"
  [ -n "$store_tmp" ] && rm -f "$store_tmp" || true
  [ -n "$out_tmp" ] && rm -f "$out_tmp" || true
}
trap cleanup EXIT

# Avoid piping jq directly so jq errors are never masked; strip CR for Windows jq.
jqr() {
  command jq "$@" > "$tmp/jq" || return 1
  tr -d '\r' < "$tmp/jq"
}

semver_cmp() {
  awk -v a="$1" -v b="$2" '
  function numcmp(x, y) {
    if (length(x) < length(y)) return -1
    if (length(x) > length(y)) return 1
    if (x < y) return -1
    if (x > y) return 1
    return 0
  }
  function parse(t, out,    core, rc, p) {
    sub(/^v/, "", t)
    if (match(t, /-rc\./)) {
      core = substr(t, 1, RSTART - 1)
      rc = substr(t, RSTART + 4)
      out["pre"] = 1
      out["rc"] = rc
    } else {
      core = t
      out["pre"] = 0
      out["rc"] = "0"
    }
    split(core, p, ".")
    out["maj"] = p[1]; out["min"] = p[2]; out["pat"] = p[3]
  }
  BEGIN {
    parse(a, pa); parse(b, pb)
    c = numcmp(pa["maj"], pb["maj"]); if (c != 0) { print c; exit 0 }
    c = numcmp(pa["min"], pb["min"]); if (c != 0) { print c; exit 0 }
    c = numcmp(pa["pat"], pb["pat"]); if (c != 0) { print c; exit 0 }
    if (pa["pre"] != pb["pre"]) { print (pa["pre"] == 0 ? 1 : -1); exit 0 }
    if (pa["pre"] == 1) { print numcmp(pa["rc"], pb["rc"]); exit 0 }
    print 0
  }'
}

sha256_of() {
  printf '%s' "$1" | sha256sum | awk '{print $1}'
}

emit_github_output() {
  changed_val=$1
  key_val=$2
  [ -n "$github_output" ] || return 0
  end_ms=$(now_ms)
  proc_ms=$((end_ms - start_ms))
  [ "$proc_ms" -ge 0 ] || proc_ms=0
  out_dir=$(dirname "$github_output")
  [ -d "$out_dir" ] || mkdir -p "$out_dir"
  {
    printf 'changed=%s\n' "$changed_val"
    printf 'processing_ms=%s\n' "$proc_ms"
    printf 'idempotency_key=%s\n' "$key_val"
  } >> "$github_output"
}

write_projection_json() {
  store_src=$1
  dest=$2
  dest_dir=$(dirname "$dest")
  mkdir -p "$dest_dir" || die "cannot create directory for --out-json: $dest_dir" 1
  out_tmp=$(mktemp "$dest_dir/.release_tag_ci_status_json.XXXXXX") || die "cannot create temp file for --out-json: $dest" 1
  : > "$tmp/entries.ndjson"
  tr -d '\r' < "$store_src" | awk -F'|' '!/^#/ && NF == 15 { print }' > "$tmp/store_rows"
  while IFS='|' read -r r_repo r_repoid r_line r_tag r_commit r_digest r_key r_run_ids r_platforms r_profiles r_signing r_links r_counts r_durations r_recorded; do
    jqr -nc \
      --arg repository "$r_repo" \
      --argjson repository_id "$r_repoid" \
      --arg release_line "$r_line" \
      --arg tag "$r_tag" \
      --arg commit "$r_commit" \
      --arg result_digest "$r_digest" \
      --arg idempotency_key "$r_key" \
      --arg run_ids "$r_run_ids" \
      --arg platforms "$r_platforms" \
      --arg profiles "$r_profiles" \
      --arg signing_state "$r_signing" \
      --arg artifact_links "$r_links" \
      --arg check_counts "$r_counts" \
      --arg durations "$r_durations" \
      --arg recorded_at "$r_recorded" \
      '{
        repository: $repository,
        repository_id: $repository_id,
        release_line: $release_line,
        tag: $tag,
        commit: $commit,
        result_digest: $result_digest,
        idempotency_key: $idempotency_key,
        run_ids: ($run_ids | split(",") | map(if test("^[0-9]+$") then tonumber else . end)),
        platforms: ($platforms | split(",")),
        profiles: ($profiles | split(",")),
        signing_state: $signing_state,
        artifact_links: ($artifact_links | fromjson),
        check_counts: ($check_counts | fromjson),
        durations: ($durations | fromjson),
        recorded_at: $recorded_at
      }' >> "$tmp/entries.ndjson" || die "failed to serialize projection JSON" 1
  done < "$tmp/store_rows"
  generated_at=${INGEST_RELEASE_TAG_NOW:-$(date -u '+%Y-%m-%dT%H:%M:%SZ')}
  jqr -s --arg generated_at "$generated_at" \
    '{schema: "simply/release-tag-ci-status/1", generated_at: $generated_at, entries: .}' \
    "$tmp/entries.ndjson" > "$out_tmp" || die "failed to write projection JSON" 1
  [ -s "$out_tmp" ] || die "projection JSON is empty" 1
}

# 1. Parse and validate JSON payload shape and fields.
tr -d '\r' < "$payload" > "$tmp/payload.raw"
command jq -es 'length == 1 and (.[0] | type == "object")' "$tmp/payload.raw" >/dev/null 2>&1 ||
  die "malformed JSON payload (expected a single JSON object)" 1

default_recorded_at=${INGEST_RELEASE_TAG_NOW:-$(date -u '+%Y-%m-%dT%H:%M:%SZ')}
jqr -r --arg default_now "$default_recorded_at" '
  def safe_str:
    type == "string" and length > 0
    and test("\\S")
    and (explode | all(. >= 32 and (. < 127 or . > 159) and . != 92 and . != 124));
  def safe_token:
    safe_str and (test("[,[:space:]]") | not);
  def safe_repo:
    safe_token and length <= 200 and test("^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$")
    and (contains("..") | not);
  def safe_repo_id:
    (type == "number" and . == floor and . > 0 and isfinite)
    or (type == "string" and test("^[1-9][0-9]*$"));
  def safe_release_line:
    safe_token and length <= 128 and test("^release/[A-Za-z0-9._-]+$")
    and (contains("..") | not) and (contains("//") | not)
    and (startswith("release/.") | not) and (endswith(".") | not);
  def safe_semver_tag:
    safe_token and test("^v(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)(-rc\\.(0|[1-9][0-9]*))?$");
  def safe_commit:
    safe_token and test("^[0-9a-f]{40}$");
  def safe_digest:
    safe_token and test("^(sha256:)?[0-9a-f]{64}$");
  def safe_run_id:
    (type == "number" and . == floor and . > 0 and isfinite)
    or (safe_token and test("^[A-Za-z0-9._:-]+$"));
  def safe_https_url:
    safe_str and (test("[[:space:]<>\"'\''`\\\\]") | not)
    and test("^https://([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)(\\.([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?))*(:([1-9][0-9]{0,4}))?(/[^[:space:]<>\"'\''`\\\\|]*)?$")
    and (capture("^https://[^:/]+(?::(?<port>[0-9]+))?").port as $p | ($p == null or ($p | tonumber) <= 65535));
  def safe_counts:
    type == "object" and length > 0
    and (keys | all(safe_token and test("^[A-Za-z0-9._-]+$")))
    and (to_entries | all(.value | type == "number" and . == floor and . >= 0 and isfinite));
  def safe_durations:
    type == "object" and length > 0
    and (keys | all(safe_token and test("^[A-Za-z0-9._-]+$")))
    and (to_entries | all(.value | type == "number" and . >= 0 and isfinite));

  if .event != "simple-ci-release-tag" then error("event must be simple-ci-release-tag")
  elif (.repository | safe_repo | not) then error("invalid repository")
  elif (.repository_id | safe_repo_id | not) then error("invalid repository_id")
  elif (.release_line | safe_release_line | not) then error("invalid release_line")
  elif (.tag | safe_semver_tag | not) then error("invalid release tag (strict SemVer vMAJOR.MINOR.PATCH[-rc.N] required)")
  elif (.commit | safe_commit | not) then error("invalid commit SHA (40-hex lowercase required)")
  elif (.result_digest | safe_digest | not) then error("invalid result_digest (64-hex SHA-256 or sha256:<64-hex> required)")
  elif ((.run_ids | type) != "array" or (.run_ids | length) == 0 or (.run_ids | all(safe_run_id) | not)) then error("invalid run_ids (non-empty array required)")
  elif ((.platforms | type) != "array" or (.platforms | length) == 0 or (.platforms | all(safe_token) | not)) then error("invalid platforms (non-empty array required)")
  elif ((.profiles | type) != "array" or (.profiles | length) == 0 or (.profiles | all(safe_token) | not)) then error("invalid profiles (non-empty array required)")
  elif (.signing_state | safe_str | not) then error("invalid signing_state")
  elif ((.artifact_links | type) != "array" or (.artifact_links | all(safe_https_url) | not)) then error("invalid artifact_links (https:// URLs only)")
  elif (.check_counts | safe_counts | not) then error("invalid check_counts")
  elif (.durations | safe_durations | not) then error("invalid durations")
  elif ((has("recorded_at") and .recorded_at != null) and (.recorded_at | safe_token | not)) then error("invalid recorded_at")
  else
    [
      .repository,
      (.repository_id | tostring),
      .release_line,
      .tag,
      .commit,
      .result_digest,
      (.run_ids | map(tostring) | join(",")),
      (.platforms | join(",")),
      (.profiles | join(",")),
      .signing_state,
      (.artifact_links | tojson),
      (.check_counts | tojson),
      (.durations | tojson),
      (if (has("recorded_at") and .recorded_at != null) then .recorded_at else $default_now end)
    ] | @tsv
  end
' "$tmp/payload.raw" > "$tmp/fields.tsv" 2> "$tmp/jq.err" || {
  err=$(tr -d '\r' < "$tmp/jq.err" | head -n 1)
  die "payload validation failed: ${err:-invalid schema}" 1
}

# Re-canonicalize JSON columns with -cS for deterministic SDN output.
IFS='	' read -r repo repo_id release_line tag commit result_digest run_ids platforms profiles signing_state artifact_links_raw check_counts_raw durations_raw recorded_at < "$tmp/fields.tsv"

# Defensive check against empty/malformed parsed fields.
[ -n "$repo" ] && [ -n "$repo_id" ] && [ -n "$release_line" ] && [ -n "$tag" ] || die "missing required payload fields" 1

artifact_links=$(printf '%s' "$artifact_links_raw" | jqr -c '.')
check_counts=$(printf '%s' "$check_counts_raw" | jqr -cS 'with_entries(.value |= (if . == 0 then 0 else . end))')
durations=$(printf '%s' "$durations_raw" | jqr -cS 'with_entries(.value |= (if . == 0 then 0 else . end))')

# 2. Verify repository & repository_id match a public entry in project_repositories.sdn.
tr -d '\r' < "$repositories" > "$tmp/repositories.sdn"
repo_check=$(awk -F'|' -v want_repo="$repo" -v want_id="$repo_id" '
  BEGIN { match_ok = 0; bad = 0; saw_repo = 0 }
  /^#/ || /^[ \t]*$/ { next }
  {
    if (NF != 8) next
    rid = $2; rname = $3; vis = $5
    if (rname == want_repo) {
      saw_repo = 1
      if (vis != "public") {
        bad = 1
      } else if (rid != want_id || rid !~ /^[1-9][0-9]*$/) {
        bad = 2
      } else {
        match_ok++
      }
    }
  }
  END {
    if (bad == 1) print "private"
    else if (bad == 2) print "id_mismatch"
    else if (saw_repo == 0) print "unknown"
    else if (match_ok > 0) print "ok"
    else print "unknown"
  }' "$tmp/repositories.sdn")

case $repo_check in
  ok) ;;
  private) die "repository is private and cannot be ingested: $repo" 1 ;;
  id_mismatch) die "repository_id does not match public entry for $repo" 1 ;;
  *) die "unknown repository not registered in $repositories: $repo" 1 ;;
esac

# 3. Compute canonical idempotency key.
idempotency_key=$(sha256_of "${repo}|${release_line}|${tag}|${commit}|${result_digest}")
case $idempotency_key in
  [0-9a-f][0-9a-f]*)
    [ "${#idempotency_key}" -eq 64 ] || die "failed to compute sha256 idempotency key" 1
    ;;
  *)
    die "failed to compute sha256 idempotency key" 1
    ;;
esac

new_row="${repo}|${repo_id}|${release_line}|${tag}|${commit}|${result_digest}|${idempotency_key}|${run_ids}|${platforms}|${profiles}|${signing_state}|${artifact_links}|${check_counts}|${durations}|${recorded_at}"

# 4. Validate existing store (if present) and compare against existing (repository, release_line) row.
: > "$tmp/other_rows"
existing_tag=""
existing_key=""

if [ -f "$store" ]; then
  tr -d '\r' < "$store" > "$tmp/store.in"
  if [ -s "$tmp/store.in" ]; then
    first_line=$(sed -n '1p' "$tmp/store.in")
    [ "$first_line" = "$header" ] || die "store header is invalid or corrupt: $store" 2
    awk -F'|' -v want_repo="$repo" -v want_line="$release_line" \
      -v others="$tmp/other_rows" -v match_file="$tmp/match_row" '
      BEGIN { bad = "" }
      NR == 1 { next }
      /^[ \t]*$/ { next }
      /^#/ { next }
      {
        if (NF != 15) {
          bad = "bad_cols"
          exit 1
        }
        if ($2 !~ /^[1-9][0-9]*$/) {
          bad = "bad_repo_id"
          exit 1
        }
        if ($4 !~ /^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-rc\.(0|[1-9][0-9]*))?$/) {
          bad = "bad_tag"
          exit 1
        }
        k = $1 SUBSEP $3
        if (seen[k]++) {
          bad = "dup_key"
          exit 1
        }
        if ($1 == want_repo && $3 == want_line) {
          print $0 > match_file
        } else {
          print $0 > others
        }
      }
      END {
        if (bad != "") print bad
        else print "ok"
      }' "$tmp/store.in" > "$tmp/store_status" || true
    store_status=$(cat "$tmp/store_status")
    [ "$store_status" = "ok" ] || die "store is corrupt ($store_status): $store" 2
    if [ -s "$tmp/match_row" ]; then
      IFS='|' read -r _ _ _ existing_tag _ _ existing_key _ < "$tmp/match_row"
    fi
  fi
fi

# 5. Idempotency check & SemVer monotonic guard.
if [ -n "$existing_key" ] && [ "$existing_key" = "$idempotency_key" ]; then
  if [ -n "$out_json" ] && [ ! -f "$out_json" ]; then
    write_projection_json "$tmp/store.in" "$out_json"
    mv "$out_tmp" "$out_json"
    out_tmp=""
  fi
  emit_github_output "false" "$idempotency_key"
  echo "NOOP: $repo $release_line $tag already ingested (idempotency_key=$idempotency_key)"
  exit 0
fi

if [ -n "$existing_tag" ]; then
  cmp_rc=$(semver_cmp "$tag" "$existing_tag")
  if [ "$cmp_rc" -lt 0 ]; then
    die "superseded tag rejected: $tag is older than existing $existing_tag for $repo $release_line" 1
  fi
fi

# 6. Atomically stage updated store & optional projection JSON before committing either.
store_dir=$(dirname "$store")
mkdir -p "$store_dir" || die "cannot create directory for --store: $store_dir" 1
store_tmp=$(mktemp "$store_dir/.release_tag_ci_status.XXXXXX") || die "cannot create temp file for --store: $store" 1
{
  printf '%s\n' "$header"
  {
    cat "$tmp/other_rows"
    printf '%s\n' "$new_row"
  } | LC_ALL=C sort -t'|' -k1,1 -k3,3
} > "$store_tmp"

[ -s "$store_tmp" ] || die "generated store is empty" 1

if [ -n "$out_json" ]; then
  write_projection_json "$store_tmp" "$out_json"
fi

mv "$store_tmp" "$store"
store_tmp=""

if [ -n "$out_json" ]; then
  mv "$out_tmp" "$out_json"
  out_tmp=""
fi

emit_github_output "true" "$idempotency_key"
echo "UPDATED: $repo $release_line $tag (idempotency_key=$idempotency_key)"
