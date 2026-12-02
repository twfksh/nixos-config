{
  # fooyin is the Qt6 music player. nixpkgs builds it with FFmpeg, TagLib and
  # the PipeWire/Pulse/ALSA backends, so it plays through the session's
  # PipeWire server unchanged. Its own settings live in ~/.config/fooyin and
  # are not declared here.
  #
  # Qt apps follow the wallpaper palette through KColorScheme; see
  # modules/features/theming.nix and modules/features/noctalia/config.toml.

  config,
  ...
}:
let
  identity = config.identity;
in
{
  flake.modules.nixos.fooyin = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.fooyin ];

    # Audio files open in fooyin from Luciole and anything else that asks for
    # the default handler. Video containers are deliberately left alone.
    hjem.users.${identity.username}.xdg.mime-apps.default-applications = {
      "audio/mpeg" = [ "org.fooyin.fooyin.desktop" ];
      "audio/mp4" = [ "org.fooyin.fooyin.desktop" ];
      "audio/aac" = [ "org.fooyin.fooyin.desktop" ];
      "audio/flac" = [ "org.fooyin.fooyin.desktop" ];
      "audio/x-flac" = [ "org.fooyin.fooyin.desktop" ];
      "audio/ogg" = [ "org.fooyin.fooyin.desktop" ];
      "audio/x-vorbis+ogg" = [ "org.fooyin.fooyin.desktop" ];
      "audio/wav" = [ "org.fooyin.fooyin.desktop" ];
      "audio/x-wav" = [ "org.fooyin.fooyin.desktop" ];
      "audio/opus" = [ "org.fooyin.fooyin.desktop" ];
      "audio/x-m4a" = [ "org.fooyin.fooyin.desktop" ];
      "audio/x-ape" = [ "org.fooyin.fooyin.desktop" ];
      "audio/x-wavpack" = [ "org.fooyin.fooyin.desktop" ];
    };
  };

}
