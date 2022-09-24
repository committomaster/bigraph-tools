external gbs_equal : string -> string -> bool
  = "ocaml_gbs_equal"

external gbs_match_one : string -> string ->
  ((int * int) list * (int * int) list * (int * int) list) list
  = "ocaml_gbs_match_one"

external gbs_match_all : string -> string ->
  ((int * int) list * (int * int) list * (int * int) list) list
  = "ocaml_gbs_match_all"

external gbs_count_sols : string -> string -> int
  = "ocaml_gbs_count_sols"

external gbs_start_pattern : int -> unit
  = "ocaml_gbs_start_pattern"

external gbs_start_target  : int -> unit
  = "ocaml_gbs_start_target"

external gbs_add_node : int -> string -> int -> int -> unit
  = "ocaml_gbs_add_node"

external gbs_add_edge : int -> int -> unit
  = "ocaml_gbs_add_edge"

external gbs_match_one_flat : unit ->
  ((int * int) list * (int * int) list * (int * int) list) list
  = "ocaml_gbs_match_one_flat"

(* Debugging *)
let sols_to_str sols =
  let sol_str (nodes, edgs, hyp) =
    let to_arr (i,j) = string_of_int i ^ "->" ^ string_of_int j in
    let es = edgs |> List.map to_arr |> String.concat "," in
    let ns = nodes |> List.map to_arr |> String.concat "," in
    let hs = hyp |> List.map to_arr |> String.concat "," in
    ns ^ "; " ^ es ^ "; " ^ hs
  in List.map sol_str sols |> String.concat "\n"

let match_one = gbs_match_one
let match_all = gbs_match_all
let equal = gbs_equal
let count_sols = gbs_count_sols

type node = {
  ident : int;
  lbl   : string;
  in_deg : int Option.t; (* Only if root is parent *)
  out_deg : int Option.t (* Only if site is child *)
}

(** Type of flattened digraphs *)
type t = {
  nodes : node list;
  adj : (int * int) list
}

let _print_node_list t =
  let print_node n = Printf.printf "Node: %d %s\n" n.ident n.lbl in
  List.iter print_node t.nodes;
  flush stdout

let match_one_flat p t =
  gbs_start_pattern (List.length p.nodes);
  (* _print_node_list p; *)
  List.iter (fun (n:node) ->
      gbs_add_node n.ident n.lbl
        (Option.value ~default:(-1) n.in_deg)
        (Option.value ~default:(-1) n.out_deg))
    p.nodes;
  List.iter (fun (i,j) -> gbs_add_edge i j) p.adj;
  gbs_start_target (List.length t.nodes);
  List.iter (fun (n:node) ->
      gbs_add_node n.ident n.lbl
        (Option.value ~default:(-1) n.in_deg)
        (Option.value ~default:(-1) n.out_deg))
    t.nodes;
  List.iter (fun (i,j) -> gbs_add_edge i j) t.adj;
  gbs_match_one_flat ()
