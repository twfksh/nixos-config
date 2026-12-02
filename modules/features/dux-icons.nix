{
  # Dux Icons is a generated icon theme: Noctalia's community template writes
  # the shell palette to a file and runs `dux-icons` on palette changes. It is
  # not in our pinned nixpkgs, so build the upstream source directly.

  inputs,
  ...
}: {
  flake.modules.nixos.duxIcons = { pkgs, ... }: let
    duxIcons = pkgs.stdenv.mkDerivation {
      pname = "dux-icons";
      version = "1.0.0";
      src = inputs.dux-icons;
      nativeBuildInputs = [ pkgs.python3 ];

      # Upstream's first make target is `install`, so the generic build
      # phase would install into $HOME instead of the Nix output.
      dontBuild = true;

      # Upstream's Makefile installs bin/dux-icons as a symlink to the
      # generator script and copies its src/ and index.theme.in beside it.
      installPhase = ''
        runHook preInstall
        make install PREFIX=$out
        runHook postInstall
      '';
      postFixup = ''
        patchShebangs $out
      '';

      meta = {
        description = "Icon theme generated from your colors";
        homepage = "https://github.com/duxlabs-dev/dux-icons";
        license = pkgs.lib.licenses.mit;
        mainProgram = "dux-icons";
      };
    };
  in {
    environment.systemPackages = [ duxIcons ];
  };
}
