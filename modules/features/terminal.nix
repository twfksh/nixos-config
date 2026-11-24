{
  # Ghostty is the terminal of the GNOME session. `xdg.terminal-exec` also
  # makes it the default for "open terminal here" in desktop applications.

  self,
  config,
  ...
}:

let
  ghostty = builtins.elem "gnome" config.my.desktop.sessions;
in
{
  flake.modules.nixos.terminal = { pkgs, lib, ... }: {
    home-manager.sharedModules = [ self.modules.homeManager.terminal ];

    environment.systemPackages = lib.optionals ghostty [
      pkgs.ghostty
      # Ghostty uses TERM=xterm-ghostty; its terminfo entry lives in a
      # separate output so curses apps (vim, less, ...) work.
      pkgs.ghostty.terminfo
    ];

    # The terminal used by "open terminal here" in desktop apps.
    xdg.terminal-exec = {
      enable = true;
      settings.default = lib.optionals ghostty [ "com.mitchellh.ghostty.desktop" ];
    };
  };

  flake.modules.homeManager.terminal = { lib, ... }: {
    # Ghostty config, ported from ~/dotfiles/ghostty/.config/ghostty/config.
    programs.ghostty = lib.mkIf ghostty {
      enable = true;
      settings = {
        # Window
        gtk-single-instance = true;
        gtk-titlebar-style = "tabs";
        window-subtitle = "working-directory";
        window-padding-balance = true;
        window-width = 100;
        window-height = 28;

        # Only the cursor smear shader is used; the other shaders in the
        # dotfiles are intentionally not ported.
        custom-shader = "./shaders/cursor_smear.glsl";

        # Fonts. The dotfiles use "JetBrainsMono Nerd Font" and "Maple NF",
        # which are not installed here; JetBrains Mono (with Symbols Nerd Font
        # Mono for icons and Noto Sans Bengali for Bengali text) and Maple Mono
        # NF are the installed equivalents.
        font-family = [
          "JetBrains Mono"
          "Symbols Nerd Font Mono"
          "Noto Sans Bengali"
        ];
        font-family-bold = "JetBrains Mono";
        font-family-italic = "Maple Mono NF";
        font-family-bold-italic = "Maple Mono NF";
        font-size = 13;
        adjust-underline-position = 4;

        # Mouse
        mouse-hide-while-typing = true;

        # Cursor and colors
        cursor-invert-fg-bg = true;
        background-opacity = "0.9";
        window-theme = "ghostty";
        # No `theme` set: Ghostty uses its built-in default palette.

        # Keybindings
        keybind = [
          "clear"
          "alt+t=new_tab"
          "alt+shift+enter=new_split:auto"

          "alt+h=previous_tab"
          "alt+l=next_tab"

          "alt+shift+h=goto_split:left"
          "alt+shift+j=goto_split:bottom"
          "alt+shift+k=goto_split:top"
          "alt+shift+l=goto_split:right"

          "alt+shift+comma=move_tab:-1"
          "alt+shift+period=move_tab:1"

          "ctrl+shift+c=copy_to_clipboard"
          "ctrl+shift+v=paste_from_clipboard"

          "super+shift+i=inspector:toggle"
          "super+shift+r=reload_config"
          "super+shift+s=write_screen_file:open"
          "alt+shift+w=close_surface"

          "ctrl+shift+p=toggle_command_palette"
        ];

        # Other
        copy-on-select = true;
        selection-clear-on-copy = true;
        shell-integration-features = "cursor,sudo,no-title";
      };
    };

    # Ghostty resolves custom-shader paths relative to its config file, so the
    # shader must live next to ~/.config/ghostty/config.
    xdg.configFile = lib.mkIf ghostty {
      "ghostty/shaders/cursor_smear.glsl".source = ../../apps/ghostty/shaders/cursor_smear.glsl;
    };
  };
}
