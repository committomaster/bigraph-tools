open Bogue
module W = Widget
module L = Layout

let widget_sep () = W.icon "ellipsis-v"

let popup_error msg layout =
  Popup.info msg layout

let string_of_command c =
  if c = 0 then "full"
  else if c = 1 then "sim"
  else if c = 2 then "validate"
  else "format"

let string_of_format f =
  if f = 0 then "dot"
  else if f = 1 then "json"
  else if f = 2 then "svg"
  else "txt"

let main () =
  let background = L.theme_bg in
  let layout = L.empty ~w:950 ~h:550 ~name:"GUI - Bigrapher" () in

  (* Layout command *)
  let cmd_label = L.resident ~background (W.label " Choose command : ") in
  let radiolist_cmd = Radiolist.vertical [|"full"; "sim"; "validate"; "format"|] in
  let cmd_layout = Radiolist.layout radiolist_cmd in
  let layout_cmd = L.flat ~align:Draw.Center [cmd_label ; cmd_layout] in
  (*Space.make_hfill cmd_layout;*)

  (* Layout model file *)
  let file_label = L.resident ~background (W.label  " Model file : ") in
  let file_input = W.text_input ~text:(FileUtil.pwd ()) ~prompt:(String.make 250 ' ') () in
  let file_input_layout = L.resident file_input in
  let layout_model_file = L.flat ~align:Draw.Center [file_label; file_input_layout] in

  (* Layout save path *)
  let path_label = L.resident ~background (W.label " Save path : ") in
  (*let words = Text_display.bold @@ Text_display.underline @@ Text_display.raw "Path : " in
    let path_label = W.rich_text ~w:40 ~h:20 [words] in*)
  let path_input = W.text_input ~text:(FileUtil.pwd ()) ~prompt:(String.make 250 ' ') () in
  let path_input_layout = L.resident path_input in
  let layout_save_path = L.flat ~align:Draw.Center [path_label; path_input_layout] in
  (*L.auto_scale layout_save_path;*)

  (* Layout format *)
  let format_label = L.resident ~background (W.label " Choose output format : ") in
  let radiolist_format = Radiolist.vertical ~selected:0 [|"dot" ; "json" ; "svg" ; "txt"|] in
  let format_layout = Radiolist.layout radiolist_format in
  let layout_format = L.flat ~align:Draw.Center [format_label ; format_layout] in

  (* Layout settings *)
  let settings_label = L.resident ~background (W.label " Settings : ") in
  let debug_check, debug_label = W.check_box_with_label "debug" in
  let debug_layout = L.flat_of_w ~align:Draw.Center [debug_label; debug_check] in
  let layout_settings = L.flat ~align:Draw.Center [settings_label ; debug_layout] in

  (* Result window *)
  let result_text = W.text_display ~w:900 ~h:800 " Result window" in
  let result_window = L.resident ~name:"Result Window" result_text in
  let result_window = L.make_clip ~h:300 result_window in
  L.set_show result_window false;
  let window2 = Window.create ~on_close:(fun _ -> L.hide_window result_window) result_window in


  let result_cmd = W.text_display ~w:700 ~h:100 "" in
  (*let result_cmd = W.text_input () ~text:"" ~prompt:(String.make 250 ' ') in*)
  let action _ =
    L.hide_window result_window;
    let model_file = W.get_text file_input in
    let save_path = W.get_text path_input in
    let format = Radiolist.get_index radiolist_format in
    let cmd = Radiolist.get_index radiolist_cmd in
    let debug = if W.get_state debug_check then "--debug" else "" in

    let cond_cmd = Option.is_none cmd in
    let cond_model_file = String.equal model_file String.empty in
    let cond_save_path = String.equal save_path String.empty in

    if cond_cmd then popup_error "You must choose a command !" layout
    else if cond_model_file then popup_error "You must choose a file !" layout
    else if cond_save_path then popup_error "You must choose a path !" layout
    else
      let cmd = string_of_command @@ Option.get cmd in
      let format = string_of_format @@ Option.get format in
      let res = ref "" in
      if cmd = "full" then
        res := "bigrapher " ^ cmd ^ " -a -n -d " ^ save_path ^ " -f " ^ format ^ " " ^ model_file ^ " " ^ debug;
      if cmd = "sim" then
        res := "bigrapher " ^ cmd ^ " -a -n -d " ^ save_path ^ " -f " ^ format ^ " " ^ model_file ^ " " ^ debug;
      if cmd = "validate" then
        res := "bigrapher " ^ cmd ^ " -n -d " ^ save_path ^ " -f " ^ format ^ " " ^ model_file ^ " " ^ debug;
      if cmd ="format" then
        res := "bigrapher " ^ cmd ^ " -n -d " ^ save_path ^ " -f " ^ format ^ " " ^ model_file ^ " " ^ debug;
      let _ = Sys.command !res in
      W.set_text result_cmd !res;
      print_endline "----------------------";
     (* let inp = Unix.open_process_in !res in
      let r = Stdio.In_channel.input_lines inp in
      In_channel.close inp;
      let res2 = ref "" in
      List.iter (fun s -> res2 := !res2 ^ "\n" ^ s) r;
      print_endline !res2;
      W.set_text result_text !res2;
      L.show_window result_window; *)


      let stdout, stdin, stderr = Unix.open_process_full !res [||] in
      close_out stdin;
      let stdout = Stdio.In_channel.input_lines stdout in
      let stderr = Stdio.In_channel.input_lines stderr in
      let rs = ref "" in
      List.iter (fun s -> rs := !rs ^ "\n" ^ s) stdout;
      rs := !rs ^ "\n\nstderr:";
      List.iter (fun s -> rs := !rs ^ "\n" ^ s) stderr;
      print_endline !rs;
      W.set_text result_text !rs;
      L.show_window result_window
  in

  let background_btn_off = Style.color_bg (Draw.transp Draw.grey) in
  let background_btn_over = Option.some (Style.color_bg (Draw.transp Draw.dark_grey)) in
  let run_button = W.button ~bg_off:background_btn_off ~bg_over:background_btn_over ~action "Run" in
  let layout_button = L.flat_of_w ~align:Draw.Min [run_button; result_cmd] in
  (*let layout_button = L.flat [L.resident run_button; L.make_clip ~w:1 ~scrollbar:true ~scrollbar_width:2 ~h:5 @@ L.empty ~w:200 ~h:200 ()] in*)


  let layout_global = L.tower ~name:"Bigraph" ~margins:20 ~align:Draw.Min
      [layout_cmd; layout_model_file; layout_save_path; layout_format; layout_settings; layout_button(*; layout_scrollbar*)] in

  L.set_rooms layout [layout_global];
    L.auto_scale layout;


  (*let layout_options = L.tower ~adjust:L.Fit [cmd_label; file_label; path_label; format_label; settings_label] in
  let layout_choice = L.tower [cmd_layout; file_input_layout; path_input_layout; format_layout; debug_layout] in
  let layout = L.flat [layout_options; layout_choice] in
  let layout_run = L.flat [L.resident run_button; L.resident result_cmd] in
    let layout = L.tower [layout; layout_run] in*)


  let shortcuts = Bogue.shortcuts_of_list [Bogue.exit_on_escape] in
  (*let board = Bogue.of_layouts ~shortcuts [layout; result_window] in*)
  let board = Bogue.create ~shortcuts [Window.create layout; window2] in
  Bogue.run board

let () = main ();
  Bogue.quit ()

