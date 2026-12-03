{ config, ... }:
{
  # Desktop session and its applications. Keep this bundle disjoint from the
  # others: an aspect listed twice would be imported twice.
  flake.modules.nixos.bundle-desktop.imports = [
    config.flake.modules.nixos.mango
    config.flake.modules.nixos.noctalia
    config.flake.modules.nixos.idle
    config.flake.modules.nixos.display-manager
    config.flake.modules.nixos.input
    config.flake.modules.nixos.luciole
    config.flake.modules.nixos.image-viewer
    config.flake.modules.nixos.pdf-reader
    config.flake.modules.nixos.screen-recording
    config.flake.modules.nixos.fooyin
    config.flake.modules.nixos.mpv
    config.flake.modules.nixos.app-manager
    config.flake.modules.nixos.appimage
    config.flake.modules.nixos.flatpak
  ];
}
