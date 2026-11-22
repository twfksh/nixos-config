{ inputs, config, ... }:
let
  identity = config.identity;
in
{

  # The user aspect owns both the system user and Home Manager. Features publish
  # their Home Manager half through home-manager.sharedModules, so the host's
  # import list in system/configuration.nix remains the only wiring needed.
  flake.modules.nixos.users = { pkgs, ... }: {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    users.users.${identity.username} = {
      isNormalUser = true;
      uid = identity.uid;
      description = identity.fullName;
      extraGroups = [ "networkmanager" "wheel" "uinput" ];
      shell = pkgs.zsh;
    };

    home-manager = {
      # Build user packages with the system nixpkgs and install them through
      # users.users.<username>.packages instead of a separate nixpkgs instance.
      useGlobalPkgs = true;
      useUserPackages = true;

      # Move pre-existing files aside instead of failing activation.
      backupFileExtension = "hm-backup";

      users.${identity.username} = {
        # Matches the system install date. Home Manager state versions are
        # independent of nixpkgs and should not be bumped on upgrades.
        home.stateVersion = "26.05";
      };
    };
  };

}
