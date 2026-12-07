# Verification — 2026-10-06

Test environment: installed Quickshell 0.3.1, Hyprland with Lua support,
Python 3.14 and Qt 6; managed workspace-write sandbox.

## Passed

- Ten Python tests: atomic preference persistence and last-good recovery;
  invalid palette/type/range/list rejection; structured launch argv and working
  directory; terminal wrapping and missing terminal rejection; actual fixture
  process launch with literal arguments; session confirmation guards; unavailable
  action/failure handling; CPU/memory/swap parsing; user installer backup/update/
  uninstall and edit preservation; optional system staging/uninstall roundtrip.
- Offscreen QML production presentations loaded through a layer-window adapter.
  Runtime harness checks search name/keyword/category ranking, favorites/recents,
  monitor routing fallback, palette persistence, invalid palette rejection,
  interactive panel entrance, close lifecycle and immediate disabled motion.
  All scanner, quickhacks, overview, dashboard, control, notifications, settings
  and session surfaces were opened. No mutation commands were allowed.
- Production lock component loads offscreen without activating a lock or PAM.
  Standalone greetd component loads with an unavailable socket; authentication
  was not exercised.
- Shell syntax checks, Python compilation and Lua parsing.
- Hyprland `--verify-config` reports **config ok** for the standalone profile.
- Original SVG/font assets load from their config-local paths. No runtime path
  points into OVERWATCH. Source file hashes were retained for attribution.
- Inactive installation roundtrip completed in temporary prefixes and sysroots.
  Workspace alternative installation was completed after checks.

## Rendered visual checks

Production panel grabs use an offscreen window adapter, isolated paths, no
external executables or authentication, and labelled synthetic inputs.
The matrix covers scanner, quickhacks, dashboard, controls, settings and overview:
red, cyan and work mode at 1280×800 laptop, 1920×1080, 3440×1440 ultrawide,
and 1536×960 logical dimensions with text scale 1.25. The last case is a
layout/text-scale simulation, not a real fractional-output-scale acceptance test.

Scanner selection, readable headings, keyboard hints, warning states, unavailable
hardware, dashboard spacing and neutral work mode were inspected. Long headings
elide; long content scrolls. Desktop composites are made from production window
grabs and labelled as previews. No screenshot represents live device telemetry.

## Blocked / not performed

The sandbox denies Unix sockets: `hyprctl monitors` cannot reach the compositor;
a private D-Bus daemon cannot bind its socket; Quickshell IPC and PipeWire are
unavailable. Validation falls back to disconnected session/system buses and
reports this limitation explicitly. Nested Hyprland with private XDG paths
fails to create its Aquamarine backend; no isolated live acceptance session was
available.

Therefore these remain unperformed: actual GUI launch and focus return; desktop
field-code variants through real installed applications; actual workspace/window
operations; notification delivery/actions/ownership; MPRIS playback; Wi-Fi,
Bluetooth, audio, brightness and power-profile changes; physical output hotplug
and fractional scaling; greetd/PAM success/failure, retries and all-output session
lock coverage; Plymouth boot activation; scanner-to-application video capture.
Offscreen checks cannot establish those behaviors. No full verification claim
is made, and no privileged configuration was activated.

## Live acceptance procedure

Use a spare TTY/session and its own D-Bus, not the active OVERWATCH desktop.
Start `./session` and run all `nrctl` surfaces. Check scanner keyboard/pointer
selection, empty-query ordering, terminal and Path desktop entries, fast repeated
opening/closing, missing executables, launch submission versus window detection,
and desktop focus after activation. Record a real scanner-to-app take.

Create several windows/workspaces; focus and move cards, then close a window
while overview is open. Send ordinary and critical notifications, exercise
DND/critical bypass and history bounds, and activate notification buttons.
Start/stop MPRIS media. Change available devices, then remove or disable one
while its control is open and confirm failure feedback.

Connect/disconnect a second display while panels and notices are open. Repeat
on fractional scaling and verify each panel follows the invoking output and
falls back when that output disappears. Verify no duplicate notices.

Test lock separately with a recovery TTY available: inspect all outputs, enter
an incorrect credential, retry successfully, and confirm only PAM success
releases the lock. Test multi-prompt authentication and added/removed outputs.
Use an isolated greetd installation for correct/incorrect credentials, echoed
and secret prompts, user/session switching, failures and retry. Only then stage
and activate any privileged boot/login changes.
