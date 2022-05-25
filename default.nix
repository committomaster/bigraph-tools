{ pkgs ? import (fetchTarball "https://github.com/NixOS/nixpkgs/archive/21.11.tar.gz") {}}:

with pkgs;

let bigrapher_all = callPackage ./bigrapher.nix {}; in

# nix-build will build all bigrapher versions, to build just one then you can do
# for example: nix-build -A bigrapher_static
let self = rec {
    bigrapher = bigrapher_all.bigrapher;
    bigrapher_flambda = (callPackage ./bigrapher.nix {flambda = true;}).bigrapher;
    bigrapher_full = bigrapher_all.bigrapher_full;
    bigrapher_static = callPackage ./static.nix {};
    bigrapher_docker = lib.callPackageWith (self // pkgs) ./bigraph-docker/bigrapher-docker.nix {};
  };
in
self
