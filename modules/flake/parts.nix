{
  # Flake-wide settings. Every flake.modules.nixos.<name> is also exposed as
  # aspects.<name>, so hosts pick bundles/aspects instead of maintaining
  # hand-written imports lists. The `key` imports deduplicate repeated aspects.
  inputs,
  config,
  lib,
  ...
}: {
  imports = [ inputs.flake-parts.flakeModules.modules ];

  options.flake.lib = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.raw;
    default = {};
  };

  config._module.args.aspects = lib.mapAttrs (name: module: {
    key = "nixos-config#aspects.${name}";
    imports = [ module ];
  }) config.flake.modules.nixos;
}
