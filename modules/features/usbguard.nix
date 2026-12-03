{
  # USBGuard is the USB authorization framework: the daemon decides whether a
  # plugged device may enumerate. usbguard-tui is the terminal front end for it
  # (from NUR, not nixpkgs) and is the only way to manage the rules from the
  # desktop, so both live in this aspect.
  #
  # Boot safety: `presentDevicePolicy = "keep"` leaves whatever is already
  # attached alone, so the internal keyboard and touchpad are never
  # re-evaluated. The built-in policy blocks anything plugged in after the
  # daemon starts until a rule allows it.

  config,
  inputs,
  ...
}:
let
  identity = config.identity;
in
{
  flake.modules.nixos.usbguard = { pkgs, lib, ... }: {
    services.usbguard = {
      enable = true;
      presentDevicePolicy = "keep";
      implicitPolicyTarget = "block";
    };

    hjem.users.${identity.username}.packages =
      let
        tui = inputs.nur.legacyPackages.${pkgs.stdenv.hostPlatform.system}.repos.anotherhadi.usbguard-tui;

        # pkexec clears the environment, and the TUI looks up `usbguard` and
        # `systemctl` by name, so give root a PATH that finds both.
        rootPath = lib.makeBinPath [
          pkgs.usbguard
          pkgs.systemd
          pkgs.coreutils
        ];

        privileged = pkgs.writeShellScriptBin "usbguard-tui-root" ''
          export PATH=${rootPath}
          exec ${tui}/bin/usbguard-tui "$@"
        '';
      in
      [
        tui
        (pkgs.makeDesktopItem {
          name = "usbguard-tui";
          desktopName = "USBGuard";
          comment = "Manage USB device authorization rules";
          # xdg-terminal-exec resolves the session terminal (monstar, via its
          # X-TerminalArgExec=-e) from xdg.terminal-exec. pkexec must be the
          # setuid wrapper in /run/wrappers; the store path is not setuid and
          # polkit refuses it.
          exec = "xdg-terminal-exec /run/wrappers/bin/pkexec ${privileged}/bin/usbguard-tui-root";
          terminal = false;
          categories = [
            "Settings"
            "System"
          ];
          keywords = [
            "usb"
            "usbguard"
            "security"
            "devices"
            "rules"
          ];
        })
      ];
  };
}
