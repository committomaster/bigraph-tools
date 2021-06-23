(** This module provides a basic interface to the CaDiCaL SAT solver.

    @author Michele Sevegnani *)

(** {2 Datatypes} *)

type t
(** The type of CaDiCaL solvers. *)

type var
(** The type of variables. *)

type lit
(** The type of literals. *)

(** The type of variable values. *)
type value = False | True | Unknown

(** The type of CaDiCaL solver solutions. *)
type solution = SAT | UNSAT

val create : unit -> t

val solve : t -> (solution, int) result

val simplify : ?rounds:int -> t -> unit

val value_of : t -> var -> value

val get_models : ?vars:var list -> t -> var list list
(** Return a list of valid models. Note, only [true] variables are included
    in each model. Optional argument [vars] is a list of variables that are
    banned at each iteration. If this argument is missing all variables are
    banned. *)

val var_of_int : int -> var

val add_clause_empty : t -> unit

val add_clause_unit : t -> lit -> unit

val add_clause_binary : t -> lit -> lit -> unit

val add_clause_ternary : t -> lit -> lit -> lit -> unit

val add_clause_quaternary : t -> lit -> lit -> lit -> lit -> unit

val add_clause : t -> lit list -> unit

val string_of_value : value -> string
(** Convert a value to a string. *)

val pos_lit : var -> lit
(** Return the positive literal for a variable. *)

val neg_lit : var -> lit
(** Return the negative literal for a variable. *)

val negate : lit -> lit
(** Negate a literal. *)

val print_stats : t -> unit

val set_option : t -> string -> int -> bool

val get_option : t -> string -> int

val vars : t -> int
(** Maximum variable index. *)

val redundant : t -> int64
(** Number of active redundant clauses. *)

val irredundant : t -> int64
(** Number of active irredundant clauses. *)

(**/**)
