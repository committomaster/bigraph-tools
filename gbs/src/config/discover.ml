module C = Configurator.V1

let () =
  C.main ~name:"foo" (fun c ->
      let default : C.Pkg_config.package_conf =
        {
          libs =
            [
              "-lpthread";
              "-lboost_thread -lboost_system -lboost_program_options \
               -lboost_iostreams";
              "-lbz2";
              "-Lgbs/src/";
              "-lglasgow_bigraph";
            ];
          cflags =
            [
              "-pedantic";
              "-fpermissive";
              "-Wno-return-type-c-linkage";
              "-fPIC";
              "-O3";
              "-std=c++17";
              "-Iglasgow-subgraph-solver/src";
            ];
        }
      in
      let conf : C.Pkg_config.package_conf =
        match C.ocaml_config_var c "system" with
        | Some "freebsd" ->
            {
              libs = ("-lc++" :: default.libs) @ [ "-L/usr/local/lib" ];
              cflags = "-I/usr/local/include" :: default.cflags;
            }
        | Some "netbsd" | Some "openbsd" ->
            {
              libs = ("-lstdc++" :: default.libs) @ [ "-L/usr/local/lib" ];
              cflags = "-I/usr/local/include" :: default.cflags;
            }
        | Some "macosx" ->
            (* Assuming a pkgrsc distribution for now *)
            {
              libs = ("-lc++" :: default.libs) @ [ "-L/opt/pkg/lib" ];
              cflags = "-I/opt/pkg/include" :: default.cflags;
            }
        | Some _ | None ->
            { libs = "-lstdc++" :: default.libs; cflags = default.cflags }
      in
      C.Flags.write_sexp "libs.sexp" conf.libs;
      C.Flags.write_sexp "flags.sexp" conf.cflags)
