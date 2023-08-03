(* Dynamically resizing Bitsets with immutable interface *)

include Set.S with type elt = int

val to_string : t -> string
val shift : int -> t -> t
val ordinal : int -> t

val to_list : t -> int list
