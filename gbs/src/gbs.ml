external gbs_equal : string -> string ->
  ((int * int) list * (int * int) list * (int * int list) list) list
  = "ocaml_gbs_equal"

external gbs_match_one : string -> string ->
  ((int * int) list * (int * int) list * (int * int list) list) list
  = "ocaml_gbs_match_one"

external gbs_match_all : string -> string ->
  ((int * int) list * (int * int) list * (int * int list) list) list
  = "ocaml_gbs_match_all"

(* Debugging *)
(* let sol_str (nodes, edgs, hyp) = *)
(*   let es = edgs *)
(*   |> List.map (fun (i,j) -> string_of_int i ^ "->" ^ string_of_int j) *)
(*   |> String.concat "," *)
(*   in *)
(*   let ns = nodes *)
(*   |> List.map (fun (i,j) -> string_of_int i ^ "->" ^ string_of_int j) *)
(*   |> String.concat "," *)
(*   in *)
(*   let hs = hyp *)
(*   |> List.map (fun (i,j) -> string_of_int i ^ "->{" ^ (List.map string_of_int j |> String.concat ",")^ "}") *)
(*   |> String.concat "," *)
(*   in ns ^ "; " ^ es ^ "; " ^ hs *)

let match_one = gbs_match_one
let match_all = gbs_match_all
let equal = gbs_equal
