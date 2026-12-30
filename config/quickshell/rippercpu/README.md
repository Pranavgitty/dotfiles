# RipperCPU

RipperCPU is a Quickshell process manager HUD for Hyprland. It samples Linux
process and system data and includes task, system information, and journal log
views. Its visual design is a Quickshell recreation of the SYSTEM MONITOR modal
from [CyberArch-Shell](https://github.com/ARCANGEL0/CyberArch-Shell); this repo
contains only the RipperCPU component.

Install the dependencies and link this component with:

```sh
./scripts/install-rippercpu.sh --dry-run
./scripts/install-rippercpu.sh
```

Run it from a terminal with `rippercpu toggle`, or bind
`~/.local/bin/rippercpu toggle` to `SUPER + SHIFT + Escape` in your Hyprland
keybinds. The installer does not edit Hyprland configuration.

## Dependencies and data

The package list installs Quickshell, Python, and `pciutils` (`lspci`). The
backend reads `/proc` and `/sys`, and uses `hyprctl`, `pacman`, and
`journalctl` when available for system information and logs. NVIDIA utilization
uses `nvidia-smi` when the NVIDIA driver utilities are installed; otherwise
the HUD falls back to available DRM sysfs data.

The font files resolve to the shared fonts in the repository's `assets/fonts`
directory. The font licenses are included alongside those assets.

## Process termination

The FORCE KILL action sends `SIGKILL` to the selected process. The default UI
requires a second confirmation. PID 1, the backend, and the HUD's parent
process are protected, but other selected processes can still be terminated
immediately after confirmation. Review the process and PID before confirming.

## Removal

```sh
rm -f ~/.config/quickshell/rippercpu ~/.local/bin/rippercpu
```

Also remove the `SUPER + SHIFT + Escape` binding if you added it to your
Hyprland configuration.
