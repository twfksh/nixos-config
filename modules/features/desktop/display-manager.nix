{
  # Noctalia Greeter on greetd replaces ly. greetd takes over the
  # display-manager alias, lists the Mango Wayland session from
  # `services.displayManager.sessionData`, and Noctalia can sync the desktop
  # wallpaper, palette and layout to the login screen.
  #
  # Keep a TTY open for the first switch: switching display managers can stop
  # the graphical login immediately.

  config,
  ...
}:
let
  identity = config.identity;
  themeCfg = config.theme;
in
{
  flake.modules.nixos.display-manager = { pkgs, config, ... }: {
    services.displayManager.noctalia-greeter = {
      enable = true;

      # Match the desktop cursor/theme installed by modules/features/system/theming.nix.
      cursorTheme = {
        package = pkgs.yaru-theme;
        name = "Yaru";
      };

      # The constrained appearance sync runs through pkexec. Allowing the
      # login user here avoids an admin prompt every time Noctalia's
      # greeter_sync auto-sync fires.
      passwordlessSyncUsers = [ identity.username ];

      settings = {
        session.default = "Mango";
        user.default = identity.username;
        keyboard.layout = "us";
        clock.enabled = true;

        # The greeter runs as its own greetd user before login, so it does not
        # read the desktop shell's config. Pin the Synced scheme so it uses the
        # palette/wallpaper/font that greeter_sync copies from Noctalia instead
        # of falling back to the built-in Noctalia scheme, and hide the brand
        # logo (a UI element, not part of the wallpaper).
        appearance = {
          scheme = "Synced";
          theme_mode = "dark";
          font_family = themeCfg.shellFont;
          hide_logo = true;
        };
      };
    };

    # The nixpkgs greeter module (unlike the upstream project module) does not
    # export the session-desktop directory. Without this, greetd's greeter
    # cannot discover Mango in /run/current-system/sw/share.
    systemd.services.greetd.environment.XDG_DATA_DIRS =
      "${config.services.displayManager.sessionData.desktops}/share:/run/current-system/sw/share";
  };
}
