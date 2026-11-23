{
  # Appearance shared by every session: GTK theme, icons, cursors, fonts and
  # the sound theme name. GNOME-only settings (Shell, mutter, the dock, window
  # decorations) live in `desktop/gnome.nix`.

  self,
  inputs,
  ...
}:

{
  flake.modules.nixos.theming = { pkgs, lib, ... }: {
    # Yaru (Ubuntu's theme) for GTK, icons, cursors and sounds.
    environment.systemPackages = with pkgs; [
      # yaru-theme ships a "Yaru session" .desktop file, which GDM would list
      # next to GNOME. Strip it so the login screen only offers real sessions.
      (yaru-theme.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          rm -rf "$out/share/wayland-sessions"
        '';
      }))
    ];

    # Cursor for XWayland and other non-GNOME clients.
    environment.sessionVariables = {
      XCURSOR_THEME = "Yaru";
      XCURSOR_SIZE = "24";
    };

    # Defaults for GTK applications in any session. These live in the dconf
    # file-db, so values set by the user still take priority.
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
            # Disable shell/GTK animations for a snappier feel.
            enable-animations = false;
          };
        };
      }
    ];
  };
}
