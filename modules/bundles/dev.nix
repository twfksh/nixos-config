{ config, ... }:
{
  # Development toolchain and graphical IDE.
  flake.modules.nixos.bundle-dev.imports = [
    config.flake.modules.nixos.devel
    config.flake.modules.nixos.zed
  ];
}
