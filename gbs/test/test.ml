open Gbs
(* Hardcoded for now *)
(* P27 *)
let pat =
{|
{(0, Signal:1),(1, Router:2)}
2 2 1
100
010
011
000
({}, {}, {(0, 1), (1, 1)})
({}, {n1}, {(1, 1)})
|}

(* T17 *)
let tar =
{|
{(0, Internet:0),(1, Signal:1),(2, Router:2)}
1 3 0
110
000
001
000
({}, {}, {(1, 1), (2, 1)})
({}, {}, {(2, 1)})
|}

let () =
  Printf.printf "Match: %s\n" (sols_to_str (match_one pat tar));
  Printf.printf "Match ALL: %s\n" (sols_to_str (match_all pat tar));
  Printf.printf "Equal: %s\n" ((string_of_bool (equal pat tar)));
  Printf.printf "Equal Same: %s\n" ((string_of_bool (equal tar tar)));
