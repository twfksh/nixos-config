{ config, ... }:
let
  identity = config.identity;
in
{
  flake.modules.nixos.fastfetch = {
    # The logo is fastfetch's own ASCII art, so nothing has to be substituted.
    hjem.users.${identity.username}.xdg.config.files."fastfetch/config.jsonc".source =
      ../../apps/fastfetch/config.jsonc;
  };
}
