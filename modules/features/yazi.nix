{
  # Yazi is the terminal file manager, installed per-user so it can find its
  # optional preview tools without putting them in the system profile.
  # `file`, jq, fd, ripgrep, fzf, chafa, p7zip and unar already come from
  # base.nix. The Noctalia community template "yazi" owns the color flavor;
  # see modules/features/noctalia/config.toml.

  config,
  ...
}:
let
  identity = config.identity;
in
{
  flake.modules.nixos.yazi = { pkgs, ... }: {
    hjem.users.${identity.username}.packages = [
      # RAR-capable archive preview and extraction.
      (pkgs.yazi.override { _7zz = pkgs._7zz-rar; })
      pkgs.ffmpeg-headless # video thumbnails
      pkgs.poppler-utils # PDF preview
      pkgs.imagemagick # font / HEIC / JPEG XL preview
      pkgs.resvg # SVG preview
      pkgs.zoxide # directory history
      pkgs.wl-clipboard # Wayland clipboard
      pkgs.mediainfo # "Show media info" opener
    ];
  };
}
