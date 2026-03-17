#!/bin/bash
# Mobile Terminal Connection Helper
# Auto-creates or reattaches to a persistent tmux session
#
# Usage:
#   From mobile SSH/mosh: ~/mobile-connect.sh
#   Or:  mosh user@host -- ~/mobile-connect.sh

SESSION_NAME="${MOBILE_SESSION_NAME:-mobile}"
WORKSPACE_DIR="${MOBILE_WORKSPACE_DIR:-$HOME}"

# Check if session exists
if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
    echo "Reattaching to existing session: $SESSION_NAME"
    tmux attach-session -t "$SESSION_NAME"
else
    echo "Creating new session: $SESSION_NAME"
    tmux new-session -s "$SESSION_NAME" -d

    # Window 1: Main workspace
    tmux rename-window -t "$SESSION_NAME:1" "workspace"
    tmux send-keys -t "$SESSION_NAME:1" "cd $WORKSPACE_DIR && clear" C-m

    # Window 2: Git/monitoring
    tmux new-window -t "$SESSION_NAME" -n "git"
    tmux send-keys -t "$SESSION_NAME:2" "cd $WORKSPACE_DIR && git status 2>/dev/null; clear" C-m

    # Window 3: Services/Docker
    tmux new-window -t "$SESSION_NAME" -n "services"
    tmux send-keys -t "$SESSION_NAME:3" "docker ps 2>/dev/null || echo 'Docker not running'" C-m

    # Select first window
    tmux select-window -t "$SESSION_NAME:1"

    # Attach
    tmux attach-session -t "$SESSION_NAME"
fi
