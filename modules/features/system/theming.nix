{
  # Appearance shared by every session: GTK theme, icons, cursors, fonts and
  # the sound theme name. GTK and Qt/KDE colors follow Noctalia's wallpaper
  # palette; see dots/noctalia/config.toml for its gtk3/gtk4,
  # kcolorscheme and Luciole templates.

  config,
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
    #
    # Qt/KDE: plasma-integration provides the `kde` platform theme, which reads
    # the palette Noctalia merges into ~/.config/kdeglobals (KColorScheme) plus
    # the icons/fonts declared in /etc/xdg/kdeglobals below. That covers both
    # KDE-framework apps (Dolphin, Okular) and plain Qt apps (fooyin); kio
    # supplies the native KDE file dialogs and its worker plugins.
    environment.systemPackages = with pkgs; [
      papirus-icon-theme
      adw-gtk3
      kdePackages.plasma-integration
      kdePackages.kio
      # yaru-theme ships a "Yaru session" .desktop file, which the
      # display manager would otherwise list next to Mango. Strip it so only
      # real sessions are offered.
      (yaru-theme.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          rm -rf "$out/share/wayland-sessions"
        '';
      }))
    ];

    # Qt applications only find plugins installed in the profiles when the
    # NixOS Qt module is enabled: it exports QT_PLUGIN_PATH and QML2_IMPORT_PATH
    # for $profile/lib/qt-6/plugins. Setting a platform theme by hand without
    # this leaves plasma-integration's plugin invisible to the apps.
    qt.enable = true;

    # Cursor for XWayland and other non-Wayland-native clients. Fusion follows
    # the KColorScheme palette exactly, unlike the Adwaita/Breeze styles which
    # carry fixed colors of their own.
    environment.sessionVariables = {
      XCURSOR_THEME = themeCfg.cursorTheme;
      XCURSOR_SIZE = toString themeCfg.cursorSize;
      QT_QPA_PLATFORMTHEME = "kde";
      QT_STYLE_OVERRIDE = themeCfg.qtStyle;
      # Qt try the native Wayland plugin first and fall back to xcb (XWayland)
      # when it cannot connect. Without this, Qt apps stay on XWayland even
      # though qtbase ships libqwayland. NIXOS_OZONE_WL only covers Electron.
      QT_QPA_PLATFORM = "wayland;xcb";
    };

    # System-wide KDE defaults for the keys Noctalia does not write. Noctalia's
    # kcolorscheme template merges the palette (and ColorScheme=noctalia) into
    # the writable ~/.config/kdeglobals, which cascades over this file, so
    # palette changes keep working while icons/fonts stay declarative here.
    environment.etc."xdg/kdeglobals".text = ''
      [General]
      font=${themeCfg.uiFont},${toString themeCfg.uiFontSize},-1,5,50,0,0,0,0,0
      fixed=${themeCfg.monoFont},${toString themeCfg.monoFontSize},-1,5,50,0,0,0,0,0

      [Icons]
      Theme=${themeCfg.iconTheme}
    '';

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
