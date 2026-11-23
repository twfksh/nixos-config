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
          type = lib.types.listOf (lib.types.enum [ "gnome" ]);
          description = ''
            Desktop sessions to install. New sessions can be added here once
            their own aspect exists.
          '';
          example = [ "gnome" ];
        };

        displayManager = lib.mkOption {
          type = lib.types.enum [ "gdm" ];
          description = "Login manager.";
        };
      };
    };
  };

  config.my.desktop = {
    sessions = [ "gnome" ];
    displayManager = "gdm";
  };
}
