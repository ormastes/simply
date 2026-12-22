#!/bin/sh
# Verify split-ecosystem CI workflows, SPM package manifests, and observation sync
# across all 9 split repos + ormastes/simple, with optional live SPM download check.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
OBS="$ROOT/data/project_observations.sdn"
PROJ="$ROOT/data/projects.sdn"
LIVE_SPM=0
SPM_SLOT="${SPM_SLOT:-auto}"
SIMPLE_REPO="${SIMPLE_REPO:-}"
SIMPLE_BIN="${SIMPLE_BIN:-}"

while [ $# -gt 0 ]; do
  case "$1" in
    --live-spm) LIVE_SPM=1; shift ;;
    --spm-slot) shift; SPM_SLOT="${1:-auto}"; shift ;;
    --simple-repo) shift; SIMPLE_REPO="${1:-}"; shift ;;
    --simple-bin) shift; SIMPLE_BIN="${1:-}"; shift ;;
    --help|-h)
      echo "usage: sh scripts/check_spm_and_ci.sh [--live-spm] [--spm-slot auto|all|<idx>] [--simple-repo DIR] [--simple-bin BIN]"
      exit 0 ;;
    *) echo "FAIL: unknown argument $1" >&2; exit 2 ;;
  esac
done

SPLIT_REPOS="simple-restaurant simple-payment simple.nvim simple-erp simple-browser simple-caret-suite simple-ide simple-os simple-media-editor"

check_manifest_and_ci() {
  _repo=$1
  grep -q "^${_repo}|" "$PROJ" || { echo "FAIL: $_repo missing from data/projects.sdn" >&2; return 1; }
  _obs_row=$(awk -F'|' -v id="$_repo" '$1 == id { print }' "$OBS")
  [ -n "$_obs_row" ] || { echo "FAIL: $_repo missing from data/project_observations.sdn" >&2; return 1; }
  _obs_sha=$(printf '%s\n' "$_obs_row" | cut -d'|' -f3)
  printf '%s' "$_obs_sha" | grep -Eq '^[0-9a-f]{40}$' || { echo "FAIL: $_repo invalid observation commit '$_obs_sha'" >&2; return 1; }

  _has_pkg=0
  if gh api "repos/ormastes/$_repo/contents/package.sdn?ref=main" --jq .path >/dev/null 2>&1; then
    _has_pkg=1
  elif gh api "repos/ormastes/$_repo/contents/simple.sdn?ref=main" --jq .path >/dev/null 2>&1; then
    _has_pkg=1
  fi
  [ "$_has_pkg" -eq 1 ] || { echo "FAIL: ormastes/$_repo missing package.sdn or simple.sdn on main" >&2; return 1; }

  gh api "repos/ormastes/$_repo/contents/.github/workflows/ci.yml?ref=main" --jq .path >/dev/null 2>&1 || {
    echo "FAIL: ormastes/$_repo missing .github/workflows/ci.yml on main" >&2
    return 1
  }

  _live_sha=$(gh api "repos/ormastes/$_repo/commits/main" --jq .sha 2>/dev/null || true)
  printf '%s' "$_live_sha" | grep -Eq '^[0-9a-f]{40}$' || { echo "FAIL: could not resolve live main SHA for ormastes/$_repo" >&2; return 1; }

  echo "PASS [$_repo] manifest=ok ci=.github/workflows/ci.yml obs=$(printf '%.10s' "$_obs_sha") live=$(printf '%.10s' "$_live_sha")"
}

echo "=== Check core ormastes/simple main CI & observation ==="
_simple_obs=$(awk -F'|' '$1 == "simple" { print $3 }' "$OBS")
printf '%s' "$_simple_obs" | grep -Eq '^[0-9a-f]{40}$' || { echo "FAIL: invalid simple observation commit '$_simple_obs'" >&2; exit 1; }
gh api "repos/ormastes/simple/contents/.github/workflows/ci-round-robin-precheck.yml?ref=main" --jq .path >/dev/null
gh api "repos/ormastes/simple/contents/scripts/ci/check-round-robin-build-test-spm.shs?ref=main" --jq .path >/dev/null
echo "PASS [simple] ci=.github/workflows/ci-round-robin-precheck.yml + scripts/ci/check-round-robin-build-test-spm.shs obs=$(printf '%.10s' "$_simple_obs")"

echo "=== Check all 9 split ecosystem repos ==="
for _r in $SPLIT_REPOS; do
  check_manifest_and_ci "$_r"
done

if [ "$LIVE_SPM" -eq 1 ]; then
  [ -n "$SIMPLE_REPO" ] || { echo "FAIL: --live-spm requires --simple-repo <dir>" >&2; exit 2; }
  _bin_flag=""
  if [ -n "$SIMPLE_BIN" ]; then
    _bin_flag="--compiler $SIMPLE_BIN"
  fi
  echo "=== Live SPM + Round-Robin Check (spm-slot=$SPM_SLOT) ==="
  sh "$SIMPLE_REPO/scripts/ci/check-round-robin-build-test-spm.shs" \
    --slot auto --spm-slot "$SPM_SLOT" --budget-sec 270 $_bin_flag
fi

echo "PASS: all split-repo manifests, CI workflows, and observations verified"
