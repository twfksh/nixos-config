{
  # Monstar is installed for every session and is the default for
  # "open terminal here" in desktop applications. Its config is kept in
  # dots/terminal/config so it can be edited and hot-reloaded; Monstar reads
  # it from ~/.config/monstar/config. The separate terminfo derivation puts
  # its entry in the profile so curses apps (vim, less, ...) work.

  config,
  inputs,
  ...
}:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{

  flake.modules.nixos.terminal =
    { pkgs, ... }:
    let
      monstar = inputs.monstar.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      environment.systemPackages = [
        monstar
        monstar.terminfo
      ];

      # The terminal used by "open terminal here" in desktop apps.
      xdg.terminal-exec = {
        enable = true;
        settings.default = [ "dev.rockorager.monstar.desktop" ];
      };

      hjem.users.${identity.username}.xdg.config.files = {
        "monstar/config".source = dots + "/terminal/config";
      };
    };

}
