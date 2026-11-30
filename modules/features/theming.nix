{
  # Appearance shared by every session: GTK theme, icons, cursors, fonts and
  # the sound theme name. GTK colors follow Noctalia's wallpaper palette; see
  # modules/features/noctalia/config.toml for its gtk3/gtk4 and Thunar templates.

  config,
  self,
  inputs,
  ...
}:
let
  themeCfg = config.theme;
in
{
  flake.modules.nixos.theming = { pkgs, lib, ... }: {
    # Papirus for icons, adw-gtk3 as the GTK widget style that Noctalia
    # recolors from the wallpaper. Its apply hook only selects adw-gtk3 when
    # the theme is installed here. Papirus ships no cursors, so Yaru remains
    # for cursors and event sounds only; its GTK and icon themes are unused.
    environment.systemPackages = with pkgs; [
      papirus-icon-theme
      adw-gtk3
      # yaru-theme ships a "Yaru session" .desktop file, which the
      # display manager would otherwise list next to Mango. Strip it so only
      # real sessions are offered.
      (yaru-theme.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          rm -rf "$out/share/wayland-sessions"
        '';
      }))
    ];

    # Cursor for XWayland and other non-Wayland-native clients.
    environment.sessionVariables = {
      XCURSOR_THEME = themeCfg.cursorTheme;
      XCURSOR_SIZE = toString themeCfg.cursorSize;
    };

    # GTK applications get their fallback cursor from the icon theme.
    xdg.icons.fallbackCursorThemes = [ themeCfg.cursorTheme ];

    # Event sounds and the sound theme for GTK apps.
    xdg.sounds.enable = true;

    # Defaults live in the dconf file-db; user values normally take priority.
    # The icon theme is locked so an old user-level icon-theme cannot hide
    # Papirus. gtk-theme stays unlocked because Noctalia's GTK template sets
    # it to adw-gtk3 / adw-gtk3-dark as the theme mode changes.
    programs.dconf.enable = true;
    programs.dconf.profiles.user.databases = [
      {
        settings = {
          "org/gnome/desktop/interface" = {
            gtk-theme = themeCfg.gtkTheme;
            icon-theme = themeCfg.iconTheme;
            cursor-theme = themeCfg.cursorTheme;
            cursor-size = lib.gvariant.mkInt32 themeCfg.cursorSize;
            color-scheme = themeCfg.colorScheme;
            # No static accent: Noctalia's generated GTK CSS supplies the
            # wallpaper-derived one.
            font-name = "${themeCfg.uiFont} ${toString themeCfg.uiFontSize}";
            document-font-name = "${themeCfg.uiFont} ${toString themeCfg.uiFontSize}";
            monospace-font-name = "${themeCfg.monoFont} ${toString themeCfg.monoFontSize}";
            # Enable shell/GTK animations.
            enable-animations = true;
          };
        };
        locks = [ "/org/gnome/desktop/interface/icon-theme" ];
      }
    ];
  };
}
