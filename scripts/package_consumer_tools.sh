#!/bin/sh
# Assemble local owner archives from a trusted fresh install. Never publish.
set -eu
umask 077
if [ "$#" -ne 2 ] || [ "$(uname -sm)" != "Linux x86_64" ]; then
    echo 'Usage: sh scripts/package_consumer_tools.sh INSTALL NEW_ARCHIVE_DIRECTORY' >&2
    exit 2
fi
root=$(realpath -e -- "$1")
manifest=$(dirname "$0")/install_consumer_tools.sh
mkdir -- "$2"
dest=$(realpath -e -- "$2")
package() (
    owner=$1
    shift
    source=$root/packages/$owner
    rev=$(awk -v owner="$owner" '$1=="source_package" && $2==owner { print $3 }' "$manifest")
    test -n "$rev" && test "$(git -C "$source" rev-parse HEAD)" = "$rev" || exit 1
    git -C "$source" diff --exit-code --quiet HEAD
    name=$owner-0.1.0-preview.5-linux-x86_64
    stage=$dest/$name
    mkdir -p "$stage/bin"
    cp "$source/LICENSE" "$stage/LICENSE"
    printf 'owner: "%s"\ncommit: "%s"\nplatform: "linux-x86_64"\n' "$owner" "$rev" > "$stage/consumer.sdn"
    cat "$root/sdk.sdn" >> "$stage/consumer.sdn"
    for file do
        test -f "$root/bin/$file" && test ! -L "$root/bin/$file" && test -x "$root/bin/$file" || exit 1
        install -m 755 "$root/bin/$file" "$stage/bin/$file"
    done
    cd "$dest"
    tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -czf "$name.tar.gz" -C "$stage" bin LICENSE consumer.sdn
    sha256sum "$name.tar.gz" > "$name.tar.gz.sha256"
)
package simple-caret-suite remote
package simple-os consumer consumer.scan consumer-process consumer-trash consumer-trash.files download download.https simple-wget
package simple-browser browser-downloads browser-tor
