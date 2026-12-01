#!/bin/bash
# Builds CalendarBar.app with the Xcode Command Line Tools (no Xcode project needed).
# Usage: ./build.sh            -> builds into ./build
#        ./build.sh install    -> also copies to /Applications and launches it
set -euo pipefail
cd "$(dirname "$0")"

APP="build/CalendarBar.app"
rm -rf build
mkdir -p "$APP/Contents/MacOS"

echo "Compiling…"
swiftc -O -parse-as-library -swift-version 5 \
  CalendarBar.swift -o "$APP/Contents/MacOS/CalendarBar"

cp Info.plist "$APP/Contents/Info.plist"

# Ad-hoc signature so macOS will show the Calendar permission prompt
codesign --force --deep --sign - "$APP"
echo "Built $APP"

if [[ "${1:-}" == "install" ]]; then
  pkill -x CalendarBar 2>/dev/null || true
  rm -rf /Applications/CalendarBar.app
  cp -R "$APP" /Applications/
  open /Applications/CalendarBar.app
  echo "Installed and launched from /Applications"
else
  open "$APP"
fi
