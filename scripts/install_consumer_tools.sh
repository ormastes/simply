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
# Keep custom SDK checkouts usable, but never describe one as the tested pin.
sdk_pin=2f715d75e97656d181b00b167503cf630d2eac75
sdk_commit=$(git -C "$SIMPLE_PROJECT_ROOT" rev-parse --verify HEAD 2>/dev/null || printf unknown)
sdk_match=false
if [ "$sdk_commit" = "$sdk_pin" ] && git -C "$SIMPLE_PROJECT_ROOT" diff --quiet HEAD -- src/runtime tools/counterpart; then
    sdk_match=true
else
    echo "Using a custom SDK. Reference revision is $sdk_pin." >&2
fi
if grep -q 'tools/counterpart/sdk/c/simple_counterpart_abi.h' "$SIMPLE_PROJECT_ROOT/src/runtime/counterpart_abi_runtime.c" 2>/dev/null &&
   [ ! -f "$SIMPLE_PROJECT_ROOT/tools/counterpart/sdk/c/simple_counterpart_abi.h" ]; then
    echo 'Incomplete Simple checkout. Include tools/counterpart in the SDK source tree.' >&2
    exit 2
fi
mkdir "$root"
printf 'sdk_commit: "%s"\nsdk_reference: "%s"\nruntime_matches_reference: %s\n' "$sdk_commit" "$sdk_pin" "$sdk_match" > "$root/sdk.sdn"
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

source_package simple-caret-suite 5cd0efe6e4d7e228a90fb7219c97c6fd21a3aec2
sh packages/simple-caret-suite/tools/remote/build.sh "$root/bin/remote"
source_package simple-os 557e2b5e5aede5628165216894de5ee703c57cbf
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
