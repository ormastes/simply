#!/bin/sh
# Input must be a trusted directory. SHA-256 sidecars detect corruption only.
set -eu
umask 077
if [ "$#" -ne 2 ] || [ "$(uname -sm)" != "Linux x86_64" ]; then
    echo 'Usage: sh scripts/install_consumer_preview.sh ARCHIVE_DIRECTORY NEW_INSTALL' >&2
    exit 2
fi
source=$(realpath -e -- "$1")
# Select one generation for the entire installation. Reject partial sets.
for version in 0.1.0-preview.5 0.1.0-preview.4 0.1.0-preview.3 0.1.0-preview.2 0.1.0-preview.1; do
    for owner in simple-caret-suite simple-os simple-browser; do
        file=$source/$owner-$version-linux-x86_64.tar.gz
        if [ -f "$file" ] || [ -f "$file.sha256" ]; then break 2; fi
    done
done
for owner in simple-caret-suite simple-os simple-browser; do
    file=$source/$owner-$version-linux-x86_64.tar.gz
    if [ ! -f "$file" ] || [ ! -f "$file.sha256" ]; then
        echo "Missing archive or checksum for $owner ($version)" >&2
        exit 2
    fi
    # Verify the exact basename and bytes without interpreting sidecar paths.
    expected=$(cat "$file.sha256")
    actual=$(cd "$source" && sha256sum "${file##*/}")
    if [ "$actual" != "$expected" ]; then
        echo "SHA-256 mismatch for $owner ($version)" >&2
        exit 2
    fi
done
mkdir -- "$2"
root=$(realpath -e -- "$2")
mkdir "$root/bin" "$root/receipts"
for owner in simple-caret-suite simple-os simple-browser; do
    file=$source/$owner-$version-linux-x86_64.tar.gz
    spm install "$owner" --binary-only --archive="$file" --sha256-file="$file.sha256" --install-dir="$root/bin"
    cp "$root/bin/tools-install.sdn" "$root/receipts/$owner.sdn"
done
for tool in remote consumer consumer.scan consumer-process consumer-trash consumer-trash.files download download.https simple-wget browser-downloads browser-tor; do
    test -x "$root/bin/$tool" || { echo "Missing $tool" >&2; exit 1; }
done
