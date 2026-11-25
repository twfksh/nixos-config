{
  # Host-level desktop selection. This is a flake-parts option (like
  # `identity`), so the chosen sessions are read once and handed to the
  # modules that need them.

  lib,
  ...
}:

{
  options.my.desktop = lib.mkOption {
    type = lib.types.submodule {
      options = {
        sessions = lib.mkOption {
          type = lib.types.listOf (lib.types.enum [ "cosmic" ]);
          description = ''
            Desktop sessions to install. New sessions can be added here once
            their own aspect exists.
          '';
          example = [ "cosmic" ];
        };
      };
    };
  };

  config.my.desktop = {
    sessions = [ "cosmic" ];
  };
}
