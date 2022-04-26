{ config, lib, pkgs, ... }:

with pkgs;

let self = rec {
  bigrapher = stdenv.mkDerivation rec {
    name = "bigrapher-${version}";
    version = "1.9.4";

    src = lib.cleanSource ./.;

    buildInputs = with ocamlPackages; [ pkgs.minisat
                                        zlib
                                        jsonm
                                        cmdliner
                                        mtime
                                        boost
                                        bzip2
                                      ];
    nativeBuildInputs = with ocamlPackages; [ dune_2
                                              ocaml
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
        BIG_ALL_SOLVERS=1 dune build @install --profile=allsolvers
      '';

    installPhase = ''
        BIG_ALL_SOLVERS=1 dune install --profile=allsolvers --prefix=$out
      '';
    });
  };
in
self
