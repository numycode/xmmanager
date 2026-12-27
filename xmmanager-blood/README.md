# XMManager in Blood

A port of XMManager to [Blood](https://github.com/anomalyco/blood). The Python app in the folder above is still the real one. This one installs beside it as `XMManager Blood.app`, with its own bundle id and log files.

**AI notice:** the whole Blood version (code, tests, icons, build script, CI job and this page) was written by AI (Claude), as a port of `main.py`.

**Status:** early. The `Blood port` CI job runs it on macOS 26 with shell scripts in place of xmrig: starting, stopping and Quit through the real menu, the missing-xmrig alert, and macOS asking to allow its notifications. A notification itself has not been seen on screen, and it has not run with a real miner. On Linux the process handling, xmrig search and logs match the Python version. Blood is pre-alpha, so expect breakage when it updates; `package.blood` pins 0.0.25.

## Build

Needs an Apple silicon Mac on macOS 15 or later, the Xcode command line tools, and Blood 0.0.25.

```sh
cd xmmanager-blood
blood pkg fetch  # downloads the two Blood packages it uses
blood test       # real processes, but never a real miner
sh bundle.sh     # makes build/XMManager Blood.app
```

A bare `blood check` or `blood lint` reports 7 errors inside Blood's own `objc` package, in helpers this app doesn't use. Name the files instead: `blood check main.blood app.blood`.

To try the app without mining:

```sh
printf '#!/bin/sh\nexec sleep 600\n' > /tmp/xmrig && chmod +x /tmp/xmrig
open --env XMRIG_PATH=/tmp/xmrig "build/XMManager Blood.app"
```

## Files

- `main.blood`: startup
- `app.blood`: the menu bar item and event loop, on AppKit
- `miner.blood`: starting, watching and stopping xmrig
- `find.blood`: where xmrig is looked for
- `log.blood`: the log file and its rotation
- `menu-test.sh`: drives the built app through its menu, as CI does
- `icon/`: the app and menu bar icons. The `.icns` and `.png` files are made from the SVGs
- `names.blood`: the app and log names that keep it apart from the Python app

## Different from the Python version

- **Missing xmrig** shows an alert that waits for OK, then quits. The Python app sends a notification and quits, but the current notification system could lose it, since the app is gone before macOS asks for permission.
- **The menu bar** shows an icon instead of the name.
- **Notifications** use the UserNotifications framework, not the deprecated `NSUserNotification` that rumps uses. macOS asks for permission the first time one is sent. If it is refused, the log still has the news.
- **Stopping** runs on a timer in the event loop, not a second thread. Clicks during a stop are ignored. If the menu is held open during a stop, the check mark and the switch to `SIGKILL` wait until it closes.
- **Logs** are `~/Library/Logs/XMManager-Blood.log` and `xmrig-Blood.log`.
- **Apple silicon only:** Blood can't be built on Intel Macs.

The same in both: xmrig keeps running if the app is force-quit, crashes or is ended by a logout, because only the Quit menu item stops it.
