#!/usr/bin/env bash
# Minimal Neovim essential runtime dependencies installer
set -euo pipefail

SUDO=""
[ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1 && SUDO="sudo"

# Detect clipboard tool based on session type (Wayland vs X11)
CLIPBOARD_PKG="wl-clipboard"
if [ "${XDG_SESSION_TYPE:-}" = "x11" ] || ([ -n "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]); then
    CLIPBOARD_PKG="xclip"
fi

echo "==> Installing minimal essential runtime dependencies..."

if command -v pacman >/dev/null 2>&1; then
    $SUDO pacman -S --needed --noconfirm \
        neovim git ripgrep fd curl unzip tree-sitter-cli "$CLIPBOARD_PKG"

elif command -v apt-get >/dev/null 2>&1; then
    $SUDO apt-get update -y
    $SUDO apt-get install -y \
        neovim git ripgrep fd-find curl unzip "$CLIPBOARD_PKG"

elif command -v dnf >/dev/null 2>&1; then
    $SUDO dnf install -y \
        neovim git ripgrep fd-find curl unzip "$CLIPBOARD_PKG"

elif [ "$(uname -s)" = "Darwin" ] && command -v brew >/dev/null 2>&1; then
    brew install neovim git ripgrep fd curl unzip tree-sitter

else
    echo "Error: Unsupported package manager. Please install core dependencies manually:" >&2
    echo "neovim, git, ripgrep, fd, curl, unzip, wl-clipboard/xclip" >&2
    exit 1
fi

# Ensure 'fd' command is available if distro installed it as 'fdfind' (Debian/Ubuntu/Fedora)
if ! command -v fd >/dev/null 2>&1 && command -v fdfind >/dev/null 2>&1; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
fi

echo "==> Minimal dependencies installed successfully!"
