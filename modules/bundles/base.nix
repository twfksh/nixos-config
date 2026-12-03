{ config, ... }:
{
  # Headless-capable core: Nix, locale, CLI tools, networking, users and
  # host security. Desktop-only pieces live in the other bundles.
  flake.modules.nixos.bundle-base.imports = [
    config.flake.modules.nixos.nix
    config.flake.modules.nixos.locale
    config.flake.modules.nixos.cli-tools
    config.flake.modules.nixos.networking
    config.flake.modules.nixos.ssh
    config.flake.modules.nixos.docker
    config.flake.modules.nixos.users
    config.flake.modules.nixos.impure
    config.flake.modules.nixos.kernel-hardening
    config.flake.modules.nixos.usbguard
  ];
}
