open Bogue
module W = Widget
module L = Layout

let lorem = "Sed ut perspiciatis,
unde omnis iste natus error sit voluptatem accusantium doloremque laudantium, totam rem aperiam eaque ipsa, quae ab illo inventore veritatis et quasi architecto beatae vitae dicta sunt, explicabo.
Nemo enim ipsam voluptatem, quia voluptas sit, aspernatur aut odit aut fugit, sed quia consequuntur magni dolores eos, qui ratione voluptatem sequi nesciunt, neque porro quisquam est, qui dolorem ipsum, quia dolor sit, amet, consectetur, adipisci velit, sed quia non numquam eius modi tempora incidunt, ut labore et dolore magnam aliquam quaerat voluptatem."


let main () =
  let td = W.text_display lorem in
  let layout = L.resident td in
  (*let layout = L.make_clip ~h:300 layout in*)
  let board = Bogue.of_layout layout in
  Bogue.run board

let () = main ();
  Bogue.quit ()
