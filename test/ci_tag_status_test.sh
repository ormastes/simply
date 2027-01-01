#!/bin/sh
# Tests scripts/ingest_release_tag_ci.sh fail-closed validation, idempotency,
# SemVer monotonicity, and per-(repository, release_line) row isolation.
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
script="$root/scripts/ingest_release_tag_ci.sh"
repos="$root/data/project_repositories.sdn"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

pass_count=0
fail() {
  echo "FAIL: $1" >&2
  exit 1
}
pass() {
  pass_count=$((pass_count + 1))
}

A=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
B=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
C=cccccccccccccccccccccccccccccccccccccccc
D1=1111111111111111111111111111111111111111111111111111111111111111
D2=2222222222222222222222222222222222222222222222222222222222222222
D3=3333333333333333333333333333333333333333333333333333333333333333
D4=4444444444444444444444444444444444444444444444444444444444444444
D5=5555555555555555555555555555555555555555555555555555555555555555

store="$tmp/release_tag_ci_status.sdn"
out_json="$tmp/out.json"
gh_out="$tmp/gh_out"

make_payload() {
  # Args: file event repo repo_id release_line tag commit digest
  cat > "$1" <<EOF
{
  "event": "$2",
  "repository": "$3",
  "repository_id": $4,
  "release_line": "$5",
  "tag": "$6",
  "commit": "$7",
  "result_digest": "$8",
  "run_ids": [1001, 1002],
  "platforms": ["linux-x86_64", "macos-arm64"],
  "profiles": ["release", "minimal"],
  "signing_state": "signed",
  "artifact_links": ["https://github.com/ormastes/simple/releases/tag/$6"],
  "check_counts": {"passed": 12, "failed": 0, "skipped": 1},
  "durations": {"total_ms": 4200, "build_ms": 3000},
  "recorded_at": "2027-01-01T00:00:00Z"
}
EOF
}

get_out() {
  sed -n "s/^$1=//p" "$gh_out" | tr -d '\r'
}

row_count() {
  awk '!/^#/ && NF > 0 { c++ } END { print c + 0 }' "$store"
}

run_expect_ok() {
  name=$1; p=$2
  : > "$gh_out"
  sh "$script" --payload "$p" --store "$store" --repositories "$repos" \
    --out-json "$out_json" --github-output "$gh_out" > "$tmp/run.log" 2>&1 ||
    fail "$name unexpectedly failed: $(cat "$tmp/run.log")"
}

run_expect_fail_unchanged() {
  name=$1; p=$2
  cp "$store" "$tmp/store.before"
  cp "$out_json" "$tmp/out.before"
  : > "$gh_out"
  if sh "$script" --payload "$p" --store "$store" --repositories "$repos" \
      --out-json "$out_json" --github-output "$gh_out" > "$tmp/run.log" 2>&1; then
    fail "$name unexpectedly succeeded"
  fi
  cmp -s "$tmp/store.before" "$store" || fail "$name mutated store on rejection"
  cmp -s "$tmp/out.before" "$out_json" || fail "$name mutated out-json on rejection"
  pass
}

# 1. Valid latest SemVer RC tag updates ONE row (changed=true, valid SDN + JSON).
make_payload "$tmp/p_rc2.json" "simple-ci-release-tag" "ormastes/simple" 1175797696 "release/1.0.0" "v1.0.0-rc.2" "$A" "$D1"
run_expect_ok "initial v1.0.0-rc.2" "$tmp/p_rc2.json"
[ "$(get_out changed)" = "true" ] || fail "initial changed != true"
case "$(get_out processing_ms)" in ''|*[!0-9]*) fail "processing_ms not numeric";; esac
expected_key=$(printf '%s' "ormastes/simple|release/1.0.0|v1.0.0-rc.2|${A}|${D1}" | sha256sum | awk '{print $1}')
[ "$(get_out idempotency_key)" = "$expected_key" ] || fail "idempotency_key mismatch"
[ "$(row_count)" -eq 1 ] || fail "expected 1 row after initial ingest"
awk -F'|' '!/^#/ && NF > 0 { if (NF != 15) exit 1 }' "$store" || fail "SDN row does not have 15 columns"
command jq -e '.schema == "simply/release-tag-ci-status/1" and (.entries | length) == 1 and .entries[0].tag == "v1.0.0-rc.2"' "$out_json" >/dev/null ||
  fail "projection JSON invalid after initial ingest"
pass

# 2. Repeat delivery of identical payload is a clean no-op (changed=false, byte-identical store).
cp "$store" "$tmp/store.before"
run_expect_ok "repeat v1.0.0-rc.2" "$tmp/p_rc2.json"
[ "$(get_out changed)" = "false" ] || fail "repeat delivery changed != false"
[ "$(get_out idempotency_key)" = "$expected_key" ] || fail "repeat delivery idempotency_key mismatch"
cmp -s "$tmp/store.before" "$store" || fail "repeat delivery mutated store"
pass

# 3. Numeric SemVer RC comparison: v1.0.0-rc.10 replaces v1.0.0-rc.2 (changed=true).
make_payload "$tmp/p_rc10.json" "simple-ci-release-tag" "ormastes/simple" 1175797696 "release/1.0.0" "v1.0.0-rc.10" "$B" "sha256:$D2"
run_expect_ok "upgrade to v1.0.0-rc.10" "$tmp/p_rc10.json"
[ "$(get_out changed)" = "true" ] || fail "rc.10 changed != true"
[ "$(row_count)" -eq 1 ] || fail "expected 1 row after rc.10 upgrade"
grep -q '|v1.0.0-rc.10|' "$store" || fail "store missing v1.0.0-rc.10"
pass

# 4. Superseded older RC tag (v1.0.0-rc.2 after v1.0.0-rc.10) is rejected with zero mutation.
run_expect_fail_unchanged "superseded v1.0.0-rc.2 after rc.10" "$tmp/p_rc2.json"

# 5. Final release v1.0.0 replaces v1.0.0-rc.10 (changed=true).
make_payload "$tmp/p_final.json" "simple-ci-release-tag" "ormastes/simple" 1175797696 "release/1.0.0" "v1.0.0" "$C" "$D3"
run_expect_ok "upgrade to v1.0.0" "$tmp/p_final.json"
[ "$(get_out changed)" = "true" ] || fail "v1.0.0 changed != true"
[ "$(row_count)" -eq 1 ] || fail "expected 1 row after v1.0.0 upgrade"
grep -q '|v1.0.0|' "$store" || fail "store missing v1.0.0"
pass

# 6. Superseded older SemVer tags after v1.0.0 are rejected with zero mutation.
make_payload "$tmp/p_rc1.json" "simple-ci-release-tag" "ormastes/simple" 1175797696 "release/1.0.0" "v1.0.0-rc.1" "$A" "$D4"
run_expect_fail_unchanged "superseded v1.0.0-rc.1 after v1.0.0" "$tmp/p_rc1.json"
run_expect_fail_unchanged "superseded v1.0.0-rc.2 after v1.0.0" "$tmp/p_rc2.json"
run_expect_fail_unchanged "superseded v1.0.0-rc.10 after v1.0.0" "$tmp/p_rc10.json"

# 7. Independent release line (release/2.0.0) coexists without touching release/1.0.0.
awk -F'|' '$1 == "ormastes/simple" && $3 == "release/1.0.0"' "$store" > "$tmp/line1.before"
make_payload "$tmp/p_r2.json" "simple-ci-release-tag" "ormastes/simple" 1175797696 "release/2.0.0" "v2.0.0-rc.1" "$A" "$D5"
run_expect_ok "independent release/2.0.0" "$tmp/p_r2.json"
[ "$(get_out changed)" = "true" ] || fail "release/2.0.0 changed != true"
[ "$(row_count)" -eq 2 ] || fail "expected 2 rows after release/2.0.0"
awk -F'|' '$1 == "ormastes/simple" && $3 == "release/1.0.0"' "$store" > "$tmp/line1.after"
cmp -s "$tmp/line1.before" "$tmp/line1.after" || fail "release/1.0.0 row was altered by release/2.0.0"
# Deterministic sort order: release/1.0.0 precedes release/2.0.0.
order=$(awk -F'|' '!/^#/ && NF > 0 { print $1 "|" $3 }' "$store" | tr '\n' ' ')
[ "$order" = "ormastes/simple|release/1.0.0 ormastes/simple|release/2.0.0 " ] || fail "unexpected row order: $order"
pass

# 8. Shared-repo public entry (ormastes/simple-ide) is accepted and sorted deterministically.
make_payload "$tmp/p_ide.json" "simple-ci-release-tag" "ormastes/simple-ide" 1259245569 "release/1.0.0" "v1.0.0-rc.1" "$A" "$D1"
run_expect_ok "shared public repo simple-ide" "$tmp/p_ide.json"
[ "$(row_count)" -eq 3 ] || fail "expected 3 rows after simple-ide"
order=$(awk -F'|' '!/^#/ && NF > 0 { print $1 "|" $3 }' "$store" | tr '\n' ' ')
[ "$order" = "ormastes/simple|release/1.0.0 ormastes/simple|release/2.0.0 ormastes/simple-ide|release/1.0.0 " ] ||
  fail "unexpected row order with simple-ide: $order"
pass

# 9. Event type rejections (PR, push, workflow_dispatch without tag schema).
make_payload "$tmp/p_pr.json" "pull_request" "ormastes/simple" 1175797696 "release/1.0.0" "v1.0.1" "$A" "$D1"
run_expect_fail_unchanged "pull_request event" "$tmp/p_pr.json"

make_payload "$tmp/p_push.json" "push" "ormastes/simple" 1175797696 "release/1.0.0" "v1.0.1" "$A" "$D1"
run_expect_fail_unchanged "push event" "$tmp/p_push.json"

printf '{"event":"workflow_dispatch","ref":"refs/heads/main"}\n' > "$tmp/p_wd.json"
run_expect_fail_unchanged "workflow_dispatch without tag schema" "$tmp/p_wd.json"

# 10. Non-SemVer tag rejections.
for bad_tag in "rc-1.0.0-rc.92" "tools-1.0.0-rc.92" "sdk-1.0.0-rc.2" "compiler-1.0.0-rc.1" "" "1.0.0" "v01.0.0" "v1.01.0" "v1.0.01" "v1.0.0-alpha.1" "v1.0.0-beta.1" "v1.0.0-rc.01" "v1.0.0+build.1" "v1.0.0-rc.1+build.1"; do
  make_payload "$tmp/p_bad_tag.json" "simple-ci-release-tag" "ormastes/simple" 1175797696 "release/1.0.0" "$bad_tag" "$A" "$D1"
  run_expect_fail_unchanged "bad tag '$bad_tag'" "$tmp/p_bad_tag.json"
done
command jq '.tag = "v1.0.1\n"' "$tmp/p_rc2.json" > "$tmp/p_bad_tag_nl.json"
run_expect_fail_unchanged "tag with trailing newline" "$tmp/p_bad_tag_nl.json"

# 11. Malformed JSON rejections.
printf '{broken' > "$tmp/p_malformed1.json"
run_expect_fail_unchanged "malformed JSON syntax" "$tmp/p_malformed1.json"
printf '[]' > "$tmp/p_malformed2.json"
run_expect_fail_unchanged "JSON array instead of object" "$tmp/p_malformed2.json"
printf '{}{}' > "$tmp/p_malformed3.json"
run_expect_fail_unchanged "concatenated JSON objects" "$tmp/p_malformed3.json"

# 12. Bad commit SHA and bad result_digest rejections.
for bad_sha in "abc123" "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" "gggggggggggggggggggggggggggggggggggggggg"; do
  make_payload "$tmp/p_bad_sha.json" "simple-ci-release-tag" "ormastes/simple" 1175797696 "release/1.0.0" "v1.0.1" "$bad_sha" "$D1"
  run_expect_fail_unchanged "bad commit '$bad_sha'" "$tmp/p_bad_sha.json"
done
for bad_digest in "deadbeef" "sha256:short" "md5:$D1" "$(printf '%s' "$D1" | tr '1' 'A')"; do
  make_payload "$tmp/p_bad_digest.json" "simple-ci-release-tag" "ormastes/simple" 1175797696 "release/1.0.0" "v1.0.1" "$A" "$bad_digest"
  run_expect_fail_unchanged "bad digest '$bad_digest'" "$tmp/p_bad_digest.json"
done

# 13. Artifact URL rejections (only https:// allowed) and empty array allowed.
for bad_url in "http://example.com/a" "javascript:alert(1)" "file:///etc/passwd" "https://evil.com@github.com/a" "https://../a" "https://example.com:99999/a"; do
  command jq --arg u "$bad_url" '.tag = "v1.0.1" | .artifact_links = [$u]' "$tmp/p_rc2.json" > "$tmp/p_bad_url.json"
  run_expect_fail_unchanged "bad artifact URL '$bad_url'" "$tmp/p_bad_url.json"
done
empty_links_store="$tmp/empty_links.sdn"
command jq '.artifact_links = []' "$tmp/p_rc2.json" > "$tmp/p_empty_links.json"
sh "$script" --payload "$tmp/p_empty_links.json" --store "$empty_links_store" --repositories "$repos" >/dev/null 2>&1 ||
  fail "empty artifact_links array rejected"
pass

# 14. Unknown repo, private repo, and mismatched repository_id rejections.
make_payload "$tmp/p_unknown.json" "simple-ci-release-tag" "ormastes/does-not-exist" 999999 "release/1.0.0" "v1.0.1" "$A" "$D1"
run_expect_fail_unchanged "unknown repo" "$tmp/p_unknown.json"

make_payload "$tmp/p_private_str.json" "simple-ci-release-tag" "ormastes/simple-spostgre" '"private"' "release/1.0.0" "v1.0.1" "$A" "$D1"
run_expect_fail_unchanged "private repo (string id)" "$tmp/p_private_str.json"

make_payload "$tmp/p_private_num.json" "simple-ci-release-tag" "ormastes/simple-spostgre" 123456 "release/1.0.0" "v1.0.1" "$A" "$D1"
run_expect_fail_unchanged "private repo (numeric id)" "$tmp/p_private_num.json"

make_payload "$tmp/p_id_mismatch.json" "simple-ci-release-tag" "ormastes/simple" 1175797697 "release/1.0.0" "v1.0.1" "$A" "$D1"
run_expect_fail_unchanged "mismatched repository_id" "$tmp/p_id_mismatch.json"

# 15. Release line traversal/injection and required-field rejections.
for bad_line in "main" "release/../main" "release/a/b" "release/a|b" ""; do
  command jq --arg l "$bad_line" '.tag = "v1.0.1" | .release_line = $l' "$tmp/p_rc2.json" > "$tmp/p_bad_line.json"
  run_expect_fail_unchanged "bad release_line '$bad_line'" "$tmp/p_bad_line.json"
done
for filter in \
  '.tag = "v1.0.1" | .run_ids = []' \
  '.tag = "v1.0.1" | .platforms = []' \
  '.tag = "v1.0.1" | .profiles = []' \
  '.tag = "v1.0.1" | .signing_state = ""' \
  '.tag = "v1.0.1" | .signing_state = "   "' \
  '.tag = "v1.0.1" | .signing_state = "signed\\evil"' \
  '.tag = "v1.0.1" | .signing_state = "signed|evil"' \
  '.tag = "v1.0.1" | .signing_state = "signed\nevil"' \
  '.tag = "v1.0.1" | .signing_state = "signed\tevil"' \
  '.tag = "v1.0.1" | .signing_state = "signed\u009bevil"' \
  '.tag = "v1.0.1" | .platforms = ["linux\\x64"]' \
  '.tag = "v1.0.1" | .platforms = ["linux,x64"]' \
  '.tag = "v1.0.1" | del(.check_counts)' \
  '.tag = "v1.0.1" | .check_counts = {}' \
  '.tag = "v1.0.1" | .check_counts = {"passed": -1}' \
  '.tag = "v1.0.1" | .check_counts = {"passed": 1.5}' \
  '.tag = "v1.0.1" | del(.durations)' \
  '.tag = "v1.0.1" | .durations = {}' \
  '.tag = "v1.0.1" | .durations = {"total_ms": -1}' \
  '.tag = "v1.0.1" | .durations = {"total_ms": "fast"}'
do
  command jq "$filter" "$tmp/p_rc2.json" > "$tmp/p_bad_field.json"
  run_expect_fail_unchanged "bad field ($filter)" "$tmp/p_bad_field.json"
done

# 16. Rejection when store does not exist creates no store file.
missing_store="$tmp/never_created.sdn"
if sh "$script" --payload "$tmp/p_pr.json" --store "$missing_store" --repositories "$repos" >/dev/null 2>&1; then
  fail "PR event succeeded with missing store"
fi
[ ! -e "$missing_store" ] || fail "missing store was created on rejected payload"
pass

# 17. Damaged existing store cases (bad header, bad_cols, bad_repo_id, bad_tag, dup_key) are refused cleanly and never overwritten.
hdr=$(sed -n '1p' "$store")
damaged_store="$tmp/damaged.sdn"
printf 'not a valid sdn store\n' > "$damaged_store"
if sh "$script" --payload "$tmp/p_rc2.json" --store "$damaged_store" --repositories "$repos" >/dev/null 2>&1; then
  fail "accepted damaged store (bad header)"
fi
[ "$(cat "$damaged_store")" = "not a valid sdn store" ] || fail "damaged store was overwritten"
pass

for corrupt_case in bad_cols bad_repo_id bad_tag dup_key; do
  cs="$tmp/corrupt_${corrupt_case}.sdn"
  case $corrupt_case in
    bad_cols)
      printf '%s\nonly|three|cols\n' "$hdr" > "$cs" ;;
    bad_repo_id)
      printf '%s\n' "$hdr" > "$cs"
      sed -n '2p' "$store" | awk -F'|' 'BEGIN{OFS="|"} {$2="notanid"; print}' >> "$cs" ;;
    bad_tag)
      printf '%s\n' "$hdr" > "$cs"
      sed -n '2p' "$store" | awk -F'|' 'BEGIN{OFS="|"} {$4="rc-1.0.0-rc.1"; print}' >> "$cs" ;;
    dup_key)
      printf '%s\n' "$hdr" > "$cs"
      sed -n '2p' "$store" >> "$cs"
      sed -n '2p' "$store" >> "$cs" ;;
  esac
  cp "$cs" "$tmp/cs.before"
  if sh "$script" --payload "$tmp/p_rc2.json" --store "$cs" --repositories "$repos" > "$tmp/corrupt.err" 2>&1; then
    fail "accepted corrupt store ($corrupt_case)"
  fi
  grep -q "store is corrupt ($corrupt_case):" "$tmp/corrupt.err" || fail "unexpected error for $corrupt_case: $(cat "$tmp/corrupt.err")"
  cmp -s "$tmp/cs.before" "$cs" || fail "corrupt store ($corrupt_case) was overwritten"
  pass
done

# 18. Failed --out-json path does not mutate --store.
cp "$store" "$tmp/store.before"
bad_out_parent="$tmp/not_a_dir"
printf 'blocker\n' > "$bad_out_parent"
make_payload "$tmp/p_v101.json" "simple-ci-release-tag" "ormastes/simple" 1175797696 "release/1.0.0" "v1.0.1" "$C" "$D5"
if sh "$script" --payload "$tmp/p_v101.json" --store "$store" --repositories "$repos" --out-json "$bad_out_parent/out.json" >/dev/null 2>&1; then
  fail "expected failure when --out-json parent is a file"
fi
cmp -s "$tmp/store.before" "$store" || fail "store was mutated despite --out-json failure"
pass

# 19. Workflow guard checks: client_payload.payload envelope (GitHub 10-property cap) and refs/heads/main guard.
grep -q 'toJson(github.event.client_payload.payload)' "$root/.github/workflows/ci-tag-status.yml" ||
  fail "workflow missing client_payload.payload envelope extraction"
grep -q 'refs/heads/main' "$root/.github/workflows/ci-tag-status.yml" ||
  fail "workflow missing refs/heads/main commit guard"
grep -q 'BASE_SHA' "$root/.github/workflows/ci-tag-status.yml" ||
  fail "workflow missing base SHA drift guard"
pass

echo "PASS: ci_tag_status_test.sh ($pass_count/$pass_count checks passed)"
