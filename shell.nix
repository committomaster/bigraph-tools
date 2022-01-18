let
    pkgs = import (fetchTarball "https://github.com/NixOS/nixpkgs/archive/21.05.tar.gz") {
        overlays = [ (self: super: {
            ocamlPackages = super.ocamlPackages.overrideScope' (slf: spr: {

                ppx_optcomp = spr.ppx_optcomp.overrideAttrs (o : rec {
                    src = self.fetchFromGitHub {
                        owner = "janestreet";
                        repo = "ppx_optcomp";
                        rev = "883540df301e49ca04fdbe0c8d5b8dec8b60a682";
                        sha256 = "045qayv6akn8cbrgc436brc2d1maq88swrqcilpsdjw3sx3rnk31";
                    };

                    patches = [./nix/optcomp_env.patch];
                });
            });
        }) ];
    };
in with pkgs;
mkShell {
  buildInputs = [
    zlib
    minisat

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
    ocamlPackages.ppx_jane
    ocamlPackages.mtime
  ];
}
