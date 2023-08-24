open Bogue
module W = Widget
module L = Layout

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

let execute_cmd cmd format model_file save_path debug result_cmd result_text result_window =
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
    res := "bigrapher " ^ cmd ^ " -n -o " ^ save_path ^ " " ^ model_file ^ " " ^ debug;

  W.set_text result_cmd !res;
  let stdout, stdin, stderr = Unix.open_process_full !res [||] in
  close_out stdin;
  let stdout = Stdio.In_channel.input_lines stdout in
  let stderr = Stdio.In_channel.input_lines stderr in
  let rs = ref "" in
  List.iter (fun s -> rs := !rs ^ "\n" ^ s) stdout;
  if List.length stderr <> 0  then
    begin
      rs := !rs ^ "\n\nstderr:";
      List.iter (fun s -> rs := !rs ^ "\n" ^ s) stderr
    end;
  print_endline !rs;
  W.set_text result_text !rs;
  L.show_window result_window

let popup_yesno msg layout cmd format model_file save_path debug result_cmd result_text result_window =
  Popup.yesno
    ~yes_action:(fun _ ->
        Sys.mkdir save_path 777;
        execute_cmd cmd format model_file save_path debug result_cmd result_text result_window)
    ~no_action:(fun _ -> ())
    msg
    layout

let main () =
  let background = L.theme_bg in
  let layout = L.empty ~w:650 ~h:650 ~name:"GUI - Bigrapher" () in

  (* Layout command *)
  let cmd_label = L.resident ~background (W.label " Choose command : ") in
  let radiolist_cmd = Radiolist.vertical [|"full"; "sim"; "validate"; "format"|] in

  let cmd_layout = Radiolist.layout radiolist_cmd in
  let layout_cmd = L.flat ~align:Draw.Center [cmd_label ; cmd_layout] in
  (*Space.make_hfill cmd_layout;*)

  (* Layout model file *)
  let file_label = L.resident ~background (W.label  " Model file : ") in
  let file_input = W.text_input ~text:("../bigrapher/examples/") ~prompt:(String.make 250 ' ') () in
  let file_input_layout = L.resident file_input in
  let layout_model_file = L.flat ~align:Draw.Center [file_label; file_input_layout] in

  (* Layout save path *)
  let path_label = L.resident ~background (W.label " Save path : ") in
  (*let words = Text_display.bold @@ Text_display.underline @@ Text_display.raw "Path : " in
    let path_label = W.rich_text ~w:40 ~h:20 [words] in*)
  let path_input = W.text_input ~text:("./") ~prompt:(String.make 250 ' ') () in
  let path_input_layout = L.resident path_input in
  let layout_save_path = L.flat ~align:Draw.Center [path_label; path_input_layout] in
  (*L.auto_scale layout_save_path;*)

  (* Layout format *)
  let format_label = W.label " Choose output format : " in
  let radiolist_format = Radiolist.vertical ~selected:0 [|"dot" ; "json" ; "svg" ; "txt"|] in
  let format_layout = Radiolist.layout radiolist_format in
  let layout_format = L.flat ~align:Draw.Center [L.resident ~background format_label ; format_layout] in

  (* Layout settings *)
  let settings_label = L.resident ~background (W.label " Settings : ") in
  let debug_label = W.label "Debug" in
  let debug_check = W.check_box () in
  let debug_layout = L.flat_of_w ~align:Draw.Center [debug_label; debug_check] in
  (*let layout_settings = L.flat ~align:Draw.Center [settings_label ; debug_layout] in*)

  let export_label_check = W.check_box () in
  let export_label_l = W.label "Export label" in
  let export_label_layout = L.flat_of_w ~align:Draw.Center [export_label_l; export_label_check] in
  let export_label_file_input = W.text_input ~prompt:("Enter file"  ^ String.make 240 ' ') () in
  let export_label_file_input_layout = L.resident export_label_file_input in
  let export_label_layout_ = L.flat ~align:Draw.Center [export_label_layout; export_label_file_input_layout] in
  L.hide export_label_file_input_layout;
  L.hide export_label_layout_;

  let layout_options = L.tower ~align:Draw.Min [debug_layout; export_label_layout_] in
  let layout_settings = L.flat ~align:Draw.Min [settings_label; layout_options] in


  (* Connections *)
  let action_export_label room w _ _ =
    if W.get_state w
    then (L.show room; L.fade_in room)
    else (L.hide room; L.fade_out room)  in
  let c_export_label = W.connect export_label_check export_label_file_input (action_export_label export_label_file_input_layout) Trigger.buttons_down in

  let list_widgets = Radiolist.active_widgets radiolist_cmd in
  let action_format_even i w _ _ =
    if W.get_state w
    then
      begin
        (L.show layout_format; L.fade_in ~duration:0 layout_format);
        if i<=3
        then (L.show export_label_layout_;L.fade_in export_label_layout_)
        else (L.hide export_label_layout_;L.fade_out export_label_layout_)
      end

  in
  let action_format_odd i _ _ _ =
    action_format_even i (List.nth list_widgets (i-1)) () () in
  let action_format_6 w _ _ =
    if W.get_state w
    then (L.hide layout_format; L.fade_out layout_format;L.hide export_label_layout_;L.fade_out export_label_layout_)
    else (L.show layout_format; L.fade_in layout_format) in
  let action_format_7 _ _ _ =
    action_format_6 (List.nth list_widgets 6) () () in

  let connection_list = ref [] in
  List.iteri (fun i t ->
    if i=6 then connection_list := (W.connect t format_label action_format_6 Trigger.buttons_down)::!connection_list
    else if i=7 then  connection_list := (W.connect t format_label action_format_7 Trigger.buttons_down)::!connection_list
    else if i mod 2=0 then connection_list := (W.connect t format_label (action_format_even i) Trigger.buttons_down)::!connection_list
    else connection_list := (W.connect t format_label (action_format_odd i) Trigger.buttons_down)::!connection_list) list_widgets;


   (* Result window *)
  let result_text = W.text_display ~w:900 ~h:900 " Result window" in
  let result_window = L.resident ~name:"Result Window" result_text in
  (*L.auto_scale result_window;*)
  let result_window = L.make_clip ~h:600 result_window in
 (* L.auto_scale result_window;*)
  L.set_show result_window false;
  let window2 = Window.create ~on_close:(fun _ -> L.hide_window result_window) result_window in


  let result_cmd = W.text_display ~w:600 ~h:100 "" in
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
    else if not (Sys.file_exists model_file) then popup_error "The model file does not exist !" layout
    else if Sys.is_directory model_file then popup_error "The model file is a directory, it should be a file !" layout
    else if not (FilePath.check_extension model_file "big") then popup_error "The model file does not have .big extension" layout
    else if cond_save_path then popup_error "You must choose a save path !" layout
    else if (Option.get cmd <> 3) then
      if not (Sys.file_exists save_path) then popup_yesno "The save path does not exist !\nDo you want to create a new directory ?" layout cmd format model_file save_path debug result_cmd result_text result_window
      else if not (Sys.is_directory save_path) then popup_error "The save path is not a directory !" layout
      else execute_cmd cmd format model_file save_path debug result_cmd result_text result_window
    else
      begin
        execute_cmd cmd format model_file save_path debug result_cmd result_text result_window
      end
  in

  let background_btn_over = Option.some (Style.color_bg (Draw.opaque Draw.grey)) in
  let background_btn_off = Style.color_bg (Draw.transp Draw.grey) in
  let run_button = W.button ~bg_off:background_btn_off ~bg_over:background_btn_over ~action "Run" in
  let run_button_layout = L.resident run_button in
  L.auto_scale run_button_layout;
  let layout_button = L.tower ~align:Draw.Center [run_button_layout; L.resident result_cmd] in
  (*let layout_button = L.flat [L.resident run_button; L.make_clip ~w:1 ~scrollbar:true ~scrollbar_width:2 ~h:5 @@ L.empty ~w:200 ~h:200 ()] in*)


  let layout_global = L.tower ~margins:20 ~align:Draw.Min
      [layout_cmd; layout_model_file; layout_save_path; layout_format; layout_settings; layout_button(*; layout_scrollbar*)] in

  L.set_rooms layout [layout_global];
  L.auto_scale layout;
  let layout = L.make_clip ~h:650 layout in

  (*let layout_options = L.tower ~adjust:L.Fit [cmd_label; file_label; path_label; format_label; settings_label] in
  let layout_choice = L.tower [cmd_layout; file_input_layout; path_input_layout; format_layout; debug_layout] in
  let layout = L.flat [layout_options; layout_choice] in
  let layout_run = L.flat [L.resident run_button; L.resident result_cmd] in
    let layout = L.tower [layout; layout_run] in*)


  let shortcuts = Bogue.shortcuts_of_list [Bogue.exit_on_escape] in
  (*let board = Bogue.of_layouts ~shortcuts [layout; result_window] in*)
  let board = Bogue.create ~shortcuts ~connections:([c_export_label]@(!connection_list)) [Window.create layout; window2] in
  Bogue.run board

let () = main ();
  Bogue.quit ()
