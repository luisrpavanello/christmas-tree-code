#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
label=io.github.luisrpavanello.ChristmasTreeCode
root="$HOME/Library/Application Support/ChristmasTreeCode"
plist="$HOME/Library/LaunchAgents/$label.plist"
if [[ -e "$root" || -e "$plist" ]]; then
  echo "Installation path already exists. Review the existing installation first."
  exit 1
fi
bash macos/build.sh
mkdir -p "$HOME/Library/LaunchAgents"
mkdir -p "$root"
ditto build/Tree.app "$root/Tree.app"
plutil -create xml1 "$plist"
plutil -insert Label -string "$label" "$plist"
plutil -insert ProgramArguments -json '[]' "$plist"
plutil -insert ProgramArguments.0 -string "$root/Tree.app/Contents/MacOS/Tree" "$plist"
plutil -insert RunAtLoad -bool YES "$plist"
plutil -insert KeepAlive -bool YES "$plist"
plutil -insert LimitLoadToSessionType -string Aqua "$plist"
plutil -insert ThrottleInterval -integer 20 "$plist"
plutil -lint "$plist"
launchctl bootstrap "gui/$(id -u)" "$plist"
echo "Christmas Tree Code is active. The animation starts after five minutes of inactivity."
