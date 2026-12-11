#!/usr/bin/env bash
set -euo pipefail

## Fresh Kali Setup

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
    gdb \
    gdb-multiarch \
    strace \
    ltrace \
    binutils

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

echo "[+] Setup complete!"
echo "[!] Log out and back in for Docker group permissions."
