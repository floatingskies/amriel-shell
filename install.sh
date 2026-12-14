#!/usr/bin/env bash
# Install the Amriel dotfiles. Existing files are copied to a backup folder first.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

install_file() {
    local src="$1" dest="$2"
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        mkdir -p "$BACKUP/$(dirname "${dest#"$HOME"/}")"
        cp -a "$dest" "$BACKUP/${dest#"$HOME"/}"
        echo "backup  $dest"
    fi
    cp -a "$src" "$dest"
    echo "install $dest"
}

install_file "$ROOT/noctalia/config.toml"                 "$HOME/.config/noctalia/config.toml"
install_file "$ROOT/noctalia/palettes/Amriel.json"        "$HOME/.config/noctalia/palettes/Amriel.json"
install_file "$ROOT/niri/config.kdl"                      "$HOME/.config/niri/config.kdl"
install_file "$ROOT/settings/amriel-settings"             "$HOME/.local/bin/amriel-settings"
install_file "$ROOT/settings/amriel-menu"                 "$HOME/.local/bin/amriel-menu"
install_file "$ROOT/settings/amriel-blur"                 "$HOME/.local/bin/amriel-blur"
install_file "$ROOT/settings/amriel-keys"                 "$HOME/.local/bin/amriel-keys"
install_file "$ROOT/settings/amriel-settings.desktop"     "$HOME/.local/share/applications/amriel-settings.desktop"
chmod +x "$HOME/.local/bin/amriel-settings" "$HOME/.local/bin/amriel-menu" "$HOME/.local/bin/amriel-blur" "$HOME/.local/bin/amriel-keys"

echo
echo "Backup: $BACKUP"
echo "Check the config: noctalia config validate"
echo "Start Noctalia:   noctalia"
