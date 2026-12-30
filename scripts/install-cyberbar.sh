#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
    cat <<'EOF'
Install the CyberBar Quickshell component on Arch Linux or CachyOS.

Usage: ./scripts/install-cyberbar.sh [--dry-run]

The installer uses pacman, enables NetworkManager, Bluetooth, and power-profiles-daemon,
then links CyberBar, its shared library, wrapper command, and fonts into your home.
Existing destinations are moved to ~/.local/state/dotfiles-backups/cyberbar/.
EOF
}

dry_run=0
case "${1:-}" in
    "") ;;
    --dry-run) dry_run=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac

if (( EUID == 0 )); then
    printf 'Run this as your normal user; it calls sudo for pacman and system services.\n' >&2
    exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
    printf 'This component installer currently supports Arch Linux and CachyOS (pacman required).\n' >&2
    exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
    printf 'sudo is required to install packages and enable system services.\n' >&2
    exit 1
fi

repo_root=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
package_file="$repo_root/packages/cyberbar-arch.txt"
if [[ ! -f "$package_file" ]]; then
    printf 'Package list not found: %s\n' "$package_file" >&2
    exit 1
fi

mapfile -t packages < <(sed -e '/^[[:space:]]*#/d' -e '/^[[:space:]]*$/d' "$package_file")

run() {
    printf '+'
    printf ' %q' "$@"
    printf '\n'
    if (( ! dry_run )); then
        "$@"
    fi
}

if (( dry_run )); then
    run sudo pacman -S --needed "${packages[@]}"
else
    sudo pacman -S --needed "${packages[@]}"
fi

for service in NetworkManager bluetooth power-profiles-daemon; do
    run sudo systemctl enable --now "$service"
done

link_path() {
    local source_path=$1
    local destination=$2
    local backup_root="$HOME/.local/state/dotfiles-backups/cyberbar/$(date +%Y%m%d-%H%M%S)"
    local relative_destination=${destination#"$HOME"/}

    if [[ -L "$destination" ]] && [[ "$(readlink -f -- "$destination" || true)" == "$source_path" ]]; then
        printf 'Already linked: %s\n' "$destination"
        return
    fi

    run mkdir -p "$(dirname -- "$destination")"
    if [[ -e "$destination" || -L "$destination" ]]; then
        run mkdir -p "$backup_root/$(dirname -- "$relative_destination")"
        run mv -- "$destination" "$backup_root/$relative_destination"
    fi
    run ln -s -- "$source_path" "$destination"
}

link_path "$repo_root/config/quickshell/cyberbar" "$HOME/.config/quickshell/cyberbar"
link_path "$repo_root/config/quickshell/cyber-common" "$HOME/.config/quickshell/cyber-common"
link_path "$repo_root/bin/cyberbar" "$HOME/.local/bin/cyberbar"
link_path "$repo_root/assets/fonts" "$HOME/.local/share/fonts/dotfiles-cyberbar"

if (( ! dry_run )); then
    fc-cache -f "$HOME/.local/share/fonts/dotfiles-cyberbar"
fi

if (( dry_run )); then
    cat <<'EOF'

Dry run complete; no changes were made.
EOF
else
    cat <<'EOF'

CyberBar files and dependencies are installed.
Start it in the current Hyprland session with: cyberbar start
To start it automatically, add `~/.local/bin/cyberbar start` to your Hyprland startup config.

Panel actions can use separately installed components: cybernotif, radioport,
and rippercpu. Install each component separately to enable its integration.
EOF
fi
