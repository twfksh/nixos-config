{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:denful/import-tree";

    # Per-user configuration (currently the Ghostty terminal). Inputs follow
    # the system nixpkgs so packages and options stay in lockstep.
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wrapper-modules.url = "github:nix-community/nix-wrapper-modules";

    # AppImage installer/manager, pinned to a release tag. `follows` keeps its
    # GTK/libadwaita build on the same nixpkgs as the rest of the system.
    app-manager = {
      url = "github:kem-a/AppManager/v3.8.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.flake-parts.flakeModules.modules
        (inputs.import-tree ./modules)
        (inputs.import-tree ./system)
      ];
    };
}
