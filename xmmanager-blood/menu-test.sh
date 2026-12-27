#!/bin/sh
# Drives the built app through its menu bar item, with a stand-in for xmrig: on, off, both logs, Quit,
# then macOS quitting the app and the app being killed. The terminal needs Accessibility permission.
set -eu
cd "$(dirname "$0")"
app="build/XMManager Blood.app"
log="$HOME/Library/Logs/XMManager-Blood.log"
fake="$(mktemp -d)/xmrig"
# It keeps its own command line, as xmrig does, because leftovers are found by it.
printf '#!/bin/sh\necho "stand-in for xmrig"\nwhile :; do sleep 1; done\n' > "$fake"
chmod +x "$fake"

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
running() { pgrep -f 'log-file=.*/xmrig-Blood.log' > /dev/null; }
fail() { echo "FAILED: $1"; cat "$log"; exit 1; }
launch() { open --env XMRIG_PATH="$fake" "$app"; sleep 4; }
closed() { sleep 2; ! pgrep -x xmmanager || fail "the app is still running"; }

launch
pick "Toggle XMRig"; sleep 1; running || fail "did not start"
pick "Toggle XMRig"; sleep 1; ! running || fail "did not stop"
pick "Toggle XMRig"; sleep 1; running || fail "did not start again"
pick "Open XMRig Log"; pick "Open XMManager Log"; sleep 4
shown=$(osascript -e 'tell application "System Events" to get name of every window of process "Console"')
echo "Console shows: $shown"
case "$shown" in *xmrig-Blood.log*XMManager-Blood.log* | *XMManager-Blood.log*xmrig-Blood.log*) ;; *) fail "the logs did not open" ;; esac
killall Console
pick "Quit"; closed; ! running || fail "xmrig outlived Quit"

# What a logout does: macOS asks the app to quit.
launch
pick "Toggle XMRig"; sleep 1; running || fail "did not start"
osascript -e 'with timeout of 10 seconds' -e 'tell application id "dev.numycode.xmmanager.blood" to quit' -e 'end timeout'
closed; ! running || fail "xmrig outlived macOS quitting the app"

# Killed, the app can stop nothing, so the next launch does.
launch
pick "Toggle XMRig"; sleep 1; running || fail "did not start"
pkill -9 -x xmmanager; sleep 1; running || fail "expected xmrig to be left running"
launch
! running || fail "the leftover xmrig was not stopped"
pick "Quit"; closed

cat "$log"
echo "menu test passed"
