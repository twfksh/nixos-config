{
  # zsh is the login shell. The NixOS module owns /etc/zshenv, /etc/zprofile
  # and /etc/zshrc (compinit, NIX_PROFILES, PATH from environment.profiles);
  # Hjem links the interactive setup from dots/zshrc.

  config,
  ...
}:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{
  flake.modules.nixos.shell = { ... }: {
    programs.zsh.enable = true;

    hjem.users.${identity.username}.files.".zshrc".source = dots + "/zshrc";
  };
}
