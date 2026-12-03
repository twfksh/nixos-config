# Hjem (user configuration)

Hjem replaces Home Manager here. Do not add Home Manager modules or `home-manager.users` unless asked. Hjem is deliberately thin: it manages files in `$HOME`, so expect to write config files rather than find a `programs.<x>` option. Home Manager option names and shapes do not carry over.

## Shape (confirm against the pinned version)
- Users are declared under `hjem.users.<name>`; each must correspond to a user in `users.users`.
- File management: `hjem.users.<name>.files."<path relative to home>"` with `text` or `source`, plus flags such as `clobber`, `executable`, `enable`.
- XDG helpers such as `xdg.config.files."<path>"` can take `generator` + `value` to render JSON/TOML/etc. from Nix data (e.g. `lib.generators.toJSON {}`).
- Linking has changed across versions (systemd-tmpfiles, later a dedicated linker). Check which one the pinned Hjem uses and its clobber behavior, because it affects activation order and what happens to pre-existing files.
- Hjem is imported once as a NixOS module from the input; do not re-import it per host.

## Dendritic placement
- Keep user-facing config next to its owning feature: compositor config with the compositor feature, shell with the shell feature.
- Keep user identity (name, groups, shell, shared defaults) in a user aspect.
- A feature may define both a NixOS piece and a Hjem piece in the same file. Keep the boundary explicit, e.g.:

```nix
{ ... }:
{
  flake.modules.nixos.mango = { pkgs, ... }: {
    programs.mango.enable = true;   # verify the real option
  };

  flake.modules.nixos.mango-user = { ... }: {
    hjem.users.alice.files.".config/mango/config.conf".text = ''
      # ...
    '';
  };
}
```

If one user must be shared across hosts, avoid hardcoding `alice` in every feature: expose the primary user name from the user aspect and reference it, or iterate over declared users. Choose whichever the repo already does.

## Checks
- Persistent paths the user config writes into must be mounted before Hjem activation (see `preservation.md`).
- Inspect the result: `nix eval .#nixosConfigurations.<host>.config.hjem.users.<name>.files --apply builtins.attrNames`.
- Packages installed for the user (`hjem.users.<name>.packages` or system `environment.systemPackages`) come from the system `pkgs`, so overlays belong at the NixOS level (see `inputs-and-overlays.md`).
