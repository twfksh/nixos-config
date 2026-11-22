{ self, ... }:
{
  flake.modules.nixos.fastfetch = {
    home-manager.sharedModules = [ self.modules.homeManager.fastfetch ];
  };

  flake.modules.homeManager.fastfetch = {
    # The logo is fastfetch's own ASCII art, so nothing has to be substituted.
    xdg.configFile."fastfetch/config.jsonc".source = ../../apps/fastfetch/config.jsonc;
  };
}
