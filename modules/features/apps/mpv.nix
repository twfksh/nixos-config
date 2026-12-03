{
  # mpv is the default video player. It runs natively on Wayland with GPU
  # output, and VA-API decoding uses the iHD driver installed in
  # hosts/toufiqspc/hardware.nix. Audio files stay with fooyin.

  config,
  ...
}:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{
  flake.modules.nixos.mpv = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.mpv ];

    hjem.users.${identity.username} = {
      xdg.config.files."mpv/mpv.conf".source = dots + "/mpv/mpv.conf";

      # Video containers open in mpv from Luciole and other apps that ask for
      # the default handler. Audio MIME types stay with fooyin.
      xdg.mime-apps.default-applications = {
        "video/mp4" = [ "mpv.desktop" ];
        "video/mp4v-es" = [ "mpv.desktop" ];
        "video/x-m4v" = [ "mpv.desktop" ];
        "video/x-matroska" = [ "mpv.desktop" ];
        "application/x-matroska" = [ "mpv.desktop" ];
        "video/webm" = [ "mpv.desktop" ];
        "video/quicktime" = [ "mpv.desktop" ];
        "video/x-msvideo" = [ "mpv.desktop" ];
        "video/avi" = [ "mpv.desktop" ];
        "video/x-avi" = [ "mpv.desktop" ];
        "video/vnd.avi" = [ "mpv.desktop" ];
        "video/mpeg" = [ "mpv.desktop" ];
        "video/x-mpeg2" = [ "mpv.desktop" ];
        "video/mp2t" = [ "mpv.desktop" ];
        "video/x-flv" = [ "mpv.desktop" ];
        "video/x-ms-wmv" = [ "mpv.desktop" ];
        "video/3gpp" = [ "mpv.desktop" ];
        "video/3gpp2" = [ "mpv.desktop" ];
        "video/ogg" = [ "mpv.desktop" ];
        "video/x-theora+ogg" = [ "mpv.desktop" ];
        "video/x-ogm+ogg" = [ "mpv.desktop" ];
        "video/divx" = [ "mpv.desktop" ];
        "application/vnd.rn-realmedia" = [ "mpv.desktop" ];
        "application/vnd.rn-realmedia-vbr" = [ "mpv.desktop" ];
      };
    };
  };
}
