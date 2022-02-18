let
pkgs = import (fetchTarball "https://github.com/NixOS/nixpkgs/archive/21.05.tar.gz") {};
in with pkgs;
mkShell {
  buildInputs = [
    zlib
    minisat
    boost

    ocaml
    ocamlformat
    ocamlPackages.dune_2
    ocamlPackages.cppo
    ocamlPackages.findlib
    ocamlPackages.utop
    ocamlPackages.menhir
    ocamlPackages.jsonm
    ocamlPackages.cmdliner
    ocamlPackages.odoc
    ocamlPackages.dune-configurator
    ocamlPackages.mtime
  ];
}
