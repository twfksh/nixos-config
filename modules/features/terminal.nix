{
  # Terminal emulator selection, driven by the installed sessions:
  #
  #   GNOME    -> Ghostty
  #   Hyprland -> Monstar
  #
  # `xdg.terminal-exec` keys are matched against $XDG_CURRENT_DESKTOP, so the
  # same system default resolves to a different terminal in each session.

  self,
  inputs,
  config,
  ...
}:

let
  ghostty = builtins.elem "gnome" config.my.desktop.sessions;
  monstar = builtins.elem "hyprland" config.my.desktop.sessions;
in
{
  flake.modules.nixos.terminal = { pkgs, lib, ... }: {
    environment.systemPackages =
      lib.optionals ghostty [
        pkgs.ghostty
        # Ghostty uses TERM=xterm-ghostty; its terminfo entry lives in a
        # separate output so curses apps (vim, less, ...) work.
        pkgs.ghostty.terminfo
      ]
      ++ lib.optionals monstar [
        # Monstar ships its terminfo entry in the main output; NixOS puts any
        # package's share/terminfo on TERMINFO_DIRS.
        inputs.monstar.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

    # The terminal used by "open terminal here" in desktop apps and by the
    # Noctalia launcher.
    xdg.terminal-exec = {
      enable = true;
      settings = {
        default =
          lib.optionals monstar [ "dev.rockorager.monstar.desktop" ]
          ++ lib.optionals ghostty [ "com.mitchellh.ghostty.desktop" ];
      }
      // lib.optionalAttrs ghostty {
        GNOME = [
          "com.mitchellh.ghostty.desktop"
        ]
        ++ lib.optionals monstar [ "dev.rockorager.monstar.desktop" ];
      };
    };
  };

  flake.modules.homeManager.terminal = { pkgs, lib, ... }: {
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
        theme = "Everforest Dark Hard";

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

    # Monstar config. Deliberately small: everything Ghostty-specific
    # (shaders, tabs, splits) has no Monstar equivalent, and `theme` is left
    # unset so the terminal follows the desktop light/dark preference that
    # Noctalia publishes.
    xdg.configFile = lib.mkMerge [
      (lib.mkIf ghostty {
        # Ghostty resolves custom-shader paths relative to its config file, so
        # the shader must live next to ~/.config/ghostty/config.
        "ghostty/shaders/cursor_smear.glsl".source = ../../apps/ghostty/shaders/cursor_smear.glsl;
      })
      (lib.mkIf monstar {
        "monstar/config".text = ''
          # Managed by NixOS. Monstar embeds Nerd Font symbols, so the primary
          # family is enough; fontconfig supplies the language fallbacks.

          font-family = JetBrains Mono
          font-size = 13

          background-opacity = 0.9
          window-padding-x = 8
          window-padding-y = 6

          mouse-scroll-multiplier = precision:1,discrete:3
          smooth-scrolling = true

          copy-on-select = true
        '';
      })
      {
        # fastfetch config. The logo is fastfetch's own ASCII art, so nothing
        # has to be substituted into the file.
        "fastfetch/config.jsonc".source = ../../apps/fastfetch/config.jsonc;
      }
    ];
  };
}
