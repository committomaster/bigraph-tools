let
pkgs = import (fetchTarball "https://github.com/NixOS/nixpkgs/archive/21.11.tar.gz") {};
in with pkgs;
mkShell {
  buildInputs = [
    zlib
    ocaml
    ocamlformat
    ocamlPackages.mtime
    ocamlPackages.dune_2
    ocamlPackages.findlib
    ocamlPackages.utop
    ocamlPackages.menhir
    ocamlPackages.jsonm
    ocamlPackages.cmdliner
    ocamlPackages.odoc
    ocamlPackages.dune-configurator
    ocamlPackages.ppx_jane
    ocamlPackages.mtime
    ocamlPackages.zarith
  ];
}
