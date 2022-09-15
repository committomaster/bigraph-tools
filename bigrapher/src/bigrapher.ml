[%%import "solver_config.h"]

open Ast
open Bigraph

(******** PRETTY PRINTING FUNCTIONS *********)

let colorise c msg =
  if Cmd.(defaults.colors) then Utils.colorise c msg else msg

let max_width = 50

type val_type = [ `s of string | `i of int | `f of float ]

type row = {
  descr : string * Utils.text_style;
  value : val_type;
  pp_val : Format.formatter -> val_type -> unit;
  display : bool;
}

let print_msg fmt c msg =
  if not Cmd.(defaults.debug || defaults.running_time) then
    Format.fprintf fmt "@?@[%s@]@." (colorise c msg)

let print_descr fmt (d, c) = Format.fprintf fmt "%s" (colorise c d)

let pp_float unit fmt = function
  | `f f -> Format.fprintf fmt "@[<h>%-3g%s@]" f unit
  | `i _ | `s _ -> assert false

let pp_string fmt = function
  | `s s -> Format.fprintf fmt "@[<h>%s@]" s
  | `i _ | `f _ -> assert false

let pp_int fmt = function
  | `i i -> Format.fprintf fmt "@[<h>%-8d@]" i
  | `f _ | `s _ -> assert false

let print_table fmt (rows : row list) =
  let pp_row fmt r =
    Format.(
      pp_print_tab fmt ();
      fprintf fmt "%a" print_descr r.descr;
      pp_print_tab fmt ();
      fprintf fmt "%a" r.pp_val r.value)
  in
  match List.filter (fun r -> r.display) rows with
  | r :: rows ->
      Format.(
        pp_open_tbox fmt ();
        (* First row *)
        pp_set_tab fmt ();
        fprintf fmt "@[<h>%s" (colorise (snd r.descr) (fst r.descr));
        pp_print_break fmt (15 - String.length (fst r.descr)) 0;
        fprintf fmt "@]";
        pp_set_tab fmt ();
        fprintf fmt "%a" r.pp_val r.value;
        List.iter (pp_row fmt) rows;
        pp_close_tbox fmt ();
        pp_print_newline fmt ())
  | _ -> ()

let print_header fmt () =
  if not Cmd.(defaults.debug || defaults.running_time) then (
    Format.fprintf fmt "@[<v>@,%s@,%s@,"
      (colorise `bold "BigraphER: Bigraph Evaluator & Rewriting")
      "========================================";
    [
      {
        descr = ("Version:", `blue);
        value = `s (String.trim Version.version);
        pp_val = pp_string;
        display = true;
      };
      {
        descr = ("Date:", `blue);
        value = `s (Utils.format_time ());
        pp_val = pp_string;
        display = true;
      };
      {
        descr = ("Hostname:", `blue);
        value = `s (Unix.gethostname ());
        pp_val = pp_string;
        display = true;
      };
      {
        descr = ("OS type:", `blue);
        value = `s Sys.os_type;
        pp_val = pp_string;
        display = true;
      };
      {
        descr = ("Solver:", `blue);
        value = `s Cmd.(string_of_solver_type defaults.solver);
        pp_val = pp_string;
        display = true;
      };
      {
        descr = ("Command line:", `blue);
        value = `s (String.concat " " (Array.to_list Sys.argv));
        pp_val = pp_string;
        display = true;
      };
    ]
    |> print_table fmt)

let print_max fmt =
  print_table fmt
    [
      {
        descr = ("Max # states:", `cyan);
        value = `i Cmd.(defaults.max_states);
        pp_val = pp_int;
        display = not Cmd.defaults.running_time;
      };
    ]

let print_max_sim fmt typ seed =
  (match typ with
  | Rs.BRS | Rs.PBRS | Rs.ABRS ->
      {
        descr = ("Max sim steps:", `cyan);
        value = `i Cmd.(defaults.steps);
        pp_val = pp_int;
        display = not Cmd.defaults.running_time;
      }
  | Rs.SBRS ->
      {
        descr = ("Max sim time:", `cyan);
        value = `f Cmd.(defaults.time);
        pp_val = pp_float "";
        display = not Cmd.defaults.running_time;
      })
  ::
  (match seed with
  | None -> []
  | Some x ->
      [
        {
          descr = ("Seed:", `cyan);
          value = `i x;
          pp_val = pp_int;
          display = not Cmd.defaults.running_time;
        };
      ])
  |> print_table fmt

let open_progress_bar ~total f =
  (* Another arg to handle callbacks? *)
  let progress_bar =
    Progress.Line.(
      list
        [
          spinner
            ?color:
              (if Cmd.defaults.colors then Some (Progress.Color.ansi `green)
              else None)
            ();
          spacer 1;
          (brackets (elapsed ()));
          spacer 2;
          bar ~style:`UTF8 (* `ASCII *)
            ~data:`Sum
            ?color:
              (if Cmd.defaults.colors then Some (Progress.Color.ansi `cyan) else None)
            ~width:(`Fixed 60) total;
          count_to total;
        ])
  in
  if Cmd.(defaults.debug || defaults.quiet || defaults.running_time) then
    f (fun _ _ -> ())
  else
    Progress.with_reporter progress_bar (fun report ->
        f (fun _ _ -> (* handle callback here *) report 1))


(* if i mod 10 = 0 then
 *           Progress.interject_with (fun () ->
 *               print_endline (":: Finished " ^ string_of_int i));
 *         Unix.sleepf 0.025 *)

let print_callback _ _ = ()
(* if not Cmd.(defaults.debug || defaults.quiet || defaults.running_time) then
 *   let m =
 *     if Cmd.(defaults.max_states) >= 1000 then
 *       Cmd.(defaults.max_states) / 1000
 *     else 1
 *   in
 *   match (i + 1) mod (max_width * m) with
 *   | 0 ->
 *       print_char '.';
 *       print_string "  ";
 *       print_int (i + 1);
 *       print_newline ();
 *       print_char ' ';
 *       flush stdout
 *   | i when i mod m = 0 ->
 *       print_char '.';
 *       flush stdout
 *   | _ -> () *)

let checkpoint_callback c i s =
  let m =
    if Cmd.(defaults.max_states) >= 1000 then
      Cmd.(defaults.max_states) / 1000
    else 1
  in
  let c' = if c = 0 then max_width * m else c in
  if i mod c' = 0 then (
    let n = string_of_int i ^ ".txt" in
    let p = Option.value ~default:"." Cmd.defaults.export_states in
    ignore (Export.B.write_txt s ~name:n ~path:p);
    print_callback i s)

let callback_fn =
  match Cmd.defaults.checkpoint with
  | None -> print_callback
  | Some c ->
      fun i s ->
        checkpoint_callback c i s;
        print_callback i s

let print_fun fmt c verb fname i =
  if verb then
    print_msg fmt c (string_of_int i ^ " bytes written to `" ^ fname ^ "'")

let format_map = function
  | Cmd.Svg -> (Export.B.write_svg, ".svg")
  | Cmd.Dot -> (Export.B.write_dot, ".dot")
  | Cmd.Json -> (Export.B.write_json, ".json")
  | Cmd.Txt -> (Export.B.write_txt, ".txt")

module Run
    (T : Rs.RS with type ac := AppCond.t) (L : sig
      val stop : T.limit
    end) (P : sig
      val parse_react :
        string ->
        Big.t ->
        Big.t ->
        ?conds:AppCond.t list ->
        [ `E of unit | `F of float | `P of string * int * float ] ->
        Fun.t option ->
        Loc.t ->
        (T.react, string) result
    end) (J : sig
      val f : ?minify:bool -> T.graph -> String.t
    end) =
struct
  module S = Store.Make (T) (P)
  module E = Export.T (T) (J)

  (******** EXPORT FUNCTIONS *********)

  let export_decs fmt path m env env_t =
    print_msg fmt `yellow ("Exporting declarations to " ^ path ^ " ...");
    S.export m.model_decs env env_t path
      (List.map format_map Cmd.(defaults.out_format))
      fmt
      Cmd.(defaults.colors)
      (print_fun fmt `white Cmd.(defaults.verb))

  let export_prism argument fmt msg f =
    match argument with
    | None -> ()
    | Some file -> (
        print_msg fmt `yellow (msg ^ file ^ " ...");
        try
          f ~name:(Filename.basename file) ~path:(Filename.dirname file)
          |> print_fun fmt `white Cmd.(defaults.verb) file
        with E.EXPORT_ERROR e ->
          Format.(
            pp_print_flush fmt ();
            fprintf err_formatter "@[<v>@[%s@ %s@]@."
              (Utils.err_opt Cmd.(defaults.colors))
              e))

  let export_csl fmt f =
    match Cmd.(defaults.export_lab) with
    | None -> ()
    | Some file -> (
        print_msg fmt `yellow ("Exporting properties to " ^ file ^ " ...");
        try
          f ~name:(Filename.basename file) ~path:(Filename.dirname file)
          |> print_fun fmt `white Cmd.(defaults.verb) file
        with E.EXPORT_ERROR e ->
          Format.(
            pp_print_flush fmt ();
            fprintf err_formatter "@[<v>@[%s@ %s@]@."
              (Utils.err_opt Cmd.(defaults.colors))
              e))

  let export_states fmt f g =
    if Cmd.(defaults.export_states_flag) then
      match Cmd.(defaults.export_states) with
      | None -> assert false
      | Some path ->
          print_msg fmt `yellow ("Exporting states to " ^ path ^ " ...");
          f
            (fun i s ->
              let aux i s f ext =
                let fname = string_of_int i ^ ext in
                try
                  f s ~name:fname ~path
                  |> print_fun fmt `white
                       Cmd.(defaults.verb)
                       (Filename.concat path fname)
                with Failure msg ->
                  Format.(
                    pp_print_flush fmt ();
                    fprintf err_formatter "@[<v>@[%s@ %s@]@."
                      (Utils.err_opt Cmd.(defaults.colors))
                      msg)
              in
              Cmd.(defaults.out_format)
              |> List.map format_map
              |> List.iter (fun (f, ext) -> aux i s f ext))
            g

  let export_ts fmt msg formats =
    match Cmd.(defaults.export_graph) with
    | None -> ()
    | Some file ->
        let name =
          let n = Filename.basename file in
          try Filename.chop_extension n with Invalid_argument _ -> n
        and path = Filename.dirname file in
        List.iter
          (fun (f, ext) ->
            try
              let file' = Filename.concat path (name ^ ext) in
              print_msg fmt `yellow (msg ^ file' ^ " ...");
              f ~name:(name ^ ext) ~path
              |> print_fun fmt `white Cmd.(defaults.verb) file
            with E.EXPORT_ERROR e ->
              Format.(
                pp_print_flush fmt ();
                fprintf err_formatter "@[<v>@[%s@ %s@]@."
                  (Utils.err_opt Cmd.(defaults.colors))
                  e))
          formats

  let print_stats_store fmt env priorities =
    [
      {
        descr = ("Type:", `cyan);
        value = `s (Rs.string_of_rs_type T.typ);
        pp_val = pp_string;
        display = true;
      };
      {
        descr = ("Bindings:", `cyan);
        value = `i (Base.H_string.length env);
        pp_val = pp_int;
        display = true;
      };
      {
        descr = ("Rules:", `cyan);
        value = `i (T.cardinal priorities);
        pp_val = pp_int;
        display = true;
      };
    ]
    |> print_table fmt

  let print_stats fmt stats =
    if Cmd.defaults.running_time then
      Format.fprintf fmt "%a@." (pp_float "") (`f Rs.(stats.time))
    else
      Rs.stats_descr stats
      |> List.map (fun (descr, value, flag) ->
             {
               descr = (descr, `green);
               value = `s value;
               pp_val = pp_string;
               display = not (Cmd.defaults.debug && flag);
             })
      |> print_table fmt

  let after fmt (graph, stats) =
    let format_map = function
      | Cmd.Svg -> (E.write_svg graph, ".svg")
      | Cmd.Json -> (E.write_json graph, ".json")
      | Cmd.Dot -> (E.write_dot graph, ".dot")
      | Cmd.Txt -> (E.write_prism graph, ".txt")
    in
    print_stats fmt stats;
    export_ts fmt
      ("Exporting " ^ Rs.string_of_rs_type T.typ ^ " to ")
      (List.map format_map Cmd.(defaults.out_format));
    export_states fmt T.iter_states graph;
    export_prism
      Cmd.(defaults.export_prism)
      fmt
      ("Exporting " ^ Rs.string_of_rs_type T.typ ^ " in PRISM format to ")
      (E.write_prism graph);
    export_prism
      Cmd.(defaults.export_state_rewards)
      fmt
      ("Exporting the state rewards of "
      ^ Rs.string_of_rs_type T.typ
      ^ " in PRISM format to ")
      (E.write_state_rewards graph);
    export_prism
      Cmd.(defaults.export_transition_rewards)
      fmt
      ("Exporting the transition rewards of "
      ^ Rs.string_of_rs_type T.typ
      ^ " in PRISM format to ")
      (E.write_transition_rewards graph);
    export_csl fmt (E.write_lab graph);
    Format.(pp_print_flush err_formatter ());
    exit 0

  (* - handle early termination            OK
   * - handle checkpoints
   * - handle quiet/debug flags            OK
   * - handle simulation (time and steps)  OK
   * - color (bar and spinner)             OK
   * - if warn active print warning when setting S or T for simulation limits, now silently ignored *)

  let sim fmt s0 priorities preds =
    let sim_type = function
      | Rs.BRS | PBRS | ABRS -> "simulation"
      | SBRS -> "stochastic simulation"
    and total =
      match T.typ with
      | Rs.BRS | PBRS | ABRS -> Cmd.defaults.steps
      | SBRS -> Int.of_float Cmd.defaults.time
    in
    print_msg fmt `yellow ("Starting " ^ sim_type T.typ ^ " ...");
    print_max_sim fmt T.typ Cmd.defaults.seed;
    open_progress_bar ~total
      (T.sim ~s0 ?seed:Cmd.defaults.seed ~priorities ~predicates:preds
         ~init_size:Cmd.(defaults.max_states)
         ~stop:L.stop)
    (* callback_fun for checkpointing support *)
    |> after fmt

  let full fmt s0 priorities preds =
    let ts_type = function
      | Rs.BRS -> "transition system"
      | PBRS -> "DTMC" (* Discrete Time Markov Chain *)
      | SBRS -> "CTMC" (* Continuous Time Markov Chain *)
      | ABRS -> "MDP" (* Markov Decision Process *)
    in
    print_msg fmt `yellow ("Computing " ^ ts_type T.typ ^ " ...");
    print_max fmt;
    open_progress_bar ~total:Cmd.defaults.max_states
      (T.bfs ~s0 ~priorities ~predicates:preds
         ~max:Cmd.(defaults.max_states))
    |> after fmt

  let set_trap fmt =
    Sys.set_signal Sys.sigint
      (Sys.Signal_handle
         (fun _ ->
           print_msg fmt `yellow "Execution interrupted by the user.";
           Format.(pp_print_flush err_formatter ());
           exit 0))

  let check fmt =
    print_msg fmt `yellow "Model file parsed correctly";
    Format.(pp_print_flush err_formatter ());
    exit 0

  let format fmt ast =
    Format.(pp_print_flush err_formatter ());
    try
      match Cmd.defaults.fmt_out with
      | None ->
          Pp_ast.pp Format.std_formatter ~margin:Cmd.defaults.fmt_columns
            ~sort:Cmd.defaults.fmt_norm ast
      | Some file ->
          print_msg fmt `yellow ("Saving formatted model to " ^ file ^ " ...");
          let ch_out = open_out file in
          Pp_ast.pp
            (Format.formatter_of_out_channel ch_out)
            ~margin:Cmd.defaults.fmt_columns ~sort:Cmd.defaults.fmt_norm ast;
          print_fun fmt `white
            Cmd.(defaults.verb)
            file
            (out_channel_length ch_out);
          close_out ch_out;
          exit 0
    with Sys_error s ->
      Format.(
        pp_print_flush fmt ();
        fprintf err_formatter "@[<v>@[%s@ %s@]@."
          (Utils.err_opt Cmd.(defaults.colors))
          s)

  let run_aux fmt ast s0 priorities preds = function
    | Cmd.Sim -> (
        set_trap fmt;
        try sim fmt s0 priorities preds with
        | T.LIMIT (graph, stats) ->
            let limit_msg = function
              | Rs.BRS | PBRS | ABRS -> "number of simulation steps"
              | SBRS -> "simulation time"
            in
            print_msg fmt `yellow ("Maximum " ^ limit_msg T.typ ^ " reached.");
            after fmt (graph, stats)
        | T.DEADLOCK (graph, stats, limit) ->
            let limit_type = function
              | Rs.BRS | PBRS | ABRS -> "step"
              | SBRS -> "time"
            in
            print_msg fmt `yellow
              ("Deadlock state reached at " ^ limit_type T.typ ^ " "
             ^ T.string_of_limit limit ^ ".");
            after fmt (graph, stats))
    | Cmd.Full -> (
        set_trap fmt;
        try full fmt s0 priorities preds
        with T.MAX (graph, stats) ->
          print_msg fmt `yellow "Maximum number of states reached.";
          after fmt (graph, stats))
    | Cmd.Check -> check fmt
    | Cmd.Fmt -> format fmt ast
    | Cmd.Exit -> ()

  let run fmt c m exec_type =
    try
      let env = S.init_env fmt c Cmd.(defaults.consts) in
      let s0, pri, preds, env_t = S.eval_model fmt c m env in
      if Cmd.defaults.warn then S.warn_unused env;
      if Option.is_some Cmd.defaults.export_decls then
        export_decs fmt (Option.get Cmd.defaults.export_decls) m env env_t;
      if not Cmd.defaults.running_time then print_stats_store fmt env pri;
      run_aux fmt m s0 pri preds exec_type
    with S.ERROR (e, p) ->
      Format.(
        pp_print_flush fmt ();
        fprintf err_formatter "@[<v>";
        Loc.print_loc err_formatter p;
        S.report_error err_formatter c e;
        pp_print_flush err_formatter ();
        exit 1)
end

(******** BIGRAPHER *********)

let open_lex model =
  let fname, file =
    match model with
    | None -> ("stdin", stdin)
    | Some path -> (Filename.basename path, open_in path)
  in
  let lexbuf = Lexing.from_channel file in
  lexbuf.Lexing.lex_curr_p <-
    {
      Lexing.pos_fname = fname;
      Lexing.pos_lnum = 1;
      Lexing.pos_bol = 0;
      Lexing.pos_cnum = 0;
    };
  (lexbuf, file)

(* Ignore mutually exlusive flags *)
let ignore_flags () =
  Cmd.(
    if defaults.quiet then defaults.verb <- false;
    if defaults.debug then (
      defaults.running_time <- false;
      defaults.colors <- false);
    if defaults.running_time then defaults.colors <- false)

let set_output_ch () =
  if Cmd.(defaults.quiet) then Format.str_formatter else Format.std_formatter

let report_invalid_arrow name loc =
  Format.fprintf Format.err_formatter
    "@[%s@ Invalid or missing arrow expression for rule `%s' at `%s'@]@."
    (Utils.err_opt Cmd.(defaults.colors))
    name (Loc.string_of_pos loc);
  exit 1

let () =
  (* Format.(pp_set_margin std_formatter 100;
   *         pp_set_margin err_formatter 100); *)
  (* Allow early exit, e.g. when the config is to be printed *)
  match Cmd.parse_cmds with
  | Ok (`Ok Cmd.Exit) -> exit 1
  | Error `Parse | Error `Term -> exit Cmdliner.Cmd.Exit.cli_error
  | Error `Exn -> exit Cmdliner.Cmd.Exit.internal_error
  | Ok `Version | Ok `Help -> exit 0
  | Ok (`Ok exec_type) -> (
      ignore_flags ();
      try
        let fmt = set_output_ch () in
        print_header fmt ();
        print_msg fmt `yellow
          ("Parsing model file "
          ^ (match Cmd.(defaults.model) with
            | None -> "stdin"
            | Some name -> name)
          ^ " ...");
        Format.pp_print_flush fmt ();
        let lexbuf, file = open_lex Cmd.(defaults.model) in
        try
          let m = Parser.model Lexer.token lexbuf in
          close_in file;
          let module Selector (T : sig
            val rs_type : Bigraph.Rs.rs_type
          end)
          (M : Solver.M) =
          struct
            let run fmt colors m exec_type =
              match T.rs_type with
              | Rs.BRS ->
                  let module BRS = Brs.Make (M) in
                  let module R =
                    Run
                      (BRS)
                      (struct
                        let stop = Cmd.(defaults.steps)
                      end)
                      (struct
                        let parse_react name lhs rhs ?(conds = []) _ eta _ =
                          BRS.parse_react_err ~name ~lhs ~rhs ~conds () eta
                      end)
                      (struct
                        let f = Big_json.ts_to_json
                      end)
                  in
                  R.run fmt colors m exec_type
              | Rs.PBRS ->
                  let module PBRS = Pbrs.Make (M) in
                  let module R =
                    Run
                      (PBRS)
                      (struct
                        let stop = Cmd.(defaults.steps)
                      end)
                      (struct
                        let parse_react name lhs rhs ?(conds = []) l eta loc
                            =
                          match l with
                          | `F f ->
                              PBRS.parse_react_err ~name ~lhs ~rhs ~conds f
                                eta
                          | _ -> report_invalid_arrow name loc
                      end)
                      (struct
                        let f = Big_json.dtmc_to_json
                      end)
                  in
                  R.run fmt colors m exec_type
              | Rs.SBRS ->
                  let module SBRS = Sbrs.Make (M) in
                  let module R =
                    Run
                      (SBRS)
                      (struct
                        let stop = Cmd.(defaults.time)
                      end)
                      (struct
                        let parse_react name lhs rhs ?(conds = []) l eta loc
                            =
                          match l with
                          | `F f ->
                              SBRS.parse_react_err ~name ~lhs ~rhs ~conds f
                                eta
                          | _ -> report_invalid_arrow name loc
                      end)
                      (struct
                        let f = Big_json.ctmc_to_json
                      end)
                  in
                  R.run fmt colors m exec_type
              | Rs.ABRS ->
                  let module ABRS = Abrs.Make (M) in
                  let module R =
                    Run
                      (ABRS)
                      (struct
                        let stop = Cmd.(defaults.steps)
                      end)
                      (struct
                        let parse_react name lhs rhs ?(conds = []) l eta loc
                            =
                          match l with
                          | `P p ->
                              ABRS.parse_react_err ~name ~lhs ~rhs ~conds p
                                eta
                          | _ -> report_invalid_arrow name loc
                      end)
                      (struct
                        let f = Big_json.mdp_to_json
                      end)
                  in
                  R.run fmt colors m exec_type
          end in
          let module T = struct
            let rs_type = m.model_rs.dbrs_type
          end in
          match Cmd.(defaults.solver) with
          | Bigraph.Solver.MSAT ->
              let module S =
                Selector (T) (Solver.Make_SAT (Solver.BasicInstances.MS))
              in
              S.run fmt Cmd.(defaults.colors) m exec_type
          | Bigraph.Solver.MCARD ->
              let module S =
                Selector (T) (Solver.Make_SAT (Solver.BasicInstances.MC))
              in
              S.run fmt Cmd.(defaults.colors) m exec_type
          | (Bigraph.Solver.KSAT [@if defined BIG_ALL_SOLVERS]) ->
              let module S =
                Selector (T) (Solver.Make_SAT (Solver.ExtraInstances.KS))
              in
              S.run fmt Cmd.(defaults.colors) m exec_type
          | (Bigraph.Solver.MAPLE [@if defined BIG_ALL_SOLVERS]) ->
              let module S =
                Selector (T) (Solver.Make_SAT (Solver.ExtraInstances.MP))
              in
              S.run fmt Cmd.(defaults.colors) m exec_type
          | (Bigraph.Solver.CADICAL [@if defined BIG_ALL_SOLVERS]) ->
              let module S =
                Selector (T) (Solver.Make_SAT (Solver.ExtraInstances.CD))
              in
              S.run fmt Cmd.(defaults.colors) m exec_type
        with
        | Place.NOT_PRIME ->
            (* close_progress_bar (); *)
            Format.(
              fprintf err_formatter
                "@[<v>@[%s@ The parameter of a reaction rule is not \
                 prime.@]@."
                (Utils.err_opt Cmd.(defaults.colors)));
            exit 1
        | Parser.Error ->
            Format.(
              pp_print_flush fmt ();
              fprintf err_formatter "@[<v>";
              Loc.print_loc err_formatter
                Loc.
                  {
                    lstart = Lexing.(lexbuf.lex_start_p);
                    lend = Lexing.(lexbuf.lex_curr_p);
                  };
              fprintf err_formatter "@[%s@ Syntax error near token `%s'@]@."
                (Utils.err_opt Cmd.(defaults.colors))
                (Lexing.lexeme lexbuf);
              exit 1)
      with
      | Lexer.ERROR (e, p) ->
          Format.(
            fprintf err_formatter "@[<v>";
            Loc.print_loc err_formatter p;
            Lexer.report_error err_formatter
              (Utils.err_opt Cmd.(defaults.colors))
              e;
            pp_print_newline err_formatter ();
            exit 1)
      | Sys_error s ->
          Format.(
            fprintf err_formatter "@[%s@ %s@]@."
              (Utils.err_opt Cmd.(defaults.colors))
              s;
            exit 1)
      | e ->
          Format.(
            fprintf err_formatter "@[%s@ %s@]@." (Printexc.to_string e)
              (Printexc.get_backtrace ());
            exit 1))
