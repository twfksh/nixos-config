{ config, ... }:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{
  flake.modules.nixos.fastfetch = {
    # The logo is fastfetch's own ASCII art, so nothing has to be substituted.
    hjem.users.${identity.username}.xdg.config.files."fastfetch/config.jsonc".source =
      dots + "/fastfetch/config.jsonc";
  };
}
