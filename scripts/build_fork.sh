#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
version="$(sed -nE '1s/^#+ \[([0-9]+\.[0-9]+\.[0-9]+)\].*/\1/p' changelog.md)"
if [[ -z "$version" ]]; then
    printf 'Could not read the upstream version from changelog.md.\n' >&2
    exit 1
fi

xcodebuild \
    -project alt-tab-macos.xcodeproj \
    -scheme Release \
    -configuration Release \
    -derivedDataPath DerivedData \
    -destination 'platform=macOS' \
    "CURRENT_PROJECT_VERSION=$version" \
    "CODE_SIGN_IDENTITY=${ALT_TAB_CODE_SIGN_IDENTITY:--}" \
    'CODE_SIGN_STYLE=Manual' \
    'OTHER_CODE_SIGN_FLAGS=--timestamp=none' \
    'ONLY_ACTIVE_ARCH=YES'

app="$PWD/DerivedData/Build/Products/Release/AltTab.app"
codesign --verify --deep --strict "$app"
printf 'Built and verified %s\n' "$app"
