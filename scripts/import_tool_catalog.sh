#!/bin/sh
# Import source declarations from an exact Simple revision, not installed
# package receipts. No network or release activation is performed.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
[ "$#" -eq 2 ] || { echo "usage: $0 SIMPLE_CHECKOUT REVISION" >&2; exit 2; }
src=$(CDPATH= cd -- "$1" && pwd -P)
rev=$(git -C "$src" rev-parse --verify "$2^{commit}")
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
git -C "$src" show "$rev:config/tools/products.sdn" > "$tmp/products"
git -C "$src" show "$rev:src/app/cli/command_registry.spl" > "$tmp/commands"
git -C "$src" cat-file -e "$rev:bin/devhub"
# All imported table fields are quoted. The source parser rejects unexpected
# quote-bearing/multiline declarations rather than silently dropping a row.
awk '
  function emit() {
    if(id=="") return
    if(pkg=="" || kind=="" || entry=="" || qual=="") {bad=1; return}
    printf "    \"%s\", \"simple\", \"%s\", \"%s\", \"none\", \"Source-declared product %s\", \"%s\", \"%s\", \"config/tools/products.sdn\"\n",id,kind,pkg,id,entry,qual
    n++
  }
  /^  - id: / { emit(); id=$0; sub(/^  - id: /,"",id); pkg=kind=entry=qual=""; next }
  /^    package: / {pkg=$0;sub(/^    package: /,"",pkg)}
  /^    kind: / {kind=$0;sub(/^    kind: /,"",kind)}
  /^    entrypoint: / {entry=$0;sub(/^    entrypoint: /,"",entry)}
  /^    qualification: / {qual=$0;sub(/^    qualification: /,"",qual)}
  END {emit(); if(bad || !n) exit 1}
' "$tmp/products" > "$tmp/product-rows"
awk -F'"' '
  NR==FNR { if(NF==19 && $14!="none") pkg[$14]=$8; next }
  /^        _cmd\(/ {
    if(NF!=15 || $2 !~ /^[a-z0-9][a-z0-9-]*$/ || seen[$2]++ || $4=="" || $6=="") {bad=1; next}
    path=($14=="" ? "none" : $14)
    package=(path in pkg ? pkg[path] : "none")
    printf "    \"cli-%s\", \"simple\", \"cli-command\", \"%s\", \"simple %s\", \"%s\", \"%s\", \"installed_cli_registry_parity\", \"src/app/cli/command_registry.spl\"\n",$2,package,$4,$6,path
    n++
  }
  END {if(bad || !n) exit 1}
' "$tmp/product-rows" "$tmp/commands" > "$tmp/command-rows"
# Validate declared entrypoints against the pinned tree. The SPipe adapter is
# external: its source is bound by the repository's gitlink, not a vendored
# file in the Simple tree.
awk -F'"' '{print $14}' "$tmp/product-rows" "$tmp/command-rows" | sort -u > "$tmp/entrypoints"
while IFS= read -r entry; do
  case "$entry" in
    none) ;;
    .spipe/spipe/*) git -C "$src" ls-tree "$rev" .spipe/spipe | grep -q '^160000 commit ' ;;
    *) git -C "$src" cat-file -e "$rev:$entry" ;;
  esac
done < "$tmp/entrypoints"
{
  printf 'schema: "simply.source-tool-inventory/v1"\n'
  printf 'source_revision: "%s"\n' "$rev"
  printf 'product_manifest_blob: "%s"\n' "$(git -C "$src" rev-parse "$rev:config/tools/products.sdn")"
  printf 'command_registry_blob: "%s"\n' "$(git -C "$src" rev-parse "$rev:src/app/cli/command_registry.spl")"
  printf 'product_count: %s\n' "$(wc -l < "$tmp/product-rows" | tr -d ' ')"
  printf 'command_count: %s\n' "$(wc -l < "$tmp/command-rows" | tr -d ' ')"
  printf 'spipe_gitlink: "%s"\n' "$(git -C "$src" rev-parse "$rev:.spipe/spipe")"
  printf 'wrapper_count: 1\n'
  printf '# Source declarations only. Installed entrypoints and package receipts remain unverified.\n'
  printf 'tools |id, project, kind, package, source_usage, purpose, entrypoint, qualification, source_owner|\n'
  cat "$tmp/product-rows" "$tmp/command-rows"
  printf '    "devhub", "simple", "source-wrapper", "none", "none", "Developer hub launcher", "bin/devhub", "installed_wrapper_provenance", "bin/devhub"\n'
} > "$tmp/tools.sdn"
mv "$tmp/tools.sdn" "$root/data/tools.sdn"
