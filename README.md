# NETRUNNER OS

A standalone Quickshell 0.3.1 shell for Hyprland's Lua configuration. Corporate
red and underground cyan share the same layout; work mode uses neutral colors
and silence. No game install or OVERWATCH runtime dependency is required.

The shell includes a 56 logical pixel workspace rail, 32 pixel status strip,
keyboard scanner, searchable quickhacks, workspace/window overview, telemetry
dashboard, device controls, notifications, preferences, startup display and PAM
session lock. A separate greetd screen and original Plymouth theme are optional.

**Status:** implementation and isolated checks pass. Live session acceptance,
authentication success/failure, physical monitor hotplug and scanner-to-application
recording remain unverified because this execution sandbox cannot access display,
D-Bus or compositor sockets. Do not treat the lock or greeter as production accepted
yet. The existing desktop and login configuration have not been changed.

## Try a separate session

From a spare TTY, with no desktop session on that TTY:

```bash
cd /path/to/netrunner-os
./session
```

This starts only the standalone tiling profile. It does not source the user's
active Hyprland config. Super+Return opens Kitty, Super+Q closes a window,
Super+Shift+F toggles floating, and Super+1–9 switches workspaces.

Do not start this shell on top of another notification daemon for acceptance.
A separate D-Bus/session is needed to test NETRUNNER notification ownership.

| Command | Shortcut / behavior |
| --- | --- |
| `shell/scripts/nrctl scanner` | Super+Space; arrows select, Enter launches, Esc closes |
| `shell/scripts/nrctl quickhacks` | Super+Shift+Space; explicit confirmation for session changes |
| `shell/scripts/nrctl overview` | Super+Tab; Enter activates, Alt+1–9 moves a selected window |
| `shell/scripts/nrctl dashboard` | Super+D; sampled summaries and visible-only process/GPU detail |
| `shell/scripts/nrctl control` | Super+X; audio, mic, brightness, Wi-Fi, Bluetooth, power profiles |
| `shell/scripts/nrctl notifications` | Super+A; bounded history and notification actions |
| `shell/scripts/nrctl settings` | Palette, work mode, motion, sounds, scaling, policy and idle |
| `shell/scripts/nrctl lock` | Super+L; compositor session lock and PAM login service |
| `shell/scripts/nrctl session` | Super+Alt+C; lock, logout, reboot and shutdown |
| `shell/scripts/nrctl work on` / `off` | Neutral, silent work presentation |
| `shell/scripts/nrctl start` / `stop` | Own config only; duplicate starts are suppressed |

Scanner entry commands come from parsed desktop argv. The launch adapter preserves
`Path`, wraps `Terminal=true` in Foot, Kitty, Alacritty or Xterm, and never evaluates
search text as a shell command. Launch submission closes the scanner immediately;
window detection is reported separately. Favorites and recents persist.

Telemetry reads `/proc`, `/sys`, `ip`, and discovered NVIDIA/DRM GPU data. It shows
unavailable and stale samples explicitly. Media uses MPRIS. Device operations use
PipeWire, BlueZ, NetworkManager, brightnessctl and powerprofilesctl as available.
Wi-Fi passwords go through stdin to a private temporary nmcli password file,
which is removed after the operation; they do not enter preferences or argv.
Bluetooth pairing that requires PIN confirmation needs a system Bluetooth agent.

## Reversible inactive installation

```bash
./install.sh dry-run
./install.sh install
./install.sh update
./uninstall.sh
```

Default destination: `~/.local/share/netrunner-alternative`, containing `config`,
`bin` and `data` directories. Invoke its `bin/nrctl` or `bin/netrunner-session` by
full path. It adds no autostart, changes no active profile, and needs no root.
`--prefix PATH` chooses another destination. The timestamped backups and hashed
ownership manifest protect existing files and later edits. Preferences stay in
`$XDG_CONFIG_HOME/netrunner/preferences.json` and are preserved on uninstall.

In this restricted workspace an inactive copy was installed under
`$HOME/Projects/.netrunner-alternative`. Its launcher is
`$HOME/Projects/.netrunner-alternative/bin/netrunner-session`.
The default home-directory destination was not written.

## Optional privileged staging

```bash
python3 boot/install-system.py session --dry-run
sudo python3 boot/install-system.py session
sudo python3 boot/install-system.py boot
sudo python3 boot/install-system.py greetd
sudo python3 boot/install-system.py uninstall
```

These stage a session registration, Plymouth theme and standalone
`/etc/greetd/netrunner.toml`, respectively. They do not select a boot theme,
rebuild an initramfs, replace `/etc/greetd/config.toml`, create a greeter account,
or restart services. Activation is an administrator step after acceptance.
The greetd template expects `cage`, `qs`, and an existing `greeter` account with
appropriate display permissions. The greeter supports discovered user/session
selection, actual greetd prompts (including echoed responses), failure and retry.

Privileged installers support `--sysroot PATH` for safe roundtrip testing and use
`/var/lib/netrunner/system-manifest.json` with timestamped backups and edit detection.
They were tested only against temporary sysroots, not the live system.

## Verification and evidence

```bash
python3 tests/validate.py
python3 tests/load.py
python3 tests/render.py --full
python3 tests/render_desktop.py
NETRUNNER_ROOT="$PWD" Hyprland --verify-config --config "$PWD/hypr/hyprland.lua"
```

See [verification results](docs/VERIFICATION.md), [rendered evidence](docs/evidence/)
and [source attribution](NOTICE.md). Rendered evidence uses labelled synthetic
inputs and disconnected devices. It demonstrates layout, not live hardware or
successful application activation.
