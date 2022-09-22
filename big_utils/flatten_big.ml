open Bigraph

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

let in_file = ref ""
let gather_files f = in_file := f

let options = []

(* Flattening *)
type node = {
  ident : int;
  lbl   : string (* Probably make this an int colour instead *)
}

type t = {
  nodes : node list;
  adj : Sparse.t;
}


let is_closed_link l =
  let open Link in
  Face.is_empty l.o && Face.is_empty l.i

let cartesian l l' =
  List.concat (List.map (fun e -> List.map (fun e' -> (e,e')) l') l)


module M_int = Map.Make (Int)

let flatten_target b =
  let open Big in
  (* Nodes get ids from *)
  (* Roots n + x *)
  (* Sites n + r + x *)
  (* Ports n + r + s + x *)
  (* Links n + r + s + ps + x *)
  let num_nodes = Nodes.size b.n in
  let root_base = num_nodes in
  let site_base = root_base + b.p.r in
  let port_base = site_base + b.p.s in
  let closure_base = port_base + Nodes.fold (fun _ c acc -> acc + Ctrl.arity c) b.n 0 in
  let total_nodes = closure_base + Link.closed_edges b.l in

  let add_ns n base l = List.init n (fun i -> { ident = base + i; lbl = l } ) in
  let port_nodes = Nodes.fold
      (fun _ c (b, acc) -> let ar = Ctrl.arity c in
        (b + ar, acc @ add_ns ar b "L")) b.n (port_base, [])
      |> snd
  in
  let closure_nodes =
    Link.Lg.fold (fun l (i, acc) ->
        if is_closed_link l
        then (i + 1, acc @ [{ ident = i; lbl = "ANCHOR"} ])
        else (i, acc)) b.l (closure_base, []) |> snd
  in
  let port_links adj = Nodes.fold
      (fun n c (b, acc) -> let ar = Ctrl.arity c in
        (b + ar, Sparse.add_list acc (List.init ar (fun i -> (n, b + i))))) b.n (port_base, adj)
      |> snd
  in
  (* TODO: O(n) caching *)
  let get_port_id n a =
    let exception PortN of int in
    match Nodes.fold (fun x c acc ->
        if x = n then raise (PortN acc)
        else acc + Ctrl.arity c) b.n 0
    with
      | exception PortN p -> port_base + p + a
      | _ -> raise Exit
  in
  let link_links adj =
    Link.Lg.fold (fun l (c, acc) ->
        let ports =
        Link.Ports.fold (fun x y acc -> (x,y) :: acc) l.p []
        |> List.map (fun (n, a) -> get_port_id n a)
        in
        (* Add all links *)
        let acc' =
          cartesian ports ports
          |> List.filter (fun (x,y) -> x != y)
          |> Sparse.add_list acc
        in
        (* Closure if required *)
        if is_closed_link l then
          let cid = closure_base + c in
          let acc'' = List.map (fun p -> (p, cid)) ports |> Sparse.add_list acc'
          in (c + 1, acc'')
        else (c, acc')
      ) b.l (0, adj)
    |> snd
  in

  (* Add Nodes *)
  let ns = Nodes.fold (fun i c acc -> acc @ [ { ident = i; lbl = Ctrl.long_name c} ]) b.n []
           @ add_ns b.p.r root_base "ROOT"
           @ add_ns b.p.s site_base "SITE"
           @ port_nodes
           @ closure_nodes
  in
  (* Add Links *)
  let adj = Sparse.make total_nodes total_nodes
            |> Sparse.fold (fun i j acc -> Sparse.add i j acc) b.p.nn
            |> Sparse.fold (fun i j acc -> Sparse.add (root_base + i) j acc) b.p.rn
            |> Sparse.fold (fun i j acc -> Sparse.add (site_base + i) j acc) b.p.ns
            |> port_links
            |> link_links
  in
  { nodes = ns; adj = adj }

let to_dot t =
  let to_digraph_nodes =
    List.fold_left (fun acc n ->
        (Printf.sprintf "%d [label=\"%s\"]\n" n.ident n.lbl) ^ acc)
      "" t.nodes;
  in
  let to_digraph_edges =
    Sparse.fold (fun i j acc -> (Printf.sprintf "%d -> %d\n" i j) ^ acc) t.adj ""
  in
  "digraph {\n" ^ to_digraph_nodes ^ to_digraph_edges ^ "}"

(* Main *)
let () =
  Arg.parse options gather_files
    "Usage: flatten_big <file1>";
  if !in_file = "" then failwith "You must provide an input file";
  let b = read_ch (open_in !in_file) |> Big.of_string in
  print_endline (to_dot (flatten_target b))
