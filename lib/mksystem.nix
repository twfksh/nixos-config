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
  hardware ? name,
  ...
}:
nixpkgs.lib.nixosSystem {
  inherit system;

  modules = [
    systemModules.systemConfiguration
    systemModules."hardware-${hardware}"
  ];

  # Feature modules read `self.modules.nixos.*` and `inputs.<pin>`, so the
  # system needs the same arguments flake-parts gives top-level modules.
  specialArgs = {
    inherit self inputs aspects;
    currentSystem = system;
    currentSystemName = name;
  };
}
