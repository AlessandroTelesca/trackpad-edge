#!/bin/sh
# Install trackpad-edge for the current user. Asks for sudo once for the udev rule.
set -e
cd "$(dirname "$0")"

python3 -c 'import evdev' 2>/dev/null || {
    echo "python-evdev is missing: install python3-evdev (Fedora) / python3-evdev (Debian) / python-evdev (Arch)" >&2
    exit 1
}

install -Dm755 trackpad-edge "$HOME/.local/bin/trackpad-edge"
install -Dm644 trackpad-edge.service "$HOME/.config/systemd/user/trackpad-edge.service"

sudo install -Dm644 70-trackpad-edge.rules /etc/udev/rules.d/70-trackpad-edge.rules
sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=input --subsystem-match=misc

systemctl --user daemon-reload
systemctl --user enable --now trackpad-edge.service
echo "trackpad-edge installed and running. Logs: journalctl --user -u trackpad-edge -f"
