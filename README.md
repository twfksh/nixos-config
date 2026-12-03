# nixos-config

NixOS configuration for `toufiqspc`, built with
[flake-parts](https://github.com/hercules-ci/flake-parts) and
[import-tree](https://github.com/denful/import-tree); inputs are managed by tack.

## Apply

```sh
sudo nixos-rebuild switch --flake '.#laptop-x1c7'   # or: make switch
```

The flake reference is quoted because zsh treats `#` as a glob. New files must be
`git add`ed first — flakes only see git-tracked files.

## Where things live

- `.tack/pins.toml`: flake inputs; `tack update`, `tack look`, `tack undo`
- `modules/contracts/identity.nix`: username, full name, email
- `modules/contracts/desktop.nix`: which desktop sessions to install
- `modules/features/`: one file or directory per feature (system part and/or
  Hjem user part)
- `modules/bundles.nix`: groups features into bundles; add new aspects here
- `systems/hosts/`: one composition root per machine (hostname, stateVersion,
  bundles, hardware)
- `systems/hardware/`: one hardware module per machine

Everything under `modules/` and `systems/` is imported automatically.
