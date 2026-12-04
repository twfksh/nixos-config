{
  # Neovim 0.12 installs its plugins itself with vim.pack, so there is no Nix
  # wrapper and no packloadall. The plain Lua config lives in dots/nvim and is
  # linked into ~/.config/nvim by Hjem; $MYVIMRC is the real config path.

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

      # Link the whole config directory so new files are live without a
      # rebuild; nvim-pack-lock.json is updated in place by vim.pack.
      xdg.config.files."nvim".source = dots + "/nvim";
    };
  };

}
