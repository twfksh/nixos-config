{
  # Neovim 0.12 installs its plugins itself with vim.pack, so there is no Nix
  # wrapper and no packloadall. The plain Lua config lives in apps/nvim/ and is
  # linked into ~/.config/nvim by Hjem; $MYVIMRC is the real config path.

  config,
  ...
}:
let
  identity = config.identity;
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
        "nvim/init.lua".source = ../../apps/nvim/init.lua;
        "nvim/lua".source = ../../apps/nvim/lua;
        "nvim/after".source = ../../apps/nvim/after;
      };
    };
  };

}
