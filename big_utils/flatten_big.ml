open Bigraph
open Flatten

(* Arg handling *)
(* Read all lines from a channel and return a string *)
let read_ch ch =
  let rec read_lines out ch =
    try read_lines (input_line ch :: out) ch
    with End_of_file ->
      close_in ch;
      List.rev out
  in
  read_lines [] ch |> String.concat "\n"

let in_files = ref []
let gather_files f = in_files := !in_files @ [f]

let pattern = ref false

let options =
  [
    ( "-pat",
      Arg.Set pattern,
      "Compute pattern flattening instead of target" )
  ]

let to_dot t =
  let str_degs n =
    let get_val v =
      (Option.value (Option.map (fun i -> ">= " ^ string_of_int i) v) ~default:"")
    in
    if Option.is_some n.in_deg || Option.is_some n.out_deg
    then Printf.sprintf " {%s, %s}" (get_val n.in_deg) (get_val n.out_deg) else ""
  in
  let to_digraph_nodes =
    List.fold_left (fun acc n ->
        (Printf.sprintf "%d [label=\"%s%s\"]\n" n.ident n.lbl (str_degs n)) ^ acc)
      "" t.nodes;
  in
  let to_digraph_edges =
    Sparse.fold (fun i j acc -> (Printf.sprintf "%d -> %d\n" i j) ^ acc) t.adj ""
  in
  "digraph {\n" ^ to_digraph_nodes ^ to_digraph_edges ^ "}"

(* Main *)
let () =
  Arg.parse options gather_files
    "Usage: flatten_big <pattern> <target>";
  if List.length !in_files != 2 then
    failwith "You must provide 2 files <pat> <tar>";
  let pat = Big.of_string (read_ch (open_in (List.nth !in_files 0))) in
  let tar = Big.of_string (read_ch (open_in (List.nth !in_files 1))) in

  (* Test the result via flattening *)
  let res = Gbs.match_one_flat
    (Flatten.flatten_pattern pat |> Flatten.toGBS)
    (Flatten.flatten_target tar |> Flatten.toGBS)
  in
  Printf.printf "Result (flat): %s\n" (Gbs.sols_to_str res);

  (* Test the result via strings *)
  let res' = Gbs.match_one (Big.to_string pat) (Big.to_string tar) in
  Printf.printf "Result (str): %s\n" (Gbs.sols_to_str res')

  (* then print_endline (to_dot (flatten_pattern b)) *)
  (* else print_endline (to_dot (flatten_target b)) *)
