{
  # Paths to the plain dotfiles kept under dots/. Declared here rather than in
  # a feature so any feature can read them without pulling in an unrelated
  # aspect such as `impure`.

  config,
  lib,
  ...
}:
{
  options.dotsDir = lib.mkOption {
    type = lib.types.str;
    default = "${../../dots}";
    description = "Pure path to dots/, shared with hjem-impure relinking.";
  };

  options.dotsDirImpure = lib.mkOption {
    type = lib.types.str;
    default = "/home/${config.identity.username}/nixos-config/dots";
    description = ''
      Writable checkout path of dots/, used by hjem-impure to relink plain
      config files back into the repository.
    '';
  };
}
