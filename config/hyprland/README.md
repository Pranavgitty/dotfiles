# Hyprland integration

This small Lua module connects the installed Quickshell components to the
existing Hyprland Lua configuration. It starts CyberNotif before CyberBar,
adds the Rofi, RipperCPU, and CyberNotif shortcuts, and applies blur to the
CyberBar layer.

## Requirements

- An existing Hyprland Lua configuration with the `hl` API used by this setup.
- The CyberNotif, CyberBar, and RipperCPU components installed from this repo.
- An Arch Linux or CachyOS system with `pacman` and `sudo`.

This module does not install or replace the rest of the Hyprland configuration.

## Install

From the repository root on a machine whose main Lua entry point is
`~/.config/hypr/hyprland.lua`:

```sh
./scripts/install-hyprland-integration.sh --dry-run
./scripts/install-hyprland-integration.sh
```

The installer installs Rofi, links this module as
`~/.config/hypr/hyprland/dotfiles.lua`, backs up the main Lua entry point, and
adds `require("hyprland.dotfiles")` if it is not already present. It does not
overwrite the rest of your Hyprland settings.

If you are merging this module into an existing config that already has these
bindings or start commands, remove the corresponding old lines from
`hyprland/keybinds.lua` and `hyprland/execs.lua` to avoid duplicate bindings
and startup calls. Remove the existing CyberBar layer rule from
`hyprland/rules.lua` if present.

Reload Hyprland using the reload method provided by your Lua configuration.

## Shortcuts

| Shortcut | Action |
|---|---|
| Super+Space | Rofi application launcher |
| Super+Shift+Escape | Toggle RipperCPU |
| Super+Alt+E | Read the current notification |
| Super+Alt+X | Dismiss the current notification |
| Left click | Close the CyberNotif popup or activate its HUD click action |
| Super+Alt+M | Toggle CyberNotif message history |
