#!/bin/sh
# Builds "XMManager Blood.app" in xmmanager-blood/build. Needs macOS 15+ on Apple silicon, Blood 0.0.25 and
# the Xcode command line tools.
set -eu
cd "$(dirname "$0")"
app="build/XMManager Blood.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
blood build -o "$app/Contents/MacOS/xmmanager"
cp Info.plist "$app/Contents/Info.plist"
cp icon/XMManager.icns icon/MenuTemplate*.png "$app/Contents/Resources/"
# An ad-hoc signature of the whole bundle: macOS ties the notification permission to it. The hardened
# runtime keeps other programs from loading code into the app through its environment.
codesign --force --options runtime --sign - "$app"
echo "built xmmanager-blood/$app"
