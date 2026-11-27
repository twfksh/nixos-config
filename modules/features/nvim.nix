{
  # Neovim is wrapped with the nixpkgs plugins, so there is no plugin manager.
  # init.lua, lua/ and after/ stay plain files under apps/nvim and are linked
  # into ~/.config/nvim, so $MYVIMRC is the real config path.

  config,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.nvim =
    { pkgs, ... }:
    let
      neovim = pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
        plugins = with pkgs.vimPlugins; [
          everforest
          vague-nvim
          marks-nvim
          oil-nvim
          nvim-web-devicons
          (nvim-treesitter.withAllGrammars)
          nvim-treesitter-textobjects
          fzf-lua
          typst-preview-nvim
          csvview-nvim
          nvim-lspconfig
          luasnip
          nvim-dap
          nvim-dap-ui
          nvim-dap-virtual-text
          nvim-nio
          blink-lib
          blink-cmp
          gitsigns-nvim
        ];

        # The wrapper prepends the plugin packpath before init.lua runs, and
        # init.lua calls packloadall. Keeping wrapRc off leaves init.lua as a
        # normal config file instead of a VIMINIT script.
        wrapRc = false;
      };
    in
    {
      environment.sessionVariables = {
        EDITOR = "nvim";
        VISUAL = "nvim";
      };

      hjem.users.${identity.username} = {
        packages = [ neovim ];

        # The config is linked from the store, so changes need a rebuild.
        xdg.config.files = {
          "nvim/init.lua".source = ../../apps/nvim/init.lua;
          "nvim/lua".source = ../../apps/nvim/lua;
          "nvim/after".source = ../../apps/nvim/after;
        };
      };
    };

}
