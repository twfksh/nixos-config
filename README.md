# nixos-config

NixOS configuration for `toufiqspc`, built with
[flake-parts](https://github.com/hercules-ci/flake-parts) and
[import-tree](https://github.com/denful/import-tree); inputs are managed by tack.

## Apply

```sh
sudo nixos-rebuild switch --flake '.#toufiqspc'   # or: make switch
```

The flake reference is quoted because zsh treats `#` as a glob. New files must be
`git add`ed first — flakes only see git-tracked files.

## Where things live

- `.tack/pins.toml`: flake inputs; `tack update`, `tack look`, `tack undo`
- `hosts/<machine>/default.nix`: composition root and `nixosConfigurations`
- `hosts/<machine>/hardware.nix`: disks, boot, CPU/GPU quirks
- `modules/contracts/`: username, theme, dotfile paths
- `modules/policies/`: shared boot, kernel and memory policy
- `modules/bundles/`: groups of aspects a host imports (`base`, `workstation`,
  `cli`, `dev`, `desktop`)
- `modules/features/`: one capability per aspect, grouped by domain
- `dots/`: plain dotfiles mirroring `~/.config`, linked per directory
- `pkgs/`: optional local derivations

Everything under `modules/` and `hosts/` is imported automatically. Aspect keys
are kebab-case and hosts select them with the native flake-parts registry, e.g.
`config.flake.modules.nixos.bundle-desktop`.

`_`-prefixed files or directories are not auto-imported; use that to park a
module or keep an explicitly imported helper. Assets under `dots/` are not
imported at all.

## Impure dots

Hjem links each `dots/` directory as a whole (`~/.config/mpv` points at
`dots/mpv`, and so on), and `hjem-impure` re-points those links at the working
checkout after activation. Editing, adding or removing files inside a linked
directory is therefore live and needs no rebuild. Generated config that
interpolates Nix values (tmux, Zed, direnv) stays as `.text` in its feature
instead.

Runtime files that applications write into their config directory — mpv's
`watch_later/`, Noctalia's `noctaliarc`, its shell themes — remain in the
working tree but are listed in `.gitignore`.

After a rebuild the `hjem-impure@toufiq.service` unit runs automatically. The
`@toufiq` follows systemd's per-user instance naming, but this is a concrete
unit generated for `toufiq`; unlike `hjem-activate@.service`, there is no
`hjem-impure@.service` template. A second user would need a real template with
a per-user dispatcher.

To run it manually:

```sh
hjem-impure
```

To return to pure Hjem links:

```sh
sudo systemctl start hjem-activate@toufiq.service
```

Adding a new directory under `dots/` still needs a `git add` and one rebuild to
declare it; after that, every file inside it is live. The same applies to the
store path Hjem links to: flakes only see git-tracked files.
