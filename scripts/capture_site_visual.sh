#!/bin/sh
# Capture actual site pages, not product proof. Keep output outside docs so
# visual baselines cannot accidentally become qualified product media.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
[ "$#" -ge 1 ] && [ "$#" -le 2 ] || { echo "usage: $0 OUTPUT_DIRECTORY [ROUTE]" >&2; exit 2; }
route_filter=${2:-}
if [ -n "$route_filter" ]; then
  printf '%s' "$route_filter" | grep -Eq '^(index|projects|tools)[.]html$|^(projects|tools)/[[:alnum:]_][[:alnum:]_.-]*/index[.]html$' || { echo 'invalid route' >&2; exit 2; }
  [ -f "$root/docs/$route_filter" ] || { echo 'unknown route' >&2; exit 2; }
fi
mkdir -p "$1"
out=$(CDPATH= cd -- "$1" && pwd -P)
case "$out/" in "$root/docs/"*) echo 'visual output must be outside docs' >&2; exit 2;; esac
browser=${FIREFOX_BIN:-firefox}
command -v "$browser" >/dev/null
profile=$(mktemp -d "$out/.profile.XXXXXX")
trap 'rm -rf "$profile"' EXIT HUP INT TERM
mkdir "$profile/light" "$profile/dark"
for theme in light dark; do
  dark=0
  [ "$theme" = light ] || dark=1
  printf '%s\n' 'user_pref("layout.css.prefers-color-scheme.content-override", 2);'     "user_pref(\"ui.systemUsesDarkTheme\", $dark);" > "$profile/$theme/user.js"
done
manifest="$out/site-visual-receipt.sdn"
[ ! -e "$manifest" ] || { echo 'refusing to overwrite an existing receipt; use a fresh output directory' >&2; exit 2; }
{
  printf 'schema: "simply.site-visual-capture/v1"\n'
  printf 'source_revision: "%s"\n' "$(git -C "$root" rev-parse HEAD)"
  printf 'browser: "%s"\n' "$("$browser" --version | head -1)"
  printf 'stylesheet_sha256: "%s"\n' "$(sha256sum "$root/docs/glass.css" | cut -d' ' -f1)"
  if command -v fc-match >/dev/null 2>&1; then
    font=$(fc-match -f '%{file}' system-ui)
    if [ -f "$font" ]; then
      printf 'system_ui_font_sha256: "%s"\n' "$(sha256sum "$font" | cut -d' ' -f1)"
    fi
  fi
  printf 'captured_at: "%s"\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf 'scope: "site screenshot only; no product execution or install proof"\n'
  printf 'captures |route, theme, width, height, html_sha256, image_sha256, file|\n'
} > "$profile/receipt"
capture() {
  route=$1; theme=$2; width=$3; height=$4
  slug=$(printf '%s' "$route" | tr '/' '_')
  name="$slug-$width-$height-$theme.png"
  page="$root/docs/$route"
  [ -f "$page" ] && [ ! -e "$out/$name" ] || return 1
  gtk=Adwaita
  [ "$theme" = light ] || gtk=Adwaita:dark
  GTK_THEME="$gtk" timeout 60 "$browser" --headless --no-remote     --profile "$profile/$theme" --window-size "$width,$height"     --screenshot "$out/$name" "file://$page" > "$profile/browser.log" 2>&1 ||
    { tail -10 "$profile/browser.log" >&2; return 1; }
  test -s "$out/$name"
  printf '    "%s", "%s", %s, %s, "%s", "%s", "%s"\n'     "$route" "$theme" "$width" "$height"     "$(sha256sum "$page" | cut -d' ' -f1)"     "$(sha256sum "$out/$name" | cut -d' ' -f1)" "$name" >> "$profile/receipt"
}
for theme in light dark; do
  if [ -n "$route_filter" ]; then
    capture "$route_filter" "$theme" 1280 900
    capture "$route_filter" "$theme" 320 900
    continue
  fi
  capture index.html "$theme" 1280 900
  capture projects.html "$theme" 1280 900
  capture tools.html "$theme" 1280 900
  while IFS= read -r id; do
    case "$id" in ''|*[!A-Za-z0-9_.-]*|.|..) exit 2;; esac
    capture "projects/$id/index.html" "$theme" 1280 900
  done < "$root/docs/projects/.generated-project-ids"
  while IFS= read -r id; do
    case "$id" in ''|*[!a-z0-9-]*) exit 2;; esac
    capture "tools/$id/index.html" "$theme" 1280 900
  done < "$root/docs/tools/.generated-tool-ids"
  capture index.html "$theme" 320 900
  capture projects.html "$theme" 320 900
  capture tools.html "$theme" 320 900
  for id in simple simple-ide simple-llm-cli-tools; do
    capture "projects/$id/index.html" "$theme" 320 900
  done
  for id in pkg cli-test devhub; do
    capture "tools/$id/index.html" "$theme" 320 900
  done
done
mv "$profile/receipt" "$manifest"
printf 'PASS: captured site visual matrix: %s\n' "$manifest"
