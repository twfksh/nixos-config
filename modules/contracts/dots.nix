{
  # Paths to the plain config files kept beside the feature modules. Declared
  # here rather than in a feature so any feature can read them without also
  # pulling in an unrelated aspect such as `impure`.

  config,
  lib,
  ...
}:
{
  options.dotsDir = lib.mkOption {
    type = lib.types.str;
    default = "${../features}";
    description = "Pure path to modules/features, shared with hjem-impure relinking.";
  };

  options.dotsDirImpure = lib.mkOption {
    type = lib.types.str;
    default = "/home/${config.identity.username}/nixos-config/modules/features";
    description = ''
      Writable checkout path of modules/features, used by hjem-impure to
      relink plain config files back into the repository.
    '';
  };
}
