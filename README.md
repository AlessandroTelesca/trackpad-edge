# trackpad-edge

Touchpad **edge motion** for Linux/Wayland (GNOME, KDE, anything that uses libinput).

When your finger slides into the edge of the touchpad, the cursor keeps moving
slowly in the direction it was going, the way the old Synaptics driver
and many Windows/macOS drivers do it. libinput doesn't offer this, so
trackpad-edge runs as a small user daemon:

- It reads the touchpad's raw events (without grabbing it, so normal input is unaffected).
- When a **single finger** enters the edge band **while moving towards that edge**,
  it starts gliding the pointer in that direction through a virtual uinput mouse.
- Gliding stops when the finger leaves the edge band, lifts, a second finger lands,
  or a button is clicked.
- A touch that *starts* in the edge band never triggers, so clicking at the bottom of a
  clickpad or resting your thumb there is safe.

## Install

Requires `python3-evdev`.

```sh
git clone https://github.com/AlessandroTelesca/trackpad-edge
cd trackpad-edge
./install.sh
```

The installer copies the script to `~/.local/bin`, installs a systemd **user**
service, and adds a udev rule (`/etc/udev/rules.d/70-trackpad-edge.rules`) that gives
the logged-in user access to touchpad event nodes and `/dev/uinput`. It does not add
you to the `input` group, which would expose your keyboard too.

If the service can't open the device right after install, log out and back in once.

## Tuning

Edit `ExecStart` in `~/.config/systemd/user/trackpad-edge.service`
(then `systemctl --user daemon-reload && systemctl --user restart trackpad-edge`):

| option | default | meaning |
|---|---|---|
| `--edge MM` | 4 | width of the edge band in mm |
| `--speed N` | 350 | glide speed in pointer units/s |
| `--min-velocity MM_S` | 15 | finger speed needed when entering the edge |
| `--edges LIST` | `left,right,top,bottom` | which edges trigger gliding |
| `--device NAME` | autodetect | name substring or `/dev/input/eventN` |
| `-v` | | log glide start/stop |

Example: `ExecStart=%h/.local/bin/trackpad-edge --edge 5 --speed 250 --edges left,right,top`

The virtual pointer appears as a mouse, so the desktop's *mouse* speed and
acceleration settings also affect glide speed. With GNOME's touchpad option
"disable while external mouse is connected" turned on, the virtual
pointer would disable your touchpad. Leave that option off.

Try it in the foreground first: `systemctl --user stop trackpad-edge; trackpad-edge -v`

## Uninstall

```sh
systemctl --user disable --now trackpad-edge
rm ~/.local/bin/trackpad-edge ~/.config/systemd/user/trackpad-edge.service
sudo rm /etc/udev/rules.d/70-trackpad-edge.rules
```

## License

MIT — see [LICENSE](LICENSE).
