let
  pkgs = import (fetchTarball "https://github.com/NixOS/nixpkgs/archive/21.05.tar.gz") {};
in

let
  bigrapher = pkgs.callPackage ../static.nix {};
in
pkgs.dockerTools.buildImage {
  name = "bigrapher";
  tag = "latest";
  contents = [ bigrapher pkgs.graphviz ];
  config = {
    EntryPoint = "bigrapher";
    WorkingDir = "/data";
  };
}
