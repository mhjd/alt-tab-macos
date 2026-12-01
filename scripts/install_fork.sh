#!/usr/bin/env bash
set -euo pipefail
umask 077

if [[ $# != 1 || ! -d "$1/Contents" ]]; then
    printf 'Usage: %s path/to/AltTab.app\n' "$0" >&2
    exit 1
fi

source_app="$(cd "$1" && pwd -P)"
destination=/Applications/AltTab.app
bundle_id=com.lwouis.alt-tab-macos
if [[ "$source_app" == "$destination" || ! -d "$destination/Contents" || -L "$destination" ]]; then
    printf 'Expected a separate build and an existing AltTab installation in /Applications.\n' >&2
    exit 1
fi
for app in "$source_app" "$destination"; do
    if [[ "$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")" != "$bundle_id" ]]; then
        printf 'Unexpected bundle identifier in %s\n' "$app" >&2
        exit 1
    fi
done
codesign --verify --deep --strict "$source_app"

stage="$(mktemp -d /Applications/.alttab-install.XXXXXX)"
cleanup() {
    if [[ -d "$stage/Previous.app" && ! -e "$destination" ]]; then
        mv "$stage/Previous.app" "$destination"
    fi
    if [[ ! -e "$stage/Previous.app" ]]; then
        [[ ! -d "$stage/AltTab.app" ]] || rm -rf "$stage/AltTab.app"
        rmdir "$stage"
    fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
ditto "$source_app" "$stage/AltTab.app"
codesign --verify --deep --strict "$stage/AltTab.app"

running_alt_tab() {
    pgrep -f '^/Applications/AltTab\.app/Contents/MacOS/AltTab( |$)'
}
if pids="$(running_alt_tab)"; then
    while IFS= read -r pid; do
        kill -TERM "$pid"
    done <<< "$pids"
    for ((attempt = 0; attempt < 40; attempt++)); do
        if ! running_alt_tab >/dev/null; then break; fi
        sleep 0.25
    done
    if running_alt_tab >/dev/null; then
        printf 'AltTab is still running. Quit it and retry the installation.\n' >&2
        exit 1
    fi
fi

backup_root="$HOME/Library/Application Support/AltTab Fork/Backups"
mkdir -p "$backup_root"
backup="$(mktemp -d "$backup_root/$(date +%Y%m%d-%H%M%S).XXXXXX")"
ditto "$destination" "$backup/AltTab.app"
if defaults read "$bundle_id" >/dev/null 2>&1; then
    defaults export "$bundle_id" "$backup/$bundle_id.plist"
fi

mv "$destination" "$stage/Previous.app"
mv "$stage/AltTab.app" "$destination"
rm -rf "$stage/Previous.app"
printf 'Installed %s\nPrevious version and settings: %s\n' "$destination" "$backup"
open "$destination"
