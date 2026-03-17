# mobile-terminal-setup

Access your macOS or Linux workstation's terminal from an Android phone — with persistent sessions that survive network drops, app switches, and lock screens.

Built on three battle-tested tools:

- **SSH** — encrypted remote shell access
- **[mosh](https://mosh.org)** — mobile shell that handles roaming, intermittent connectivity, and high latency
- **[tmux](https://github.com/tmux/tmux)** — terminal multiplexer that keeps sessions alive server-side

```
┌──────────────┐         ┌──────────────────────────────────┐
│   Android    │  mosh   │         Host Machine             │
│   (Termux)   │ ──────> │                                  │
│              │  UDP    │  SSH ─> tmux ─> shell session(s) │
│  mobile kbd  │         │    ├── workspace (window 1)      │
│  touch input │         │    ├── git       (window 2)      │
│              │         │    └── services  (window 3)      │
└──────────────┘         └──────────────────────────────────┘
```

## Prerequisites

**Host machine (macOS or Linux):**
- macOS 12+ with [Homebrew](https://brew.sh), or Linux with apt/dnf/yum/pacman
- Admin (sudo) access to enable SSH and configure the firewall

**Android device:**
- [Termux](https://f-droid.org/en/packages/com.termux/) installed from **F-Droid** (the Play Store version is abandoned and will not work)

**Network:**
- Both devices on the same WiFi, or reachable via VPN/Tailscale/port forwarding

## Setup

### Step 1 — Host machine

Clone the repo on your workstation:

```bash
git clone https://github.com/mkpvishnu/mobile-terminal-setup.git
cd mobile-terminal-setup
```

Run the setup script for your OS:

**macOS:**
```bash
sudo bash scripts/setup-host-macos.sh
```

**Linux:**
```bash
sudo bash scripts/setup-host-linux.sh
```

The script will:
1. Install `tmux` and `mosh` (via Homebrew on macOS, system package manager on Linux)
2. Enable the SSH daemon (Remote Login)
3. Add firewall rules for SSH (port 22/tcp) and mosh (ports 60000-61000/udp)
4. Install the mobile-optimized `tmux.conf` to `~/.tmux.conf`
5. Create `~/.ssh/authorized_keys` with correct permissions
6. Copy `mobile-connect.sh` to your home directory

> **Note:** On macOS, if you run without `sudo`, the script installs what it can and prints the exact sudo commands you need for SSH and firewall setup.

Take note of your host's IP address:
```bash
# macOS
ipconfig getifaddr en0

# Linux
hostname -I | awk '{print $1}'
```

### Step 2 — Android (Termux)

Open Termux and run:

```bash
pkg install git -y
git clone https://github.com/mkpvishnu/mobile-terminal-setup.git
bash mobile-terminal-setup/scripts/setup-android-termux.sh
```

The script installs `openssh`, `mosh`, and `tmux`, then generates an SSH key pair. At the end it prints your **public key** — you need this for the next step.

### Step 3 — Authorize the phone

Copy the public key that the Android setup script printed and add it on your **host machine**:

```bash
echo "ssh-ed25519 AAAA...your-key-here... android-termux" >> ~/.ssh/authorized_keys
```

> **Tip:** The fastest way to transfer the key is to display it in Termux (`cat ~/.ssh/id_ed25519.pub`), copy it, and paste it into a message/note you can access on your workstation.

### Step 4 — Connect

From Termux on your Android device:

```bash
# Replace with your actual username and host IP
mosh youruser@192.168.1.100 -- ~/mobile-connect.sh
```

You'll land in a tmux session with three windows pre-configured. If the connection drops and you reconnect, mosh reattaches automatically. If mosh itself is restarted, `mobile-connect.sh` reattaches to the existing tmux session — no work is lost.

## How it works

### Connection layers

| Layer | What it does | Handles |
|---|---|---|
| **SSH** | Authenticates and establishes the initial encrypted channel | Security, key-based auth |
| **mosh** | Wraps SSH with a UDP-based protocol using local prediction | Network roaming, WiFi drops, high latency |
| **tmux** | Keeps shell sessions alive on the server | Phone locking, app backgrounding, disconnects |

mosh establishes the connection over SSH, then switches to its own UDP protocol. This means:
- Keystrokes appear instantly (local echo prediction)
- Switching from WiFi to mobile data doesn't kill the session
- The phone can sleep for hours — mosh reconnects when you return

tmux runs server-side, so even if mosh is fully disconnected:
- All your shells, running commands, and output history persist
- Reconnect and reattach with `tmux attach` or run `mobile-connect.sh` again

### mobile-connect.sh

The connection script auto-manages tmux sessions:
- **First connection:** Creates a new session called `mobile` with three windows (workspace, git, services)
- **Reconnection:** Detects the existing session and reattaches to it

Customize via environment variables:
```bash
export MOBILE_SESSION_NAME="work"          # Session name (default: mobile)
export MOBILE_WORKSPACE_DIR="~/projects"   # Starting directory (default: $HOME)
```

### tmux.conf

The included config is optimized for mobile use:
- **Prefix is `Ctrl-a`** instead of `Ctrl-b` (easier to reach on phone keyboards)
- **Mouse/touch enabled** — tap to select panes, scroll to view history
- **Windows start at 1** — matches phone keyboard layout (no `0` key on Termux default row)
- **50,000 lines scrollback** — never lose output
- **Aggressive resize** — adapts to your phone's screen dimensions
- **Zero escape delay** — no lag on `Escape` key

## tmux quick reference

These are the most useful bindings for mobile. All start with the prefix `Ctrl-a`:

| Action | Keys |
|---|---|
| **Windows** | |
| New window | `Ctrl-a c` |
| Next window | `Ctrl-a n` |
| Previous window | `Ctrl-a p` |
| Switch to window N | `Ctrl-a 1` / `Ctrl-a 2` / `Ctrl-a 3` |
| **Panes** | |
| Split vertically | `Ctrl-a \|` |
| Split horizontally | `Ctrl-a -` |
| Switch pane | `Alt + Arrow keys` (no prefix needed) |
| Resize pane | `Ctrl-a H/J/K/L` |
| **Sessions** | |
| Detach (safe disconnect) | `Ctrl-a d` |
| Session picker | `Ctrl-a s` |
| New session | `Ctrl-a S` |
| **Other** | |
| Scroll mode | `Ctrl-a [` then arrows/swipe, `q` to exit |
| Reload config | `Ctrl-a r` |
| Reattach from shell | `tmux attach` or `~/mobile-connect.sh` |

## Network scenarios

### Same WiFi (simplest)

Both devices on the same local network. Use the host's local IP:

```bash
mosh youruser@192.168.1.100 -- ~/mobile-connect.sh
```

Find the host IP with `ipconfig getifaddr en0` (macOS) or `hostname -I` (Linux).

### Corporate VPN

If both devices connect to the same VPN, use the host's VPN-assigned IP:

```bash
# Check VPN IP on host
ifconfig utun0   # or utun1, utun2 — look for inet address

# Connect from phone
mosh youruser@10.0.0.50 -- ~/mobile-connect.sh
```

### Tailscale (recommended for remote access)

[Tailscale](https://tailscale.com) creates a private mesh network between your devices. Install it on both the host and Android:

```bash
# Host: install and authenticate
brew install tailscale   # or use the app
sudo tailscale up

# Check your Tailscale IP
tailscale ip -4

# From Android (after installing Tailscale app)
mosh youruser@100.x.y.z -- ~/mobile-connect.sh
```

Tailscale works across any network — home WiFi, coffee shop, mobile data — with no port forwarding needed.

### Over the internet (port forwarding)

Forward these ports on your router to your host machine's local IP:
- **22/tcp** — SSH (used by mosh for initial connection)
- **60000-61000/udp** — mosh data channel

Then connect using your public IP or dynamic DNS hostname:

```bash
mosh youruser@your.public.ip -- ~/mobile-connect.sh
```

> **Security warning:** Exposing SSH to the internet requires hardened configuration. At minimum: disable password auth, use key-only auth, and consider `fail2ban`.

## Troubleshooting

### "Connection refused" on SSH

SSH daemon isn't running on the host:

```bash
# macOS — enable Remote Login
sudo systemsetup -setremotelogin on

# Linux — start and enable sshd
sudo systemctl enable --now sshd
```

### "Permission denied (publickey)"

Your phone's public key isn't in the host's `authorized_keys`, or file permissions are wrong:

```bash
# On host — check permissions
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys

# Verify the key is in the file
cat ~/.ssh/authorized_keys
```

### mosh connects but immediately disconnects

The firewall is blocking mosh's UDP ports:

```bash
# macOS
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --add "$(which mosh-server)"
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --unblockapp "$(which mosh-server)"

# Linux (ufw)
sudo ufw allow 60000:61000/udp

# Linux (firewalld)
sudo firewall-cmd --permanent --add-port=60000-61000/udp && sudo firewall-cmd --reload
```

### "mosh: command not found" in Termux

```bash
pkg install mosh
```

### tmux session exists but can't attach ("sessions should be nested")

You're already inside a tmux session. Detach first with `Ctrl-a d`, then reattach:

```bash
tmux attach -t mobile
```

### Locale warnings on connection

Add to your Termux `~/.bashrc` or `~/.zshrc`:

```bash
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
```

## Repo structure

```
mobile-terminal-setup/
├── configs/
│   └── tmux.conf                # Mobile-optimized tmux configuration
├── scripts/
│   ├── setup-host-macos.sh      # macOS host setup (SSH, tmux, mosh, firewall)
│   ├── setup-host-linux.sh      # Linux host setup (SSH, tmux, mosh, firewall)
│   ├── setup-android-termux.sh  # Termux setup (packages, SSH key generation)
│   └── mobile-connect.sh        # Session manager (auto-create/reattach tmux)
├── LICENSE
└── README.md
```

## License

MIT
