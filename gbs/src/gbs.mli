(** This module provides a basic interface to the GBS solver. *)

val equal : string -> string ->
  ((int * int) list * (int * int) list * (int * int list) list) list

val match_one : string -> string ->
  ((int * int) list * (int * int) list * (int * int list) list) list

val match_all : string -> string ->
  ((int * int) list * (int * int) list * (int * int list) list) list

external gbs_equal : string -> string ->
  ((int * int) list * (int * int) list * (int * int list) list) list
  = "ocaml_gbs_equal"

external gbs_match_one : string -> string ->
  ((int * int) list * (int * int) list * (int * int list) list) list
  = "ocaml_gbs_match_one"
(** pat -> target -> (nodes, edges, hyp) *)

external gbs_match_all : string -> string ->
  ((int * int) list * (int * int) list * (int * int list) list) list
  = "ocaml_gbs_match_all"
(**/**)
