{
  # Rex is the terminal multiplexer monstar panes run in. The official NixOS
  # module is used instead of a profile install so the binary, terminfo,
  # SSH fallback and server units all come from the same pinned release.
  #
  # The login-server mode is the only module mode whose per-account server
  # runs as ${identity.username}: a shared server would run every pane as the
  # `rex` system account and lose the user's home and dotfiles. Local `rex`
  # commands autostart the same personal server the login server attaches to,
  # so local monstar sessions and remote ones are one server.
  #
  # The login socket stays root-only; only the Tailscale principal is listed.
  # Linger keeps the account server alive while logged out, which remote
  # connections need.
  #
  # The official NixOS module only ships the system-level login server; the
  # personal server is part of its home-manager module, which Hjem replaces.
  # Define it here so `monstar --rex local` finds its socket after boot
  # instead of needing a prior `rex` command to autostart it.

  config,
  inputs,
  ...
}:
let
  identity = config.identity;
in
{
  flake.modules.nixos.rex =
    { pkgs, ... }:
    let
      rex = inputs.rex.packages.${pkgs.stdenv.hostPlatform.system}.rex;
    in
    {
      imports = [ inputs.rex.nixosModules.default ];

      services.rex.loginServer = {
        enable = true;
        socketActivation = true;
        accounts.${identity.username}.principals = [ "tailscale:twfksh@github" ];
        # Nothing else on this host serves HTTPS to the tailnet, so use 443 and
        # keep the URL portless (the CLI's 10s budget is spent on 443 first).
        tailscaleServe = {
          enable = true;
          httpsPort = 443;
        };
      };

      # The account's own server, mirroring Rex's home-manager module. It uses
      # the default socket under $XDG_RUNTIME_DIR, so every rex command and
      # monstar attach to the same server. No --listen or --state-dir: those
      # would hide it from `rex server status` and `rex server stop`.
      systemd.user.services.rex = {
        description = "Rex Server";
        wantedBy = [ "default.target" ];
        after = [ "network-online.target" ];
        environment = {
          # The user service does not inherit session variables, and the
          # server needs xterm-rex for itself and the programs it starts.
          TERMINFO_DIRS = "${rex}/share/terminfo:";
          GODEBUG = "";
          REX_CGROUP_DELEGATED = "1";
        };
        serviceConfig = {
          Type = "notify";
          NotifyAccess = "main";
          ExecStart = "${rex}/bin/rex server run";
          Restart = "on-failure";
          RestartSec = 5;
          # Terminals run login shells, which exit on SIGTERM; stop only the
          # server so it can save sessions without closing their programs.
          KillMode = "mixed";
          OOMPolicy = "continue";
          OOMScoreAdjust = 0;
          # Lets the server give each terminal its own cgroup.
          Delegate = true;
          DelegateSubgroup = "server";
        };
      };

      users.users.${identity.username}.linger = true;
    };
}
