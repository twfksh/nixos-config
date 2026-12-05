{ config, ... }:
{
  # Terminal user environment: shell, editors, file managers and VCS tools.
  flake.modules.nixos.bundle-cli.imports = [
    config.flake.modules.nixos.shell
    config.flake.modules.nixos.terminal
    config.flake.modules.nixos.tmux
    config.flake.modules.nixos.rex
    config.flake.modules.nixos.nvim
    config.flake.modules.nixos.elio
    config.flake.modules.nixos.vcs
    config.flake.modules.nixos.fastfetch
  ];
}
