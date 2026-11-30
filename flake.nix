{
  # Inputs are pinned by tack in .tack/pins.toml + pins.lock.json. There are
  # deliberately no flake inputs here: `import ./.tack` resolves the pins.
  outputs =
    inputs@{ ... }:
    let
      pins = (import ./.tack) {
        overrides = inputs.tackOverrides or { };
      };
    in
    pins.flake-parts.lib.mkFlake { inputs = inputs // pins; } (
      {
        config,
        self,
        aspects,
        ...
      }:
      {
        imports = [
          pins.flake-parts.flakeModules.modules
          (pins.import-tree ./modules)
          (pins.import-tree ./systems)
        ];

        config.flake.nixosConfigurations.laptop-x1c7 =
          (import ./lib/mksystem.nix {
            nixpkgs = pins.nixpkgs;
            systemModules = config.flake.modules.nixos;
            inherit self aspects;
            inputs = inputs // pins;
          }) "laptop-x1c7" { hardware = "laptop-x1c7"; };
      }
    );
}
