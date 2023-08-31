{ pkgs ? import (fetchTarball "https://github.com/NixOS/nixpkgs/archive/23.05.tar.gz") {}}:

let
  # ocaml_version = "ocamlPackages_5_0";
  ocaml_version = "ocamlPackages_4_14";

  bigrapher_builder = {static ? false} :
    let
      pkgs' = if static then pkgs.pkgsStatic else pkgs;
      ocamlPkgs = pkgs'.ocaml-ng.${ocaml_version};
    in
      pkgs'.stdenv.mkDerivation rec {
        name = "bigrapher-${version}";
        version = "2.0.0";

        src = pkgs.lib.cleanSource ./.;

        buildInputs = [
          pkgs'.zlib
          pkgs'.boost
          pkgs'.bzip2
          ocamlPkgs.cmdliner
          ocamlPkgs.mtime
          ocamlPkgs.progress
          ocamlPkgs.zarith
          ocamlPkgs.dune-configurator
          ocamlPkgs.yojson
        ];

        nativeBuildInputs = [
          ocamlPkgs.dune_3
          ocamlPkgs.ocaml
          ocamlPkgs.findlib
          ocamlPkgs.menhir
          ocamlPkgs.ppx_yojson_conv
        ];

        buildPhase = ''
        dune build @install --profile=release
      '';

        installPhase = ''
        dune install --profile=release --prefix=$out
      '';
      };
in
rec {
  bigrapher = bigrapher_builder { static = false; };

  shell = pkgs.mkShell {
      buildInputs = [
          (bigrapher_builder {}).buildInputs
          (bigrapher_builder {}).nativeBuildInputs
          pkgs.ocamlformat
          pkgs.git # Needed for CI
      ];
  };

  bigrapher_docker =
      pkgs.dockerTools.buildImage {
          name = "bigrapher";
          tag = "latest";
          contents = [ bigrapher pkgs.graphviz ];
          config = {
              CMD = [ "bigrapher" ];
              WorkingDir = "/data";
          };
      };

  # Currently not working with ocaml5
  bigrapher_static = (bigrapher_builder { static = true; }).overrideAttrs (o: rec {
    name = "bigrapher-${o.version}-static";

    patches = [ ./nix/minisat_static.patch
                ./nix/minisat_static_dune.patch
                ./nix/minicard_static_build.patch
                ./nix/minicard_static.patch ];
  });
}
