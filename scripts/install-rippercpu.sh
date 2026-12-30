#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
    cat <<'EOF'
Install the RipperCPU process manager HUD on Arch Linux or CachyOS.

Usage: ./scripts/install-rippercpu.sh [--dry-run]

The installer uses pacman, then links RipperCPU and its wrapper into your home.
Existing destinations are moved to ~/.local/state/dotfiles-backups/rippercpu/.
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
    printf 'Run this as your normal user; it calls sudo for pacman.\n' >&2
    exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
    printf 'This component installer currently supports Arch Linux and CachyOS (pacman required).\n' >&2
    exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
    printf 'sudo is required to install packages.\n' >&2
    exit 1
fi

repo_root=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
package_file="$repo_root/packages/rippercpu-arch.txt"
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

link_path() {
    local source_path=$1
    local destination=$2
    local backup_root="$HOME/.local/state/dotfiles-backups/rippercpu/$(date +%Y%m%d-%H%M%S)"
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

link_path "$repo_root/config/quickshell/rippercpu" "$HOME/.config/quickshell/rippercpu"
link_path "$repo_root/bin/rippercpu" "$HOME/.local/bin/rippercpu"

if (( dry_run )); then
    printf '\nDry run complete; no changes were made.\n'
else
    cat <<'EOF'

RipperCPU is installed. Open it with: rippercpu toggle
Its configured Hyprland shortcut is Super+Shift+Escape; add that binding
separately if you want the shortcut on a new machine.
EOF
fi
