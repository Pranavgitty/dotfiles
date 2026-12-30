#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
    cat <<'EOF'
Install this repo's Quickshell integration into an existing Hyprland Lua config.

Usage: ./scripts/install-hyprland-integration.sh [--dry-run]

The script links the integration module and adds one require() to
~/.config/hypr/hyprland.lua. The original entry point is backed up under
~/.local/state/dotfiles-backups/hyprland-integration/ before it is edited.
EOF
}

dry_run=0
case "${1:-}" in
    "") ;;
    --dry-run) dry_run=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac

repo_root=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
package_file="$repo_root/packages/hyprland-integration-arch.txt"
module_source="$repo_root/config/hyprland/dotfiles.lua"
module_target="$HOME/.config/hypr/hyprland/dotfiles.lua"
main_config="$HOME/.config/hypr/hyprland.lua"
require_line='require("hyprland.dotfiles")'

if [[ ! -f "$module_source" ]]; then
    printf 'Integration module not found: %s\n' "$module_source" >&2
    exit 1
fi
if [[ ! -f "$main_config" ]]; then
    printf 'Expected an existing Hyprland Lua entry point at %s\n' "$main_config" >&2
    printf 'This installer does not set up a different Hyprland config framework.\n' >&2
    exit 1
fi
if (( EUID == 0 )); then
    printf 'Run this as your normal user; it calls sudo for pacman.\n' >&2
    exit 1
fi
if ! command -v pacman >/dev/null 2>&1; then
    printf 'This installer currently supports Arch Linux and CachyOS (pacman required).\n' >&2
    exit 1
fi
if ! command -v sudo >/dev/null 2>&1; then
    printf 'sudo is required to install the Rofi package.\n' >&2
    exit 1
fi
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

link_path() {
    local source_path=$1
    local destination=$2
    local backup_root="$HOME/.local/state/dotfiles-backups/hyprland-integration/$(date +%Y%m%d-%H%M%S)"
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

run sudo pacman -S --needed "${packages[@]}"

link_path "$module_source" "$module_target"

if grep -Fq -- "$require_line" "$main_config"; then
    printf 'Already configured: %s\n' "$require_line"
else
    backup_root="$HOME/.local/state/dotfiles-backups/hyprland-integration/$(date +%Y%m%d-%H%M%S)"
    backup_path="$backup_root/.config/hypr/hyprland.lua"
    run mkdir -p "$(dirname -- "$backup_path")"
    run cp -p -- "$main_config" "$backup_path"
    if (( dry_run )); then
        printf '+ append %q to %q\n' "$require_line" "$main_config"
    else
        printf '\n-- Dotfiles Quickshell integration\n%s\n' "$require_line" >> "$main_config"
    fi
fi

if (( dry_run )); then
    printf '\nDry run complete; no changes were made.\n'
else
    printf '\nHyprland integration installed. Reload using your Lua config framework.\n'
fi
