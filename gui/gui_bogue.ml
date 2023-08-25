open Bogue
module W = Widget
module L = Layout

type cmd = {
  start : string;
  cmd : string;
  save_path : string;
  format : string;
  model_file : string;
  export_label_file : string;
  export_prism_file : string;
  debug : string;
  manual_options : string;
  options : string
}

let cmd = ref {start="bigrapher ";
           cmd = "full";
           save_path="./";
           format="dot";
           model_file = "../bigrapher/examples/";
           export_label_file = "";
           export_prism_file = "";
           debug = "";
           manual_options = "";
           options = " -a -n "
          }

let popup_error msg layout =
  Popup.info msg layout

let string_of_command c =
  if c = 0 then "full"
  else if c = 1 then "sim"
  else if c = 2 then "validate"
  else "format"

let string_of_radiolist_cmd c =
  if c<=1 then "full"
  else if c<=3 then "sim"
  else if c<=5 then "validate"
  else "format"

let string_of_format f =
  if f = 0 then "dot"
  else if f = 1 then "json"
  else if f = 2 then "svg"
  else "txt"

let string_of_radiolist_format f =
  if f<=1 then "dot"
  else if f<=3 then "json"
  else if f<=5 then "svg"
  else "txt"

let make_cmd (cmd:cmd) =
  let el = if cmd.export_label_file = "" then "" else " -l " ^ cmd.export_label_file in
  let ep = if cmd.export_prism_file = "" then "" else " -p " ^ cmd.export_prism_file in
  if not (String.equal cmd.cmd "format") then
    cmd.start ^ cmd.cmd ^ " -d " ^ cmd.save_path ^ " -f " ^ cmd.format  ^
    el ^ ep ^ " " ^ cmd.model_file ^
    " " ^ cmd.debug ^ cmd.options ^ " " ^ cmd.manual_options
  else
    cmd.start ^ cmd.cmd ^ " -o " ^ cmd.save_path ^ " " ^ cmd.model_file ^
    " " ^ cmd.debug ^ cmd.options ^ " " ^ cmd.manual_options

let execute_cmd cmd result_text result_window =
  let cmd = make_cmd cmd in
  let stdout, stdin, stderr = Unix.open_process_full cmd [||] in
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
  (*print_endline !rs;*)
  W.set_text result_text !rs;
  L.show_window result_window

let popup_yesno msg layout cmd result_text result_window =
  Popup.yesno
    ~yes_action:(fun _ ->
        Sys.mkdir cmd.save_path 777;
        execute_cmd cmd result_text result_window)
    ~no_action:(fun _ -> ())
    msg
    layout

let main () =
  let background = L.theme_bg in
  let layout = L.empty ~w:650 ~h:670 ~name:"GUI - Bigrapher" () in

  (* Layout command *)
  let cmd_label = W.label " Choose command : " in
  let cmd_label_l = L.resident ~background cmd_label in
  let radiolist_cmd = Radiolist.vertical ~selected:0
      [|"full"; "sim"; "validate"; "format"|] in

  let cmd_layout = Radiolist.layout radiolist_cmd in
  let layout_cmd = L.flat ~align:Draw.Center [cmd_label_l ; cmd_layout] in
  (*Space.make_hfill cmd_layout;*)

  (* Layout model file *)
  let file_label = L.resident ~background (W.label  " Model file : ") in
  let file_input = W.text_input
      ~text:!cmd.model_file
      ~prompt:("Enter file" ^ String.make 240 ' ') () in
  let file_input_layout = L.resident file_input in
  let layout_model_file = L.flat ~align:Draw.Center
      [file_label; file_input_layout] in

  (* Layout save path *)
  let path_label = L.resident ~background (W.label " Save path : ") in
  let path_input = W.text_input
      ~text:!cmd.save_path ~prompt:("Enter path" ^ String.make 240 ' ') () in
  let path_input_layout = L.resident path_input in
  let layout_save_path = L.flat ~align:Draw.Center
      [path_label; path_input_layout] in
  (*L.auto_scale layout_save_path;*)

  (* Layout format *)
  let format_label = W.label " Choose output format : " in
  let radiolist_format = Radiolist.vertical ~selected:0
      [|"dot" ; "json" ; "svg" ; "txt"|] in
  let format_layout = Radiolist.layout radiolist_format in
  let layout_format = L.flat ~align:Draw.Center
      [L.resident ~background format_label ; format_layout] in

  (* Layout settings *)
  let settings_label = L.resident ~background (W.label " Settings : ") in

  (* export label *)
  let export_label_check = W.check_box () in
  let export_label_l = W.label "Export label" in
  let export_label_file_i = W.text_input ~text:"./"
      ~prompt:("Enter file"  ^ String.make 240 ' ') () in
  let export_label_file_i_l = L.resident export_label_file_i in
  let export_label_layout = L.flat ~margins:10 ~align:Draw.Center
      [L.resident export_label_l;
       L.resident export_label_check;
       export_label_file_i_l] in
  L.set_show export_label_file_i_l false;

  (* export prism *)
  let export_p_check = W.check_box () in
  let export_p_l = W.label "Export prism" in
  let export_p_file_i = W.text_input ~text:"./"
      ~prompt:("Enter file"  ^ String.make 240 ' ') () in
  let export_p_file_i_l = L.resident export_p_file_i in
  let export_p_layout = L.flat ~margins:10 ~align:Draw.Center
      [L.resident export_p_l; L.resident export_p_check; export_p_file_i_l] in
  L.set_show export_p_file_i_l false ;

  (* debug *)
  let debug_label = W.label "Debug" in
  let debug_check = W.check_box () in
  let debug_layout = L.flat ~margins:10 ~align:Draw.Center
      [L.resident debug_label; L.resident debug_check] in

  (* add options manually *)
  let m_o_check = W.check_box () in
  let m_o_l = W.label "Add options manually" in
  let m_o_i = W.text_input
      ~prompt:("Enter options"  ^ String.make 100 ' ') () in
  let m_o_i_l = L.resident m_o_i in
  let m_o_layout = L.flat ~margins:10 ~align:Draw.Center
      [L.resident m_o_l; L.resident m_o_check; m_o_i_l] in
  L.set_show m_o_i_l false ;

  (* Setting layout*)
  let layout_options = L.tower ~sep:(-5) ~align:Draw.Min
      [export_label_layout; export_p_layout; debug_layout; m_o_layout] in
  let layout_settings = L.flat ~align:Draw.Min
      [settings_label; layout_options] in

  (* Add connections to hide/show layout*)
  (* for settings *)
  let action_check room w _ _ =
    if W.get_state w
    then L.set_show room true
    else L.set_show room false in
  let c_export_label = W.connect export_label_check export_label_file_i
      (action_check export_label_file_i_l) Trigger.buttons_down in
  let c_export_ml = W.connect export_p_check export_p_file_i
      (action_check export_p_file_i_l) Trigger.buttons_down in
  let c_manual_options = W.connect m_o_check m_o_i
      (action_check m_o_i_l) Trigger.buttons_down in

  (* for commands *)
  let list_widgets_cmd = Radiolist.active_widgets radiolist_cmd in
  let action_format_even i w _ _ =
    if W.get_state w
    then
      begin
        L.set_show layout_format true;
        if i<=3
        then (L.set_show export_label_layout true;
              if W.get_state export_label_check then
                L.set_show export_label_file_i_l true
              else L.set_show export_label_file_i_l false;
              L.set_show export_p_layout true;
              if W.get_state export_p_check then
                L.set_show export_p_file_i_l true
              else L.set_show export_p_file_i_l false;)
        else (L.set_show export_label_layout false;
              W.set_state export_label_check false;
             L.set_show export_p_layout false;
              W.set_state export_p_check false)
      end

  in
  let action_format_odd i _ _ _ =
    action_format_even i (List.nth list_widgets_cmd (i-1)) () () in
  let action_format_6 w _ _ =
    if W.get_state w
    then (L.set_show layout_format false;
          L.set_show export_label_layout false;
          W.set_state export_label_check false;
          L.set_show export_p_layout false;
          W.set_state export_p_check false)
    else L.set_show layout_format true in
  let action_format_7 _ _ _ =
    action_format_6 (List.nth list_widgets_cmd 6) () () in

  let connection_list =
    ref [c_export_label; c_export_ml; c_manual_options] in
  List.iteri (fun i t ->
    if i=6 then
      connection_list := (W.connect t format_label
                            action_format_6
                            Trigger.buttons_down)::!connection_list
    else if i=7 then
      connection_list := (W.connect t format_label
                            action_format_7
                            Trigger.buttons_down)::!connection_list
    else if i mod 2=0 then
      connection_list := (W.connect t format_label
                            (action_format_even i)
                            Trigger.buttons_down)::!connection_list
    else connection_list := (W.connect t format_label
                               (action_format_odd i)
                               Trigger.buttons_down)::!connection_list)
    list_widgets_cmd;

  (* Add conections for dynamic text *)
  let result_cmd = W.text_display ~w:600 ~h:200 (make_cmd !cmd) in

  (* for commands *)
  let action_cmd i _ w _ =
    if i <= 3 then
      cmd := {!cmd with cmd = string_of_radiolist_cmd i; options = " -a -n "}
    else if i<= 5 then
      cmd := {!cmd with cmd = string_of_radiolist_cmd i;
                        export_label_file = "";
                        export_prism_file = "";
                        options = " -n "}
    else
      cmd := {!cmd with cmd = string_of_radiolist_cmd i;
                        export_label_file = "";
                        export_prism_file = "";
                        options = " -n "};
    W.set_text w (make_cmd !cmd) in
  List.iteri
    (fun i t -> connection_list := (W.connect t
                                    result_cmd (action_cmd i)
                                    Trigger.buttons_down)::!connection_list)
    list_widgets_cmd;

  (* for formats *)
  let list_widgets_format = Radiolist.active_widgets radiolist_format in
  let action_format i _ w _ =
    cmd := {!cmd with format = string_of_radiolist_format i};
    W.set_text w (make_cmd !cmd) in
  List.iteri
    (fun i t -> connection_list := (W.connect t
                                      result_cmd (action_format i)
                                    Trigger.buttons_down)::!connection_list)
    list_widgets_format;
  
  (* for text inputs *)
  let action_file_i i r _ =
    cmd := {!cmd with model_file = W.get_text i };
    W.set_text r (make_cmd !cmd) in
  let action_path_i i r _ =
    cmd := {!cmd with save_path = W.get_text i };
    W.set_text r (make_cmd !cmd) in
  let action_el_i i r _ =
    cmd := {!cmd with export_label_file = W.get_text i };
    W.set_text r (make_cmd !cmd) in
  let action_p_i i r _ =
    cmd := {!cmd with export_prism_file = W.get_text i };
    W.set_text r (make_cmd !cmd) in
  let action_mo_i i r _ =
    cmd := {!cmd with manual_options = W.get_text i };
    W.set_text r (make_cmd !cmd) in
  connection_list :=
    W.connect file_input result_cmd
      action_file_i Trigger.[text_input; key_down]::
    W.connect path_input result_cmd
      action_path_i Trigger.[text_input; key_down]::
    W.connect export_label_file_i result_cmd
      action_el_i Trigger.[text_input; key_down]::
    W.connect export_p_file_i result_cmd
      action_p_i Trigger.[text_input; key_down]::
    W.connect m_o_i result_cmd
      action_mo_i Trigger.[text_input; key_down]::!connection_list;

  (* for checks *)
  let action_check_el w r _ =
    if W.get_state w
    then
      begin
        cmd := {!cmd with export_label_file = W.get_text export_label_file_i};
        W.set_text r (make_cmd !cmd)
      end
    else
      begin
        cmd := {!cmd with export_label_file = ""};
        W.set_text r (make_cmd !cmd)
      end
  in
  let action_check_p w r _ =
    if W.get_state w
    then
      begin
        cmd := {!cmd with export_prism_file = W.get_text export_p_file_i};
        W.set_text r (make_cmd !cmd)
      end
    else
      begin
        cmd := {!cmd with export_prism_file = ""};
        W.set_text r (make_cmd !cmd)
      end
  in
  let action_check_mo w r _ =
    if W.get_state w
    then
      begin
        cmd := {!cmd with manual_options = W.get_text m_o_i};
        W.set_text r (make_cmd !cmd)
      end
    else
      begin
        cmd := {!cmd with manual_options = ""};
        W.set_text r (make_cmd !cmd)
      end
  in
  let action_check_debug w r _ =
    if W.get_state w
    then
      begin
        cmd := {!cmd with debug = "--debug"};
        W.set_text r (make_cmd !cmd)
      end
    else
      begin cmd := {!cmd with debug = ""};
        W.set_text r (make_cmd !cmd)
      end
  in
  connection_list :=
    W.connect export_label_check result_cmd
      action_check_el Trigger.buttons_down::
    W.connect export_p_check result_cmd
      action_check_p Trigger.buttons_down::
    W.connect m_o_check result_cmd
      action_check_mo Trigger.buttons_down::
    W.connect debug_check result_cmd
      action_check_debug Trigger.buttons_down::
    !connection_list;

  (* Result window *)
  let result_text = W.text_display ~w:900 ~h:900 " Result window" in
  let result_window = L.resident ~name:"Result Window" result_text in
  let result_window = L.make_clip ~h:600 result_window in
 (* L.auto_scale result_window;*)
  L.set_show result_window false;
  let window2 = Window.create
      ~on_close:(fun _ -> L.hide_window result_window)
      result_window in

  let action _ =
    L.hide_window result_window;
    let cond_model_file = String.equal !cmd.model_file String.empty in
    let cond_save_path = String.equal !cmd.save_path String.empty in

    if cond_model_file then
      popup_error "You must choose a file !" layout
    else if not (Sys.file_exists !cmd.model_file) then
      popup_error "The model file does not exist !" layout
    else if Sys.is_directory !cmd.model_file then
      popup_error "The model file is a directory, it should be a file !" layout
    else if not (FilePath.check_extension !cmd.model_file "big") then
      popup_error "The model file does not have .big extension" layout
    else if cond_save_path then
      popup_error "You must choose a save path !" layout
    else if not (String.equal !cmd.cmd "format") then
      if not (Sys.file_exists !cmd.save_path) then
        popup_yesno
          "The save path does not exist !\nDo you want to create a new directory ?"
          layout !cmd result_text result_window
      else if not (Sys.is_directory !cmd.save_path) then
        popup_error "The save path is not a directory !" layout
      else
        execute_cmd !cmd result_text result_window
    else
      execute_cmd !cmd result_text result_window
  in

  let background_btn_over = Option.some (Style.color_bg (Draw.opaque Draw.grey)) in
  let background_btn_off = Style.color_bg (Draw.transp Draw.grey) in
  let run_button = W.button
      ~bg_off:background_btn_off
      ~bg_over:background_btn_over
      ~action
      ~border_radius:0
      "Run" in
  let run_button_layout = L.resident run_button in
  L.auto_scale run_button_layout;
  let layout_button = L.tower ~align:Draw.Center
      [run_button_layout; L.resident result_cmd] in

  let layout_global = L.tower ~vmargin:15 ~hmargin:20 ~align:Draw.Min
      [layout_cmd;
       layout_model_file;
       layout_save_path;
       layout_format;
       layout_settings;
       layout_button] in

  L.set_rooms layout [layout_global];
  L.auto_scale layout;
  let layout = L.make_clip ~h:650 layout in

  let shortcuts = Bogue.shortcuts_of_list [Bogue.exit_on_escape] in
  let board = Bogue.create ~shortcuts ~connections:(!connection_list)
      [Window.create layout; window2] in
  Bogue.run board

let () = main ();
  Bogue.quit ()
