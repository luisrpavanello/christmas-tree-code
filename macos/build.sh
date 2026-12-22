#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
app="$PWD/build/Tree.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
sed 's/<nav aria-label/<nav hidden aria-label/' docs/index.html > "$app/Contents/Resources/Tree.html"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Tree</string>
<key>CFBundleName</key><string>Christmas Tree Code</string>
<key>CFBundleIdentifier</key><string>io.github.luisrpavanello.ChristmasTreeCode</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleShortVersionString</key><string>1.0.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
xcrun swiftc macos/Tree.swift -o "$app/Contents/MacOS/Tree"
# Finder can attach metadata to a newly built bundle in synced folders.
xattr -d com.apple.FinderInfo "$app" 2>/dev/null || true
codesign --force --sign - "$app"
codesign --verify "$app"
