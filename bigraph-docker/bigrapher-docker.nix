{ pkgs, bigrapher_static }:

pkgs.dockerTools.buildImage {
  name = "bigrapher-docker";
  tag = "latest";
  contents = [ bigrapher_static pkgs.graphviz ];
  config = {
    EntryPoint = "bigrapher";
    WorkingDir = "/data";
  };
}
