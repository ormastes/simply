#!/bin/sh
# Verify rejection of changed bytes before SPM puts any program in bin.
set -eu
test "$#" -eq 1
file=simple-os-0.1.0-preview.2-linux-x86_64.tar.gz
if [ ! -f "$1/$file" ]; then file=simple-os-0.1.0-preview.1-linux-x86_64.tar.gz; fi
work=$(mktemp -d)
trap 'rm -f "$work/$file" "$work/result"; rmdir "$work/bin" "$work"' EXIT
mkdir "$work/bin"
cp "$1/$file" "$work/$file"
printf x >> "$work/$file"
if spm install simple-os --binary-only --archive="$work/$file" --sha256-file="$1/$file.sha256" --install-dir="$work/bin" >"$work/result" 2>&1; then
    echo "SPM accepted modified bytes" >&2
    exit 1
fi
grep -qiE '(sha-?256|checksum|digest).*(mismatch|verification failed)' "$work/result" || { cat "$work/result" >&2; exit 1; }
test -z "$(ls -A "$work/bin")"
echo 'PASS modified archive rejected before installation'
