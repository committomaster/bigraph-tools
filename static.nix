{ pkgs, ... } :

with pkgs;

let
  ocaml_static = pkgsStatic.ocaml.overrideDerivation (o: {
    preConfigure = ''
            configureFlagsArray+=("CC=$CC" "AS=$AS" "PARTIALLD=$LD -r")
          '';
    configureFlags = (pkgs.lib.remove "--no-shared-libs" o.configureFlags) ++ [
      "--disable-shared"
      "--host ${o.stdenv.hostPlatform.config}"
      "--target ${o.stdenv.targetPlatform.config}"
    ];
  });

  ocamlPackagesStatic = pkgsStatic.ocamlPackages.overrideScope' (self: super: {
    ocaml = ocaml_static;
  });
in

pkgsStatic.stdenv.mkDerivation rec {
  name = "bigrapher-${version}-static";
  version = "1.9.4";

  patches = [ ./nix/minisat_static.patch
              ./nix/minisat_static_dune.patch
              ./nix/minicard_static_build.patch
              ./nix/minicard_static.patch
              ./nix/gbs_static_build.patch
            ];

  src = lib.cleanSource ./.;

  buildInputs = with ocamlPackages; [ pkgsStatic.zlib
                                      pkgsStatic.bzip2
                                      jsonm
                                      cmdliner
                                      dune-configurator
                                      mtime
                                      ocamlPackagesStatic.ppx_optcomp
                                      ocamlPackagesStatic.zarith
                                      pkgsStatic.boost
                                    ];
  nativeBuildInputs = with ocamlPackages; [ dune_2
                                            ocaml_static
                                            findlib
                                            menhir
                                          ];

  buildPhase = ''
      dune build @install --profile=release
    '';

  installPhase = ''
      dune install --profile=release --prefix=$out
    '';

}
