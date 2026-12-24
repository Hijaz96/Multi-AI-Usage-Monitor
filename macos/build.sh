#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
app="build/Multi-AI Usage Monitor.app/Contents"
mkdir -p "$app/MacOS" "$app/Resources"
swiftc -module-cache-path "$PWD/build/modules" macos/main.swift macos/Settings.swift macos/Usage.swift -o "$app/MacOS/Monitor"
cp org.local.multiaiusage/contents/scripts/{reader,token-report-v3}.py "$app/Resources/"
cp helpers/codex-widget-account helpers/codex-reset-credit "$app/Resources/"
widget="$app/PlugIns/CodexQuota.appex"
mkdir -p "$widget/Contents/MacOS"
swiftc -module-cache-path "$PWD/build/modules" -application-extension -parse-as-library macos/Widget.swift macos/Usage.swift -o "$widget/Contents/MacOS/CodexQuota"
cat > "$widget/Contents/Info.plist" <<'PLIST'
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>org.local.multiaiusage.widget</string>
<key>CFBundleExecutable</key><string>CodexQuota</string>
<key>CFBundleName</key><string>Codex Usage</string>
<key>CFBundlePackageType</key><string>XPC!</string>
<key>CFBundleVersion</key><string>2</string>
<key>CFBundleShortVersionString</key><string>1.1</string>
<key>NSExtension</key><dict>
<key>NSExtensionPointIdentifier</key><string>com.apple.widgetkit-extension</string>
</dict></dict></plist>
PLIST
codesign --force --sign - --entitlements macos/widget.entitlements "$widget"
cat > "$app/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>org.local.multiaiusage</string>
<key>CFBundleExecutable</key><string>Monitor</string>
<key>CFBundleName</key><string>Multi-AI Usage Monitor</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>2</string>
<key>CFBundleShortVersionString</key><string>1.1</string>
<key>CFBundleURLTypes</key><array><dict>
<key>CFBundleURLSchemes</key><array><string>multiaiusage</string></array>
</dict></array>
<key>LSUIElement</key><true/>
<key>LSMultipleInstancesProhibited</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "${app%/Contents}"
