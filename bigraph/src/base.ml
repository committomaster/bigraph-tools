let int_equal (a : int) (b : int) = a = b [@@inline]
let int_compare a b = a - b [@@inline]

module type Pp = sig
  type t (*[@@deriving yojson]*)

  val pp : Format.formatter -> t -> unit

  (*val t_of_yojson : Yojson.Safe.t -> t
    val yojson_of_t : t -> Yojson.Safe.t*)
end

(*
module type Map_S = sig
  type key
  type +'a t
  val empty : 'a t

  val is_empty : 'a t -> bool
  val mem : key -> 'a t -> bool
  val add : key -> 'a -> 'a t -> 'a t
  val singleton : key -> 'a -> 'a t
  val remove : key -> 'a t -> 'a t
  val merge : (key -> 'a option -> 'b option -> 'c option) ->
       'a t -> 'b t -> 'c t
  val compare : ('a -> 'a -> int) -> 'a t -> 'a t -> int
  val equal : ('a -> 'a -> bool) -> 'a t -> 'a t -> bool
  val iter : (key -> 'a -> unit) -> 'a t -> unit
  val fold : (key -> 'a -> 'b -> 'b) -> 'a t -> 'b -> 'b
  val for_all : (key -> 'a -> bool) -> 'a t -> bool
  val exists : (key -> 'a -> bool) -> 'a t -> bool
  val filter : (key -> 'a -> bool) -> 'a t -> 'a t
  val partition : (key -> 'a -> bool) -> 'a t -> 'a t * 'a t
  val cardinal : 'a t -> int
  val bindings : 'a t -> (key * 'a) list
  val min_binding : 'a t -> key * 'a
  val max_binding : 'a t -> key * 'a
  val choose : 'a t -> key * 'a
  val split : key -> 'a t -> 'a t * 'a option * 'a t
  val find : key -> 'a t -> 'a
  val choose_opt : 'a t -> (key * 'a) option
  val find_opt : key -> 'a t -> 'a option
  val map : ('a -> 'b) -> 'a t -> 'b t
  val mapi : (key -> 'a -> 'b) -> 'a t -> 'b t
  val min_binding_opt : 'a t -> (key * 'a) option
  val max_binding_opt : 'a t -> (key * 'a) option
  val to_seq : 'a t -> (key * 'a) Seq.t
  val of_seq : (key * 'a) Seq.t -> 'a t
  val t_of_yojson : Yojson.Safe.t -> 'a t
  val yojson_of_t : 'a t -> Yojson.Safe.t

end

module type Map_opt_S = sig
  type key
  type +'a t
  val empty : 'a t

  val is_empty : 'a t -> bool
  val mem : key -> 'a t -> bool
  val add : key -> 'a -> 'a t -> 'a t
  val singleton : key -> 'a -> 'a t
  val remove : key -> 'a t -> 'a t
  val merge : (key -> 'a option -> 'b option -> 'c option) ->
       'a t -> 'b t -> 'c t
  val compare : ('a -> 'a -> int) -> 'a t -> 'a t -> int
  val equal : ('a -> 'a -> bool) -> 'a t -> 'a t -> bool
  val iter : (key -> 'a -> unit) -> 'a t -> unit
  val fold : (key -> 'a -> 'b -> 'b) -> 'a t -> 'b -> 'b
  val for_all : (key -> 'a -> bool) -> 'a t -> bool
  val exists : (key -> 'a -> bool) -> 'a t -> bool
  val filter : (key -> 'a -> bool) -> 'a t -> 'a t
  val partition : (key -> 'a -> bool) -> 'a t -> 'a t * 'a t
  val cardinal : 'a t -> int
  val bindings : 'a t -> (key * 'a) list
  (*val min_binding : 'a t -> key * 'a*)
  (*val max_binding : 'a t -> key * 'a*)
  (*val choose : 'a t -> key * 'a*)
  val split : key -> 'a t -> 'a t * 'a option * 'a t
  (*val find : key -> 'a t -> 'a*)
  val choose : 'a t -> (key * 'a) option
  val find : key -> 'a t -> 'a option
  val map : ('a -> 'b) -> 'a t -> 'b t
  val mapi : (key -> 'a -> 'b) -> 'a t -> 'b t
  val min_binding : 'a t -> (key * 'a) option
  val max_binding : 'a t -> (key * 'a) option
  val t_of_yojson : Yojson.Safe.t -> 'a t
  val yojson_of_t : 'a t -> Yojson.Safe.t

end
*)
let pp_print_pair ~open_b ~first ~last ~sep a b out p =
  open_b out ();
  first out;
  a out (fst p);
  sep out;
  b out (snd p);
  last out;
  Format.pp_close_box out ()

(*Map.S*)
module M_opt (M_lib : Map.S) (P : Pp with type t = M_lib.key) = struct
  include M_lib

  let find_exn = find
  let find = find_opt
  let choose = choose_opt
  let min_binding = min_binding_opt
  let max_binding = max_binding_opt

 (* let t_of_yojson (json:Yojson.Safe.t) = list_of_yojson M_lib.t_of_yojson json |> List.to_seq |> of_seq

  let yojson_of_t (t:'a M_lib.t) = to_seq t |> List.of_seq |> yojson_of_list M_lib.yojson_of_t
 *)

  let pp ~open_b ~first ~last ~sep pp_b out m =
    let open Format in
    let pp_binding out a b =
      pp_print_pair ~open_b:pp_open_hbox
        ~first:(fun out -> pp_print_string out "(")
        ~last:(fun out -> pp_print_string out ")")
        ~sep:(fun out ->
          pp_print_string out ",";
          pp_print_space out ())
        P.pp pp_b out (a, b)
    in
    open_b out ();
    first out;
    (match min_binding m with
    | None -> ()
    | Some (a, b) ->
        let m' = remove a m in
        pp_binding out a b;
        iter
          (fun a b ->
            sep out;
            pp_binding out a b)
          m');
    last out;
    pp_close_box out ()
end

module type S_opt_int = sig
  include Set.S with type elt = int

  val find : elt -> t -> elt option
  val min_elt : t -> elt option
  val max_elt : t -> elt option
  val choose : t -> elt option
end

module type Set_S = sig
  type elt
  type t
  val empty : t
  val is_empty : t -> bool
  val mem : elt -> t -> bool
  val add : elt -> t -> t
  val singleton : elt -> t
  val remove : elt -> t -> t
  val union : t -> t -> t
  val inter : t -> t -> t
  val disjoint : t -> t -> bool
  val diff : t -> t -> t
  val compare : t -> t -> int
  val equal : t -> t -> bool
  val subset : t -> t -> bool
  val iter : (elt -> unit) -> t -> unit
  val map : (elt -> elt) -> t -> t
  val choose_opt : t -> elt option
  val find_opt : elt -> t -> elt option
  val min_elt_opt : t -> elt option
  val max_elt_opt : t -> elt option
  val fold : (elt -> 'a -> 'a) -> t -> 'a -> 'a
  val t_of_yojson : Yojson.Safe.t -> t
  val yojson_of_t : t -> Yojson.Safe.t
end


module S_opt (S_lib : Set.S) (P : Pp with type t = S_lib.elt) = struct
  include S_lib

  let find = find_opt
  let min_elt = min_elt_opt
  let max_elt = max_elt_opt
  let choose = choose_opt

  let is_singleton s =
    try
      fold (fun _ acc -> if acc > 1 then raise_notrace Exit else acc + 1) s 0
      = 1
    with Exit -> false

  let pp ~open_b ~first ~last ~sep out s =
    let open Format in
    open_b out ();
    first out;
    (match min_elt s with
    | None -> ()
    | Some min ->
        let s' = remove min s in
        P.pp out min;
        iter
          (fun x ->
            sep out;
            P.pp out x)
          s');
    last out;
    pp_close_box out ()

  (*let t_of_yojson = S_lib.t_of_yojson
  let yojson_of_t = S_lib.yojson_of_t
  *)
end

module Predicate = struct
  type t = string * int

  let compare = compare
  let equal x y = x = y
  let hash = Hashtbl.hash
end

module M_int = (*struct
                 module Tmp =*)
    struct
      module Tmp =
        M_opt
          (Map.Make
             (struct
               type t = int [@@deriving yojson]
               let compare = int_compare
         (*let t_of_yojson (json:Yojson.Safe.t) = int_of_yojson json
           let yojson_of_t (t:t) = yojson_of_int t*)
             end))
          (struct
            type t = int [@@deriving yojson]
            let pp = Format.pp_print_int
          end)
      include Tmp

      (*let yojson_of_ctrl m = Tmp.bindings m |> [%yojson_of: (int * Ctrl.t) list]
      let ctrl_of_yojson json = [%of_yojson: (int * Ctrl.t) list] json |> List.to_seq |> of_seq
      *)
      (*let yojson_of_intset m = Tmp.bindings m |> [%yojson_of: (int * IntSet.t) list]
      let instset_of_yosjon json = [%of_yojson: (int * IntSet.t) list] json |> List.to_seq |> of_seq
 *)
      end

(*
  include Tmp

  (*let yojson_of_t (t:int t) = Tmp.bindings t |> [%yojson_of: (int * int) list]

  let t_of_yojson (json:Yojson.Safe.t) = [%of_yojson: (int * int) list] json
  *)
end*)

(*let t_of_yojson json =
  match int_of_yojson json with
  | exception _ -> Error "Invalid JSON"
  | v -> Ok v
*)



module M_string =
  M_opt
    (Map.Make
       (String))
       (struct
         type t = string [@@deriving yojson]

         let pp = Format.pp_print_string
       end)

module S_string =
  S_opt
    (Set.Make
    (*(String)*)
    (struct
    type t = string [@@deriving yojson]
    let compare = compare
    let t_of_yojson = Yojson.Safe.to_string
    end))

    (struct
         type t = string [@@deriving yojson]

         let pp = Format.pp_print_string
       end)

module S_predicate = Set.Make (Predicate)

module H_int = struct
  include Hashtbl.Make (struct
    type t = int

    let equal = int_equal
    let hash = Hashtbl.hash
  end)

  let find = find_opt
end

module H_string = struct
  include Hashtbl.Make (struct
    type t = string

    let equal (x : string) y = x = y
    let hash = Hashtbl.hash
  end)

  let find = find_opt
end

module H_predicate = struct
  include Hashtbl.Make (Predicate)

  let find = find_opt
end

let safe = function Some v -> v | None -> assert false

let pair_compare fa fb ((a0, b0) : 'a * 'b) ((a1, b1) : 'a * 'b) =
  match fa a0 a1 with 0 -> fb b0 b1 | x -> x
  [@@inline]

let ints_compare (i0, p0) (i1, p1) =
  match i0 - i1 with 0 -> p0 - p1 | x -> x
  [@@inline]

let string_of_ints a b = "(" ^ string_of_int a ^ "," ^ string_of_int b ^ ")"

let opt_equal eq a b =
  match (a, b) with
  | None, None -> true
  | None, _ | _, None -> false
  | Some v, Some v' -> eq v v'

let flip f x y = f y x [@@inline]
let flip2 f a b c = f a c b [@@inline]

(* "\n12\n4\n678\n" -> ["12"; "4"; "678"] "01234\n" -> ["01234"] "0123" ->
   ["0123"] *)
let parse_lines = Str.(split (regexp_string "\n"))

(* "{}" -> "" "[123]" -> "123" *)
let remove_block_delims s =
  if String.length s >= 2 then String.(sub s 1 (length s - 2))
  else invalid_arg "String \"" ^ s ^ "\" has no block delimiters"

(* Funcitons on square matrices *)

let fold_matrix f m acc =
  Array.fold_left
    (fun (i, acc) r ->
      ( i + 1,
        Array.fold_left (fun (j, acc) x -> (j + 1, f acc i j x)) (0, acc) r
        |> snd ))
    (0, acc) m
  |> snd

let iter_matrix f m =
  Array.iteri (fun i r -> Array.iteri (fun j x -> f i j x) r) m

let is_square_matrix m =
  let x = Array.length m in
  Array.for_all (fun r -> Array.length r = x) m

let elements_matrix m = fold_matrix (fun acc _ _ x -> x :: acc) m []

(* m is assumed square *)
let size_matrix m =
  match Array.length m with 0 -> 0 | r -> r * Array.length m.(0)

(* List utilities *)

let list_equal f a b = List.length a = List.length b && List.for_all2 f a b

let list_of_pair (a, b) = [ a; b ] [@@inline]

let cartesian a b =
  List.fold_left
    (fun acc j -> List.fold_left (fun acc j' -> (j, j') :: acc) acc b)
    [] a

let list_rev_split_left l = List.fold_left (fun res (a, _) -> a :: res) [] l

(* Fold over n-1,..,0 *)
let rec fold_n acc n f =
  assert (n >= 0);
  if n >= 1 then fold_n (f (n - 1) acc) (n - 1) f else acc

(* Iterate until you get a Some value. None if you never get a Some value *)
let iter_till_some f ls =
  let rec aux_ acc xs =
    match acc with
    | Some _ as r -> r
    | None -> ( match xs with [] -> None | y :: ys -> aux_ (f y) ys)
  in
  aux_ None ls
