#!/bin/bash
# macOS Host Setup for Mobile Terminal Access
# Enables SSH, installs tmux/mosh, configures firewall
#
# Run with: sudo bash setup-host-macos.sh
# Some commands require root, others run as current user

set -e

echo "=== Mobile Terminal - macOS Host Setup ==="
echo ""

# --- Check for Homebrew ---
if ! command -v brew &>/dev/null; then
    echo "[!] Homebrew not found. Install from https://brew.sh"
    exit 1
fi

# --- Install dependencies (no sudo needed) ---
echo "[1/5] Installing tmux and mosh..."
brew install tmux mosh 2>/dev/null || echo "Already installed"

# --- Enable Remote Login (SSH) ---
echo "[2/5] Enabling Remote Login (SSH)..."
if [[ $EUID -ne 0 ]]; then
    echo "  [!] Need sudo for this step. Run:"
    echo "      sudo systemsetup -setremotelogin on"
else
    systemsetup -setremotelogin on
fi

# --- Configure Firewall ---
echo "[3/5] Configuring firewall..."
SSHD_PATH="/usr/sbin/sshd"
MOSH_PATH="$(command -v mosh-server 2>/dev/null || echo '/opt/homebrew/bin/mosh-server')"

if [[ $EUID -ne 0 ]]; then
    echo "  [!] Need sudo for firewall. Run:"
    echo "      sudo /usr/libexec/ApplicationFirewall/socketfilterfw --add $SSHD_PATH"
    echo "      sudo /usr/libexec/ApplicationFirewall/socketfilterfw --unblockapp $SSHD_PATH"
    echo "      sudo /usr/libexec/ApplicationFirewall/socketfilterfw --add $MOSH_PATH"
    echo "      sudo /usr/libexec/ApplicationFirewall/socketfilterfw --unblockapp $MOSH_PATH"
else
    /usr/libexec/ApplicationFirewall/socketfilterfw --add "$SSHD_PATH"
    /usr/libexec/ApplicationFirewall/socketfilterfw --unblockapp "$SSHD_PATH"
    /usr/libexec/ApplicationFirewall/socketfilterfw --add "$MOSH_PATH"
    /usr/libexec/ApplicationFirewall/socketfilterfw --unblockapp "$MOSH_PATH"
fi

# --- Install tmux config ---
echo "[4/5] Installing tmux config..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"

if [[ -f "$REPO_DIR/configs/tmux.conf" ]]; then
    cp "$REPO_DIR/configs/tmux.conf" "$HOME/.tmux.conf"
    echo "  Installed tmux.conf to ~/.tmux.conf"
else
    echo "  [!] configs/tmux.conf not found, skipping"
fi

# --- Setup authorized_keys ---
echo "[5/5] Setting up SSH authorized keys..."
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
touch "$HOME/.ssh/authorized_keys"
chmod 600 "$HOME/.ssh/authorized_keys"
echo "  authorized_keys ready at ~/.ssh/authorized_keys"

# --- Install mobile-connect script ---
cp "$SCRIPT_DIR/mobile-connect.sh" "$HOME/mobile-connect.sh" 2>/dev/null
chmod +x "$HOME/mobile-connect.sh" 2>/dev/null

echo ""
echo "=== Setup Complete ==="
echo ""
echo "Next steps:"
echo "  1. Run 'sudo bash $0' if you haven't already (for SSH + firewall)"
echo "  2. Add your Android device's public key to ~/.ssh/authorized_keys"
echo "  3. Find your IP: ipconfig getifaddr en0"
echo "  4. Connect from Android: mosh \$(whoami)@\$(ipconfig getifaddr en0) -- ~/mobile-connect.sh"
