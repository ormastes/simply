#!/bin/sh
# Verify split-ecosystem CI workflows, SPM package manifests, and observation sync
# across all 9 split repos + ormastes/simple, with optional live installs using the
# spm binary shipped in the newest ormastes/simple tools-* release (linux-x86_64).
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
OBS="$ROOT/data/project_observations.sdn"
PROJ="$ROOT/data/projects.sdn"
LIVE_SPM=0
SPM_TIMEOUT="${SPM_TIMEOUT:-120}"  # seconds per package

while [ $# -gt 0 ]; do
  case "$1" in
    --live-spm) LIVE_SPM=1; shift ;;
    --help|-h)
      echo "usage: sh scripts/check_spm_and_ci.sh [--live-spm]"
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

# Download the highest-version tools-* release that has a linux-x86_64 tarball and
# checksum, verify it, and set SPM to the extracted binary.
fetch_shipped_spm() {
  # sort -V ranks "1.0.0" below "1.0.0-rc.1"; "~" sorts before end of string.
  _tags=$(gh release list --repo ormastes/simple --limit 200 --exclude-drafts --json tagName --jq '.[].tagName' |
    sed -n 's/^tools-//p' | sed 's/-/~/' | sort -rV | sed 's/~/-/; s/^/tools-/')
  _tag=""
  for _t in $_tags; do
    _names=$(gh release view "$_t" --repo ormastes/simple --json assets --jq '.assets[].name')
    _asset="simple-$_t-linux-x86_64.tar.gz"
    if printf '%s\n' "$_names" | grep -Fxq "$_asset" && printf '%s\n' "$_names" | grep -Fxq "$_asset.sha256"; then
      _tag=$_t
      break
    fi
  done
  [ -n "$_tag" ] || { echo "FAIL: no tools-* release with a linux-x86_64 tarball and checksum" >&2; exit 1; }
  echo "Release: $_tag ($_asset)"
  gh release download "$_tag" --repo ormastes/simple -p "$_asset" -p "$_asset.sha256" -D "$WORK"
  (cd "$WORK" && sha256sum -c "$_asset.sha256") || { echo "FAIL: checksum mismatch for $_asset" >&2; exit 1; }
  mkdir "$WORK/tools"
  tar -xzf "$WORK/$_asset" -C "$WORK/tools" --strip-components=1
  SPM="$WORK/tools/bin/spm"
  [ -s "$SPM" ] || { echo "FAIL: $_asset has no bin/spm" >&2; exit 1; }
  if [ ! -x "$SPM" ]; then
    echo "::warning::$_asset ships bin/spm without the executable bit; users must run chmod +x"
    chmod +x "$SPM"
  fi
}

# Install one package into its own empty directory; report the channel it came from.
check_spm_install() {
  _pkg=$1
  _dir="$WORK/install/$_pkg"
  _dest="$_dir/pkgs/$_pkg"
  mkdir -p "$_dir"
  _rc=0
  (cd "$_dir" && SIMPLE_PACKAGES_DIR="$_dir/pkgs" timeout "$SPM_TIMEOUT" "$SPM" install "$_pkg") \
    >"$WORK/install/$_pkg.log" 2>&1 </dev/null || _rc=$?
  if [ -f "$_dest/tools-install.sdn" ]; then _channel="binary release"
  elif [ -d "$_dest/.git" ]; then _channel="git source"
  else _channel="unknown"; fi
  if [ "$_rc" -eq 0 ] && { [ -s "$_dest/package.sdn" ] || [ -s "$_dest/simple.sdn" ]; }; then
    echo "PASS [$_pkg] channel=$_channel $(grep '^Installed ' "$WORK/install/$_pkg.log" | sed 's/ -> .*//' || true)"
    return 0
  fi
  echo "FAIL [$_pkg] channel=$_channel rc=$_rc (124 = timed out after ${SPM_TIMEOUT}s); spm output:"
  tail -n 40 "$WORK/install/$_pkg.log" | sed 's/^/    /'
  ls -la "$_dest" 2>&1 | sed 's/^/    /'
  return 1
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
  echo "=== Install all split packages with the shipped spm ==="
  WORK=$(mktemp -d)
  trap 'rm -rf "$WORK"' EXIT
  fetch_shipped_spm
  _failed=""
  for _r in $SPLIT_REPOS; do
    check_spm_install "$_r" || _failed="$_failed $_r"
  done
  [ -z "$_failed" ] || { echo "FAIL: spm could not install:$_failed" >&2; exit 1; }
fi

echo "PASS: all split-repo manifests, CI workflows, and observations verified"
