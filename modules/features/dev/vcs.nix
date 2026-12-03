{ config, ... }:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{

  flake.modules.nixos.vcs = { pkgs, lib, ... }: {
    hjem.users.${identity.username} = {
      packages = [
        pkgs.lazygit
        pkgs.jujutsu
      ];

      xdg.config.files = {
        "git/config".text = lib.generators.toGitINI {
          user = {
            name = identity.fullName;
            email = identity.email;
          };
          "credential \"https://github.com\"".helper = [
            ""
            "!${pkgs.gh}/bin/gh auth git-credential"
          ];
          "credential \"https://gist.github.com\"".helper = [
            ""
            "!${pkgs.gh}/bin/gh auth git-credential"
          ];
        };

        "jj/config.toml".text = ''
          [user]
          name = "${identity.fullName}"
          email = "${identity.email}"
        '';

        "lazygit/config.yml".source = dots + "/lazygit/config.yml";
      };
    };
  };

}
