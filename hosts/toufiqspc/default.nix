{ config, inputs, ... }:
let
  # Composition root for this machine: it picks the shared system policy, the
  # hardware module and the bundles, and owns everything that is specific to
  # this host. Adding a machine means a directory like this one.
  host = {
    imports = [
      config.flake.modules.nixos.system-policy
      config.flake.modules.nixos.host-toufiqspc-hardware
      config.flake.modules.nixos.bundle-base
      config.flake.modules.nixos.bundle-workstation
      config.flake.modules.nixos.bundle-cli
      config.flake.modules.nixos.bundle-dev
      config.flake.modules.nixos.bundle-desktop
    ];

    networking.hostName = "toufiqspc";

    # Initial NixOS version this machine was installed with. Do not bump
    # this to track nixpkgs upgrades.
    system.stateVersion = "26.11";
  };
in
{
  flake.modules.nixos.host-toufiqspc = host;

  flake.nixosConfigurations.toufiqspc = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [ host ];
  };
}
