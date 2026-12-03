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
      { ... }:
      {
        imports = [
          pins.flake-parts.flakeModules.modules
          (pins.import-tree ./modules)
          (pins.import-tree ./hosts)
        ];
      }
    );
}
