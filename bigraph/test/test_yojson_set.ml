(*module Int_set =
  Set.Make
    (struct
      type t = int [@@deriving yojson]
      let compare = compare
    end)
*)

module type OrderedType = sig
  type t [@@deriving yojson]
  val compare : t -> t -> int
  (*val t_of_yojson : Yojson.Safe.t -> t
  val yojson_of_t : t -> Yojson.Safe.t
  *)
end

module Set = struct
  module type S = sig
    include Set.S
    val t_of_yojson : Yojson.Safe.t -> t
    val yojson_of_t : t -> Yojson.Safe.t
  end
  module Make(O:OrderedType) = struct
    include Set.Make(O)

    let t_of_yojson (json:Yojson.Safe.t) =
      list_of_yojson O.t_of_yojson json |> of_list

    let yojson_of_t (t:t) =
      to_seq t |> List.of_seq |> yojson_of_list O.yojson_of_t
  end
end

module Int = struct
  type t = int [@@deriving yojson]
  let compare = Stdlib.compare
end

module M = Set.Make(Int)

let () =
  let s =
    M.empty
    |> M.add 1
    |> M.add 2
    |> M.add 3 in
  (*let json = [%yojson_of: M.t] s in*)

  let json = M.yojson_of_t s in
  print_string @@ Yojson.Safe.to_string json;
  print_string "\n"

(*
  let set = Int_set.empty in
  let set = Int_set.add 1 set in
  Int_set.iter (fun i -> print_string @@ string_of_int i) set;

  print_endline "";
  (*print_string @@ Yojson.Safe.to_string @@ Int_set.yojson_of_t set*)
*)
