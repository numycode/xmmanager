#!/bin/sh
# Drives the built app through its menu bar item: on, off, on, Quit. $1 is a stand-in for xmrig that
# ends up running `sleep 600`. The terminal needs Accessibility permission.
set -eu
cd "$(dirname "$0")"
log="$HOME/Library/Logs/XMManager-Blood.log"

pick() {
    osascript - "$1" "$PWD" <<'AS'
on run argv
    tell application "System Events"
        set app_ to first process whose bundle identifier is "dev.numycode.xmmanager.blood"
        set icon to menu bar item 1 of last menu bar of app_
        if item 1 of (get size of icon) > 60 then error "the menu bar shows the name, not the icon"
        ignoring application responses
            click icon
        end ignoring
        delay 1
        set entry to menu item (item 1 of argv) of menu 1 of icon
        set mark to value of attribute "AXMenuItemMarkChar" of entry
        do shell script "cd " & quoted form of (item 2 of argv) & " && screencapture -x build/menu-$(date +%s).png || true"
        click entry
        return "mark before the click: " & mark
    end tell
end run
AS
}
running() { pgrep -f '^sleep 600$' > /dev/null; }
fail() { echo "FAILED: $1"; cat "$log"; exit 1; }

open --env XMRIG_PATH="$1" "build/XMManager Blood.app"
sleep 4
pick "Toggle XMRig"; sleep 1; running || fail "did not start"
pick "Toggle XMRig"; sleep 1; ! running || fail "did not stop"
pick "Toggle XMRig"; sleep 1; running || fail "did not start again"
pick "Quit"; sleep 2; ! running || fail "xmrig outlived Quit"
! pgrep xmmanager || fail "the app is still running"
cat "$log"
echo "menu test passed"
