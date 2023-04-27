[%%import "solver_config.h"]

(** This module provides operation to flatten a bigraph to a directed graph with
    special nodes and constraints as defined in:

    "Archibald, Blair; Burns, Kyle; McCreesh, Ciaran; Sevegnani, Michele
    Practical Bigraphs via Subgraph Isomorphism, CP2021"

    @author Blair Archibald *)

(** Flattened node representation *)
type node = {
  ident : int;
  lbl   : string;
  name  : string;
  in_deg : int list; (* Only if root is parent *)
  out_deg : int list (* Only if site is child *)
}

(** Type of flattened digraphs *)
type t = {
  nodes : node list;
  adj : Sparse.t;
}

(** Convert a bigraph to flattened target representation *)
val flatten_target : Big.t -> t

(** Convert a bigraph to flattened pattern representation *)
val flatten_pattern : Big.t -> t

[%%if defined BIG_ALL_SOLVERS]
val toGBS : t -> Gbs.t
[%%endif]
