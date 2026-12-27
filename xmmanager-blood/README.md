# XMManager in Blood

A port of XMManager to [Blood](https://github.com/anomalyco/blood). The Python app in the folder above is still the real one. This one installs beside it as `XMManager Blood.app`, with its own bundle id and log files.

**AI notice:** the whole Blood version (code, tests, icons, build script, CI job and this page) was written by AI (Claude), as a port of `main.py`.

**Status:** early. The `Blood port` CI job runs it on macOS 26 with shell scripts in place of xmrig: starting, stopping, both logs and Quit through the real menu, macOS quitting the app, the app being killed, the missing-xmrig alert, and macOS asking to allow its notifications. CI has not seen a notification on screen or run a real miner. On Linux the process handling, xmrig search and logs match the Python version. Blood is pre-alpha, so expect breakage when it updates; `package.blood` pins 0.0.25.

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
- **Open XMRig Log** and **Open XMManager Log** in the menu open the logs in Console, or whichever app opens `.log` files.
- **An xmrig that dies** is noticed within two seconds. The Python app notices on the next click.
- **Notifications** use the UserNotifications framework, not the deprecated `NSUserNotification` that rumps uses. macOS asks for permission the first time one is sent. If it is refused, the log still has the news.
- **Stopping** runs on a timer in the event loop, not a second thread. Clicks during a stop are ignored. If the menu is held open during a stop, the check mark and the switch to `SIGKILL` wait until it closes.
- **Logs** are `~/Library/Logs/XMManager-Blood.log` and `xmrig-Blood.log`.
- **Apple silicon only:** Blood can't be built on Intel Macs.

- **When the app ends without Quit:** if macOS quits it (a logout, say), it stops xmrig first. If it is killed or crashes, xmrig keeps running until the app is next opened, which stops it.
- **`"background": true`** in the xmrig config can't work here, because xmrig then leaves the app's control. It is stopped and the log says why.
- **`XMRIG_PATH`** has to be a full path.

## Security

- The app opens no network connections, needs no admin rights and runs as you. It starts only the xmrig it finds, plus macOS's own `open` and `pkill`.
- It runs whatever program is at the places `find.blood` lists. The last one is the folder the app is in, so keep the app in Applications, not Downloads.
- It is signed ad hoc, with the hardened runtime on, but not notarized, which needs a paid Apple developer account. macOS therefore can't tell you who built a copy: use only one from this repository's own CI, or build it yourself.
- The xmrig log starts over at each start, but one very long run can still grow it without limit.
