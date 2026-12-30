# CyberBar

Cyberpunk 2077 inspired top panel for Quickshell and Hyprland. It uses the shared
components in `../cyber-common/` and the Quantico, Rajdhani, and Tektur fonts in
`../../../assets/fonts/`.

## Install

From the repository root on Arch Linux or CachyOS:

```sh
./scripts/install-cyberbar.sh --dry-run
./scripts/install-cyberbar.sh
```

The installer installs the packages listed in `packages/cyberbar-arch.txt`,
enables NetworkManager, Bluetooth, and power-profiles-daemon, then links the
panel, shared components, wrapper, and fonts into your home directory. If a
target already exists, it moves that target under
`~/.local/state/dotfiles-backups/cyberbar/` before linking.

Start or manage the panel with:

```sh
cyberbar start
cyberbar stop
cyberbar reload
cyberbar popup wifi
```

The current Hyprland Lua setup starts it from the `hyprland.start` callback:

```lua
hl.exec_cmd("~/.local/bin/cyberbar start")
```

The panel also uses this Hyprland layer rule for background blur:

```lua
hl.layer_rule({ match = { namespace = "^cyberbar$" }, blur = true, ignore_alpha = 0.2 })
```

These two lines belong to the Hyprland component. They are documented here so
the CyberBar integration is visible; this installer does not edit your Hyprland
configuration.

## Panel features

- Power actions, clock, battery, CPU, memory, disk, and workspaces.
- Active window title, MPRIS media controls, and weather from Open-Meteo.
- Night light, idle inhibitor, brightness, PipeWire volume, Bluetooth, and Wi-Fi.
- Popups for calendar, power, battery, brightness, volume, network, Bluetooth,
  and notifications.

Weather uses IP-based location lookup by default. The popup can use fixed
latitude and longitude values in `cyber-common/config.json` if preferred.

## Integrations installed separately

Some buttons launch other personal components: `rippercpu` for the system
meters, `radioport` for the media panel, and `cybernotif` for notification
history and controls. CyberBar itself installs without those modules; the
related actions need those components to be installed.

The app launcher is a separate Hyprland keybinding in this setup. It currently
launches Rofi with Super+Space and is not part of CyberBar.
