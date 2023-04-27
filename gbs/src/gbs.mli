(** This module provides a basic interface to the GBS solver. *)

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
  adj : (int * int) list;
}

val equal : string -> string -> bool

val match_one : string -> string ->
  ((int * int) list * (int * int) list * (int * int) list) list

val match_all : string -> string ->
  ((int * int) list * (int * int) list * (int * int) list) list

val count_sols : string -> string -> int

val sols_to_str :
  ((int * int) list * (int * int) list * (int * int) list) list
  -> string

val match_one_flat : t -> t ->
  ((int * int) list * (int * int) list * (int * int) list) list

val match_all_flat : t -> t ->
  ((int * int) list * (int * int) list * (int * int) list) list

val equal_flat : t -> t -> bool

val count_sols_flat : t -> t -> int

external gbs_equal : string -> string -> bool
  = "ocaml_gbs_equal"

external gbs_count_sols : string -> string -> int
  = "ocaml_gbs_count_sols"

external gbs_match_one : string -> string ->
  ((int * int) list * (int * int) list * (int * int) list) list
  = "ocaml_gbs_match_one"
(** pat -> target -> (nodes, edges, hyp) *)

external gbs_match_all : string -> string ->
  ((int * int) list * (int * int) list * (int * int) list) list
  = "ocaml_gbs_match_all"
(**/**)
