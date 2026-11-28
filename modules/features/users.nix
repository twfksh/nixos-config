{ inputs, config, ... }:
let
  identity = config.identity;
in
{

  # The user aspect owns the system user and Hjem's file management. Features
  # publish their per-user files and packages by writing
  # hjem.users.<username> directly; there is no separate home-module registry.
  flake.modules.nixos.users = { pkgs, ... }: {
    imports = [ inputs.hjem.nixosModules.default ];

    users.users.${identity.username} = {
      isNormalUser = true;
      uid = identity.uid;
      description = identity.fullName;
      extraGroups = [
        "networkmanager"
        "wheel"
        "uinput"
      ];
      shell = pkgs.zsh;
    };

    # Hjem links files from the manifest and installs user packages through
    # users.users.<username>.packages, so they land in the regular per-user
    # profile (/etc/profiles/per-user/<username>).
    hjem.users.${identity.username} = {
      enable = true;

      # The migration from Home Manager left symlinks Hjem did not create
      # (pointing at home-manager-files), and Zed rewrites settings.json at
      # runtime. Without clobber, activation aborts and no files are linked,
      # which leaves Mango without ~/.config/mango/config.conf.
      clobberFiles = true;
    };
  };

}
