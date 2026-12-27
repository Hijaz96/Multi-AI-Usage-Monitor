#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
app="build/Multi-AI Usage Monitor.app/Contents"
mkdir -p "$app/MacOS" "$app/Resources"
sources=(macos/{main,Desktop,Placement,Settings,Usage}.swift)
if [[ "${UNIVERSAL:-0}" == 1 ]]; then
    for arch in arm64 x86_64; do
        swiftc -target "$arch-apple-macosx14.0" -module-cache-path "$PWD/build/modules"             "${sources[@]}" -o "build/Monitor-$arch"
    done
    lipo -create build/Monitor-arm64 build/Monitor-x86_64 -output "$app/MacOS/Monitor"
else
    swiftc -module-cache-path "$PWD/build/modules" "${sources[@]}" -o "$app/MacOS/Monitor"
fi
cp org.local.multiaiusage/contents/scripts/{reader,token-report-v3}.py "$app/Resources/"
cp helpers/codex-widget-account helpers/codex-reset-credit "$app/Resources/"
widget="$app/PlugIns/CodexQuota.appex"
if [[ "${WIDGETKIT:-0}" == 1 ]]; then
mkdir -p "$widget/Contents/MacOS"
swiftc -module-cache-path "$PWD/build/modules" -target "$(uname -m)-apple-macosx14.0" -framework ExtensionKit -framework ExtensionFoundation -framework AppKit -application-extension -parse-as-library macos/Widget.swift macos/Usage.swift -o "$widget/Contents/MacOS/CodexQuota"
cp macos/Widget-Info.plist "$widget/Contents/Info.plist"
codesign --force --sign "${SIGN_IDENTITY:--}" --entitlements macos/widget.entitlements "$widget"
elif [[ -d "$widget" ]]; then
    mv "$widget" "build/CodexQuota-$(date +%s).appex.disabled"
fi
cp macos/Monitor-Info.plist "$app/Info.plist"
codesign --force --sign "${SIGN_IDENTITY:--}" "${app%/Contents}"
