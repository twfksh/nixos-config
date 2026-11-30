{
  # Neovim 0.12 installs its plugins itself with vim.pack, so there is no Nix
  # wrapper and no packloadall. The plain Lua config lives beside this module
  # and is linked into ~/.config/nvim by Hjem; $MYVIMRC is the real config path.

  config,
  ...
}:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{

  flake.modules.nixos.nvim = { pkgs, ... }: {
    environment.sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };

    hjem.users.${identity.username} = {
      packages = [ pkgs.neovim ];

      xdg.config.files = {
        "nvim/init.lua".source = dots + "/nvim/init.lua";
        "nvim/lua".source = dots + "/nvim/lua";
        "nvim/after".source = dots + "/nvim/after";
      };
    };
  };

}
