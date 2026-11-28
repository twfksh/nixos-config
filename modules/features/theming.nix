{
  # Appearance shared by every session: GTK theme, icons, cursors, fonts and
  # the sound theme name.

  self,
  inputs,
  ...
}:

{
  flake.modules.nixos.theming = { pkgs, lib, ... }: {
    # Yaru (Ubuntu's theme) for GTK, icons, cursors and sounds.
    environment.systemPackages = with pkgs; [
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

    # Defaults are stored in the dconf file-db, so values set by the user
    # still take priority.
    programs.dconf.enable = true;
    programs.dconf.profiles.user.databases = [
      {
        settings = {
          "org/gnome/desktop/interface" = {
            gtk-theme = "Yaru-dark";
            icon-theme = "Yaru-dark";
            cursor-theme = "Yaru";
            cursor-size = lib.gvariant.mkInt32 24;
            color-scheme = "prefer-dark";
            accent-color = "orange";
            font-name = "Ubuntu Sans 11";
            document-font-name = "Ubuntu Sans 11";
            monospace-font-name = "JetBrains Mono 13";
            # Enable shell/GTK animations.
            enable-animations = true;
          };
        };
      }
    ];
  };
}
