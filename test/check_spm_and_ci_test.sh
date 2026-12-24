#!/bin/sh
# Offline test of check_spm_and_ci.sh --live-spm with a stub gh and a stub spm.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/rel"

# rc.9 is listed first but rc.10 is newer; rc.11 has no linux tarball.
cat > "$tmp/bin/gh" <<'EOF'
#!/bin/sh
case "$1 $2" in
  "api "*/commits/main) echo 0123456789012345678901234567890123456789 ;;
  "api "*) echo ok ;;
  "release list") printf '%s\n' ${STUB_TAGS:-rc-1.0.0-rc.99 tools-1.0.0-rc.9 tools-1.0.0-rc.11 tools-1.0.0-rc.10} ;;
  "release view")
    [ "$3" = tools-1.0.0-rc.11 ] || printf 'simple-%s-linux-x86_64.tar.gz\nsimple-%s-linux-x86_64.tar.gz.sha256\n' "$3" "$3" ;;
  "release download")
    a="simple-$3-linux-x86_64.tar.gz"
    while [ "$1" != -D ]; do shift; done
    cp "$STUB_REL/tools.tar.gz" "$2/$a"
    if [ -n "${STUB_BAD_SHA:-}" ]; then echo tampered >> "$2/$a"; fi
    echo "$(cut -d' ' -f1 "$STUB_REL/sum")  $a" > "$2/$a.sha256" ;;
  *) exit 9 ;;
esac
EOF
mkdir -p "$tmp/rel/top/bin"
cat > "$tmp/rel/top/bin/spm" <<'EOF'
#!/bin/sh
case ",${STUB_FAIL:-}," in *",$2,"*) echo "stub refused $2"; exit 1 ;; esac
mkdir -p "$SIMPLE_PACKAGES_DIR/$2/.git"
case ",${STUB_EMPTY:-}," in *",$2,"*) : ;; *) echo x > "$SIMPLE_PACKAGES_DIR/$2/package.sdn" ;; esac
echo "Installed $2 (stub) -> $SIMPLE_PACKAGES_DIR/$2"
EOF
chmod +x "$tmp/bin/gh"
tar -czf "$tmp/rel/tools.tar.gz" -C "$tmp/rel" top
(cd "$tmp/rel" && sha256sum tools.tar.gz > sum)

run() { rc=0; env PATH="$tmp/bin:$PATH" STUB_REL="$tmp/rel" "$@" sh "$root/scripts/check_spm_and_ci.sh" --live-spm > "$tmp/out" 2>&1 || rc=$?; }
die() { echo "FAIL: $1 (rc=$rc)" >&2; cat "$tmp/out" >&2; exit 1; }
installed() { grep -c '^PASS .*channel=git source' "$tmp/out" || true; }

run A=1
[ "$rc" -eq 0 ] && [ "$(installed)" -eq 9 ] || die "nine good installs must pass"
grep -q '^Release: tools-1.0.0-rc.10 ' "$tmp/out" || die "newest usable release must be picked by version"
run STUB_TAGS="tools-1.0.0-rc.10 tools-1.0.0"
grep -q '^Release: tools-1.0.0 ' "$tmp/out" || die "a final release must outrank its candidates"
run STUB_TAGS="tools-1.0.0-rc.11"
[ "$rc" -ne 0 ] && grep -q 'no tools-\* release' "$tmp/out" || die "no usable release must fail"
run STUB_BAD_SHA=1
[ "$rc" -ne 0 ] && grep -q 'checksum mismatch' "$tmp/out" || die "bad checksum must fail"
run STUB_FAIL=simple-restaurant
[ "$rc" -ne 0 ] && [ "$(installed)" -eq 8 ] && grep -q 'stub refused simple-restaurant' "$tmp/out" ||
  die "one failed install must fail after all nine ran"
run STUB_EMPTY=simple-os
[ "$rc" -ne 0 ] && grep -q '^FAIL \[simple-os\]' "$tmp/out" || die "rc 0 without a manifest must fail"
echo 'PASS: check_spm_and_ci picks the newest release and rejects bad checksums and failed installs'
