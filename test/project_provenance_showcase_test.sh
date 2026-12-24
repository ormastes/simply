#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
export PROOF_NOW=2026-09-07T12:00:00Z
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cp -R "$root/data" "$tmp/data"; mkdir -p "$tmp/data/project_proofs"
cat > "$tmp/data/project_proofs/simple.sdn" <<'EOF'
schema=project-proof-v1
project=simple
repository=https://github.com/ormastes/simple
branch=main
commit=62eada434c050cb688598bef1ab4f5a25b5cb404
simple_tag=rc-1.0.0-rc.84
simple_commit=b0e47dbd9f07025b970c5a3e1447a4889e9e838f
simple_binary_sha256=1111111111111111111111111111111111111111111111111111111111111111
simple_version_sha256=2222222222222222222222222222222222222222222222222222222222222222
tree=clean
test_result=verified
failure_phase=none
test_command=simple test test/03_system/project_proof
test_exit=0
test_output_sha256=0f5c408234c85a2ca5db0ef87b9ddcd7d5907e2cf1cec9fa7d9ca35e2dbaaaa1
sspec_paths=test/03_system/project_proof/project_provenance_showcase_spec.spl
sspec_review=basic-static
checked_at=2026-09-07T00:00:00Z
valid_until=2026-09-08T00:00:00Z
follow_up=manual-semantic-review
EOF
work=$(mktemp -d); trap 'rm -rf "$tmp" "$work"' EXIT
cp -R "$root/scripts" "$work/"
mkdir -p "$work/docs"
cp "$root/docs/glass.css" "$work/docs/"
mkdir -p "$work/docs/media"
cp -R "$root/docs/media/project-captures" "$work/docs/media/"
mv "$tmp/data" "$work/data"
proof="$work/data/project_proofs/simple.sdn"; valid="$work/valid.sdn"; cp "$proof" "$valid"
reject() {
  set +e; sh "$work/scripts/project_proof.sh" >/dev/null 2>&1; status=$?; set -e
  [ "$status" -eq 3 ] || { echo "expected $1 evidence rejection status 3, got $status" >&2; exit 1; }
  grep -q 'st-failed' "$work/docs/projects.html"
}

sh "$work/scripts/project_proof.sh" >/dev/null
grep -q 'simple.*st-verified' "$work/docs/projects.html"
# The detail renderer uses the very same validated projection as the aggregate.
grep -Fq 'href="projects/simple/"' "$work/docs/projects.html"
grep -Fq 'st-verified' "$work/docs/projects/simple/index.html"
grep -Fq 'href="../../glass.css"' "$work/docs/projects/simple/index.html"
grep -Fq 'No release-qualified SPM installation command' "$work/docs/projects/simple/index.html"
grep -Fq 'No release-qualified themed capture' "$work/docs/projects/simple/index.html"
while IFS='|' read -r project _; do
  case "$project" in ''|'#'*) continue;; esac
  test -f "$work/docs/projects/$project/index.html"
  grep -Fxq "$project" "$work/docs/projects/.generated-project-ids"
done < "$work/data/projects.sdn"
test "$(wc -l < "$work/docs/projects/.generated-project-ids")" -eq "$(grep -cv '^#' "$work/data/projects.sdn")"


mv "$proof" "$proof.absent"
sh "$work/scripts/project_proof.sh" >/dev/null
grep -q 'simple.*st-unverified' "$work/docs/projects.html"
grep -Fq 'st-unverified' "$work/docs/projects/simple/index.html"
! grep -Fq 'st-verified' "$work/docs/projects/simple/index.html"

grep -q 'observed, not proof' "$work/docs/projects.html"
grep -q 'private revision withheld' "$work/docs/projects.html"
mv "$proof.absent" "$proof"

cp "$valid" "$proof"; sed -i 's/test_result=verified/test_result=failed/; s/failure_phase=none/failure_phase=project-test/; s/test_exit=0/test_exit=7/' "$proof"
sh "$work/scripts/project_proof.sh" >/dev/null
grep -q 'simple.*st-failed' "$work/docs/projects.html"

cp "$valid" "$proof"; sed -i 's/tree=clean/tree=dirty/' "$proof"; reject dirty
cp "$valid" "$proof"; sed -i '/^schema=/d' "$proof"; reject malformed
cp "$valid" "$proof"; sed -i 's/simple_commit=./simple_commit=f/' "$proof"; reject simple-commit-mismatch
cp "$valid" "$proof"; printf '%s\n' 'tree=clean' >> "$proof"; reject duplicate-key
cp "$valid" "$proof"; sed -i 's#test_command=.*#test_command=<script>#' "$proof"; reject unsafe-field
cp "$valid" "$proof"; sed -i 's/valid_until=.*/valid_until=2026-09-07T11:00:00Z/' "$proof"; reject expired
grep -q 'expired 2026-09-07T11:00:00Z' "$work/docs/projects.html"
grep -q 'manual-semantic-review' "$work/docs/projects.html"
cp "$valid" "$proof"; sed -i 's/valid_until=.*/valid_until=2026-09-07T11:00:00Z/; s/test_exit=0/test_exit=7/' "$proof"; reject expired-inconsistent-result
grep -q 'repair receipt or test' "$work/docs/projects.html"; ! grep -q 'manual-semantic-review' "$work/docs/projects.html"
cp "$valid" "$proof"; sed -i 's/valid_until=.*/valid_until=2026-09-07T12:00:00Z/' "$proof"; reject boundary
cp "$valid" "$proof"; sed -i 's/valid_until=.*/valid_until=2026-02-30T00:00:00Z/' "$proof"; reject malformed-expiry
grep -q 'repair receipt or test' "$work/docs/projects.html"; ! grep -q 'expired 2026-02-30' "$work/docs/projects.html"
cp "$valid" "$proof"; sed -i 's/checked_at=.*/checked_at=2026-09-08T00:00:00Z/' "$proof"; reject future-check
grep -q 'repair receipt or test' "$work/docs/projects.html"; ! grep -q 'manual-semantic-review' "$work/docs/projects.html"
cp "$valid" "$proof.real"; rm "$proof"; ln -s "$proof.real" "$proof"; reject symlink; rm "$proof"; mv "$proof.real" "$proof"
cp "$valid" "$proof"; printf '%s\n' 'project_tag=v1.0.0' 'project_tag_commit=1111111111111111111111111111111111111111' >> "$proof"; reject tag-mismatch
cp "$valid" "$proof"; printf '%s\n' 'project_tag=v1.0.1-beta.1' 'project_tag_commit=62eada434c050cb688598bef1ab4f5a25b5cb404' >> "$proof"
sh "$work/scripts/project_proof.sh" >/dev/null
grep -q 'tag v1.0.1-beta.1' "$work/docs/projects.html"

cp "$work/data/project_observations.sdn" "$work/observations.valid"
duplicate_observation=$(grep '^simple|' "$work/data/project_observations.sdn")
printf '%s\n' "$duplicate_observation" >> "$work/data/project_observations.sdn"
set +e; sh "$work/scripts/project_proof.sh" >/dev/null 2>&1; status=$?; set -e
[ "$status" -eq 1 ] || { echo "expected structural observation failure status 1, got $status" >&2; exit 1; }
grep -q 'st-failed' "$work/docs/projects.html"
mv "$work/observations.valid" "$work/data/project_observations.sdn"

# Catalog additions and retirements drive routes without hand-coded pages.
cp "$valid" "$proof"
printf '%s\n' 'fixture-project|https://github.com/ormastes/fixture-project|main|I01' >> "$work/data/projects.sdn"
printf '%s\n' 'fixture-project|libraries-examples|-' >> "$work/data/project_groups.sdn"
printf '%s\n' 'fixture-project|main|private|none|none|private|2026-09-07T12:00:00Z' >> "$work/data/project_observations.sdn"
sh "$work/scripts/project_proof.sh" >/dev/null
test -f "$work/docs/projects/fixture-project/index.html"
grep -Fq 'st-unverified' "$work/docs/projects/fixture-project/index.html"
! grep -Fq 'View source repository' "$work/docs/projects/fixture-project/index.html"
mkdir -p "$work/docs/projects/manual-note"
printf '%s\n' 'manually authored' > "$work/docs/projects/manual-note/index.html"

# Duplicate identities must fail before writing index or new detail output.
cp "$work/docs/projects.html" "$work/index.before"
printf '%s\n' 'fixture-project|https://github.com/ormastes/fixture-project|main|I01' >> "$work/data/projects.sdn"
set +e
sh "$work/scripts/project_proof.sh" >/dev/null 2>&1; status=$?
set -e
test "$status" -eq 1
cmp "$work/index.before" "$work/docs/projects.html"
sed -i '/^fixture-project|/d' "$work/data/projects.sdn"
sed -i '/^fixture-project|/d' "$work/data/project_observations.sdn"
sed -i '/^fixture-project|/d' "$work/data/project_groups.sdn"
sh "$work/scripts/project_proof.sh" >/dev/null
test ! -e "$work/docs/projects/fixture-project/index.html"
test -f "$work/docs/projects/manual-note/index.html"

# The source example is independent of the Simple release proof state.
nvim_page="$work/docs/projects/simple.nvim/index.html"
grep -Fq 'Decoded actual terminal screen, not a simulated interface.' "$nvim_page"
grep -Fq 'Headless checks and final terminal screen' "$nvim_page"
grep -Fq 'fixture.spl (synthetic)' "$nvim_page"
grep -Fq 'st-unverified' "$nvim_page"
nvim_fixture="$work/docs/media/project-captures/simple.nvim/8c79c19bc34c6f9832621a479cc4ab2118f73132/fixture.spl.txt"
cp "$nvim_fixture" "$work/nvim-fixture.valid"
printf 'changed' >> "$nvim_fixture"
set +e; sh "$work/scripts/project_proof.sh" >/dev/null 2>&1; status=$?; set -e
test "$status" -eq 3
grep -Fq 'Source capture rejected' "$nvim_page"
grep -Fq 'st-unverified' "$nvim_page"
cp "$work/nvim-fixture.valid" "$nvim_fixture"
sh "$work/scripts/project_proof.sh" >/dev/null
nvim_receipt="$work/data/project_captures/simple.nvim.sdn"
cp "$nvim_receipt" "$work/nvim-receipt.valid"
sed -i '/^producer_binary_sha256=/d' "$nvim_receipt"
set +e; sh "$work/scripts/project_proof.sh" >/dev/null 2>&1; status=$?; set -e
test "$status" -eq 3
grep -Fq 'Source capture rejected' "$nvim_page"
cp "$work/nvim-receipt.valid" "$nvim_receipt"
sed -i 's/^headless_raw_sha256=.*/headless_raw_sha256=invalid/' "$nvim_receipt"
set +e; sh "$work/scripts/project_proof.sh" >/dev/null 2>&1; status=$?; set -e
test "$status" -eq 3
grep -Fq 'Source capture rejected' "$nvim_page"
cp "$work/nvim-receipt.valid" "$nvim_receipt"
sh "$work/scripts/project_proof.sh" >/dev/null
capture_page="$work/docs/projects/simple_cmake_tutorial/index.html"
grep -Fq 'Executed source example' "$capture_page"
grep -Fq 'st-unverified' "$capture_page"
grep -Fq 'Source-example execution is not Simple SDK or SPM installation qualification.' "$capture_page"
grep -Fq 'Full captured transcript' "$capture_page"
capture_media="$work/docs/media/project-captures/simple_cmake_tutorial/0e7dd5c5d2a63a8944f6062d7cfb734be36b4624/terminal.png"
capture_receipt="$work/data/project_captures/simple_cmake_tutorial.sdn"
cp "$capture_media" "$work/capture-valid.png"
cp "$capture_receipt" "$work/capture-valid.sdn"
# Valid PNG and matching digest, but wrong viewport must still fail closed.
cp "$root/test/site_visual_baseline_2026-12-09_accessibility/index.html-320-900-light.png" "$capture_media"
wrong_digest=$(sha256sum "$capture_media" | cut -d' ' -f1)
sed -i "s/^media_sha256=.*/media_sha256=$wrong_digest/" "$capture_receipt"
set +e; sh "$work/scripts/project_proof.sh" >/dev/null 2>&1; status=$?; set -e
test "$status" -eq 3
grep -Fq 'Source capture rejected' "$capture_page"
cp "$work/capture-valid.png" "$capture_media"
cp "$work/capture-valid.sdn" "$capture_receipt"
printf 'corrupt' >> "$capture_media"
set +e; sh "$work/scripts/project_proof.sh" >/dev/null 2>&1; status=$?; set -e
test "$status" -eq 3
grep -Fq 'Source capture rejected' "$capture_page"
grep -Fq 'st-unverified' "$capture_page"
if grep -Fq 'Executed source example' "$capture_page"; then exit 1; fi
capture_receipt="$work/data/project_captures/simple_cmake_tutorial.sdn"
mv "$capture_receipt" "$work/capture.valid"
ln -s "$work/nonexistent-capture.sdn" "$capture_receipt"
set +e; sh "$work/scripts/project_proof.sh" >/dev/null 2>&1; status=$?; set -e
test "$status" -eq 3
grep -Fq 'Source capture rejected: receipt is not a regular non-symlink file' "$capture_page"
echo 'PASS: simulator covers proof states, immutable observations, private metadata, malformed evidence, catalog routes, and independent source captures'
