#!/bin/sh
# Build reviewed source revisions in a new, user-owned installation directory.
set -eu
umask 077
if [ "$#" -ne 1 ] || [ "$(uname -sm)" != 'Linux x86_64' ]; then
    echo 'Usage on Linux x86-64: sh scripts/install_consumer_tools.sh NEW_ABSOLUTE_DIRECTORY' >&2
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

source_package simple-caret-suite 378b20f1d1779b89b1a796e72cb50492bb6c88c0
sh packages/simple-caret-suite/tools/remote/build.sh "$root/bin/remote"
source_package simple-os 45d98045cd3ab75e4bf77acd70333a74d5c1816c
sh packages/simple-os/tools/consumer/build.sh "$root/bin/consumer"
sh packages/simple-os/tools/consumer/download/build.sh "$root/bin/download"
for program in consumer download download.https remote; do
    test -x "$root/bin/$program"
done
printf 'Installed Linux tools in %s/bin\n' "$root"
