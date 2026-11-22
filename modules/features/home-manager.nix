{
  self,
  inputs,
  config,
  lib,
  ...
}:
let
  identity = config.identity;
  inherit (config.my.desktop) sessions;
in
{

  flake.modules.nixos.homeManager = { ... }: {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      # Build user packages with the system nixpkgs and install them through
      # users.users.<username>.packages instead of a separate nixpkgs instance.
      useGlobalPkgs = true;
      useUserPackages = true;

      # Move pre-existing files aside instead of failing activation.
      backupFileExtension = "hm-backup";

      users.${identity.username} = {
        imports = [
          self.modules.homeManager.shell
          self.modules.homeManager.devel
          self.modules.homeManager.appManager
          self.modules.homeManager.terminal
          self.modules.homeManager.tmux
          self.modules.homeManager.zed
          self.modules.homeManager.vcs
          self.modules.homeManager.nvim
        ]
        ++ lib.optionals (builtins.elem "hyprland" sessions) [
          self.modules.homeManager.hyprland
          self.modules.homeManager.noctalia
        ];

        # Matches the system install date. Home Manager state versions are
        # independent of nixpkgs and should not be bumped on upgrades.
        home.stateVersion = "26.05";
      };
    };
  };

}
