{
  lib,
  stdenv,
  fetchurl,
  unzip,
}:
let
  version = "1.001";
  openMono = fetchurl {
    url = "https://github.com/anomalyco/openmono/releases/download/v${version}/OpenMono-${version}.zip";
    hash = "sha256-lDK1CMseeoOSYmFuaWfFjNr88Y0e9tukbRGsNpVjdHc=";
  };
  openMonoNerd = fetchurl {
    url = "https://github.com/anomalyco/openmono/releases/download/v${version}/OpenMonoNerd-${version}.zip";
    hash = "sha256-HOQfwJ7BgCROzBwV0B2it1X+SRKMR5ZLiiPnYx3A5mc=";
  };
in
stdenv.mkDerivation {
  pname = "openmono";
  inherit version;

  # Upstream ships the compiled TTFs in release zips; the repository also
  # contains the website and specimen assets, so fetch only what is installed.
  srcs = [
    openMono
    openMonoNerd
  ];

  nativeBuildInputs = [ unzip ];

  unpackPhase = ''
    runHook preUnpack
    unzip -q ${openMono} -d .
    unzip -q ${openMonoNerd} -d .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/fonts/truetype/openmono
    cp OpenMono-${version}/ttf/*.ttf \
      OpenMonoNerd-${version}/ttf/*.ttf \
      $out/share/fonts/truetype/openmono/

    install -Dm644 OpenMono-${version}/OFL.txt \
      $out/share/licenses/openmono/OFL.txt
    mkdir -p $out/share/licenses/openmono/nerd
    cp OpenMonoNerd-${version}/licenses/* \
      $out/share/licenses/openmono/nerd/

    runHook postInstall
  '';

  meta = {
    description = "OpenMono and OpenMono Nerd monospace font family";
    homepage = "https://openmono.com";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
}
