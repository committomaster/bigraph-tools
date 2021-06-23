{ pkgs ? import (fetchTarball "https://github.com/NixOS/nixpkgs/archive/21.05.tar.gz") {}}:

with pkgs;

stdenv.mkDerivation rec {
  name = "bigrapher-${version}";
  version = "1.9.4";

  src = lib.cleanSource ./.;

  buildInputs = with ocamlPackages; [ pkgs.minisat zlib jsonm cmdliner ];
  nativeBuildInputs = with ocamlPackages; [ dune_2 ocaml findlib dune-configurator menhir ];

  buildPhase = ''
      dune build @install --profile=release
    '';

  installPhase = ''
      dune install --profile=release --prefix=$out
    '';

}
