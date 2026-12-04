{ config, ... }:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{
  flake.modules.nixos.fastfetch = {
    # The logo is fastfetch's own ASCII art, so nothing has to be substituted.
    # The whole directory is linked so new config files stay live.
    hjem.users.${identity.username}.xdg.config.files."fastfetch".source =
      dots + "/fastfetch";
  };
}
