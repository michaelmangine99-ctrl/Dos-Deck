#!/bin/bash
set -eu

cd "$(dirname "$0")"
if ! /usr/bin/xcode-select -p >/dev/null 2>&1; then
    /usr/bin/xcode-select --install || true
    printf '\nFinish installing Apple Command Line Tools, then reopen this installer.\n'
    exit 1
fi

app_dir="$HOME/Applications"
target="$app_dir/DOSDeck.app"
if [ -e "$target" ]; then
    printf '\nDOSDeck already exists in ~/Applications. Type y to replace the app [y/N] '
    read -r answer
    case "$answer" in
        y|Y) ;;
        *) exit 0 ;;
    esac
fi

build_dir="$(mktemp -d)"
trap 'rm -rf "$build_dir"' EXIT
bundle="$build_dir/DOSDeck.app"
mkdir -p "$bundle/Contents/MacOS" "$app_dir"
cp Info.plist "$bundle/Contents/Info.plist"
printf 'Building DOSDeck…\n'
/usr/bin/xcrun swiftc -swift-version 5 -parse-as-library -O \
    -target "$(uname -m)-apple-macosx13.0" DOSDeck.swift \
    -o "$bundle/Contents/MacOS/DOSDeck"
/usr/bin/codesign --force --sign - "$bundle"
/usr/bin/ditto "$bundle" "$target"
/usr/bin/open "$target"
printf '\nDOSDeck is installed in ~/Applications.\n'
