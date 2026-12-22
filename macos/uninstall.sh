#!/bin/bash
set -euo pipefail
label=io.github.luisrpavanello.ChristmasTreeCode
root="$HOME/Library/Application Support/ChristmasTreeCode"
plist="$HOME/Library/LaunchAgents/$label.plist"
if [[ -e "$plist" ]]; then
  [[ "$(plutil -extract Label raw "$plist")" == "$label" ]] || exit 1
  if launchctl print "gui/$(id -u)/$label" >/dev/null 2>&1; then
    launchctl bootout "gui/$(id -u)/$label"
  fi
  rm "$plist"
fi
if [[ -d "$root/Tree.app" ]]; then
  [[ "$(plutil -extract CFBundleIdentifier raw "$root/Tree.app/Contents/Info.plist")" == "$label" ]] || exit 1
  rm -r "$root/Tree.app"
  rmdir "$root" || echo "Other files in the installation directory were preserved."
fi
