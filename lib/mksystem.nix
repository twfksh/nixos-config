# Builds a named NixOS system from the flake-parts modules. Kept outside
# modules/ and systems/ so import-tree doesn't try to import it as a module.
{
  nixpkgs,
  systemModules,
  self,
  inputs,
  aspects,
}:
name:
{
  system ? "x86_64-linux",
  ...
}:
nixpkgs.lib.nixosSystem {
  inherit system;

  # The host aspect imports the shared policy, bundles and hardware module;
  # this only has to pick the entry point.
  modules = [ systemModules."host-${name}" ];

  # Feature modules read `self.modules.nixos.*` and `inputs.<pin>`, so the
  # system needs the same arguments flake-parts gives top-level modules.
  specialArgs = {
    inherit self inputs aspects;
  };
}
