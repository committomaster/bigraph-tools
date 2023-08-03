open Yojson.Safe

let json_string = {|
  {"number" : 42,
   "string" : "yes",
   "list": ["for", "sure", 42]}|}
(* val json_string : string *)

let json = Yojson.Safe.from_string json_string
(* val json : Yojson.Safe.t *)
(*
let () = Format.printf "Parsed to %a" Yojson.Safe.pp json
*)

type t = int [@@deriving yojson]

type b = t [@@deriving yojson]

type a = {
  arg1 : int;
  arg2 : b;
} [@@deriving yojson]


let to_json_string a = Yojson.Safe.to_string (yojson_of_a a)

let of_json_string s = a_of_yojson (Yojson.Safe.from_string s)

let () =
  let test = {arg1=1;arg2=20} in
  print_string @@ to_json_string test;
  print_string "\n";
  print_string @@ to_json_string @@ of_json_string @@ to_json_string {arg1=20;arg2=1};
  print_string "\n";
  print_string @@ string_of_int @@ t_of_yojson (Yojson.Safe.from_string "5");
  print_string "\n"
