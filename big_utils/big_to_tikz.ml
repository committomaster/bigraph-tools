(* Very simple bigraph to tikz starter so I don't need to define everything
   from scratch. Output files *WILL* need modifed. But should save some
   typing and speed things along *)
open Bigraph
open IntSet

(* Read all lines from a channel and return a string *)
let read_ch ch =
  let rec read_lines out ch =
    try read_lines (input_line ch :: out) ch
    with End_of_file ->
      close_in ch;
      List.rev out
  in
  read_lines [] ch |> String.concat "\n"

(* Arg handling *)
let draw_rr = ref false
let standalone = ref false
let spacing = ref 1.0
let instmap = ref ""

let options =
  [
    ( "-rr",
      Arg.Set draw_rr,
      "Draw a reaction rule rather than a single state" );
    ( "-standalone",
      Arg.Set standalone,
      "Make the output compile with pdflatex" );
    ( "-spacing",
      Arg.Set_float spacing,
      "Change default spacing between nodes" );
    ( "-instmap",
      Arg.Set_string instmap,
      "Provide and instantiation map to draw" );
  ]

let in_files = ref []
let gather_files f = in_files := !in_files @ [ f ]

(* Standalone Header *)
let gen_standalone s =
  {|
\documentclass[crop,tikz]{standalone}
\usetikzlibrary{fit}
\usetikzlibrary{positioning}
\usetikzlibrary{calc}
\usetikzlibrary{shapes}
\usetikzlibrary{shapes.geometric}
\usetikzlibrary{shapes.multipart}
\usetikzlibrary{shapes.gates.logic.US}
\usetikzlibrary{arrows}
\usetikzlibrary{arrows.meta}

\tikzset{
  big edge/.style={
    green,
    thick,
  },
  big edgep/.style={
    big edge,
    -{Circle[fill=black,black,width=2,length=2,sep=-1]}
  },
  big pedge/.style={
    big edge,
    {Circle[fill=black,black,width=2,length=2,sep=-1]}-
  },
  big pedgep/.style={
    big edge,
    {Circle[fill=black,black,width=2,length=2,sep=-1]}-{Circle[fill=black,black,width=2,length=2,sep=-1]}
  },
  big edgec/.style={
    big edge,
    -{Bar[fill=green,green,width=4,length=0,sep=0]}
  },
  big pedgec/.style={
    big edge,
    {Circle[fill=black,black,width=2,length=2,sep=-1]}-{Bar[fill=black,black,width=4,length=0,sep=0]}
  },
  big region/.style={
    draw,
    rectangle,
    rounded corners=1.5,
    dashed,
    dash pattern=on 1pt off 1pt,
    thin,
    gray,
  },
  big site/.style={
    big region,
    fill=gray!60,
    text=black,
  },
  big react/.style={
    black,
    thick,
    -stealth,
    line width=3,
    shorten <=3,
    shorten >=3,
  },
  big react rev/.style={
    black,
    thick,
    stealth-stealth,
    line width=3,
    shorten <=3,
    shorten >=3,
  },
  big inst map/.style={
    thick,
    -stealth,
    blue,
    dashed
  },
  lbl/.style={
    font=\tiny\sf,
    inner sep=1,
  },
  lbl conc/.style={
    font=\tiny,
    inner sep=1,
  }
}
\usepackage{amsmath,amssymb,amsfonts}
\DeclareMathOperator{\react}{\mathrel{\frac{\raisebox{0.75mm}{\begin{scriptsize}\ensuremath{\hspace*{1mm}\ \hspace*{1mm}}\end{scriptsize}}}{}} \joinrel{\!\!\vartriangleright}}
\newcommand{\xreact}[1]{\operatorname{\mathrel{\frac{\raisebox{0.75mm}{\begin{scriptsize}\ensuremath{\hspace*{1mm}\ #1 \hspace*{1mm}}\end{scriptsize}}}{}} \joinrel{\!\!\vartriangleright}}}
\newcommand{\xreacts}[1]{\operatorname{\mathrel{\frac{\raisebox{0.75mm}{\begin{scriptsize}\ensuremath{\hspace*{1mm}\ #1 \hspace*{1mm}}\end{scriptsize}}}{}} \joinrel{\!\!\vartriangleright^*}}}
\newcommand{\reactp}[1]{\operatorname{\mathrel{\frac{\raisebox{0.75mm}{\begin{scriptsize}\ensuremath{\hspace*{1mm}\ #1 \hspace*{1mm}}\end{scriptsize}}}{}} \joinrel{\!\!\vartriangleright}}}
\DeclareMathOperator{\rrul}{\mathrel{\frac{\raisebox{0.75mm}{\begin{scriptsize}\ensuremath{\hspace*{1mm}\ \hspace*{1mm}}\end{scriptsize}}}{}} \joinrel{\!\!\blacktriangleright}}
\newcommand{\xrrul}[1]{\operatorname{\mathrel{\frac{\raisebox{0.75mm}{\begin{scriptsize}\ensuremath{\hspace*{1mm}\ #1 \hspace*{1mm}}\end{scriptsize}}}{}} \joinrel{\!\!\blacktriangleright}}}
\newcommand{\xrruls}[1]{\operatorname{\mathrel{\frac{\raisebox{0.75mm}{\begin{scriptsize}\ensuremath{\hspace*{1mm}\ #1 \hspace*{1mm}}\end{scriptsize}}}{}} \joinrel{\!\!\blacktriangleright^*}}}
\newcommand{\rrulp}[1]{\operatorname{\mathrel{\frac{\raisebox{0.75mm}{\begin{scriptsize}\ensuremath{\hspace*{1mm}\ #1 \hspace*{1mm}}\end{scriptsize}}}{}} \joinrel{\!\!\blacktriangleright}}}
\newcommand{\rrula}[2]{\operatorname{\mathrel{\frac{\raisebox{0.75mm}{\begin{scriptsize}\ensuremath{\hspace*{1mm}\ #1 \hspace*{1mm}}\end{scriptsize}}}{\begin{scriptsize}\ensuremath{\hspace*{1mm}\ #2 \hspace*{1mm}}\end{scriptsize}}}\joinrel{\!\!\blacktriangleright}}}

\begin{document}
|}
  ^ s ^ "\n \\end{document}"

(* Create the tree structure through lists (in order) *)
type ntype = [ `N of int | `S of int * bool | `None ]

let ntype_str = function
  | `N i -> "n" ^ string_of_int i
  | `S (i, left) -> "s" ^ string_of_int i ^ (if left then "l" else "r")
  | `None -> ""

let leaves pg isLeft =
  let isLeaf n =
    let s = Sparse.chl pg.Place.ns n |> IntSet.cardinal in
    let ns = Sparse.chl pg.Place.nn n |> IntSet.cardinal in
    s + ns = 0
  in
  let rec go (t : int) : ntype list =
    if isLeaf t then [ `N t ]
    else
      let ns = Sparse.chl pg.Place.nn t |> IntSet.elements in
      let ss =
        Sparse.chl pg.Place.ns t |> IntSet.elements
        |> List.map (fun s -> `S (s, isLeft))
      in
      let children = List.map go ns |> List.concat in
      children @ ss
  in
  let top =
    List.init pg.Place.r (fun i -> i)
    |> List.map (fun r -> Sparse.chl pg.Place.rn r |> IntSet.elements)
    |> List.concat
  in
  List.map go top |> List.concat |> List.rev

let print_leafs ls =
  print_endline (List.map ntype_str ls |> String.concat ",")

let ctrl_name c = String.uncapitalize_ascii @@ Ctrl.name c

(* Main algorithm *)
let get_all_control_names big =
  let module S = Set.Make (String) in
  let names =
    Nodes.fold
      (fun _ ctrl acc -> S.add (ctrl_name ctrl) acc)
      big.Big.n S.empty
  in
  S.elements names

let gen_names b =
  let out =
    Link.outer b.Big.l |> Link.Face.elements
    |> List.map (fun (Link.Name n) -> n)
  in
  let name prev n =
    if prev != "" then
      Printf.sprintf "\n\\node[right=1 of name_%s] (name_%s) {\\tiny $%s$};"
        prev n n
    else
      Printf.sprintf
        "\n\
         \\node[] at ($(r0.north west) + (0,0.3)$) (name_%s) {\\tiny $%s$};"
        n n
  in
  let s, _ =
    List.fold_left (fun (s, prev) n -> (s ^ name prev n, n)) ("", "") out
  in
  s

let sanitise_lbls = Str.global_replace (Str.regexp "_") "\\_"

let num_connections e =
  let ports = IntSet.cardinal (Link.Ports.to_IntSet e.Link.p) in
  let onames = Link.Face.cardinal e.Link.o in
  ports + onames

let gen_links b =
  let output_closure e =
    if Link.Ports.cardinal e.Link.p = 0 then "" else
    let n = Link.Ports.to_IntSet e.Link.p |> IntSet.elements |> List.hd in
    Printf.sprintf
      "\n\\draw[big edgec] (n%d) to[out=0,in=-90] ($(n%d) + (0.3,0.3)$);" n n
  in
  let output_direct e =
    let ps =
      Link.Ports.to_IntSet e.Link.p
      |> IntSet.elements
      |> List.map (fun n -> "n" ^ string_of_int n)
    in
    let ns =
      Link.Face.elements e.Link.o
      |> List.map (fun (Link.Name n) -> n)
      |> List.map (fun n -> "name_" ^ n)
    in
    let ns' = ps @ ns in
    let n1 = List.hd ns' in
    let n2 = List.hd (List.tl ns') in
    Printf.sprintf "\n\\draw[big edge] (%s) to[out=0,in=-90] (%s);" n1 n2
  in
  let output_hyper e i =
    let ps =
      Link.Ports.to_IntSet e.Link.p
      |> IntSet.elements
      |> List.map (fun n -> "n" ^ string_of_int n)
    in
    let ns =
      Link.Face.elements e.Link.o
      |> List.map (fun (Link.Name n) -> n)
      |> List.map (fun n -> "name_" ^ n)
    in
    let p_h = ps |> List.hd in
    (* Will fail for name only links *)
    let h_def =
      Printf.sprintf "\n\\coordinate (h%d) at ($(%s) + (0.3,0.3)$);" i p_h
    in
    h_def
    ^ List.fold_left
        (fun acc n ->
          acc
          ^ Printf.sprintf "\n\\draw[big edge] (%s) to[out=0,in=-90] (h%d);"
              n i)
        "" ps
    ^ List.fold_left
        (fun acc n ->
          acc
          ^ Printf.sprintf "\n\\draw[big edge] (%s) to[out=-90,in=90] (h%d);"
              n i)
        "" ns
  in
  let f edg i =
    match num_connections edg with
    | 1 -> (output_closure edg, i)
    | 2 -> (output_direct edg, i)
    | _ -> (output_hyper edg i, i + 1)
  in
  Link.Lg.fold
    (fun edg (s, i) ->
      let s', i' = f edg i in
      (s ^ s', i'))
    b.Big.l ("", 0)
  |> fst

let gen_regions b =
  let rs = List.init b.Big.p.r (fun i -> i) in
  let getFitNodes r =
    Sparse.fold
      (fun i j acc -> if i = r then j :: acc else acc)
      b.Big.p.rn []
  in
  let nodeDef r fit =
    let fit_str =
      List.map
        (fun i -> "(n" ^ string_of_int i ^ ")(n" ^ string_of_int i ^ "l)")
        fit
      |> String.concat ""
    in
    Printf.sprintf "\n\\node[big region, fit=%s] (r%d) {};" fit_str r
  in
  List.fold_left
    (fun acc r ->
      let fit = getFitNodes r in
      acc ^ nodeDef r fit)
    "" rs

let gen_fit_nodes levels b left =
  let getFitNodes l =
    let nfit =
      Sparse.fold
        (fun i j acc -> if i = l then j :: acc else acc)
        b.Big.p.nn []
      |> List.map (fun i -> Printf.sprintf "(n%d)(n%dl)" i i)
      |> String.concat ""
    in
    let sfit =
      Sparse.fold
        (fun i j acc -> if i = l then j :: acc else acc)
        b.Big.p.ns []
      |> List.map (fun i -> Printf.sprintf "(s%d%s)" i (if left then "l" else "r"))
      |> String.concat ""
    in
    nfit ^ sfit
  in
  let nodeDef n =
    let c = Base.safe @@ Nodes.get_ctrl n b.Big.n in
    let s = getFitNodes n in
    if s = "" then ""
    else
      Printf.sprintf
        "\n\
         \\node[%s, fit=%s, label={[inner sep=0.5, \
         name=n%dl]north:{\\sf\\tiny %s}}] (n%d) {};"
        (ctrl_name c) s n
        (sanitise_lbls @@ Ctrl.long_name c)
        n
  in
  let nodeDefns ls = List.fold_left (fun acc l -> acc ^ nodeDef l) "" ls in
  List.fold_left (fun acc ls -> acc ^ nodeDefns ls) "" levels

let gen_leaf_nodes left b =
  let levels = Sparse.levels b.Big.p.nn |> List.rev in
  let leafs = leaves b.Big.p left in
  let outputNode prev c n =
    let outN loc =
      Printf.sprintf
        "\n\
         \\node[%s, %s label={[inner sep=0.5, name=%sl]north:{\\sf\\tiny \
         %s}}] (%s) {};"
        (ctrl_name c) loc (ntype_str n)
        (sanitise_lbls @@ Ctrl.long_name c)
        (ntype_str n)
    in
    if prev != `None then
      outN (Printf.sprintf "right=%.2f of %s," !spacing (ntype_str prev))
    else outN ""
  in
  let outputSite prev s =
    let outS loc =
      Printf.sprintf "\n\\node[big site, %s] (%s){};" loc (ntype_str s)
    in
    if prev != `None then
      outS (Printf.sprintf "right=%.2f of %s," !spacing (ntype_str prev))
    else outS ""
  in
  let leafDefn n prev =
    match n with
    | `N n as n' ->
        let c = Base.safe @@ Nodes.get_ctrl n b.Big.n in
        outputNode prev c n'
    | `S _ as s' -> outputSite prev s'
    | `None -> ""
  in
  let ls, _ =
    List.fold_right
      (fun n (s, prev) -> (s ^ leafDefn n prev, n))
      leafs ("", `None)
  in
  ls ^ gen_fit_nodes (List.map IntSet.elements levels) b left

let gen_tikz ?(left=true) b = gen_leaf_nodes left b ^ gen_regions b ^ gen_names b ^ gen_links b

(* Generat tikz string *)
let tikz_state b =
  let ctrl_str =
    List.fold_right
      (fun n acc -> acc ^ ",\n" ^ n ^ "/.append style = {draw}")
      (get_all_control_names b) ""
  in
  Printf.sprintf
    {|
\begin{tikzpicture}[
  %s
  ]
    %s

\end{tikzpicture}
  |}
    ctrl_str (gen_tikz b)

let tikz_rr imap lhs rhs =
  let allCtrls =
    get_all_control_names lhs @ get_all_control_names rhs
    |> List.sort_uniq String.compare
  in
  let ctrl_str =
    List.fold_right
      (fun n acc -> acc ^ ",\n" ^ n ^ "/.append style = {draw}")
      allCtrls ""
  in
  let draw_inst_map =
    Fun.fold (fun r l acc ->
        let s = Printf.sprintf "\\draw[big inst map] (s%dr) to[looseness=0.8, out=-90, in=-90] (s%dl);" r l in
        s :: acc) imap []
    |> String.concat "\n"
  in
  Printf.sprintf
    {|
\begin{tikzpicture}[
  %s
  ]
  \begin{scope}[local bounding box=lhs, shift={(0,0)}]
    %s

  \end{scope}
  \begin{scope}[local bounding box=rhs, shift={($(lhs.east) + (1,0)$)}]
    %s

  \end{scope}

%s

  \node[xshift=0] at ($(lhs.east)!0.5!(rhs.west)$) {$\rrul$};
\end{tikzpicture}
  |}
    ctrl_str (gen_tikz ~left:true lhs) (gen_tikz ~left:false rhs) (draw_inst_map)

let () =
  Arg.parse options gather_files
    "Usage: big_to_tikz [-rr] [-standalone] <file1> [<file2>]";
  let tikzpic =
    if !draw_rr then (
      if List.length !in_files != 2 then
        failwith "You must provide 2 files to use -rr";
      let lhs = Big.of_string (read_ch (open_in (List.nth !in_files 0))) in
      let rhs = Big.of_string (read_ch (open_in (List.nth !in_files 1))) in
      let imap =
        if !instmap != "" then
          Fun.parse (!instmap |> String.split_on_char ',' |> List.map int_of_string)
        else Fun.empty
      in
      tikz_rr imap lhs rhs)
    else (
      if List.length !in_files != 1 then
        failwith "You must provide a single file to draw states";
      let big = Big.of_string (read_ch (open_in (List.nth !in_files 0))) in
      tikz_state big)
  in
  if !standalone then print_endline (gen_standalone tikzpic)
  else print_endline tikzpic
