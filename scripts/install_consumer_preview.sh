#!/bin/sh
# Input must be a trusted directory. SHA-256 sidecars detect corruption only.
set -eu
umask 077
if [ "$#" -ne 2 ] || [ "$(uname -sm)" != "Linux x86_64" ]; then
    echo 'Usage: sh scripts/install_consumer_preview.sh ARCHIVE_DIRECTORY NEW_INSTALL' >&2
    exit 2
fi
source=$(realpath -e -- "$1")
version=0.1.0-preview.2
if [ ! -f "$source/simple-os-$version-linux-x86_64.tar.gz" ]; then version=0.1.0-preview.1; fi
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
