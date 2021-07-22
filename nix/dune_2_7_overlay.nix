self: super: {
  ocamlPackages = super.ocamlPackages.overrideScope' (slf: spr: {
    dune_2 = spr.dune_2.overrideAttrs (o : rec {
      version = "2.7.0";
      src = self.fetchurl {
        url = "https://github.com/ocaml/dune/releases/download/${version}/dune-${version}.tbz";
        sha256 = "058wiyncczbmlfxj3cnwn5n68wkmbaf4mgjm2bkp2hffpn2wl5xl";
        };
      });
  });
}
