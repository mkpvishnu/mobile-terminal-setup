# Mobile Terminal Setup

Full terminal access to your macOS/Linux machine from an Android device using SSH, mosh, and tmux.

## Why mosh + tmux?

| Problem | Solution |
|---|---|
| WiFi drops mid-command | **mosh** auto-reconnects seamlessly |
| Switch WiFi to mobile data | **mosh** roams across networks |
| Phone locks / app backgrounded | **tmux** keeps session alive |
| Slow typing on mobile | **mosh** local echo — instant keystroke feedback |
| Need multiple terminals | **tmux** windows and panes |

## Quick Start

### 1. Host Setup (macOS)

```bash
git clone https://github.com/mkpvishnu/mobile-terminal-setup.git
cd mobile-terminal-setup
sudo bash scripts/setup-host-macos.sh
```

### 1. Host Setup (Linux)

```bash
git clone https://github.com/mkpvishnu/mobile-terminal-setup.git
cd mobile-terminal-setup
sudo bash scripts/setup-host-linux.sh
```

### 2. Android Setup (Termux)

Install [Termux from F-Droid](https://f-droid.org/en/packages/com.termux/) (NOT Play Store).

```bash
# Inside Termux
pkg install git -y
git clone https://github.com/mkpvishnu/mobile-terminal-setup.git
bash mobile-terminal-setup/scripts/setup-android-termux.sh
```

### 3. Add Phone's Key to Host

After running the Android setup, it prints your public key. Add it to your host:

```bash
# On the host machine
echo "PASTE_PHONE_PUBLIC_KEY_HERE" >> ~/.ssh/authorized_keys
```

### 4. Connect

```bash
# From Termux on Android
mosh USER@HOST_IP -- ~/mobile-connect.sh
```

## What's Included

```
configs/
  tmux.conf                 # Mobile-optimized tmux config (touch, Ctrl-a prefix)
scripts/
  setup-host-macos.sh       # macOS: enable SSH, install tmux/mosh, firewall
  setup-host-linux.sh       # Linux: enable SSH, install tmux/mosh, firewall
  setup-android-termux.sh   # Termux: install packages, generate SSH key
  mobile-connect.sh         # Auto-create/reattach tmux sessions
```

## tmux Cheat Sheet (Mobile)

| Action | Keys |
|---|---|
| New window | `Ctrl-a c` |
| Switch window | `Ctrl-a 1`, `Ctrl-a 2`, etc. |
| Split horizontal | `Ctrl-a -` |
| Split vertical | `Ctrl-a \|` |
| Switch pane | `Alt + Arrow keys` |
| Resize pane | `Ctrl-a H/J/K/L` |
| Scroll up | `Ctrl-a [` then swipe/arrows |
| Detach (safe exit) | `Ctrl-a d` |
| Reattach | `tmux attach` or `~/mobile-connect.sh` |
| Reload config | `Ctrl-a r` |
| Session picker | `Ctrl-a s` |

## Network Scenarios

| Scenario | Command |
|---|---|
| Same WiFi | `mosh user@192.168.x.x -- ~/mobile-connect.sh` |
| Corporate VPN | `mosh user@VPN_IP -- ~/mobile-connect.sh` |
| Tailscale | `mosh user@100.x.x.x -- ~/mobile-connect.sh` |
| Over internet | Port forward 22/tcp + 60000-61000/udp on router |

## Configuration

The `mobile-connect.sh` script supports environment variables:

```bash
export MOBILE_SESSION_NAME="work"        # tmux session name (default: mobile)
export MOBILE_WORKSPACE_DIR="~/projects" # starting directory (default: $HOME)
```

## License

MIT
