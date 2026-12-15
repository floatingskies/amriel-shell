#!/usr/bin/env bash
# Amriel shell installer and updater for Arch Linux and CachyOS.
#
# One line:
#   curl -fsSL https://raw.githubusercontent.com/floatingskies/amriel-shell/master/install.sh | bash
#
# From a checkout:
#   ./install.sh                  install shell files and missing packages
#   ./install.sh --with-browser   also install plasma-browser-integration
#   ./install.sh --no-packages    skip pacman
#   ./install.sh --dry-run        show the plan, change nothing
#   ./install.sh --version        print the version
set -euo pipefail

REPO_OWNER="floatingskies"
REPO_NAME="amriel-shell"
REPO_BRANCH="${AMRIEL_BRANCH:-master}"
REPO_URL="${AMRIEL_REPO:-https://github.com/${REPO_OWNER}/${REPO_NAME}.git}"
RAW_VERSION_URL="https://raw.githubusercontent.com/${REPO_OWNER}/${REPO_NAME}/${REPO_BRANCH}/VERSION"
INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/amriel-shell"

DRY_RUN=0
NO_PACKAGES=0
WITH_BROWSER=0
SHOW_VERSION=0
SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

say() { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }

usage() {
    cat <<'EOF'
Amriel shell installer

Usage: install.sh [options]

Options:
  -V, --version       Print the Amriel version and exit
  --with-browser      Also install plasma-browser-integration (browser MPRIS)
  --no-packages       Skip pacman package installs
  --dry-run           Print what would happen, change nothing
  -h, --help          Show this help

Files are copied to ~/.config/noctalia, ~/.config/niri, ~/.local/bin,
~/.local/share/amriel/wallpapers and ~/.local/share/noctalia/plugins/amriel.
Old files go to ~/.dotfiles-backup.
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        -h|--help) usage; exit 0 ;;
        -V|--version) SHOW_VERSION=1 ;;
        --with-browser) WITH_BROWSER=1 ;;
        --no-packages) NO_PACKAGES=1 ;;
        --dry-run) DRY_RUN=1 ;;
        --repo) REPO_URL="${2:-}"; shift ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
    esac
    shift
done

local_version() {
    local base=""
    if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/VERSION" ]; then
        base="$SCRIPT_DIR"
    elif [ -f "/usr/share/amriel-shell/VERSION" ]; then
        base="/usr/share/amriel-shell"
    elif [ -f "$INSTALL_DIR/VERSION" ]; then
        base="$INSTALL_DIR"
    fi
    if [ -n "$base" ]; then
        tr -d '[:space:]' < "$base/VERSION"
        return 0
    fi
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$RAW_VERSION_URL" 2>/dev/null | tr -d '[:space:]' || true
    fi
}

if [ "$SHOW_VERSION" = 1 ]; then
    version="$(local_version)"
    say "amriel-shell ${version:-unknown}"
    exit 0
fi

is_arch_like() {
    [ -r /etc/os-release ] || return 1
    local id="" like=""
    while IFS='=' read -r key value; do
        value="${value%\"}"
        value="${value#\"}"
        case "$key" in
            ID) id="$value" ;;
            ID_LIKE) like="$value" ;;
        esac
    done < /etc/os-release
    case " ${id} ${like} " in
        *arch*|*cachyos*) return 0 ;;
    esac
    return 1
}

resolve_root() {
    if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/plugin/plugin.toml" ]; then
        ROOT="$SCRIPT_DIR"
        return
    fi
    if [ -f "/usr/share/amriel-shell/plugin/plugin.toml" ]; then
        ROOT="/usr/share/amriel-shell"
        return
    fi

    ROOT="$INSTALL_DIR"
    say "Fetching ${REPO_NAME} into ${INSTALL_DIR} ..."
    if [ "$DRY_RUN" = 1 ]; then
        return
    fi

    if [ -d "$INSTALL_DIR/.git" ] && command -v git >/dev/null 2>&1; then
        # The copy in INSTALL_DIR belongs to the installer. Reset it to the
        # fetched commit, so a broken old copy can not block the update.
        if git -C "$INSTALL_DIR" fetch --depth 1 origin "$REPO_BRANCH" >/dev/null 2>&1; then
            if ! git -C "$INSTALL_DIR" checkout -B "$REPO_BRANCH" FETCH_HEAD >/dev/null 2>&1; then
                git -C "$INSTALL_DIR" reset --hard FETCH_HEAD >/dev/null 2>&1 || true
            fi
        else
            warn "git fetch failed. Using the copy already in ${INSTALL_DIR}."
        fi
    elif command -v git >/dev/null 2>&1; then
        rm -rf "$INSTALL_DIR"
        mkdir -p "$(dirname "$INSTALL_DIR")"
        if ! git clone --depth 1 --branch "$REPO_BRANCH" "$REPO_URL" "$INSTALL_DIR" >/dev/null 2>&1; then
            echo "error: could not clone ${REPO_URL}." >&2
            echo "Download the repo by hand, then run ./install.sh inside it." >&2
            exit 1
        fi
    elif command -v curl >/dev/null 2>&1; then
        tmp="$(mktemp -d)"
        if curl -fsSL "https://codeload.github.com/${REPO_OWNER}/${REPO_NAME}/tar.gz/refs/heads/${REPO_BRANCH}" | tar -xz -C "$tmp"; then
            rm -rf "$INSTALL_DIR"
            mkdir -p "$(dirname "$INSTALL_DIR")"
            mv "$tmp/${REPO_NAME}-${REPO_BRANCH}" "$INSTALL_DIR"
        else
            echo "error: could not download ${REPO_NAME}." >&2
            rm -rf "$tmp"
            exit 1
        fi
        rm -rf "$tmp"
    else
        echo "error: git or curl is needed to fetch ${REPO_NAME}." >&2
        exit 1
    fi

    if [ ! -f "$INSTALL_DIR/plugin/plugin.toml" ]; then
        echo "error: ${INSTALL_DIR} does not hold the Amriel files." >&2
        exit 1
    fi
}

ensure_packages() {
    if [ "$NO_PACKAGES" = 1 ]; then
        say "Skipping packages (--no-packages)."
        return
    fi
    if ! is_arch_like; then
        say "Not Arch or CachyOS. Skipping package install."
        return
    fi
    if ! command -v pacman >/dev/null 2>&1; then
        warn "pacman not found. Skipping package install."
        return
    fi

    local wanted=(noctalia niri python xdg-utils playerctl mpc mpv-mpris mpd-mpris pacman-contrib)
    if [ "$WITH_BROWSER" = 1 ]; then
        wanted+=(plasma-browser-integration)
    fi

    local missing=()
    local pkg
    for pkg in "${wanted[@]}"; do
        if ! pacman -Q "$pkg" >/dev/null 2>&1; then
            missing+=("$pkg")
        fi
    done

    if [ "${#missing[@]}" -eq 0 ]; then
        say "All packages are installed."
        return
    fi

    say "Installing packages: ${missing[*]}"
    if [ "$DRY_RUN" = 1 ]; then
        say "[dry-run] pacman -S --needed --noconfirm ${missing[*]}"
        return
    fi

    local runner=()
    if [ "$(id -u)" -ne 0 ]; then
        if command -v sudo >/dev/null 2>&1; then
            runner=(sudo)
        else
            warn "sudo not found. Install these packages yourself: ${missing[*]}"
            return
        fi
    fi

    if ! "${runner[@]}" pacman -S --needed --noconfirm "${missing[@]}"; then
        warn "Some packages did not install. The shell files still install."
    fi
}

install_file() {
    local src="$1" dest="$2"
    if [ "$DRY_RUN" = 1 ]; then
        say "[dry-run] install $dest"
        return
    fi
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        mkdir -p "$BACKUP/$(dirname "${dest#"$HOME"/}")"
        cp -a "$dest" "$BACKUP/${dest#"$HOME"/}"
        say "backup  $dest"
    fi
    cp -a "$src" "$dest"
    say "install $dest"
}

resolve_root
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION" 2>/dev/null || echo 'unknown')"
say "Amriel shell ${VERSION}"

ensure_packages

BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

install_file "$ROOT/noctalia/config.toml"                 "$HOME/.config/noctalia/config.toml"
for file in "$ROOT"/noctalia/palettes/*; do
    [ -f "$file" ] || continue
    install_file "$file" "$HOME/.config/noctalia/palettes/$(basename "$file")"
done
install_file "$ROOT/niri/config.kdl"                      "$HOME/.config/niri/config.kdl"
install_file "$ROOT/settings/amriel-blur"                 "$HOME/.local/bin/amriel-blur"
install_file "$ROOT/settings/amriel-corners"              "$HOME/.local/bin/amriel-corners"
install_file "$ROOT/settings/amriel-doctor"               "$HOME/.local/bin/amriel-doctor"
install_file "$ROOT/settings/amriel-aero"                 "$HOME/.local/bin/amriel-aero"

# Wallpapers that [wallpaper] in noctalia/config.toml points to.
WALL_DIR="$HOME/.local/share/amriel/wallpapers"
mkdir -p "$WALL_DIR"
for file in "$ROOT"/backgrounds/*; do
    [ -f "$file" ] || continue
    install_file "$file" "$WALL_DIR/$(basename "$file")"
done

# The plugin is a normal local Noctalia plugin.
PLUGIN_DEST="$HOME/.local/share/noctalia/plugins/amriel"
mkdir -p "$PLUGIN_DEST"
for file in "$ROOT"/plugin/*; do
    [ -f "$file" ] || continue
    install_file "$file" "$PLUGIN_DEST/$(basename "$file")"
done
if [ -d "$ROOT/plugin/translations" ]; then
    for file in "$ROOT"/plugin/translations/*; do
        [ -f "$file" ] || continue
        install_file "$file" "$PLUGIN_DEST/translations/$(basename "$file")"
    done
fi

if [ "$DRY_RUN" = 0 ]; then
    # Fresh timestamps, so Noctalia's file watcher reloads the plugin.
    find "$PLUGIN_DEST" -type f -exec touch {} +
    chmod +x "$HOME/.local/bin/amriel-blur" "$HOME/.local/bin/amriel-corners" "$HOME/.local/bin/amriel-doctor" "$HOME/.local/bin/amriel-aero"
fi

# Reload a running Noctalia instance.
if [ "$DRY_RUN" = 0 ] && command -v noctalia >/dev/null 2>&1; then
    if noctalia msg status >/dev/null 2>&1; then
        # A plain enable is a no-op when the plugin is already on, and it keeps
        # the old panel sizes. Disable first, so Noctalia reads the new manifest.
        noctalia msg plugins disable amriel/amriel >/dev/null 2>&1 || true
        sleep 0.5
        noctalia msg plugins enable amriel/amriel >/dev/null 2>&1 || true
        # Noctalia keeps UI-changed values in state settings.toml, which wins
        # over config.toml. Apply the overview backdrop there too.
        noctalia msg config-set backdrop.enabled true >/dev/null 2>&1 || true
        noctalia msg config-set backdrop.blur_intensity 0.65 >/dev/null 2>&1 || true
        noctalia msg config-set backdrop.tint_intensity 0.35 >/dev/null 2>&1 || true
        noctalia msg config-reload >/dev/null 2>&1 || true
        say "Noctalia reloaded with the overview backdrop on."
    else
        say "Noctalia is not running. Start it in your Niri session."
    fi
fi

say ""
if [ "$DRY_RUN" = 0 ]; then
    say "Backup: $BACKUP"
fi
say "Version: $VERSION"
say "Check the config: noctalia config validate"
say "Health check: amriel-doctor"
say "Reload Niri: niri msg action load-config-file (or log in again)"
say "Media: the widget reads MPRIS (Spotify, mpv, browsers) and MPD (MangoAMP)."
if [ "$WITH_BROWSER" = 0 ]; then
    say "For YouTube in Firefox or Chrome, add Plasma Integration, or rerun with --with-browser."
fi
