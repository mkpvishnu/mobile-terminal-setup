#!/bin/bash
# Android Termux Setup for Mobile Terminal Access
# Run this inside Termux on your Android device
#
# Install Termux from F-Droid (NOT Play Store - Play Store version is outdated)
# https://f-droid.org/en/packages/com.termux/

set -e

echo "=== Mobile Terminal - Android Termux Setup ==="
echo ""

# --- Update packages ---
echo "[1/4] Updating packages..."
pkg update -y && pkg upgrade -y

# --- Install required packages ---
echo "[2/4] Installing SSH, mosh, and tmux..."
pkg install -y openssh mosh tmux

# --- Generate SSH key ---
echo "[3/4] Setting up SSH key..."
if [[ ! -f "$HOME/.ssh/id_ed25519" ]]; then
    ssh-keygen -t ed25519 -C "android-termux" -f "$HOME/.ssh/id_ed25519" -N ""
    echo "  New SSH key generated"
else
    echo "  SSH key already exists"
fi

# --- Show public key ---
echo "[4/4] Setup complete!"
echo ""
echo "=== Your public key (add this to the host's ~/.ssh/authorized_keys) ==="
echo ""
cat "$HOME/.ssh/id_ed25519.pub"
echo ""
echo "=== Connection commands ==="
echo ""
echo "  # Basic SSH:"
echo "  ssh USER@HOST_IP"
echo ""
echo "  # Mosh (recommended - handles network changes):"
echo "  mosh USER@HOST_IP"
echo ""
echo "  # Mosh + auto-session (best):"
echo "  mosh USER@HOST_IP -- ~/mobile-connect.sh"
echo ""
echo "Replace USER with your username and HOST_IP with your host machine's IP."
