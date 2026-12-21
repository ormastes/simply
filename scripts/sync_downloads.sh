#!/bin/sh
# Synchronize ormastes/simple GitHub Releases (sdk-*, rc-*/compiler-v*, tools-*)
# and split ecosystem GitHub Releases into:
#   - data/downloads_manifest.sdn
#   - data/downloads_index.sdn
#   - data/split_packages.sdn
#
# When ormastes/simple has no usable release (none published, or none carrying
# a downloads manifest), the data is reset to the explicit "no_release" state
# (release_tag: none, zero rows) so stale rows never point at assets that 404.
# If the release list itself cannot be fetched, existing files are kept.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd -P)

MANIFEST_OUT="$ROOT_DIR/data/downloads_manifest.sdn"
INDEX_OUT="$ROOT_DIR/data/downloads_index.sdn"
SPLIT_OUT="$ROOT_DIR/data/split_packages.sdn"
SIMPLE_REPO="ormastes/simple"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --manifest) MANIFEST_OUT=$2; shift 2 ;;
    --index) INDEX_OUT=$2; shift 2 ;;
    --split-packages) SPLIT_OUT=$2; shift 2 ;;
    --repo) SIMPLE_REPO=$2; shift 2 ;;
    -h|--help)
      echo "usage: sync_downloads.sh [--repo owner/repo] [--manifest file] [--index file] [--split-packages file]" >&2
      exit 0
      ;;
    *) echo "sync_downloads: unknown option '$1'" >&2; exit 2 ;;
  esac
done

command -v gh >/dev/null 2>&1 || { echo "sync_downloads: gh CLI is required" >&2; exit 2; }
command -v python3 >/dev/null 2>&1 || { echo "sync_downloads: python3 is required" >&2; exit 2; }

TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/sync-downloads.XXXXXX")
trap 'rm -rf "$TMP_DIR"' EXIT HUP INT TERM

export SIMPLE_REPO MANIFEST_OUT INDEX_OUT SPLIT_OUT TMP_DIR

python3 - <<'PY'
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

repo = os.environ["SIMPLE_REPO"]
manifest_out = Path(os.environ["MANIFEST_OUT"])
index_out = Path(os.environ["INDEX_OUT"])
split_out = Path(os.environ["SPLIT_OUT"])
tmp_dir = Path(os.environ["TMP_DIR"])

PLATFORM_MATRIX = [
    ("linux-x86_64", "x86_64-unknown-linux-gnu", "gnu", "stable", "cc,ld"),
    ("linux-aarch64", "aarch64-unknown-linux-gnu", "gnu", "stable", "cc,ld"),
    ("darwin-arm64", "aarch64-apple-darwin", "macho", "stable", "clang,xcode-clt"),
    ("windows-x86_64", "x86_64-pc-windows-gnu", "gnu", "stable", "mingw-w64"),
    ("windows-x86_64-msvc", "x86_64-pc-windows-msvc", "msvc", "stable", "msvc,windows-sdk"),
    ("darwin-x86_64", "x86_64-apple-darwin", "macho", "experimental", "clang,xcode-clt"),
    ("windows-aarch64", "aarch64-pc-windows-gnu", "gnu", "experimental", "mingw-w64"),
    ("linux-riscv64", "riscv64gc-unknown-linux-gnu", "gnu", "experimental", "cc,ld"),
    ("freebsd-x86_64", "x86_64-unknown-freebsd", "elf", "experimental", "cc,ld"),
    ("freebsd-aarch64", "aarch64-unknown-freebsd", "elf", "experimental", "cc,ld"),
    ("freebsd-riscv64", "riscv64gc-unknown-freebsd", "elf", "experimental", "cc,ld"),
]


def gh_json(endpoint):
    res = subprocess.run(
        ["gh", "api", endpoint],
        capture_output=True,
        text=True,
        check=True,
    )
    return json.loads(res.stdout)


def gh_download_text(tag, asset_name):
    out_dir = tmp_dir / "dl"
    out_dir.mkdir(parents=True, exist_ok=True)
    dest = out_dir / asset_name
    if dest.exists():
        dest.unlink()
    subprocess.run(
        ["gh", "release", "download", tag, "--repo", repo, "-p", asset_name, "-D", str(out_dir), "--clobber"],
        capture_output=True,
        text=True,
        check=True,
    )
    return dest.read_text(encoding="utf-8", errors="replace")


def parse_sha256_sidecar(text, expected_asset=None):
    for line in text.splitlines():
        line = line.strip()
        if not line:
            continue
        m = re.match(r"^([0-9a-fA-F]{64})(?:\s+\*?(.+))?$", line)
        if m:
            digest = m.group(1).lower()
            name = m.group(2).strip() if m.group(2) else None
            if expected_asset is None or name is None or os.path.basename(name) == expected_asset:
                return digest
    return None


def resolve_tag_commit(tag):
    try:
        ref = gh_json(f"repos/{repo}/git/ref/tags/{tag}")
        obj = ref.get("object", {})
        if obj.get("type") == "tag":
            tag_obj = gh_json(f"repos/{repo}/git/tags/{obj['sha']}")
            sha = tag_obj.get("object", {}).get("sha", "")
        else:
            sha = obj.get("sha", "")
        if re.fullmatch(r"[0-9a-f]{40}", sha or ""):
            return sha
    except Exception:
        pass
    try:
        c = gh_json(f"repos/{repo}/commits/{tag}")
        sha = c.get("sha", "")
        if re.fullmatch(r"[0-9a-f]{40}", sha or ""):
            return sha
    except Exception:
        pass
    return ""


def parse_version_from_tag(tag):
    for pfx in ("sdk-", "rc-", "compiler-v", "tools-v", "tools-", "v"):
        if tag.startswith(pfx):
            return tag[len(pfx):]
    return tag


def parse_manifest_text_hashes(text):
    """Extract asset_name -> sha256 and platform -> phase from RC/ladder manifests."""
    phases = {}
    hashes = {}
    cur_plat = None
    for raw in text.splitlines():
        line = raw.strip()
        if line.startswith("- platform:"):
            cur_plat = line.split(":", 1)[1].strip()
        elif line.startswith("platform:"):
            cur_plat = line.split(":", 1)[1].strip()
        elif cur_plat and line.startswith("highest_phase:"):
            val = line.split(":", 1)[1].strip()
            if val.isdigit():
                phases[cur_plat] = int(val)
        elif cur_plat and line.startswith("phase:"):
            val = line.split(":", 1)[1].strip()
            if val.isdigit():
                phases[cur_plat] = int(val)
        elif cur_plat and line.startswith("sha256:"):
            val = line.split(":", 1)[1].strip().lower()
            if re.fullmatch(r"[0-9a-f]{64}", val):
                hashes[cur_plat] = val
    return phases, hashes


def asset_sha256(tag, assets_by_name, name, fallback_map=None, plat=None):
    sc_name = name + ".sha256"
    if sc_name in assets_by_name:
        try:
            d = parse_sha256_sidecar(gh_download_text(tag, sc_name), name)
            if d:
                return d
        except Exception:
            pass
    if fallback_map and plat and plat in fallback_map:
        return fallback_map[plat]
    return None


def is_release_asset_match(name, platform, kind, variant="release", phase_tag=None):
    if kind == "bootstrap":
        if phase_tag:
            infix = f"-{re.escape(phase_tag)}"
            neg = ""
        else:
            infix = ""
            neg = r"(?!.*-phase[1-4]-)"
        if variant == "debug":
            return bool(re.fullmatch(rf"simple-bootstrap-{neg}.*{infix}-{re.escape(platform)}-debug\.spk", name))
        return bool(re.fullmatch(rf"simple-bootstrap-{neg}.*{infix}-{re.escape(platform)}\.spk", name))
    if kind == "tools":
        return bool(re.fullmatch(rf"simple-(?:tools|mcp|libs)-.*-{re.escape(platform)}\.(?:tar\.gz|spk)", name))
    return False


def tag_sort_key(rel):
    tag = rel.get("tag_name", "")
    m = re.search(r"(\d+)\.(\d+)\.(\d+)(?:-rc\.(\d+))?", tag)
    if m:
        return (
            int(m.group(1)),
            int(m.group(2)),
            int(m.group(3)),
            1 if m.group(4) is None else 0,
            int(m.group(4) or 0),
            rel.get("published_at") or "",
        )
    return (0, 0, 0, 0, 0, rel.get("published_at") or "")


def sync_split_packages():
    if not split_out.is_file():
        print(f"sync_downloads: missing {split_out}", file=sys.stderr)
        return
    lines = split_out.read_text(encoding="utf-8").splitlines()
    out_lines = []
    updated = 0
    for line in lines:
        if not line.strip() or line.lstrip().startswith("#"):
            out_lines.append(line)
            continue
        parts = line.split("|")
        if len(parts) != 8:
            out_lines.append(line)
            continue
        pkg_id, repo_url, install_cmd, git_state, bin_state, bin_tag, reg_pkg, reg_state = parts
        slug = repo_url.removeprefix("https://github.com/").strip("/")
        try:
            rels = gh_json(f"repos/{slug}/releases?per_page=10")
        except Exception as exc:
            print(f"WARN: could not query releases for {slug}: {exc}", file=sys.stderr)
            out_lines.append(line)
            continue
        picked_tag = None
        for rel in rels:
            if rel.get("draft"):
                continue
            assets = rel.get("assets") or []
            if any(a.get("name", "").endswith((".spk", ".tar.gz")) for a in assets):
                picked_tag = rel.get("tag_name", "")
                break
        if picked_tag and re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]*", picked_tag):
            bin_state = "available"
            bin_tag = picked_tag
            updated += 1
        out_lines.append("|".join([pkg_id, repo_url, install_cmd, git_state, bin_state, bin_tag, reg_pkg, reg_state]))
    tmp_split = tmp_dir / "split_packages.sdn"
    tmp_split.write_text("\n".join(out_lines) + "\n", encoding="utf-8")
    split_out.write_bytes(tmp_split.read_bytes())
    print(f"PASS: synced split_packages.sdn ({updated} with published release assets)")


def write_no_release(reason):
    """Reset manifest/index to the explicit no-published-release state."""
    if manifest_out.is_file() and index_out.is_file():
        mraw = manifest_out.read_bytes()
        mtext = mraw.decode("utf-8")
        itext = index_out.read_text(encoding="utf-8")
        m_sha = hashlib.sha256(mraw).hexdigest()
        im = re.search(r"^manifest_sha256:[ \t]*([0-9a-f]{64})[ \t]*$", itext, re.M)
        if re.search(r"^release_status:[ \t]*no_release[ \t]*$", mtext, re.M) and im and im.group(1) == m_sha:
            print(f"sync_downloads: {reason}; already in no_release state")
            sys.exit(0)
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    m_lines = [
        "schema: simple-downloads-v1",
        "release_tag: none",
        "version: none",
        "channel: rc",
        "source_revision: " + "0" * 40,
        "release_status: no_release",
        f"generated_at: {now}",
        "provenance: none",
        "rows:",
    ]
    mbytes = ("\n".join(m_lines) + "\n").encode("utf-8")
    msha = hashlib.sha256(mbytes).hexdigest()
    i_lines = [
        "schema: simple-downloads-index-v1",
        "channel: rc",
        "release_tag: none",
        "version: none",
        "source_revision: " + "0" * 40,
        f"generated_at: {now}",
        "manifest_asset: none",
        "manifest_url: none",
        f"manifest_sha256: {msha}",
        "entries:",
    ]
    manifest_out.parent.mkdir(parents=True, exist_ok=True)
    manifest_out.write_bytes(mbytes)
    index_out.parent.mkdir(parents=True, exist_ok=True)
    index_out.write_bytes(("\n".join(i_lines) + "\n").encode("utf-8"))
    print(f"sync_downloads: {reason}; reset downloads data to no_release state")
    sys.exit(0)


# 1. Always try syncing split packages first (independent of ormastes/simple releases)
sync_split_packages()

# 2. Query ormastes/simple releases
try:
    all_rels = gh_json(f"repos/{repo}/releases?per_page=100")
except Exception as exc:
    print(f"sync_downloads: failed to list releases for {repo}: {exc}", file=sys.stderr)
    sys.exit(1)

pub_rels = [r for r in all_rels if not r.get("draft")]
if not pub_rels:
    write_no_release(f"no non-draft releases published in {repo}")

sdk_rels = sorted([r for r in pub_rels if r.get("tag_name", "").startswith("sdk-")], key=tag_sort_key, reverse=True)
rc_rels = sorted(
    [r for r in pub_rels if r.get("tag_name", "").startswith(("rc-", "compiler-v"))],
    key=tag_sort_key,
    reverse=True,
)
tools_rels = sorted(
    [r for r in pub_rels if r.get("tag_name", "").startswith(("tools-", "tools-v"))],
    key=tag_sort_key,
    reverse=True,
)

# Prefer newest qualified SDK release if it ships a simple-downloads-v1 manifest with qualified SDK rows.
primary_rel = None
use_direct_sdk_manifest = False
sdk_manifest_errors = []
for srel in sdk_rels:
    assets_map = {a["name"]: a for a in (srel.get("assets") or [])}
    if "simple-downloads-v1.sdn" in assets_map:
        try:
            mtext = gh_download_text(srel["tag_name"], "simple-downloads-v1.sdn")
            if re.search(r"profile:\s*sdk[\s\S]{0,400}?state:\s*qualified", mtext):
                primary_rel = srel
                use_direct_sdk_manifest = True
                break
        except Exception as exc:
            sdk_manifest_errors.append(f"{srel.get('tag_name')}: {exc}")

if primary_rel is None:
    for rrel in rc_rels:
        assets_map = {a["name"]: a for a in (rrel.get("assets") or [])}
        if any(re.fullmatch(r"simple-bootstrap-.*-linux-(?:x86_64|aarch64)\.spk", n) for n in assets_map):
            primary_rel = rrel
            break

if primary_rel is None:
    if sdk_manifest_errors:
        print(
            f"sync_downloads: failed to fetch SDK manifest(s) for {repo} ({'; '.join(sdk_manifest_errors)}); keeping existing downloads manifest",
            file=sys.stderr,
        )
        sys.exit(1)
    write_no_release(f"no qualified sdk-* or Linux rc-*/compiler-v* release found in {repo}")

tag = primary_rel["tag_name"]
version = parse_version_from_tag(tag)
channel = "rc" if "-rc." in version or tag.startswith(("rc-", "sdk-1.0.0-rc")) else "stable"
assets_by_name = {a["name"]: a for a in (primary_rel.get("assets") or [])}
generated_at = primary_rel.get("published_at") or datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
source_rev = resolve_tag_commit(tag)
if not re.fullmatch(r"[0-9a-f]{40}", source_rev):
    print(f"sync_downloads: could not resolve 40-hex commit SHA for tag {tag}", file=sys.stderr)
    sys.exit(1)

manifest_asset_name = "none"
manifest_url = "none"
phases_map = {}
hashes_map = {}

for cand in ("simple-downloads-v1.sdn", "platform-wide-rc-manifest.sdn", "phase-ladder-release.sdn"):
    if cand in assets_by_name:
        manifest_asset_name = cand
        manifest_url = assets_by_name[cand]["browser_download_url"]
        try:
            mtext = gh_download_text(tag, cand)
            phases_map, hashes_map = parse_manifest_text_hashes(mtext)
        except Exception:
            pass
        break

if use_direct_sdk_manifest:
    manifest_bytes = (tmp_dir / "dl" / "simple-downloads-v1.sdn").read_bytes()
    # Build matching index directly from manifest text
    mtext = manifest_bytes.decode("utf-8")
    hdr = {}
    rows = []
    cur = None
    sec = "hdr"
    for raw in mtext.splitlines():
        line = raw.rstrip("\r")
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        if line == "rows:":
            sec = "rows"
            continue
        if line == "receipts:":
            if cur:
                rows.append(cur)
                cur = None
            sec = "receipts"
            continue
        if sec == "hdr":
            if ":" in line:
                k, v = line.split(":", 1)
                hdr[k.strip()] = v.strip()
        elif sec == "rows":
            if line.startswith("  - "):
                if cur:
                    rows.append(cur)
                cur = {}
                line = line[4:]
            elif line.startswith("    "):
                line = line[4:]
            if ":" in line and cur is not None:
                k, v = line.split(":", 1)
                cur[k.strip()] = v.strip()
    if cur:
        rows.append(cur)

    # Prefer manifest header fields so index header strictly matches manifest
    idx_channel = hdr.get("channel") or channel
    idx_tag = hdr.get("release_tag") or tag
    idx_version = hdr.get("version") or version
    idx_source_rev = hdr.get("source_revision") or source_rev
    idx_generated_at = hdr.get("generated_at") or generated_at

    # Attach verified Windows MSI installer assets for qualified Windows SDK rows
    qualified_win_sdk = {
        r["platform"]: r
        for r in rows
        if r.get("profile") == "sdk"
        and r.get("state") == "qualified"
        and r.get("variant", "release") == "release"
        and r.get("platform") in ("windows-x86_64-msvc", "windows-x86_64")
    }
    seen_ids = {r.get("id", "") for r in rows}
    seen_tuples = {
        (r.get("product_id"), r.get("profile"), r.get("platform"), r.get("abi"), r.get("variant"))
        for r in rows
    }
    extra_msi_rows = []
    for name, meta in sorted(assets_by_name.items()):
        if name.endswith(".sha256"):
            continue
        m_sdk = re.fullmatch(r"simple-sdk-.*-(windows-x86_64-msvc|windows-x86_64)\.msi", name)
        m_spm = re.fullmatch(r"simple-spm-.*-(windows-x86_64-msvc|windows-x86_64)\.msi", name)
        if m_sdk:
            plat = m_sdk.group(1)
            prod = "simple-sdk-installer"
        elif m_spm:
            plat = m_spm.group(1)
            prod = "simple-spm-installer"
        else:
            continue
        sdk_row = qualified_win_sdk.get(plat)
        if not sdk_row:
            continue
        abi = sdk_row.get("abi") or ("msvc" if plat == "windows-x86_64-msvc" else "gnu")
        rid = f"{prod}-{plat}-{abi}-release"
        rtuple = (prod, "optional-tools", plat, abi, "release")
        if rid in seen_ids or rtuple in seen_tuples:
            continue
        digest = asset_sha256(tag, assets_by_name, name)
        size = int(meta.get("size") or 0)
        if not digest or size <= 0:
            continue
        seen_ids.add(rid)
        seen_tuples.add(rtuple)
        msi_row = {
            "id": rid,
            "product_id": prod,
            "profile": "optional-tools",
            "platform": plat,
            "triple": sdk_row.get("triple") or ("x86_64-pc-windows-msvc" if plat == "windows-x86_64-msvc" else "x86_64-pc-windows-gnu"),
            "abi": abi,
            "tier": sdk_row.get("tier") or "stable",
            "variant": "release",
            "phase": "none",
            "state": "qualified",
            "withdrawn_reason": "none",
            "superseded_by": "none",
            "asset_name": name,
            "asset_url": meta["browser_download_url"],
            "byte_length": str(size),
            "sha256": digest,
            "runtime_abi": "windows-msi-installer",
            "stdlib_id": sdk_row.get("stdlib_id") or f"core-{idx_version}",
            "producer_digest": digest,
            "host_prerequisites": sdk_row.get("host_prerequisites") or ("msvc-build-tools,winsdk" if plat == "windows-x86_64-msvc" else "mingw-w64"),
            "optional_tools_pin": sdk_row.get("optional_tools_pin") or "none",
            "qualification_ref": f"https://github.com/{repo}/releases/tag/{idx_tag}",
            "cap_compiler": "none",
            "cap_interpreter": "none",
            "cap_loader": "none",
            "cap_runtime_stdlib": "none",
            "cap_build_runner": "none",
            "cap_test_runner": "none",
            "cap_spm": "bin/spm.exe" if prod == "simple-spm-installer" else "none",
            "cap_scv_local": "none",
            "cap_check_fmt_lint_doc": "none",
            "cap_doctor": "none",
        }
        rows.append(msi_row)
        extra_msi_rows.append(msi_row)

    if extra_msi_rows:
        block_lines = []
        for er in extra_msi_rows:
            first = True
            for k, v in er.items():
                prefix = "  - " if first else "    "
                block_lines.append(f"{prefix}{k}: {v}")
                first = False
        raw_lines = [ln.rstrip("\r") for ln in mtext.splitlines()]
        try:
            rcp_idx = raw_lines.index("receipts:")
            merged_lines = raw_lines[:rcp_idx] + block_lines + raw_lines[rcp_idx:]
        except ValueError:
            merged_lines = raw_lines + block_lines
        manifest_bytes = ("\n".join(merged_lines) + "\n").encode("utf-8")

    manifest_sha = hashlib.sha256(manifest_bytes).hexdigest()
    idx_lines = [
        "schema: simple-downloads-index-v1",
        f"channel: {idx_channel}",
        f"release_tag: {idx_tag}",
        f"version: {idx_version}",
        f"source_revision: {idx_source_rev}",
        f"generated_at: {idx_generated_at}",
        f"manifest_asset: {manifest_asset_name}",
        f"manifest_url: {manifest_url}",
        f"manifest_sha256: {manifest_sha}",
        "entries:",
    ]
    for r in rows:
        idx_lines += [
            f"  - platform: {r['platform']}",
            f"    abi: {r['abi']}",
            f"    profile: {r['profile']}",
            f"    variant: {r['variant']}",
            f"    state: {r['state']}",
            f"    archive_sha256: {r['sha256']}",
            f"    asset_name: {r['asset_name']}",
            f"    asset_url: {r['asset_url']}",
        ]
    manifest_out.parent.mkdir(parents=True, exist_ok=True)
    manifest_out.write_bytes(manifest_bytes)
    index_out.parent.mkdir(parents=True, exist_ok=True)
    index_out.write_text("\n".join(idx_lines) + "\n", encoding="utf-8")
    print(f"PASS: synced direct SDK manifest from {tag} (msi_rows={len(extra_msi_rows)}, manifest_sha256={manifest_sha})")
    sys.exit(0)

# Build simple-downloads-v1 manifest from bootstrap RC (release + debug) + optional tools releases
rows = []
for plat, triple, abi, tier, prereqs in PLATFORM_MATRIX:
    matched_asset = None
    for name, meta in sorted(assets_by_name.items()):
        if is_release_asset_match(name, plat, "bootstrap", "release"):
            matched_asset = (name, meta)
            break
    if matched_asset:
        aname, ameta = matched_asset
        digest = asset_sha256(tag, assets_by_name, aname, hashes_map, plat)
    else:
        aname, ameta, digest = None, None, None
    if matched_asset and digest and ameta.get("size", 0) > 0:
        phase = str(phases_map.get(plat, 1))
        rows.append({
            "id": f"simple-bootstrap-{plat}-{abi}-release",
            "product_id": "simple-bootstrap",
            "profile": "bootstrap",
            "platform": plat,
            "triple": triple,
            "abi": abi,
            "tier": tier,
            "variant": "release",
            "phase": phase,
            "state": "qualified",
            "withdrawn_reason": "none",
            "superseded_by": "none",
            "asset_name": aname,
            "asset_url": ameta["browser_download_url"],
            "byte_length": int(ameta["size"]),
            "sha256": digest,
            "runtime_abi": f"bootstrap-phase{phase}",
            "stdlib_id": f"core-{version}",
            "producer_digest": digest,
            "host_prerequisites": prereqs,
            "optional_tools_pin": "none",
            "qualification_ref": f"https://github.com/{repo}/releases/tag/{tag}",
            "cap_compiler": "bin/simple",
            "cap_interpreter": "none",
            "cap_loader": "none",
            "cap_runtime_stdlib": "lib/core",
            "cap_build_runner": "none",
            "cap_test_runner": "none",
            "cap_spm": "none",
            "cap_scv_local": "none",
            "cap_check_fmt_lint_doc": "none",
            "cap_doctor": "none",
        })
    else:
        rows.append({
            "id": f"simple-bootstrap-{plat}-{abi}-release",
            "product_id": "simple-bootstrap",
            "profile": "bootstrap",
            "platform": plat,
            "triple": triple,
            "abi": abi,
            "tier": tier,
            "variant": "release",
            "phase": "none",
            "state": "missing",
            "withdrawn_reason": "none",
            "superseded_by": "none",
            "asset_name": "none",
            "asset_url": "none",
            "byte_length": 0,
            "sha256": "none",
            "runtime_abi": "none",
            "stdlib_id": "none",
            "producer_digest": "none",
            "host_prerequisites": prereqs,
            "optional_tools_pin": "none",
            "qualification_ref": f"https://github.com/{repo}/releases/tag/{tag}",
            "cap_compiler": "none",
            "cap_interpreter": "none",
            "cap_loader": "none",
            "cap_runtime_stdlib": "none",
            "cap_build_runner": "none",
            "cap_test_runner": "none",
            "cap_spm": "none",
            "cap_scv_local": "none",
            "cap_check_fmt_lint_doc": "none",
            "cap_doctor": "none",
        })
    dbg_asset = None
    for name, meta in sorted(assets_by_name.items()):
        if is_release_asset_match(name, plat, "bootstrap", "debug"):
            dbg_asset = (name, meta)
            break
    if dbg_asset:
        dname, dmeta = dbg_asset
        ddigest = asset_sha256(tag, assets_by_name, dname)
        if ddigest and dmeta.get("size", 0) > 0:
            dphase = str(phases_map.get(plat, 4))
            rows.append({
                "id": f"simple-bootstrap-{plat}-{abi}-debug",
                "product_id": "simple-bootstrap",
                "profile": "bootstrap",
                "platform": plat,
                "triple": triple,
                "abi": abi,
                "tier": tier,
                "variant": "debug",
                "phase": dphase,
                "state": "qualified",
                "withdrawn_reason": "none",
                "superseded_by": "none",
                "asset_name": dname,
                "asset_url": dmeta["browser_download_url"],
                "byte_length": int(dmeta["size"]),
                "sha256": ddigest,
                "runtime_abi": f"bootstrap-phase{dphase}-debug",
                "stdlib_id": f"core-{version}",
                "producer_digest": ddigest,
                "host_prerequisites": prereqs,
                "optional_tools_pin": "none",
                "qualification_ref": f"https://github.com/{repo}/releases/tag/{tag}",
                "cap_compiler": "bin/simple",
                "cap_interpreter": "none",
                "cap_loader": "none",
                "cap_runtime_stdlib": "lib/core",
                "cap_build_runner": "none",
                "cap_test_runner": "none",
                "cap_spm": "none",
                "cap_scv_local": "none",
                "cap_check_fmt_lint_doc": "none",
                "cap_doctor": "none",
            })
    for p3var in ("release", "debug"):
        p3_asset = None
        for name, meta in sorted(assets_by_name.items()):
            if is_release_asset_match(name, plat, "bootstrap", p3var, phase_tag="phase3"):
                p3_asset = (name, meta)
                break
        if p3_asset:
            p3name, p3meta = p3_asset
            p3digest = asset_sha256(tag, assets_by_name, p3name)
            if p3digest and p3meta.get("size", 0) > 0:
                rows.append({
                    "id": f"simple-bootstrap-phase3-{plat}-{abi}-{p3var}",
                    "product_id": "simple-bootstrap-phase3",
                    "profile": "bootstrap",
                    "platform": plat,
                    "triple": triple,
                    "abi": abi,
                    "tier": tier,
                    "variant": p3var,
                    "phase": "3",
                    "state": "qualified",
                    "withdrawn_reason": "none",
                    "superseded_by": "none",
                    "asset_name": p3name,
                    "asset_url": p3meta["browser_download_url"],
                    "byte_length": int(p3meta["size"]),
                    "sha256": p3digest,
                    "runtime_abi": "bootstrap-phase3" if p3var == "release" else "bootstrap-phase3-debug",
                    "stdlib_id": f"core-{version}",
                    "producer_digest": p3digest,
                    "host_prerequisites": prereqs,
                    "optional_tools_pin": "none",
                    "qualification_ref": f"https://github.com/{repo}/releases/tag/{tag}",
                    "cap_compiler": "bin/simple",
                    "cap_interpreter": "none",
                    "cap_loader": "none",
                    "cap_runtime_stdlib": "lib/core",
                    "cap_build_runner": "none",
                    "cap_test_runner": "none",
                    "cap_spm": "none",
                    "cap_scv_local": "none",
                    "cap_check_fmt_lint_doc": "none",
                    "cap_doctor": "none",
                })

# Append backend dynlibs from primary release (optional-tools profile)
for name, meta in sorted(assets_by_name.items()):
    if name.endswith(".sha256"):
        continue
    m = re.match(r"^simple-backends-.*-([a-z]+-[a-z0-9_]+(?:-[a-z0-9]+)?)\.(?:tar\.gz|zip|spk)$", name)
    if not m:
        continue
    plat = m.group(1)
    plat_info = next((p for p in PLATFORM_MATRIX if p[0] == plat), None)
    if not plat_info:
        continue
    _, triple, abi, tier, prereqs = plat_info
    digest = asset_sha256(tag, assets_by_name, name)
    if not digest or meta.get("size", 0) <= 0:
        continue
    rows.append({
        "id": f"simple-backends-{plat}-{abi}-release",
        "product_id": "simple-backends",
        "profile": "optional-tools",
        "platform": plat,
        "triple": triple,
        "abi": abi,
        "tier": tier,
        "variant": "release",
        "phase": "none",
        "state": "qualified",
        "withdrawn_reason": "none",
        "superseded_by": "none",
        "asset_name": name,
        "asset_url": meta["browser_download_url"],
        "byte_length": int(meta["size"]),
        "sha256": digest,
        "runtime_abi": "backend-dynlibs",
        "stdlib_id": f"core-{version}",
        "producer_digest": digest,
        "host_prerequisites": prereqs,
        "optional_tools_pin": tag,
        "qualification_ref": f"https://github.com/{repo}/releases/tag/{tag}",
        "cap_compiler": "none",
        "cap_interpreter": "none",
        "cap_loader": "none",
        "cap_runtime_stdlib": "none",
        "cap_build_runner": "none",
        "cap_test_runner": "none",
        "cap_spm": "none",
        "cap_scv_local": "none",
        "cap_check_fmt_lint_doc": "none",
        "cap_doctor": "none",
    })

# Append newest tools-* release assets (optional-tools profile)
if tools_rels:
    trel = tools_rels[0]
    ttag = trel["tag_name"]
    tassets = {a["name"]: a for a in (trel.get("assets") or [])}
    seen_ids = {r["id"] for r in rows}
    for name, meta in sorted(tassets.items()):
        if name.endswith(".sha256"):
            continue
        m = re.match(r"^(simple-(?:tools|mcp|libs))-.*-([a-z0-9]+(?:-[a-z0-9_]+)*)\.(?:tar\.gz|zip|spk)$", name)
        if not m:
            continue
        prod = m.group(1)
        plat = m.group(2)
        if plat == "noarch":
            triple, abi, tier, prereqs = "noarch", "noarch", "stable", "none"
        else:
            plat_info = next((p for p in PLATFORM_MATRIX if p[0] == plat), None)
            if not plat_info:
                continue
            _, triple, abi, tier, prereqs = plat_info
        rid = f"{prod}-{plat}-{abi}-release"
        if rid in seen_ids:
            continue
        digest = asset_sha256(ttag, tassets, name)
        if not digest or meta.get("size", 0) <= 0:
            continue
        seen_ids.add(rid)
        rows.append({
            "id": rid,
            "product_id": prod,
            "profile": "optional-tools",
            "platform": plat,
            "triple": triple,
            "abi": abi,
            "tier": tier,
            "variant": "release",
            "phase": "none",
            "state": "qualified",
            "withdrawn_reason": "none",
            "superseded_by": "none",
            "asset_name": name,
            "asset_url": meta["browser_download_url"],
            "byte_length": int(meta["size"]),
            "sha256": digest,
            "runtime_abi": prod,
            "stdlib_id": f"core-{version}",
            "producer_digest": digest,
            "host_prerequisites": prereqs,
            "optional_tools_pin": ttag,
            "qualification_ref": f"https://github.com/{repo}/releases/tag/{ttag}",
            "cap_compiler": "none",
            "cap_interpreter": "none",
            "cap_loader": "none",
            "cap_runtime_stdlib": "lib/core" if prod == "simple-libs" else "none",
            "cap_build_runner": "bin/simple_build_runner" if prod == "simple-tools" else "none",
            "cap_test_runner": "bin/simple_test_runner" if prod == "simple-tools" else "none",
            "cap_spm": "none",
            "cap_scv_local": "none",
            "cap_check_fmt_lint_doc": "none",
            "cap_doctor": "none",
        })

m_lines = [
    "schema: simple-downloads-v1",
    f"release_tag: {tag}",
    f"version: {version}",
    f"channel: {channel}",
    f"source_revision: {source_rev}",
    "release_status: bootstrap_only",
    f"generated_at: {generated_at}",
    f"provenance: github-release:{repo}@{tag}",
    "rows:",
]
for r in rows:
    first = True
    for k, v in r.items():
        prefix = "  - " if first else "    "
        m_lines.append(f"{prefix}{k}: {v}")
        first = False

manifest_text = "\n".join(m_lines) + "\n"
manifest_bytes = manifest_text.encode("utf-8")
manifest_sha = hashlib.sha256(manifest_bytes).hexdigest()

idx_lines = [
    "schema: simple-downloads-index-v1",
    f"channel: {channel}",
    f"release_tag: {tag}",
    f"version: {version}",
    f"source_revision: {source_rev}",
    f"generated_at: {generated_at}",
    f"manifest_asset: {manifest_asset_name}",
    f"manifest_url: {manifest_url}",
    f"manifest_sha256: {manifest_sha}",
    "entries:",
]
for r in rows:
    idx_lines += [
        f"  - platform: {r['platform']}",
        f"    abi: {r['abi']}",
        f"    profile: {r['profile']}",
        f"    variant: {r['variant']}",
        f"    state: {r['state']}",
        f"    archive_sha256: {r['sha256']}",
        f"    asset_name: {r['asset_name']}",
        f"    asset_url: {r['asset_url']}",
    ]

manifest_out.parent.mkdir(parents=True, exist_ok=True)
manifest_out.write_bytes(manifest_bytes)
index_out.parent.mkdir(parents=True, exist_ok=True)
index_out.write_text("\n".join(idx_lines) + "\n", encoding="utf-8")

qual_boot = sum(1 for r in rows if r["profile"] == "bootstrap" and r["state"] == "qualified")
qual_opt = sum(1 for r in rows if r["profile"] == "optional-tools" and r["state"] == "qualified")
print(f"PASS: synced {tag} (bootstrap_qualified={qual_boot}, optional_tools={qual_opt}, manifest_sha256={manifest_sha})")
PY
