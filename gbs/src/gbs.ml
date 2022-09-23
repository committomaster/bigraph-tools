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
