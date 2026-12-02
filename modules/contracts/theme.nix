{
  # Shared appearance values. NixOS features read these instead of repeating
  # font families and theme names in every module.

  lib,
  ...
}:
{
  options.theme = lib.mkOption {
    type = lib.types.submodule {
      options = {
        uiFont = lib.mkOption {
          type = lib.types.str;
          description = "GTK interface font family.";
        };
        uiFontSize = lib.mkOption {
          type = lib.types.int;
          description = "GTK interface font size.";
        };
        monoFont = lib.mkOption {
          type = lib.types.str;
          description = "Monospace font family used by GTK, Zed and editors.";
        };
        monoFontSize = lib.mkOption {
          type = lib.types.int;
          description = "GTK monospace font size.";
        };
        shellFont = lib.mkOption {
          type = lib.types.str;
          description = "Noctalia shell and greeter font family.";
        };
        zedTheme = lib.mkOption {
          type = lib.types.str;
          description = "Zed color theme.";
        };
        qtStyle = lib.mkOption {
          type = lib.types.str;
          description = "Qt widget style used by plasma-integration (e.g. Fusion).";
        };
        gtkTheme = lib.mkOption {
          type = lib.types.str;
          description = "GTK widget theme name.";
        };
        iconTheme = lib.mkOption {
          type = lib.types.str;
          description = "GTK icon theme name.";
        };
        cursorTheme = lib.mkOption {
          type = lib.types.str;
          description = "X cursor theme name.";
        };
        cursorSize = lib.mkOption {
          type = lib.types.int;
          description = "X cursor size in pixels.";
        };
        colorScheme = lib.mkOption {
          type = lib.types.str;
          description = "GTK color scheme preference.";
        };
      };
    };
  };

  config.theme = {
    uiFont = "Ubuntu Sans";
    uiFontSize = 11;
    monoFont = "JetBrainsMono Nerd Font";
    monoFontSize = 13;
    shellFont = "Inter";
    zedTheme = "macOS Classic Dark";
    qtStyle = "Fusion";
    gtkTheme = "adw-gtk3-dark";
    iconTheme = "Papirus-Dark";
    cursorTheme = "Yaru";
    cursorSize = 24;
    colorScheme = "prefer-dark";
  };
}
