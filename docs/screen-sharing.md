# Screen sharing

Screen sharing uses `xdg-desktop-portal-wlr`, which Mango's NixOS module installs
and routes the `ScreenCast` and `Screenshot` interfaces to. The portal needs a
picker; this configuration uses Noctalia's dmenu mode.

## How it is wired

- `programs.mango` (upstream 0.19.3 module) enables `xdg.portal`,
  `xdg-desktop-portal-wlr`, `xdg-desktop-portal-gtk`, `xdg-desktop-portal` and
  `xdg.portal.config.mango`.
- `xdg.portal.wlr.settings.screencast` in
  `modules/features/desktop/mango.nix` sets
  `chooser_type = "dmenu"` and
  `chooser_cmd = "${pkgs.noctalia}/bin/noctalia dmenu -p 'Share screen'"`.
- Noctalia runs as a systemd user service started at
  `mango-session.target`; `noctalia dmenu` is an IPC client and fails if the
  shell is not running.
- Mango imports `WAYLAND_DISPLAY` and `XDG_CURRENT_DESKTOP` into systemd and
  dbus before starting `mango-session.target`, so the portal and the picker see
  the correct session.
- Both `xdg-desktop-portal` and `xdg-desktop-portal-wlr` are ordered after
  `mango-session.target`. Starting the portal before Mango exports
  `WAYLAND_DISPLAY` makes the wlr unit fail its `ConditionEnvironment`; the
  portal then never retries the backend and exposes no ScreenCast interface.
- Firefox has `media.webrtc.capture.allow-pipewire = true` in
  `modules/features/base.nix`. Chromium-based browsers and Electron apps use
  the same portal; newer versions enable PipeWire capture by default.

## Testing

1. Log in to Mango and confirm the session target and portal:

   ```sh
   echo "$XDG_CURRENT_DESKTOP"                                  # mango
   systemctl --user status mango-session.target graphical-session.target
   systemctl --user status noctalia xdg-desktop-portal xdg-desktop-portal-wlr
   ```

2. Open the WebRTC test page in Firefox:

   <https://mozilla.github.io/webrtc-landing/gum_test.html>

3. Start a share. Noctalia should list every monitor and window. Select one;
   the preview should appear in the browser.

4. Repeat in Google Meet or Jitsi.

## Fallbacks

- **No picker appears:** check `systemctl --user status noctalia`; if it is not
  running, start it with `systemctl --user start noctalia`. `journalctl --user
  -u xdg-desktop-portal-wlr` shows chooser errors.
- **Tencent Meeting / VooV** (and other apps that do not wait for the picker)
  need a fixed source: in `modules/features/desktop/mango.nix`, replace the
  dmenu chooser with `output_name` (the `wlr-randr` name) and
  `chooser_type = "none"`.
- **Native Electron apps** (for example Discord) may need
  `--enable-features=WebRTCPipeWireCapturer` in their desktop entry. Using the
  browser version avoids this.
