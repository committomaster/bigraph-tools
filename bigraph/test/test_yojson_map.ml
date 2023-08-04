(*module MyMap = Map.Make(String)

let () =
  let map = MyMap.empty in
  let map = MyMap.add "1" 1 map in
  MyMap.iter (fun s i -> print_string (s ^ ", " ^ string_of_int i)) map
*)

module type OrderedType = sig
  type t [@@deriving yojson]
  val compare : t -> t -> int
  (*val t_of_yojson : Yojson.Safe.t -> t
  val yojson_of_t : t -> Yojson.Safe.t
 *)
end

module Map = struct
  module type S = sig
    include Map.S
    val t_of_yojson : (Yojson.Safe.t -> 'a) -> Yojson.Safe.t -> 'a t
    val yojson_of_t : ('a -> Yojson.Safe.t) -> 'a t -> Yojson.Safe.t
  end

  module Make(O:OrderedType) = struct
    include Map.Make(O)

    let t_of_yojson data_of_yojson (json:Yojson.Safe.t) =
      list_of_yojson
        (fun (t:Yojson.Safe.t) ->
           match t with
           | `List [key_yojson; data_yojson] ->
             let key = O.t_of_yojson key_yojson in
             let data = data_of_yojson data_yojson in
             (key, data)
           | _ -> failwith "pair_of_yojson: invalid format"
        )
        json
      |> List.to_seq
      |> of_seq


    let yojson_of_t yojson_of_data (map:'a t) =
      to_seq map
      |> List.of_seq
      |> yojson_of_list (fun (i, j) -> `List [O.yojson_of_t i; yojson_of_data j])
      (* yojson_of_list (fun (i, j) -> Yojson.Safe.(`List) [O.yojson_of_t i ; yojson_of_data j]) (List.of_seq @@ to_seq map)*)
    end
end

module Int = struct
  type t = int [@@deriving yojson]

  let compare = Stdlib.compare
end



module M = Map.Make(Int)

type t = string M.t [@@deriving yojson]


let () =
  let s = M.empty |> M.add 1 "cc" |> M.add 2 "ss" in
  let json = M.yojson_of_t yojson_of_string s in
  print_endline @@ Yojson.Safe.to_string json;

  let t = M.empty |> M.add 1 "cc" in
  let json = M.yojson_of_t yojson_of_string t in
  print_endline @@ Yojson.Safe.to_string json;

  print_endline @@ Yojson.Safe.to_string @@ yojson_of_t t
