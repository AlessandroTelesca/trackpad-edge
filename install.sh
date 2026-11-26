#!/bin/sh
# Install edge-motion for the current user. Asks for sudo once for the udev rule.
set -e
cd "$(dirname "$0")"

python3 -c 'import evdev' 2>/dev/null || {
    echo "python-evdev is missing: install python3-evdev (Fedora) / python3-evdev (Debian) / python-evdev (Arch)" >&2
    exit 1
}

install -Dm755 edge-motion "$HOME/.local/bin/edge-motion"
install -Dm644 edge-motion.service "$HOME/.config/systemd/user/edge-motion.service"

sudo install -Dm644 70-edge-motion.rules /etc/udev/rules.d/70-edge-motion.rules
sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=input --subsystem-match=misc

systemctl --user daemon-reload
systemctl --user enable --now edge-motion.service
echo "edge-motion installed and running. Logs: journalctl --user -u edge-motion -f"
