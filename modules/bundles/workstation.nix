{ config, ... }:
{
  # System-wide desktop baseline: appearance, fonts, sound and printing.
  # The session itself and its apps live in bundle-desktop.
  flake.modules.nixos.bundle-workstation.imports = [
    config.flake.modules.nixos.workstation
    config.flake.modules.nixos.theming
    config.flake.modules.nixos.fonts
    config.flake.modules.nixos.audio
    config.flake.modules.nixos.printing
  ];
}
