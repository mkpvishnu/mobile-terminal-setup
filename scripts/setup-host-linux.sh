#!/bin/bash
# Linux Host Setup for Mobile Terminal Access
# Enables SSH, installs tmux/mosh, configures firewall
#
# Run with: sudo bash setup-host-linux.sh

set -e

echo "=== Mobile Terminal - Linux Host Setup ==="
echo ""

# Detect package manager
if command -v apt-get &>/dev/null; then
    PKG_MGR="apt-get"
    INSTALL_CMD="apt-get install -y"
elif command -v dnf &>/dev/null; then
    PKG_MGR="dnf"
    INSTALL_CMD="dnf install -y"
elif command -v yum &>/dev/null; then
    PKG_MGR="yum"
    INSTALL_CMD="yum install -y"
elif command -v pacman &>/dev/null; then
    PKG_MGR="pacman"
    INSTALL_CMD="pacman -S --noconfirm"
else
    echo "[!] Unsupported package manager. Install openssh-server, tmux, mosh manually."
    exit 1
fi

echo "Detected package manager: $PKG_MGR"

# --- Install packages ---
echo "[1/4] Installing openssh-server, tmux, mosh..."
$INSTALL_CMD openssh-server tmux mosh

# --- Enable and start SSH ---
echo "[2/4] Enabling SSH daemon..."
systemctl enable sshd 2>/dev/null || systemctl enable ssh 2>/dev/null
systemctl start sshd 2>/dev/null || systemctl start ssh 2>/dev/null

# --- Configure firewall ---
echo "[3/4] Configuring firewall..."
if command -v ufw &>/dev/null; then
    ufw allow 22/tcp
    ufw allow 60000:61000/udp
    echo "  UFW rules added (SSH + mosh)"
elif command -v firewall-cmd &>/dev/null; then
    firewall-cmd --permanent --add-service=ssh
    firewall-cmd --permanent --add-port=60000-61000/udp
    firewall-cmd --reload
    echo "  firewalld rules added (SSH + mosh)"
else
    echo "  [!] No firewall manager found. Ensure ports 22/tcp and 60000-61000/udp are open."
fi

# --- Setup authorized_keys ---
echo "[4/4] Setting up SSH authorized keys..."
REAL_USER="${SUDO_USER:-$USER}"
REAL_HOME=$(eval echo "~$REAL_USER")

mkdir -p "$REAL_HOME/.ssh"
chmod 700 "$REAL_HOME/.ssh"
touch "$REAL_HOME/.ssh/authorized_keys"
chmod 600 "$REAL_HOME/.ssh/authorized_keys"
chown -R "$REAL_USER:$REAL_USER" "$REAL_HOME/.ssh"

# --- Install configs ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"

if [[ -f "$REPO_DIR/configs/tmux.conf" ]]; then
    cp "$REPO_DIR/configs/tmux.conf" "$REAL_HOME/.tmux.conf"
    chown "$REAL_USER:$REAL_USER" "$REAL_HOME/.tmux.conf"
fi

cp "$SCRIPT_DIR/mobile-connect.sh" "$REAL_HOME/mobile-connect.sh" 2>/dev/null
chmod +x "$REAL_HOME/mobile-connect.sh" 2>/dev/null
chown "$REAL_USER:$REAL_USER" "$REAL_HOME/mobile-connect.sh" 2>/dev/null

echo ""
echo "=== Setup Complete ==="
echo ""
echo "Next steps:"
echo "  1. Add your Android device's public key to $REAL_HOME/.ssh/authorized_keys"
echo "  2. Find your IP: hostname -I | awk '{print \$1}'"
echo "  3. Connect from Android: mosh $REAL_USER@HOST_IP -- ~/mobile-connect.sh"
