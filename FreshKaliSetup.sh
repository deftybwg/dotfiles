#!/usr/bin/env bash
set -euo pipefail

## Fresh Kali Setup

# Authenticate once up front. sudo may ask again if its timestamp expires
# during a long installation.
echo "[+] Authenticating with sudo..."
sudo -v

echo "[+] Updating Kali..."
sudo apt update
sudo apt full-upgrade -y

## Utilities

echo "[+] Installing utilities..."

sudo apt install -y \
    git curl wget jq unzip \
    zsh neovim tmux \
    cargo rustc golang-go \
    build-essential \
    python3-venv python3-pip \
    fonts-jetbrains-mono

## Docker

echo "[+] Installing Docker..."

sudo apt install -y docker.io docker-compose

sudo systemctl enable --now docker

# Add the current, non-root user to the docker group.
# This takes effect after logging out and back in.
sudo usermod -aG docker "$USER"

## Pentesting

echo "[+] Installing pentesting tools..."

sudo apt install -y \
    python3-impacket \
    bloodyad \
    nmap \
    netexec \
    evil-winrm \
    bloodhound.py \
    ffuf \
    feroxbuster \
    sqlmap \
    ligolo-ng \
    gdb \
    gdb-multiarch \
    strace \
    ltrace \
    binutils \
    seclists

## BloodHound Community Edition

echo "[+] Setting up BloodHound CE..."

BH_DIR="/opt/Bloodhound"
BH_COMPOSE_URL="https://ghst.ly/getbhce"

# Create the installation directory and make the current user its owner,
# so the compose file can be downloaded without running curl as root.
sudo install -d -o "$USER" -g "$(id -gn)" "$BH_DIR"

# Download to a temporary file first, so a failed download doesn't leave
# a partial docker-compose.yml behind.
curl -fL "$BH_COMPOSE_URL" -o "$BH_DIR/docker-compose.yml.tmp"
mv "$BH_DIR/docker-compose.yml.tmp" "$BH_DIR/docker-compose.yml"

# Pull the images and start BloodHound in the background.
# Use sudo because the new docker-group membership is not active until
# the next login.
sudo docker-compose -f "$BH_DIR/docker-compose.yml" pull
sudo docker-compose -f "$BH_DIR/docker-compose.yml" up -d

echo "[+] BloodHound CE has been started."
echo "[+] Web interface: http://127.0.0.1:8080"
echo "[+] To view startup output / the initial admin password:"
echo "    sudo docker-compose -f \"$BH_DIR/docker-compose.yml\" logs"

## AI Tools
# Install Claude Code using its official installation instructions.
# Review third-party installation scripts before executing them.
#
# fcc-claude:
# curl -fsSL <url> -o /tmp/fcc-install.sh
# less /tmp/fcc-install.sh
# sh /tmp/fcc-install.sh

## Dotfiles

echo "[+] Setting up dotfiles..."

if [ -d "$HOME/dotfiles/.git" ]; then
    git -C "$HOME/dotfiles" pull --ff-only
else
    git clone https://github.com/deftybwg/dotfiles.git "$HOME/dotfiles"
fi

cd "$HOME/dotfiles"

## Backup existing configurations

backup_config() {
    local target="$1"

    if [ -e "$target" ] && [ ! -L "$target" ]; then
        mv "$target" "${target}.bak"
    fi
}

backup_config "$HOME/.zshrc"
backup_config "$HOME/.tmux.conf"
backup_config "$HOME/.config/nvim/init.lua"
backup_config "$HOME/.config/nvim/lazy-lock.json"

## Create symlinks

mkdir -p "$HOME/.config/nvim"

ln -sfn "$HOME/dotfiles/.zshrc" \
    "$HOME/.zshrc"

ln -sfn "$HOME/dotfiles/.tmux.conf" \
    "$HOME/.tmux.conf"

ln -sfn "$HOME/dotfiles/init.lua" \
    "$HOME/.config/nvim/init.lua"

ln -sfn "$HOME/dotfiles/lazy-lock.json" \
    "$HOME/.config/nvim/lazy-lock.json"

bash
# ============================================================
# JETBRAINS MONO NERD FONT
# Required for Yazi file icons and terminal glyphs
# ============================================================

echo ""
echo "[+] Installing JetBrainsMono Nerd Font..."

FONT_DIR="$HOME/.local/share/fonts"
FONT_ARCHIVE="/tmp/JetBrainsMono.tar.xz"

# Create fonts directory
mkdir -p "$FONT_DIR"

# Download Nerd Font
if command -v wget >/dev/null 2>&1; then
    wget -q --show-progress \
        https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz \
        -O "$FONT_ARCHIVE"
else
    echo "[!] wget is not installed."
    exit 1
fi

# Extract font files
if [ -s "$FONT_ARCHIVE" ]; then
    tar -xf "$FONT_ARCHIVE" -C "$FONT_DIR"
    rm -f "$FONT_ARCHIVE"
else
    echo "[!] Font download failed."
    exit 1
fi

# Refresh font cache
fc-cache -f "$FONT_DIR"

# Verify installation
if fc-match "JetBrainsMono Nerd Font" | grep -qi "JetBrains"; then
    echo "[+] JetBrainsMono Nerd Font installed successfully!"
else
    echo "[!] Font installation could not be verified."
fi

echo "[+] Nerd Font installation complete."
echo "[!] Set your terminal font to JetBrainsMono Nerd Font."
echo ""

echo "[+] Setup mostly complete!"
echo "[!] Log out and back in for Docker group permissions."
echo "[!] BloodHound CE should be available at http://127.0.0.1:8080"
