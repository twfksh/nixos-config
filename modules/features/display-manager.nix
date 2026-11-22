{
  # The login manager is independent of the session choice: both GDM and
  # noctalia-greeter list every installed Wayland session.
  #
  # Note: GDM lives here rather than in `desktop/gnome.nix` so that it survives
  # removing the GNOME session.

  self,
  inputs,
  config,
  ...
}:

let
  inherit (config.my.desktop) displayManager;
in
{
  flake.modules.nixos.displayManager =
    { lib, pkgs, ... }:
    {
      services.displayManager.gdm.enable = lib.mkIf (displayManager == "gdm") true;

      # noctalia-greeter enables greetd and points greetd's default session at
      # the greeter. The greetd module creates the `greeter` user it needs.
      services.displayManager.noctalia-greeter = lib.mkIf (displayManager == "noctalia-greeter") {
        enable = true;

        settings.keyboard.layout = "us";

        # Match the system cursor (Yaru) instead of the greeter using the stock
        # Adwaita one. The path is only passed to the greeter when a package is
        # set, so the theme name alone is not enough.
        cursorTheme = {
          package = pkgs.yaru-theme;
          name = "Yaru";
        };
      };
    };
}
