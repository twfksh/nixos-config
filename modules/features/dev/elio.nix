{
  # Elio is the terminal file manager, installed per-user so it can find its
  # optional preview tools without putting them in the system profile.
  # `file`, jq, fd, ripgrep, fzf and unzip already come from cli-tools.nix. Elio is
  # not in nixpkgs; the pin in .tack/pins.toml builds it from upstream's own
  # derivation. There is no Noctalia community template for it, so its palette
  # comes from the hand-edited transparent theme in dots/elio/theme.toml.

  config,
  inputs,
  ...
}:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{
  flake.modules.nixos.elio = { pkgs, ... }: {
    hjem.users.${identity.username} = {
      xdg.config.files."elio".source = dots + "/elio";

      packages = [
        # Upstream's derivation only passes zstd, but rusqlite's `bundled` feature
        # is a no-op on Linux (`libsqlite3-sys?/bundled` refers to the wasm-only
        # optional dependency), so the crate links the system libsqlite3.
        (inputs.elio.packages.${pkgs.stdenv.hostPlatform.system}.elio.overrideAttrs (old: {
          buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.sqlite ];
        }))
        # `gio`: elio opens files with `gio open` when it exists and only falls
        # back to `xdg-open`. Rex panes inherit the long-lived rex server's boot
        # environment, which has no WAYLAND_DISPLAY, so xdg-open fails with exit
        # 3. gio launches through the XDG desktop portal and works regardless.
        pkgs.glib
        pkgs._7zz-rar # archives, comic books and RAR
        pkgs.poppler-utils # PDF page previews
        pkgs.ffmpeg-headless # media metadata, thumbnails, extra image formats
        pkgs.resvg # SVG previews
        pkgs.imagemagick # `magick`: SVG fallback when resvg cannot render it
        pkgs.libarchive # `bsdtar`: rare archive formats and ISO fallback
        pkgs.cdrkit # `isoinfo`: additional ISO listing fallback
        pkgs.unrar # RAR/CBR fallback (unfree; `_7zz-rar` already has RAR)
        pkgs.zoxide # `z`: jump from directory history
      ];
    };
  };
}
