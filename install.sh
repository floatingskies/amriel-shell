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
install_file "$ROOT/settings/amriel-blur"                 "$HOME/.local/bin/amriel-blur"
install_file "$ROOT/settings/amriel-corners"              "$HOME/.local/bin/amriel-corners"

# The plugin is a normal local Noctalia plugin.
mkdir -p "$HOME/.local/share/noctalia/plugins/amriel"
for file in "$ROOT"/plugin/*; do
    install_file "$file" "$HOME/.local/share/noctalia/plugins/amriel/$(basename "$file")"
done
# Fresh timestamps, so Noctalia's file watcher reloads the plugin.
touch "$HOME/.local/share/noctalia/plugins/amriel/"*
chmod +x "$HOME/.local/bin/amriel-blur" "$HOME/.local/bin/amriel-corners"

# Enable the plugin if Noctalia is running.
if command -v noctalia >/dev/null 2>&1; then
    noctalia msg plugins enable amriel/amriel >/dev/null 2>&1 || true
fi

echo
echo "Backup: $BACKUP"
echo "Check the config: noctalia config validate"
echo "Enable the plugin: noctalia msg plugins enable amriel/amriel"
