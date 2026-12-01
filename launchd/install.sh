#!/bin/bash
# Installs the Kanata + Karabiner launch daemons so Kanata starts at boot.
# Usage: sudo bash launchd/install.sh
# Uninstall: sudo bash launchd/install.sh uninstall

set -u

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo bash $0" >&2
  exit 1
fi

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST=/Library/LaunchDaemons
LABELS=(com.jackle.karabiner-vhiddaemon com.jackle.karabiner-vhidmanager com.jackle.kanata)

if [ "${1:-}" = "uninstall" ]; then
  for l in "${LABELS[@]}"; do
    launchctl bootout "system/$l" 2>/dev/null
    rm -f "$DEST/$l.plist"
    echo "removed $l"
  done
  exit 0
fi

# Sanity checks on the paths the plists point at
KANATA=/opt/homebrew/bin/kanata
VHID_DAEMON="/Library/Application Support/org.pqrs/Karabiner-DriverKit-VirtualHIDDevice/Applications/Karabiner-VirtualHIDDevice-Daemon.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Daemon"
VHID_MANAGER=/Applications/.Karabiner-VirtualHIDDevice-Manager.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Manager
for f in "$KANATA" "$VHID_DAEMON" "$VHID_MANAGER"; do
  if [ ! -e "$f" ]; then
    echo "Missing: $f" >&2
    echo "Install the Karabiner VirtualHIDDevice driver first (or fix the path in the plist)." >&2
    exit 1
  fi
done

# Stop any Kanata started by hand or by sync.sh (two instances conflict)
pkill -x kanata_macos_arm64 2>/dev/null
pkill -x kanata 2>/dev/null

mkdir -p /Library/Logs/Kanata

for l in "${LABELS[@]}"; do
  launchctl bootout "system/$l" 2>/dev/null   # ignore "not loaded"
  cp "$SRC_DIR/$l.plist" "$DEST/$l.plist"
  chown root:wheel "$DEST/$l.plist"
  chmod 644 "$DEST/$l.plist"
  launchctl enable "system/$l"
  launchctl bootstrap system "$DEST/$l.plist" && echo "loaded $l"
done

echo
echo "Kanata log: /Library/Logs/Kanata/kanata.err.log"
