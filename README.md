# nixos-config

NixOS configuration for `toufiqspc`, built with
[flake-parts](https://github.com/hercules-ci/flake-parts) and
[import-tree](https://github.com/denful/import-tree).

## Layout

- `flake.nix`: flake outputs; inputs come from tack, systems from `lib/mksystem.nix`
- `.tack/`: tack pins (`pins.toml`), locks (`pins.lock.json`) and the resolver
  (`default.nix`) that turns pins into flake inputs
- `lib/mksystem.nix`: factory that builds each named `nixosConfigurations` entry
  from the feature modules plus one machine's hardware module
- `Makefile`: `make switch|test|build|check` for the selected `NIXNAME`
- `systems/`: shared system definition and hardware scans. `hardware/` holds one
  file per machine (currently `laptop-x1c7.nix`); adding a machine means dropping
  a module there and adding a `mkSystem` line in `flake.nix`
- `modules/flake/parts.nix`: flake-wide settings and the `aspects` mapping
- `modules/bundles.nix`: groups features into bundles the system imports
- `modules/contracts/`: shared top-level options (identity, desktop selection,
  theme) read by the features
- `modules/contracts/identity.nix`: username, full name, email and hostname (edit
  here only)
- `modules/contracts/desktop.nix`: which desktop sessions to install (edit here
  to switch desktops); login goes through Noctalia Greeter
- `modules/features/`: one file or directory per feature. A feature can define
  the system part, the per-user part through Hjem (`hjem.users.<username>`), or
  both. Plain config files live beside the module that links them.
- `modules/features/desktop/`: one directory per desktop session. `index.nix`
  composes the ones listed in `my.desktop.sessions`; a session file is inert
  until listed.
- `docs/`: reference notes for Zed, Neovim, fooyin, screen sharing and recording

Every `.nix` file under `modules/` and `systems/` is imported automatically as a
top-level module. `modules/flake/parts.nix` exposes every feature as an
`aspects.<name>` value, and `modules/bundles.nix` groups them into `bundle-base`,
`bundle-tui` and `bundle-gui`; `systems/configuration.nix` imports those three
bundles, so adding a feature means adding its aspect to a bundle rather than
editing an imports list. Features with a user-level half write
`hjem.users.<username>` from their NixOS module; there is no separate
home-module registry.

## User files and packages (Hjem)

Per-user files and packages are declared with Hjem directly from the feature
modules (`hjem.users.<username>`). Hjem runs during `nixos-rebuild switch`,
links files from the store into `$HOME`, and installs packages through
`/etc/profiles/per-user/<username>`. Hjem is not Home Manager: there are no
`programs.*` options, so a config is either a plain file beside its feature
module or generated in the module.

`modules/features/impure.nix` enables hjem-impure: after a rebuild, run
`hjem-impure` to make Hjem files writable and relink plain configs into
`modules/features/`. A rebuild restores the store links.

## First-time setup

1. Check that `systems/hardware/laptop-x1c7.nix` matches this machine.
   Regenerate it with `nixos-generate-config --show-hardware-config` if not.
2. Set your details in `modules/contracts/identity.nix`.
3. Stage new files. Flakes only see git-tracked files, so run `git add` on any new
   file before building.
4. Build and switch:
   ```sh
   sudo nixos-rebuild switch --flake '.#laptop-x1c7'
   ```
5. Log in through Noctalia Greeter and pick **Mango** as the session.
6. Open a new terminal. The first start clones zap and its plugins, so it needs
   internet access.
7. Install the Rust toolchain once: `rustup default stable`.
8. Open Zed. Its extensions install on first launch.
9. Add the Flathub remote once with
   `flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo`.
   Install apps with `flatpak install flathub <app-id>` and launch them with
   `flatpak run <app-id>`. Flatpak state lives in `/var/lib/flatpak`, outside
   Nix generations.

## Desktops

`modules/settings/desktop.nix` decides what is installed:

```nix
my.desktop = {
  sessions = [ "mango" ];  # add more sessions here as they are added
};
```

- **Mango** — a dwl-based tiling Wayland compositor. The session comes from the
  upstream flake pinned to the `0.19.3` tag (`flake.nix`), because the pinned
  nixpkgs still packages 0.18.6. Mango sets `XDG_CURRENT_DESKTOP=mango`, imports
  the session environment into systemd/dbus, and routes screen sharing and
  screenshots to `xdg-desktop-portal-wlr`.
- **Noctalia Greeter** (`modules/features/display-manager.nix`) runs on greetd
  and lists every installed Wayland session, including Mango. It can sync the
  desktop wallpaper, palette, font and monitor layout from Noctalia; the greeter
  is pinned to the `Synced` scheme and dark mode so it actually uses that
  palette, and its brand logo is hidden. Run **Settings → Security → Noctalia
  Greeter → Sync Now** and log out to refresh a stale login screen.
- **Noctalia** (`modules/features/noctalia/config.toml`) is the whole shell layer: bar,
  launcher, notifications, wallpaper, lock screen, screenshots, OSDs, clipboard
  and the power/session menu. It runs as a `Type=notify` systemd user service
  ordered after `mango-session.target`, uses the native Mango backend for
  workspaces, and registers the polkit authentication agent. The Control Center
  avatar is a neutral placeholder bundled in `modules/features/noctalia/`.
- The compositor config is the plain file `modules/features/desktop/mango/config.conf`, linked to
  `~/.config/mango/config.conf`. Edit it, rebuild, then press `SUPER+r` to
  reload. Keybindings are Super-centric (Omarchy-style) and leave `CTRL`
  entirely to applications: `SUPER` launches apps, moves focus (`SUPER` +
  arrows) and windows (`SUPER+SHIFT` + arrows), and handles screenshots and
  locking. `ALT,1`–`9` switches tags and `ALT+SHIFT,1`–`9` moves the focused
  window to a tag. `Alt+Tab` opens jump mode, which labels every visible
  window with a letter; press the letter to focus that window and `Escape` to
  cancel. New tags start in the dwindle layout; `SUPER+n` cycles layouts.
- Session components (Noctalia, the polkit agent it hosts, greetd) start from
  systemd user units around `mango-session.target`, after Mango has imported
  the Wayland environment. Wallpaper, notifications and the lock screen are
  owned by Noctalia; Mango's `root_color` remains the fallback behind it.
  Noctalia's built-in `mango` theme template (enabled in
  `modules/features/noctalia/config.toml`) writes `~/.config/mango/noctalia.conf`,
  which `modules/features/desktop/mango/config.conf` sources so Mango follows the shell palette while
  keeping its Everforest colors as fallback.

## Usage

Quote the flake reference, since zsh treats `#` as a glob.

```sh
sudo nixos-rebuild switch --flake '.#laptop-x1c7'   # apply
sudo nixos-rebuild test --flake '.#laptop-x1c7'     # apply without making it the boot default
tack look                                       # show input drift
tack update                                     # update inputs (all, or name one)
tack undo                                       # roll back the last tack edit
make switch                                     # same, using the selected NIXNAME
```

The Makefile detects the hostname (`toufiqspc` → `laptop-x1c7`, otherwise the
hostname itself) and exposes `switch`, `test`, `build` and `check` targets.
Override the selection with `NIXNAME=some-machine make switch`.

`tack` is installed on the system. Pins are declared in `.tack/pins.toml` and
locked in `.tack/pins.lock.json`; `flake.lock` is now minimal because `flake.nix`
declares no inputs. The branch-based pins (nixpkgs, flake-parts, hjem) carry
`?rev=` to keep the versions from the previous flake.lock — remove it when you
want `tack update` to follow the branch again.

## Screen sharing

`xdg-desktop-portal-wlr` handles monitor and window capture for browsers and
Flatpak apps; `noctalia dmenu` provides the picker. Google Meet, Jitsi and
browser-based Discord need no extra setup. See `docs/screen-sharing.md` for the
checks and known fallbacks.

## Screen recording

Noctalia's `screen_recorder` plugin records with `gpu-screen-recorder`
(hardware VAAPI on the UHD 620). `SUPER+ALT+r` toggles a recording; the bar
widget and the Control Center (`SUPER+s`) expose the same toggle plus a replay
buffer. See `docs/screen-recording.md` for sources, settings and debugging.

## Music

fooyin (Qt6) is the music player and the default handler for audio files. It
follows the Noctalia palette through KColorScheme; no manual selection is
needed. See `docs/fooyin.md`.

## Notes

- Desktop sessions are selected in `modules/settings/desktop.nix`; see
  [Desktops](#desktops). The session runs on Wayland with XDG portals, PipeWire,
  NetworkManager and CUPS; login goes through Noctalia Greeter.
- Firefox's menu bar no longer opens on a bare `Alt` press
  (`ui.key.menuAccessKeyFocuses = false` in `modules/features/base.nix`), so
  Alt stays available to Mango.
- Shell is zsh with zap plugins and vi keys (`jk` to leave insert mode).
- Neovim is a plain package; its Lua config lives in `modules/features/nvim/`
  and plugins are installed by Neovim itself with `vim.pack`. See `docs/neovim.md`.
- AppManager (AppImage installer) is installed per-user through
  `modules/features/app-manager.nix`. Its flake input is pinned to a release tag
  in `flake.nix`; the same module sets the defaults for double-clicking
  AppImages and for `appimg://` install links.
- AppImages run through `appimage-run` via binfmt_misc, enabled in
  `modules/features/appimage.nix`. This supplies the FHS libraries that bundled
  AppImages expect. Files downloaded by hand still need `chmod +x` to run from
  a terminal; GUI launches work through AppManager's desktop entries.
- Flatpak is enabled in `modules/features/flatpak.nix`. The session's XDG
  portals handle file choosers (Luciole, with GTK fallback) and screen
  sharing; remotes and apps are managed
  with the `flatpak` CLI rather than in Nix. See
  [First-time setup](#first-time-setup).
- Terminal: Monstar (pinned to `v1.4.1` in `flake.nix`) is the default for
  "open terminal here", the Noctalia launcher and `SUPER+SHIFT+Return` in Mango.
  The config is `modules/features/monstar/config`; tmux uses vim-tmux-navigator.
  `SUPER+Return` opens Monstar attached to the local Rex server's `monstar`
  session. `SUPER+ALT+Return` opens Rex Launch (`twfksh/rex-launch`), which
  lists the shells in local and saved Rex hosts' `monstar` sessions and attaches
  the selected one.
- File manager: Luciole (`modules/features/luciole.nix`, pinned to the
  `cachix` branch of `noctalia-dev/luciole`) is the GUI default for folders;
  `SUPER+e` launches it in Mango and `dev.noctalia.luciole.desktop` handles
  `inode/directory`. It also serves Open/Save dialogs through the XDG portal
  (GTK stays the fallback), so a portal restart or logout is needed after the
  first switch. Its palette comes from Noctalia's built-in `luciole` template,
  which writes `~/.config/luciole/colors.toml`; Papirus-Dark supplies the
  icons. Noctalia also recolors GTK apps via its gtk3/gtk4
  templates (see `modules/features/noctalia/config.toml`).
- Image viewer: Swayimg (`modules/features/image-viewer.nix`) is the default
  for images. It is a native Wayland viewer and does not follow the palette.
- Document viewer: Zathura (`modules/features/pdf-reader.nix`, the
  `zathura_mupdf` build) handles PDFs, EPUB, CBZ and XPS. Its `zathurarc`
  includes a `noctaliarc` written by Noctalia's `zathura` community template,
  so it follows the wallpaper palette.
- Qt/KDE apps (fooyin and any KDE app such as Dolphin or Okular) follow the
  same palette through KColorScheme. `modules/features/theming.nix` enables
  `qt.enable`, sets `QT_QPA_PLATFORMTHEME=kde` and installs plasma-integration
  plus kio, while Noctalia's `kcolorscheme` template merges the palette into
  `~/.config/kdeglobals`; icons and fonts come from `/etc/xdg/kdeglobals`.
  See `docs/fooyin.md`.
- Git and Jujutsu share the identity from `modules/identity.nix`.
- Rootless Docker runs as a systemd user service started at login.
- Tailscale runs as a system service; enroll this device once with
  `sudo tailscale up`. The tailnet interface is trusted by the firewall.
- OpenSSH is enabled in `modules/features/ssh.nix`. Log in as `toufiq` over the
  LAN or the tailnet with a password until an `authorizedKeys` entry is added;
  set `PasswordAuthentication = false` once a key is in place.
- Timezone is `Asia/Dhaka`.
- Bengali and broad Unicode coverage come from Noto plus Unifont; see
  `docs/fonts.md`.
- `system.stateVersion` marks the install date. Do not change it when updating.
