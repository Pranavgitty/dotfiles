# CyberNotif

Quickshell notification popups and message history for Hyprland. CyberNotif owns
the `org.freedesktop.Notifications` D-Bus name while running, so start it before
CyberBar and other notification daemons.

## Install

From the repository root on Arch Linux or CachyOS:

```sh
./scripts/install-cybernotif.sh --dry-run
./scripts/install-cybernotif.sh
```

Existing config and command targets are moved under
`~/.local/state/dotfiles-backups/cybernotif/` before links are created.

Start and manage it with:

```sh
cybernotif start
cybernotif stop
cybernotif read
cybernotif dismiss
cybernotif hud
cybernotif test
```

In the current Hyprland Lua setup, start it before CyberBar:

```lua
hl.exec_cmd("~/.local/bin/cybernotif start")
hl.exec_cmd("~/.local/bin/cyberbar start")
```

The current shortcuts are Super+Alt+E to read, Super+Alt+X to dismiss, and
Super+Alt+M to open message history. A non-consuming left click closes the
popup while still reaching the app underneath. Their Hyprland bindings will be
handled by the separate Hyprland component.

## Sound and fonts

Sound is off in the public config because the backup does not include a
redistribution license for its local notification audio. To use your own sound, place it at
`~/.config/quickshell/cybernotif/assets/audio/notif.mp3` and set `"sound": true`
in `config.json`.

The local setup used Navine Demo and TT Supermolot Neue. Those font files are
not included in this repo. The public config uses the bundled open fonts
Rajdhani and Orbitron in those roles instead. Other fonts used by the module
are included with their license files under `assets/fonts/`.

## CyberBar integration

CyberBar's notification popup sends its history and control requests to this
module. Install CyberNotif before relying on the panel's notification popup.
