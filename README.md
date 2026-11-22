# nixos-config

NixOS configuration for `toufiqspc`, built with
[flake-parts](https://github.com/hercules-ci/flake-parts) and
[import-tree](https://github.com/denful/import-tree).

## Layout

- `flake.nix`: inputs and flake outputs
- `system/`: host definition and the hardware scan
- `modules/identity.nix`: username, full name, email and hostname (edit here only)
- `modules/settings/desktop.nix`: which desktop sessions to install and which
  login manager to use (edit here to switch desktops)
- `modules/features/`: one file per feature. A file can define the system part
  (`flake.nixosModules.<name>`), the Home Manager part (`flake.homeModules.<name>`), or both.
- `modules/features/desktop/`: one file per desktop session. `index.nix` composes
  the ones listed in `my.desktop.sessions`; a session file is inert until listed.
- `apps/`: non-Nix files used by modules: the Neovim config and the Ghostty shader
- `docs/`: reference notes for Zed and Neovim

Every `.nix` file under `modules/` and `system/` is imported automatically. To add
a feature, add a file. Home Manager modules are collected in
`modules/features/home-manager.nix`.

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

## Desktops

`modules/settings/desktop.nix` decides what is installed:

```nix
my.desktop = {
  sessions = [ "gnome" "hyprland" ];  # any subset; the login screen lists them
  displayManager = "gdm";             # or "noctalia-greeter" (greetd)
};
```

- **GNOME** — Yaru themed, fixed workspaces, Ghostty.
- **Hyprland** — dwindle layout, Noctalia shell (bar, launcher, notifications,
  lock screen, clipboard), Monstar terminal. Its config is generated as
  `~/.config/hypr/hyprland.lua`.
- Terminals are chosen per session through `xdg.terminal-exec`, which keys on
  `$XDG_CURRENT_DESKTOP`: Ghostty under GNOME, Monstar under Hyprland.
- Dropping `"gnome"` from `sessions` also stops installing Ghostty, the GNOME
  dconf defaults and the GNOME extensions.

## Usage

Quote the flake reference, since zsh treats `#` as a glob.

```sh
sudo nixos-rebuild switch --flake '.#default'   # apply
sudo nixos-rebuild test --flake '.#default'     # apply without making it the boot default
nix flake update                                # update inputs
```

## Notes

- Desktop sessions are selected in `modules/settings/desktop.nix`; see
  [Desktops](#desktops). GNOME is on Wayland with Yaru theming, PipeWire,
  NetworkManager and CUPS.
- Monstar is built from source by its flake (Zig + libghostty), so its first
  build is slow and a version bump recompiles it. It is pinned to a release tag.
- On remote hosts that you SSH *into*, `TERM=monstar` is unknown until you push
  the terminfo entry (`infocmp -x monstar | ssh host tic -x -`). Setting
  `term = xterm-256color` in `~/.config/monstar/config` is the alternative.
- Shell is zsh with zap plugins and vi keys (`jk` to leave insert mode).
- Neovim is managed by Nix. Config changes need a rebuild. See `docs/neovim.md`.
- AppManager (AppImage installer) is installed per-user through
  `modules/features/app-manager.nix`. Its flake input is pinned to a release tag
  in `flake.nix`; the same module sets the defaults for double-clicking
  AppImages and for `appimg://` install links.
- Terminals: Ghostty under GNOME, Monstar under Hyprland. tmux uses
  vim-tmux-navigator.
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
- `system.stateVersion` and `home.stateVersion` mark the install date. Do not change them when updating.
