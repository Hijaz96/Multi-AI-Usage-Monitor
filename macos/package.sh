#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export COPYFILE_DISABLE=1
UNIVERSAL=1 WIDGETKIT=0 bash macos/build.sh
work=$(mktemp -d "$PWD/build/pkg.XXXXXX")
root="$work/root"
name="Multi-AI Usage Monitor.app"
mkdir -p "$root/Applications" "$root/Library/LaunchAgents"
ditto --noextattr --norsrc "build/$name" "$root/Applications/$name"
codesign --verify --deep --strict "$root/Applications/$name"
archs=$(lipo -archs "$root/Applications/$name/Contents/MacOS/Monitor")
[[ "$archs" == *arm64* && "$archs" == *x86_64* ]]
install -m 644 macos/installer/login.plist "$root/Library/LaunchAgents/org.local.multiaiusage.login.plist"
version=$(plutil -extract CFBundleShortVersionString raw macos/Monitor-Info.plist)
pkgbuild --analyze --root "$root" "$work/components.plist"
plutil -replace 0.BundleIsRelocatable -bool false "$work/components.plist"
pkgbuild --ownership preserve --root "$root" --component-plist "$work/components.plist" --install-location / \
    --identifier org.local.multiaiusage.installer --version "$version" "$work/Monitor.pkg"
out="$PWD/build/Multi-AI-Usage-Monitor-$version.pkg"
sign=()
if [[ -n "${INSTALLER_IDENTITY:-}" ]]; then sign=(--sign "$INSTALLER_IDENTITY"); fi
productbuild --distribution macos/installer/Distribution.xml --resources macos/installer/resources \
    --package-path "$work" ${sign[@]+"${sign[@]}"} "$out"
pkgutil --expand-full "$out" "$work/check"
diff -qr "$root" "$work/check/Monitor.pkg/Payload"
codesign --verify --deep --strict "$work/check/Monitor.pkg/Payload/Applications/$name"
plutil -lint "$work/check/Monitor.pkg/Payload/Library/LaunchAgents/org.local.multiaiusage.login.plist"
shasum -a 256 "$out"
