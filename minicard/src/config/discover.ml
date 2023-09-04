module C = Configurator.V1

let () =
  C.main ~name:"foo" (fun c ->
      let default : C.Pkg_config.package_conf =
        {
          libs = [ "-Lminicard/src"; "-lminicard_c" ];
          cflags =
            [
              "-fPIC";
              "-fpermissive";
              "-pedantic";
              "-O3";
              "-std=c++11";
              "-Iminicard_c";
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
