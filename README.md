# Desktop setup

Personal Arch Linux and CachyOS desktop configuration, organized as separate
installable components. The install scripts are intended to recreate the
configured look and desktop workflow on a fresh machine.

## Components

### Quickshell CyberBar

CyberBar is the Quickshell top panel for Hyprland. Its component includes the
panel, shared QML controls, wrapper command, required Arch packages, and the
fonts it uses.

```sh
git clone <your-repository-url>
cd dotfiles
./scripts/install-cybernotif.sh --dry-run
./scripts/install-cybernotif.sh
./scripts/install-rippercpu.sh --dry-run
./scripts/install-rippercpu.sh
./scripts/install-cyberbar.sh --dry-run
./scripts/install-cyberbar.sh
./scripts/install-hyprland-integration.sh --dry-run
./scripts/install-hyprland-integration.sh
```

CyberNotif should be installed and started before CyberBar. RipperCPU is used
by CyberBar's CPU, memory, and disk interactions. Each script backs up
conflicting config targets before linking. Read the
[`config/quickshell/cyberbar/README.md`](config/quickshell/cyberbar/README.md),
[`config/quickshell/cybernotif/README.md`](config/quickshell/cybernotif/README.md),
[`config/quickshell/rippercpu/README.md`](config/quickshell/rippercpu/README.md),
and [`config/hyprland/README.md`](config/hyprland/README.md) for component
behavior, integrations, and startup details.

### Planned next components

The existing setup also has these pieces, which will be added as separate
reviewable steps:

- Quickshell media HUD (`radioport`), keybind help
  (`keydeck`), and wallpaper switcher (`hywal`).
- Remaining Hyprland shortcuts and system-specific startup integration.
- The `cybertheme` apply/revert tooling and GTK, Qt, terminal, VS Code, and HyprFM
  styling.
- The custom Brave theme, Obsidian theme, and CyberArch cursor setup.

## Scope

The repo is being assembled one component at a time. CyberBar still has
integrations for the separate `radioport` media HUD. The notification center is
installed as a separate component and must start before CyberBar. The app
launcher is also separate: Super+Space currently starts Rofi.
