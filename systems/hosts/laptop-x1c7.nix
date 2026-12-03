{ aspects, ... }:
{
  # Composition root for this machine: it picks the shared system policy, the
  # bundles and the hardware module, and owns everything that is specific to
  # this host. Adding a machine means a hardware module plus a file like this.

  flake.modules.nixos."host-laptop-x1c7" = {
    imports = [
      aspects.systemConfiguration
      aspects."hardware-laptop-x1c7"
      aspects.bundle-base
      aspects.bundle-tui
      aspects.bundle-gui
    ];

    networking.hostName = "toufiqspc";

    # Initial NixOS version this machine was installed with. Do not bump
    # this to track nixpkgs upgrades.
    system.stateVersion = "26.11";
  };
}
