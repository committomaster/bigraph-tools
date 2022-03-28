{ pkgs, bigrapher_static }:

let
  # Package that just copies the raw static binaries so the dockerfile is tiny
  # E.g. all the build deps etc are gone
  bigrapher_static_bin = pkgs.stdenv.mkDerivation {
    name = "bigrapher-bin";
    nativeBuildInputs = [ bigrapher_static ];
    phases = [ "installPhase" ];
    installPhase = ''
      mkdir -p $out/bin
      cp ${bigrapher_static}/bin/* $out/bin
    '';
  };
in
pkgs.dockerTools.buildImage {
  name = "bigrapher";
  tag = "latest";
  contents = [ bigrapher_static_bin ];
  config = {
    CMD = [ "bigrapher" ];
    WorkingDir = "/data";
  };
}
