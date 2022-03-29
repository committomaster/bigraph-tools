type t

type var = int (* positive integers *)

type lit = int (* non zero integers *)

type value = False | True | Unknown

type solution = SAT | UNSAT

external create : unit -> t = "ocaml_cadical_new"

external __solve : t -> int = "ocaml_cadical_solve"

external __simplify : t -> int -> int = "ocaml_cadical_simplify"

external add_clause_empty : t -> unit = "ocaml_cadical_add_clause_empty"

external add_clause_unit : t -> lit -> unit = "ocaml_cadical_add_clause_unit"

external add_clause_binary : t -> lit -> lit -> unit
  = "ocaml_cadical_add_clause_binary"

external add_clause_ternary : t -> lit -> lit -> lit -> unit
  = "ocaml_cadical_add_clause_ternary"

external add_clause_quaternary : t -> lit -> lit -> lit -> lit -> unit
  = "ocaml_cadical_add_clause_quaternary"

external add_clause : t -> lit list -> unit = "ocaml_cadical_add_clause"

external __value : t -> var -> int = "ocaml_cadical_value"

external get_option : t -> string -> int = "ocaml_cadical_get_option"

external set_option : t -> string -> int -> bool = "ocaml_cadical_set_option"

external print_stats : t -> unit = "ocaml_cadical_print_statistics"

external vars : t -> int = "ocaml_cadical_vars"

external irredundant : t -> int64 = "ocaml_cadical_irredundant"

external redundant : t -> int64 = "ocaml_cadical_redundant"

let simplify ?(rounds = 3) solver = ignore (__simplify solver rounds)

external __all_solutions_true : t -> var list -> var list list
  = "ocaml_cadical_solve_all"

let solve s =
  match __solve s with
  | 10 -> Ok SAT
  | 20 -> Ok UNSAT
  | x ->
      assert (x = 0);
      Error x

let value_of s var =
  let v = __value s var in
  if v > 0 then True else if v < 0 then False else Unknown

let pos_lit var =
  assert (var > 0);
  var

let neg_lit var =
  assert (var > 0);
  -var

let negate lit = -lit

let string_of_value = function
  | False -> "false"
  | True -> "true"
  | Unknown -> "unknown"

let var_of_int x =
  assert (x > 0);
  x

let get_models ?(vars = []) solver = __all_solutions_true solver vars
