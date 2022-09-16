{ config, lib, pkgs, flambda? false, ... }:

with pkgs;

let
ocamlComp = if flambda then ocaml.override {flambdaSupport = true;} else ocaml;
in
let ocamlPackagesComp = ocamlPackages.overrideScope' (self: super: {
    ocaml = ocamlComp;
  });
in
let
cmdliner_1_1 = lib.callPackageWith (pkgs // ocamlPackagesComp) ./nix/cmdliner_1_1.nix {};
in

let self = rec {
  bigrapher = stdenv.mkDerivation rec {
    name = "bigrapher-${version}" + (if flambda then "-flambda" else "");
    version = "1.9.4";

    src = lib.cleanSource ./.;

    buildInputs = with ocamlPackagesComp; [
                                        zlib
                                        jsonm
                                        cmdliner_1_1
                                        mtime
                                        progress
                                        zarith
                                      ];
    nativeBuildInputs = with ocamlPackagesComp; [ dune_2
                                              ocamlComp
                                              findlib
                                              dune-configurator
                                              menhir
                                              ppx_optcomp ];

    buildPhase = ''
        dune build @install --profile=release
      '';

    installPhase = ''
        dune install --profile=release --prefix=$out
      '';
    };

  bigrapher_full = bigrapher.overrideAttrs (o: rec {
    name = "bigrapher-${o.version}-full";

    buildPhase = ''
        dune build @install --profile=allsolvers
      '';

    installPhase = ''
        dune install --profile=allsolvers --prefix=$out
      '';
    });
  };
in
self
