{
  # Hjem links read-only store paths into the home directory. hjem-impure turns
  # those links into writable copies on demand and relinks the plain config
  # files kept beside their feature modules back into this repo, so edits are
  # live and git-visible without a rebuild.

  config,
  inputs,
  lib,
  ...
}:
let
  identity = config.identity;
in
{
  options.dotsDir = lib.mkOption {
    type = lib.types.str;
    default = "${./.}";
    description = "Pure path to modules/features, shared with hjem-impure relinking.";
  };

  config = {
    flake.modules.nixos.impure = {
      hjem.extraModules = [ inputs.hjem-impure.hjemModules.default ];
      hjem.users.${identity.username}.impure = {
        enable = true;
        dotsDir = config.dotsDir;
        dotsDirImpure = "/home/toufiq/nixos-config/modules/features";
      };
    };
  };
}
