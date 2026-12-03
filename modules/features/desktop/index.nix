{
  # Composes the selected desktop sessions. Each session lives in its own file
  # and is inert until listed in `desktop.sessions`, so adding another
  # desktop (niri, sway, ...) is a new file plus one list entry.

  self,
  config,
  ...
}:

let
  inherit (config.desktop) sessions;
in
{
  flake.modules.nixos.desktop = { ... }: {
    imports = map (session: self.modules.nixos."desktop-${session}") sessions;
  };
}
