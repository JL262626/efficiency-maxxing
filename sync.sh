#!/bin/bash
# macOS equivalent of sync.vbs
# Usage: ./sync.sh   (or: bash sync.sh)
#
# Prereqs (one-time):
#   1. Kanata binary: `brew install kanata` or download the macOS release and put
#      it in this folder as ./kanata (or anywhere on PATH).
#   2. Karabiner-DriverKit-VirtualHIDDevice installed and activated
#      (https://github.com/pqrs-org/Karabiner-DriverKit-VirtualHIDDevice).
#   3. Grant Input Monitoring + Accessibility to your terminal / kanata
#      in System Settings > Privacy & Security.

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$REPO_DIR/kanata.kbd"
LOG="$REPO_DIR/kanata.log"

# 1. Pull latest changes from git
git -C "$REPO_DIR" pull >/dev/null 2>&1

# 2. Kill any old Kanata instance (kanata needs root on macOS)
sudo pkill -x kanata >/dev/null 2>&1
sudo pkill -x kanata_macos >/dev/null 2>&1

# 3. Wait 1 second for keyboard hooks to clear
sleep 1

# 4. Launch Kanata as an independent background daemon
if [ -x "$REPO_DIR/kanata" ]; then
  KANATA="$REPO_DIR/kanata"
elif command -v kanata >/dev/null 2>&1; then
  KANATA="$(command -v kanata)"
else
  echo "kanata not found. Install with 'brew install kanata' or place the binary at $REPO_DIR/kanata" >&2
  exit 1
fi

cd "$REPO_DIR" || exit 1
sudo nohup "$KANATA" --cfg "$CONFIG" >"$LOG" 2>&1 &
disown

# 5. AutoHotkey has no macOS version, so autofill.ahk is not launched here.
#    Use Espanso (brew install --cask espanso) or macOS Text Replacements
#    for the ;1 ;2 ;3 ;c ;a ;s snippets.
