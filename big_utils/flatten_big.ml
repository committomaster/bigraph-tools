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

let pattern = ref false

let options =
  [
    ( "-pat",
      Arg.Set pattern,
      "Compute pattern flattening instead of target" )
  ]

type node = {
  ident : int;
  lbl   : string; (* Probably make this an int colour instead *)
  in_deg : int Option.t; (* Only if root is parent *)
  out_deg : int Option.t (* Only if site is child *)
}

(* Smart constructor *)
let node ?ind ?od i l =
  { ident = i; lbl = l; in_deg = ind; out_deg = od }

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

(* TODO: O(n) caching *)
let get_port_id (b : Big.t) n a pbase =
  let exception PortN of int in
  match Nodes.fold (fun x c acc ->
      if x = n then raise (PortN acc)
      else acc + Ctrl.arity c) b.n 0
  with
  | exception PortN p -> pbase + p + a
  | _ -> raise Exit

(* Node creation functions *)
let create_ns n b l = List.init n (fun i -> node (b + i) l)

let port_nodes (b : Big.t) base =
  Nodes.fold (fun _ c (b, acc) ->
       let ar = Ctrl.arity c in
       (b + ar, acc @ create_ns ar b "L"))
    b.n (base, [])
  |> snd

let closure_nodes (b : Big.t) base =
  Link.Lg.fold (fun l (i, acc) ->
      if is_closed_link l
      then (i + 1, acc @ [node i "ANCHOR" ])
      else (i, acc))
    b.l (base, [])
  |> snd

let port_links (b : Big.t) base adj =
  Nodes.fold
    (fun n c (b, acc) ->
       let ar = Ctrl.arity c in
       (b + ar, Sparse.add_list acc
          (List.init ar (fun i -> (n, b + i)))))
    b.n (base, adj)
  |> snd

  let link_links (b : Big.t) pbase cbase adj =
    Link.Lg.fold (fun l (c, acc) ->
        let ports =
        Link.Ports.fold (fun x y acc -> (x,y) :: acc) l.p []
        |> List.map (fun (n, a) -> get_port_id b n a pbase)
        in
        (* Add all links *)
        let acc' =
          cartesian ports ports
          |> List.filter (fun (x,y) -> x != y)
          |> Sparse.add_list acc
        in
        (* Closure if required *)
        if is_closed_link l then
          let cid = cbase + c in
          let acc'' = List.map (fun p -> (p, cid)) ports |> Sparse.add_list acc'
          in (c + 1, acc'')
        else (c, acc')
      ) b.l (0, adj)
    |> snd

(* Nodes get ids from *)
(* Roots n + x *)
(* Sites n + r + x *)
(* Ports n + r + s + x *)
(* Links n + r + s + ps + x *)
let flatten_target b =
  let open Big in
  let num_nodes = Nodes.size b.n in
  let root_base = num_nodes in
  let site_base = root_base + b.p.r in
  let port_base = site_base + b.p.s in
  let closure_base = port_base + Nodes.fold (fun _ c acc -> acc + Ctrl.arity c) b.n 0 in
  let total_nodes = closure_base + Link.closed_edges b.l in

  (* Add Nodes *)
  let ns = Nodes.fold (fun i c acc -> acc @ [ node i (Ctrl.long_name c) ]) b.n []
           @ create_ns b.p.r root_base "ROOT"
           @ create_ns b.p.s site_base "SITE"
           @ port_nodes b port_base
           @ closure_nodes b closure_base
  in
  (* Add Links *)
  let adj = Sparse.make total_nodes total_nodes
            |> Sparse.fold (fun i j acc -> Sparse.add i j acc) b.p.nn
            |> Sparse.fold (fun i j acc -> Sparse.add (root_base + i) j acc) b.p.rn
            |> Sparse.fold (fun i j acc -> Sparse.add (site_base + i) j acc) b.p.ns
            |> port_links b port_base
            |> link_links b port_base closure_base
  in
  { nodes = ns; adj = adj }

let flatten_pattern b =
  let open Big in
  let num_nodes = Nodes.size b.n in
  let port_base = num_nodes + b.p.s in
  let closure_base = port_base + Nodes.fold (fun _ c acc -> acc + Ctrl.arity c) b.n 0 in
  let total_nodes = closure_base + Link.closed_edges b.l in

  (* TODO: Probably a nicer way to write this *)
  let create_nodes =
    Nodes.fold (fun i c acc ->
        let rprnt = Sparse.fold (fun _ n acc -> if i = n then true else acc) b.p.rn false in
        let schld = Sparse.fold (fun n _ acc -> if i = n then true else acc) b.p.ns false in
        let nprnts = Sparse.fold (fun _ n acc -> if i = n then acc + 1 else acc) b.p.nn 0 in
        let nchld = Sparse.fold (fun n _ acc -> if i = n then acc + 1 else acc) b.p.nn 0 in
        acc @ [ node
                  i (Ctrl.long_name c)
                  ?ind:(if rprnt then Option.Some (0 + nprnts) else Option.None)
                  ?od:(if schld then Option.Some (0 + nchld) else Option.None)
              ]
          ) b.n []
  in

  (* Add Nodes *)
  let ns =
    create_nodes
    @ port_nodes b port_base
    @ closure_nodes b closure_base
  in
  (* Add Links *)
  let adj = Sparse.make total_nodes total_nodes
            |> Sparse.fold (fun i j acc -> Sparse.add i j acc) b.p.nn
            |> port_links b port_base
            |> link_links b port_base closure_base
  in
  { nodes = ns; adj = adj }

let to_dot t =
  let str_degs n =
    let get_val v =
      (Option.value (Option.map (fun i -> ">= " ^ string_of_int i) v) ~default:"")
    in
    if Option.is_some n.in_deg || Option.is_some n.out_deg
    then Printf.sprintf "{%s, %s}" (get_val n.in_deg) (get_val n.out_deg) else ""
  in
  let to_digraph_nodes =
    List.fold_left (fun acc n ->
        (Printf.sprintf "%d [label=\"%s %s\"]\n" n.ident n.lbl (str_degs n)) ^ acc)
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
  if !pattern
  then print_endline (to_dot (flatten_pattern b))
  else print_endline (to_dot (flatten_target b))
