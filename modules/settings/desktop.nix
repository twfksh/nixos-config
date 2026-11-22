{
  # Host-level desktop selection. These are flake-parts options (like
  # `identity`), so the chosen values are read once and handed to the modules
  # that need them, instead of being recomputed inside the NixOS module system.

  lib,
  ...
}:

{
  options.my.desktop = lib.mkOption {
    type = lib.types.submodule {
      options = {
        sessions = lib.mkOption {
          type = lib.types.listOf (
            lib.types.enum [
              "gnome"
              "hyprland"
            ]
          );
          description = ''
            Desktop sessions to install. Listing more than one is supported:
            the login manager offers each of them, so a new session can be
            tried without giving up the old one.
          '';
          example = [
            "hyprland"
            "gnome"
          ];
        };

        displayManager = lib.mkOption {
          type = lib.types.enum [
            "gdm"
            "noctalia-greeter"
          ];
          description = ''
            Login manager. `noctalia-greeter` runs on greetd.
          '';
        };
      };
    };
  };

  config.my.desktop = {
    sessions = [
      "gnome"
      "hyprland"
    ];
    displayManager = "gdm";
  };
}
