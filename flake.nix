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

    # Wayland terminal used by the Hyprland session. Pinned to a release tag
    # rather than `main`: the package builds Zig and libghostty from source, so
    # an unpinned input would recompile on every flake update. `follows` keeps
    # zig_0_17 coming from the system nixpkgs.
    monstar = {
      url = "github:rockorager/monstar/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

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
