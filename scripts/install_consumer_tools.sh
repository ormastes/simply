#!/bin/sh
# Build reviewed source revisions in a new, user-owned installation directory.
set -eu
umask 077
torrent=no
if [ "${1:-}" = --with-torrent ]; then
    torrent=yes
    shift
    pkg-config --atleast-version=2.0 libtorrent-rasterbar || {
        echo 'Install libtorrent-rasterbar 2.x development files and pkg-config' >&2
        exit 2
    }
fi
if [ "$#" -ne 1 ] || [ "$(uname -sm)" != 'Linux x86_64' ]; then
    echo 'Usage on Linux x86-64: sh scripts/install_consumer_tools.sh [--with-torrent] NEW_ABSOLUTE_DIRECTORY' >&2
    exit 2
fi
root=$1
case "$root" in
    /*) ;;
    *) echo 'Use an absolute destination' >&2; exit 2 ;;
esac
: "${SIMPLE_PROJECT_ROOT:?Set an absolute path to the Simple release/1.0.0 source checkout}"
case "$SIMPLE_PROJECT_ROOT" in
    /*) ;;
    *) echo "SIMPLE_PROJECT_ROOT must be absolute" >&2; exit 2 ;;
esac
test -f "$SIMPLE_PROJECT_ROOT/src/runtime/runtime.c" || {
    echo 'Missing Simple runtime sources' >&2
    exit 2
}
for provider in spm "${SIMPLE:-simple}" git "${CC:-cc}" ssh; do
    command -v "$provider" >/dev/null || { echo "Missing $provider" >&2; exit 2; }
done
mkdir "$root"
mkdir "$root/bin" "$root/packages"
cd "$root"

source_package() {
    package=$1
    revision=$2
    spm install "$package" --source --install-dir="$root/packages"
    checkout=$root/packages/$package
    if [ "$(git -C "$checkout" rev-parse HEAD)" != "$revision" ]; then
        git -C "$checkout" fetch --depth=1 origin "$revision"
        git -C "$checkout" checkout --detach "$revision"
    fi
    test "$(git -C "$checkout" rev-parse HEAD)" = "$revision"
    git -C "$checkout" diff --exit-code --quiet HEAD
}

source_package simple-caret-suite 8accbb16709af80e566b97532e0d771a3357ba64
sh packages/simple-caret-suite/tools/remote/build.sh "$root/bin/remote"
source_package simple-os bd64d9e8901dd517115dfba416c76183a2fe083b
sh packages/simple-os/tools/consumer/build.sh "$root/bin/consumer"
sh packages/simple-os/tools/consumer/download/build.sh "$root/bin/download"
sh packages/simple-os/tools/consumer/wget/build.sh "$root/bin/simple-wget"
sh packages/simple-os/tools/consumer/process/build.sh "$root/bin/consumer-process"
sh packages/simple-os/tools/consumer/trash/build.sh "$root/bin/consumer-trash"
if [ "$torrent" = yes ]; then
    sh packages/simple-os/tools/consumer/torrent/build.sh "$root/bin/torrent"
    test -x "$root/bin/torrent" && test -x "$root/bin/torrent.peer" || exit 1
fi
source_package simple-browser 44ab8b9540be64ce70f6af8ebc73e666b5a283ea
sh packages/simple-browser/tools/downloads/build.sh "$root/bin/browser-downloads"
sh packages/simple-browser/tools/tor/build.sh "$root/bin/browser-tor"
for program in consumer consumer.scan download download.https remote simple-wget \
        consumer-process consumer-trash consumer-trash.files browser-downloads browser-tor; do
    test -x "$root/bin/$program"
done
printf 'Installed Linux tools in %s/bin\n' "$root"
