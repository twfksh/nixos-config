{
  # Hjem links read-only store paths into the home directory. hjem-impure turns
  # those links into writable copies on demand and relinks the plain config
  # files under dots/ back into this repo, so edits are live and git-visible
  # without a rebuild.
  #
  # The service below runs after every Hjem activation, including the one a
  # nixos-rebuild switch triggers, so the writable state is restored without a
  # manual `hjem-impure` call.

  config,
  inputs,
  ...
}:
let
  identity = config.identity;
  dotsDir = config.dotsDir;
  dotsDirImpure = config.dotsDirImpure;
in
{
  flake.modules.nixos.impure = { config, pkgs, ... }: {
    hjem.extraModules = [ inputs.hjem-impure.hjemModules.default ];
    hjem.users.${identity.username}.impure = {
      enable = true;
      inherit dotsDir dotsDirImpure;
    };

    systemd.services."hjem-impure@${identity.username}" = {
      description = "Make Hjem links writable and relink dots";
      after = [ "hjem-activate@${identity.username}.service" ];
      requires = [ "hjem-activate@${identity.username}.service" ];
      wantedBy = [
        "multi-user.target"
        "sysinit-reactivation.target"
      ];
      path = [
        pkgs.coreutils
        pkgs.gnused
      ];
      environment = {
        HOME = "/home/${identity.username}";
        XDG_STATE_HOME = "/home/${identity.username}/.local/state";
      };
      serviceConfig = {
        Type = "oneshot";
        User = identity.username;
        ExecStart = "${config.hjem.users.${identity.username}.impure.script}/bin/hjem-impure";
      };
    };
  };
}
