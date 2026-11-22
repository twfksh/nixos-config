{
  # The GNOME session. Everything here disappears when GNOME is dropped from
  # `my.desktop.sessions`; appearance settings that other sessions also use are
  # in `theming.nix`.

  self,
  inputs,
  ...
}:

{
  flake.modules.nixos.desktop-gnome = { pkgs, lib, ... }: {
    services.desktopManager.gnome.enable = true;

    # Trim a few unused GNOME default apps.
    environment.gnome.excludePackages = with pkgs; [
      # Docs and onboarding
      gnome-user-docs
      yelp
      gnome-tour
      # Redundant with Firefox
      epiphany
      # Replaced by Celluloid below
      showtime
      # Replaced by Resources below
      gnome-system-monitor
      # Unused
      gnome-maps
      gnome-connections
      # Replaced by Ghostty
      gnome-console
    ];

    # Process/resource monitor and video player to replace the removed GNOME
    # apps above.
    environment.systemPackages = with pkgs; [
      resources
      celluloid
      gnomeExtensions.user-themes
      gnomeExtensions.rounded-window-corners-reborn
      gnomeExtensions.dash-to-dock
    ];

    # System-wide defaults. These live in the dconf file-db, so values set by
    # the user in GNOME Settings/Tweaks still take priority.
    programs.dconf.profiles.user.databases = [
      {
        settings = {
          "org/gnome/desktop/sound" = {
            theme-name = "Yaru";
            input-feedback-sounds = true;
          };

          "org/gnome/desktop/wm/preferences" = {
            button-layout = ":minimize,maximize,close";
            titlebar-font = "Ubuntu Sans Bold 11";
            # Fixed workspace count; only honoured while dynamic-workspaces
            # (org/gnome/mutter) is disabled.
            num-workspaces = lib.gvariant.mkInt32 4;
          };

          "org/gnome/mutter" = {
            dynamic-workspaces = false;
          };

          # GNOME Shell (top bar, overview, lock screen) theming needs the
          # User Themes extension, since Shell has no built-in theme setting.
          "org/gnome/shell" = {
            enabled-extensions = [
              "user-theme@gnome-shell-extensions.gcampax.github.com"
              "rounded-window-corners@fxgn"
              "dash-to-dock@micxgx.gmail.com"
            ];
          };

          "org/gnome/shell/extensions/user-theme" = {
            name = "Yaru-dark";
          };

          # Ubuntu-style dock: bottom, smart auto-hide. Replaces the Overview dash.
          "org/gnome/shell/extensions/dash-to-dock" = {
            dock-position = "BOTTOM";
            dock-fixed = false;
            extend-height = false;
            autohide = true;
            intellihide = true;
            intellihide-mode = "ALL_WINDOWS";
            dash-max-icon-size = lib.gvariant.mkInt32 40;
            click-action = "minimize";
            isolate-workspaces = true;
            show-trash = false;
            show-mounts = false;
            transparency-mode = "DEFAULT";
          };

          # This machine is reached remotely over Tailscale, so it must stay
          # awake. Left alone, gsd-power requests suspend after 15 minutes idle
          # on AC and both tailscaled and the SSH server become unreachable from
          # outside the LAN. Screen blanking and the lock screen are
          # intentionally left at their defaults.
          "org/gnome/settings-daemon/plugins/power" = {
            sleep-inactive-ac-type = "nothing";
          };

          # GNOME no longer ships a terminal shortcut, so bind Ctrl+Alt+T.
          # GNOME always uses Ghostty, even when another session prefers a
          # different terminal.
          "org/gnome/settings-daemon/plugins/media-keys" = {
            custom-keybindings = [
              "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal/"
            ];
          };
          "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal" = {
            name = "Terminal";
            command = "${lib.getExe pkgs.ghostty}";
            binding = "<Control><Alt>t";
          };
        };
      }
    ];
  };
}
