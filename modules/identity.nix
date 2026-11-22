{ lib, ... }: {

  options.identity = lib.mkOption {
    type = lib.types.submodule {
      options = {
        username = lib.mkOption {
          type = lib.types.str;
          description = "Login name of the primary user.";
        };
        uid = lib.mkOption {
          type = lib.types.int;
          description = "UID of the primary user (also used for the rootless Docker socket).";
        };
        fullName = lib.mkOption {
          type = lib.types.str;
          description = "Display name of the primary user.";
        };
        email = lib.mkOption {
          type = lib.types.str;
          description = "Email address used for version control identity.";
        };
        hostname = lib.mkOption {
          type = lib.types.str;
          description = "Hostname of this machine.";
        };
      };
    };
  };

  config.identity = {
    username = "toufiq";
    uid = 1000;
    fullName = "Toufiq Shishir";
    email = "toufiqshishir@outlook.com";
    hostname = "toufiqspc";
  };

}
