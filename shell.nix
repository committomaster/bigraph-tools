let
pkgs = import (fetchTarball "https://github.com/NixOS/nixpkgs/archive/22.05.tar.gz") {};
cmdliner_1_1 = pkgs.lib.callPackageWith (pkgs // pkgs.ocamlPackages) ./nix/cmdliner_1_1.nix {};
in with pkgs;
mkShell {
  buildInputs = [
    zlib
    boost
    ocaml
    ocamlformat
    ocamlPackages.mtime
    ocamlPackages.dune_2
    ocamlPackages.findlib
    ocamlPackages.utop
    ocamlPackages.menhir
    ocamlPackages.jsonm
    cmdliner_1_1
    ocamlPackages.odoc
    ocamlPackages.dune-configurator
    ocamlPackages.ppx_jane
    ocamlPackages.mtime
    ocamlPackages.zarith
    ocamlPackages.bz2
  ];
}
