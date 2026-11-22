{ config, ... }:
let
  identity = config.identity;
in
{

  flake.modules.nixos.docker = { ... }: {
    # Rootless Docker: a per-user dockerd managed by a systemd user service.
    # It starts on login and stops at logout (no linger).
    virtualisation.docker.rootless = {
      enable = true;
      # Fallback for shells: unix://$XDG_RUNTIME_DIR/docker.sock.
      setSocketVariable = true;
    };

    # GUI apps and IDEs launched outside a login shell need DOCKER_HOST at
    # session level too. The UID comes from the shared identity option, so this
    # aspect has no dependency on the users aspect.
    environment.sessionVariables.DOCKER_HOST =
      "unix:///run/user/${toString identity.uid}/docker.sock";
  };

}
