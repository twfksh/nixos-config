# nixos-config

NixOS configuration for `toufiqspc`, built with
[flake-parts](https://github.com/hercules-ci/flake-parts) and
[import-tree](https://github.com/denful/import-tree).

## Layout

- `flake.nix`: inputs and flake outputs
- `system/`: host definition and the hardware scan
- `modules/identity.nix`: username, full name, email and hostname (edit here only)
- `modules/settings/desktop.nix`: which desktop sessions to install (edit here
  to switch desktops); the login manager is COSMIC's greeter
- `modules/features/`: one file per feature. A feature can define the system
  part, the per-user part through Hjem (`hjem.users.<username>`), or both.
- `modules/features/desktop/`: one file per desktop session. `index.nix` composes
  the ones listed in `my.desktop.sessions`; a session file is inert until listed.
- `apps/`: non-Nix files used by modules: the Ghostty config and shader, the
  Neovim config and the COSMIC theme
- `docs/`: reference notes for Zed and Neovim

Every `.nix` file under `modules/` and `system/` is imported automatically. To add
a feature, add a file. Features with a user-level half write
`hjem.users.<username>` from their NixOS module; there is no separate
home-module registry.

## User files and packages (Hjem)

Per-user files and packages are declared with Hjem directly from the feature
modules (`hjem.users.<username>`). Hjem runs during `nixos-rebuild switch`,
links files from the store into `$HOME`, and installs packages through
`/etc/profiles/per-user/<username>`. Hjem is not Home Manager: there are no
`programs.*` options, so a config is either a plain file under `apps/` or
generated in the module.

## First-time setup

1. Check that `system/hardware-configuration.nix` matches this machine. Regenerate
   it with `nixos-generate-config --show-hardware-config` if not.
2. Set your details in `modules/identity.nix`.
3. Stage new files. Flakes only see git-tracked files, so run `git add` on any new
   file before building.
4. Build and switch:
   ```sh
   sudo nixos-rebuild switch --flake '.#default'
   ```
5. Open a new terminal. The first start clones zap and its plugins, so it needs
   internet access.
6. Install the Rust toolchain once: `rustup default stable`.
7. Open Zed. Its extensions install on first launch.
8. Add the Flathub remote once with
   `flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo`.
   Install apps with `flatpak install flathub <app-id>` and launch them with
   `flatpak run <app-id>`. Flatpak state lives in `/var/lib/flatpak`, outside
   Nix generations.

## Desktops

`modules/settings/desktop.nix` decides what is installed:

```nix
my.desktop = {
  sessions = [ "cosmic" ];  # add more sessions here as they are added
};
```

- **COSMIC** — System76's Rust desktop. It brings its own XDG portals, app
  suite, settings daemon, Yaru-dark-inspired theme and greetd-based login
  manager (`modules/features/display-manager.nix`). Dropping `"cosmic"` from
  `sessions` removes the whole session; Ghostty stays installed.

The COSMIC theme is a RON file in
`apps/cosmic/yaru-dark/cosmic-settings.ron`. It is installed to
`/run/current-system/sw/share/cosmic-themes/yaru-dark/cosmic-settings.ron`;
dark mode is set declaratively, but the palette is applied once via
**COSMIC Settings → Desktop → Appearance → Import**. Firefox's libadwaita colors
are disabled so it follows the COSMIC theme.

## Usage

Quote the flake reference, since zsh treats `#` as a glob.

```sh
sudo nixos-rebuild switch --flake '.#default'   # apply
sudo nixos-rebuild test --flake '.#default'     # apply without making it the boot default
nix flake update                                # update inputs
```

## Notes

- Desktop sessions are selected in `modules/settings/desktop.nix`; see
  [Desktops](#desktops). COSMIC runs on Wayland with XDG portals, PipeWire,
  NetworkManager and CUPS; login goes through the COSMIC greeter (greetd).
- Shell is zsh with zap plugins and vi keys (`jk` to leave insert mode).
- Neovim is managed by Nix. Config changes need a rebuild. See `docs/neovim.md`.
- AppManager (AppImage installer) is installed per-user through
  `modules/features/app-manager.nix`. Its flake input is pinned to a release tag
  in `flake.nix`; the same module sets the defaults for double-clicking
  AppImages and for `appimg://` install links.
- AppImages run through `appimage-run` via binfmt_misc, enabled in
  `modules/features/appimage.nix`. This supplies the FHS libraries that bundled
  AppImages expect. Files downloaded by hand still need `chmod +x` to run from
  a terminal; GUI launches work through AppManager's desktop entries.
- Flatpak is enabled in `modules/features/flatpak.nix`. COSMIC's XDG portals
  handle file choosers and permissions; remotes and apps are managed with the
  `flatpak` CLI rather than in Nix. See [First-time setup](#first-time-setup).
- Terminal: Ghostty is the default for "open terminal here" and for COSMIC
  launchers; cosmic-term is also installed. tmux uses vim-tmux-navigator.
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
