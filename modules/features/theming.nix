{
  # Appearance shared by every session: GTK theme, icons, cursors, fonts and
  # the sound theme name. GTK colors follow Noctalia's wallpaper palette; see
  # apps/noctalia/config.toml for its gtk3/gtk4 and Thunar templates.

  self,
  inputs,
  ...
}:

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
      XCURSOR_THEME = "Yaru";
      XCURSOR_SIZE = "24";
    };

    # GTK applications get their fallback cursor from the icon theme.
    xdg.icons.fallbackCursorThemes = [ "Yaru" ];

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
            gtk-theme = "adw-gtk3-dark";
            icon-theme = "Papirus-Dark";
            cursor-theme = "Yaru";
            cursor-size = lib.gvariant.mkInt32 24;
            color-scheme = "prefer-dark";
            # No static accent: Noctalia's generated GTK CSS supplies the
            # wallpaper-derived one.
            font-name = "Ubuntu Sans 11";
            document-font-name = "Ubuntu Sans 11";
            monospace-font-name = "JetBrainsMono Nerd Font 13";
            # Enable shell/GTK animations.
            enable-animations = true;
          };
        };
        locks = [ "/org/gnome/desktop/interface/icon-theme" ];
      }
    ];
  };
}
