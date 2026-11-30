{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:denful/import-tree";

    # Per-user files and packages. The users aspect imports Hjem's NixOS
    # module; feature aspects write hjem.users.<username>.* directly.
    hjem = {
      url = "github:feel-co/hjem";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Turns Hjem's read-only links into writable copies and relinks the plain
    # config files kept beside their feature modules back into this repo.
    hjem-impure = {
      url = "github:Rexcrazy804/hjem-impure";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.hjem.follows = "hjem";
    };

    # MangoWM, pinned to the upstream 0.19.3 tag. The pinned nixpkgs still has
    # 0.18.6; `follows` keeps the build on the system nixpkgs, which provides
    # the wlroots_0_20 it needs.
    mangowm = {
      url = "github:mangowm/mango/0.19.3";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Monstar is not packaged in nixpkgs. Pin it to a release tag and keep its
    # Zig build on the same nixpkgs as the rest of the system.
    monstar = {
      url = "github:rockorager/monstar/v1.4.1";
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
        (inputs.import-tree ./hosts)
      ];
    };
}
