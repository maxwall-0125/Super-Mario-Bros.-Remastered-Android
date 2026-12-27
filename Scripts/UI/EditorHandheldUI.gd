extends CanvasLayer
## Handheld touch controls for the level editor (scheme A).
## Only active on Android/mobile; desktop mouse & keyboard logic is untouched.

const FONT_SIZE := 10
const MIN_ZOOM := 0.5
const MAX_ZOOM := 2.0

var editor = null
var enabled := false

var root: Control
var main_ui: Control
var top_row: HBoxContainer
var action_row: HBoxContainer
var tool_col: VBoxContainer
var bottom_bar: HBoxContainer
var status_label: Label
var drawer: PanelContainer
var drawer_grid: GridContainer
var close_menu_btn: Button
var stop_play_btn: Button
var cancel_connect_btn: Button
var connect_label: Label

var btn_menu: Button
var btn_save: Button
var btn_play: Button
var btn_undo: Button
var btn_redo: Button
var btn_zoom_in: Button
var btn_zoom_out: Button
var btn_brush: Button
var btn_eraser: Button
var btn_pan: Button
var btn_more: Button
var btn_tile_prev: Button
var btn_tile_next: Button
var btn_layer_prev: Button
var btn_layer_next: Button
var tile_label: Label
var layer_label: Label

var drawer_buttons := {}
var ui_nodes: Array = []

var normal_style: StyleBoxFlat
var active_style: StyleBoxFlat
var pressed_style: StyleBoxFlat
var hover_style: StyleBoxFlat
var panel_style: StyleBoxFlat

var drawer_open := false
var toast_text := ""
var toast_timer := 0.0

# raw touch gesture tracking
var touches := {}
var gesture_active := false
var suppress_paint_until_release := false
var pinch_last_mid := Vector2.ZERO
var pinch_last_dist := 0.0


func _ready() -> void:
	editor = get_parent()
	enabled = OS.has_feature("mobile") or OS.has_feature("android")
	if not enabled:
		visible = false
		set_process(false)
		set_process_input(false)
		return
	editor.handheld_mode = true
	layer = 5
	process_priority = 10
	_build_ui()
	_hide_old_hud()
	_refresh_ui()


func _hide_old_hud() -> void:
	var info = editor.get_node_or_null("Info")
	if info == null:
		return
	var lbl = info.get_node_or_null("Label")
	if lbl != null:
		lbl.text = tr("EDITOR_HUD_MENU_TOUCH")
		lbl.visible = false
	var ld = info.get_node_or_null("LayerDisplay")
	if ld != null:
		ld.visible = false


# ---------------------------------------------------------------------------
# UI construction
# ---------------------------------------------------------------------------

func _make_style(bg: Color, border: Color, bw := 1, margin := 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(2)
	sb.content_margin_left = margin
	sb.content_margin_right = margin
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	return sb


func _init_styles() -> void:
	normal_style = _make_style(Color(0.06, 0.06, 0.08, 0.86), Color(0.45, 0.45, 0.5, 0.95))
	hover_style = _make_style(Color(0.16, 0.16, 0.2, 0.92), Color(0.6, 0.6, 0.66, 0.95))
	pressed_style = _make_style(Color(0.9, 0.55, 0.2, 0.95), Color(1, 1, 1, 0.95))
	active_style = _make_style(Color(0.35, 0.2, 0.06, 0.95), Color(1.0, 0.62, 0.2, 1.0), 2)
	panel_style = _make_style(Color(0.04, 0.04, 0.05, 0.96), Color(0.93, 0.55, 0.2, 0.95))


func _style_button(b: Button) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", normal_style)
	b.add_theme_stylebox_override("hover", hover_style)
	b.add_theme_stylebox_override("pressed", pressed_style)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", FONT_SIZE)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_focus_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(0.55, 0.55, 0.55, 0.8))


func _make_button(key: String, cb: Callable, min_size := Vector2(30, 18)) -> Button:
	var b := Button.new()
	b.text = tr(key)
	b.custom_minimum_size = min_size
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_button(b)
	if cb.is_valid():
		b.pressed.connect(cb)
	return b


func _make_panel(container: Control) -> void:
	container.add_theme_stylebox_override("panel", panel_style)
	container.mouse_filter = Control.MOUSE_FILTER_STOP


func _build_ui() -> void:
	_init_styles()

	root = Control.new()
	root.name = "Root"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	main_ui = Control.new()
	main_ui.name = "MainUI"
	main_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(main_ui)
	main_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# --- top-right row: Menu / Save / Play ---
	top_row = HBoxContainer.new()
	top_row.name = "TopRow"
	main_ui.add_child(top_row)
	top_row.anchor_left = 1.0
	top_row.anchor_right = 1.0
	top_row.offset_left = -154
	top_row.offset_right = -34
	top_row.offset_top = 2
	top_row.offset_bottom = 22
	top_row.add_theme_constant_override("separation", 2)
	btn_menu = _make_button("EDITOR_HH_MENU", _on_menu_pressed, Vector2(38, 18))
	btn_save = _make_button("EDITOR_HH_SAVE", _on_save_pressed, Vector2(38, 18))
	btn_play = _make_button("EDITOR_HH_PLAY", _on_play_pressed, Vector2(38, 18))
	top_row.add_child(btn_menu)
	top_row.add_child(btn_save)
	top_row.add_child(btn_play)
	ui_nodes.append(top_row)

	# --- second top-right row: Undo / Redo / Zoom - / Zoom + ---
	action_row = HBoxContainer.new()
	action_row.name = "ActionRow"
	main_ui.add_child(action_row)
	action_row.anchor_left = 1.0
	action_row.anchor_right = 1.0
	action_row.offset_left = -156
	action_row.offset_right = -34
	action_row.offset_top = 24
	action_row.offset_bottom = 44
	action_row.add_theme_constant_override("separation", 2)
	btn_undo = _make_button("EDITOR_HH_UNDO", _on_undo_pressed, Vector2(32, 18))
	btn_redo = _make_button("EDITOR_HH_REDO", _on_redo_pressed, Vector2(32, 18))
	btn_zoom_out = _make_button("EDITOR_HH_ZOOM_OUT", _on_zoom_out_pressed, Vector2(26, 18))
	btn_zoom_in = _make_button("EDITOR_HH_ZOOM_IN", _on_zoom_in_pressed, Vector2(26, 18))
	action_row.add_child(btn_undo)
	action_row.add_child(btn_redo)
	action_row.add_child(btn_zoom_out)
	action_row.add_child(btn_zoom_in)
	ui_nodes.append(action_row)

	# --- right column: Draw / Erase / Pan / More ---
	tool_col = VBoxContainer.new()
	tool_col.name = "ToolCol"
	main_ui.add_child(tool_col)
	tool_col.anchor_left = 1.0
	tool_col.anchor_right = 1.0
	tool_col.offset_left = -86
	tool_col.offset_right = -34
	tool_col.offset_top = 46
	tool_col.offset_bottom = 132
	tool_col.add_theme_constant_override("separation", 2)
	btn_brush = _make_button("EDITOR_HH_BRUSH", _on_brush_pressed, Vector2(52, 18))
	btn_eraser = _make_button("EDITOR_HH_ERASER", _on_eraser_pressed, Vector2(52, 18))
	btn_pan = _make_button("EDITOR_HH_PAN", _on_pan_pressed, Vector2(52, 18))
	btn_more = _make_button("EDITOR_HH_MORE", _on_more_pressed, Vector2(52, 18))
	tool_col.add_child(btn_brush)
	tool_col.add_child(btn_eraser)
	tool_col.add_child(btn_pan)
	tool_col.add_child(btn_more)
	ui_nodes.append(tool_col)

	# --- bottom bar: tile selector + layer selector ---
	bottom_bar = HBoxContainer.new()
	bottom_bar.name = "BottomBar"
	main_ui.add_child(bottom_bar)
	bottom_bar.anchor_top = 1.0
	bottom_bar.anchor_bottom = 1.0
	bottom_bar.anchor_left = 0.0
	bottom_bar.anchor_right = 1.0
	bottom_bar.offset_left = 2
	bottom_bar.offset_right = -2
	bottom_bar.offset_top = -24
	bottom_bar.offset_bottom = -2
	bottom_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom_bar.add_theme_constant_override("separation", 4)
	btn_tile_prev = _make_button("EDITOR_HH_PREV_TILE", _on_tile_prev_pressed, Vector2(18, 20))
	tile_label = Label.new()
	tile_label.custom_minimum_size = Vector2(74, 0)
	tile_label.clip_text = true
	tile_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tile_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tile_label.add_theme_font_size_override("font_size", FONT_SIZE)
	tile_label.add_theme_color_override("font_color", Color(1, 0.9, 0.6))
	btn_tile_next = _make_button("EDITOR_HH_NEXT_TILE", _on_tile_next_pressed, Vector2(18, 20))
	btn_layer_prev = _make_button("EDITOR_HH_PREV_TILE", _on_layer_prev_pressed, Vector2(18, 20))
	layer_label = Label.new()
	layer_label.custom_minimum_size = Vector2(50, 0)
	layer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	layer_label.add_theme_font_size_override("font_size", FONT_SIZE)
	layer_label.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	btn_layer_next = _make_button("EDITOR_HH_NEXT_TILE", _on_layer_next_pressed, Vector2(18, 20))
	for n in [btn_tile_prev, tile_label, btn_tile_next, btn_layer_prev, layer_label, btn_layer_next]:
		bottom_bar.add_child(n)
	ui_nodes.append(bottom_bar)

	# --- status / hint line above bottom bar ---
	status_label = Label.new()
	status_label.name = "StatusLabel"
	main_ui.add_child(status_label)
	status_label.anchor_top = 1.0
	status_label.anchor_bottom = 1.0
	status_label.anchor_left = 0.0
	status_label.anchor_right = 1.0
	status_label.offset_left = 2
	status_label.offset_right = -2
	status_label.offset_top = -42
	status_label.offset_bottom = -26
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.clip_text = true
	status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_label.add_theme_font_size_override("font_size", 9)
	status_label.add_theme_color_override("font_color", Color.WHITE)
	status_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	status_label.add_theme_constant_override("outline_size", 2)

	# --- "More tools" drawer ---
	drawer = PanelContainer.new()
	drawer.name = "MoreDrawer"
	root.add_child(drawer)
	drawer.anchor_left = 1.0
	drawer.anchor_right = 1.0
	drawer.offset_left = -154
	drawer.offset_right = -34
	drawer.offset_top = 46
	drawer.offset_bottom = 198
	drawer.visible = false
	_make_panel(drawer)
	var drawer_vbox := VBoxContainer.new()
	drawer_vbox.add_theme_constant_override("separation", 2)
	drawer.add_child(drawer_vbox)
	var drawer_title := Label.new()
	drawer_title.text = tr("EDITOR_HH_MORE_TITLE")
	drawer_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	drawer_title.add_theme_font_size_override("font_size", FONT_SIZE)
	drawer_title.add_theme_color_override("font_color", Color(1, 0.75, 0.45))
	drawer_vbox.add_child(drawer_title)
	drawer_grid = GridContainer.new()
	drawer_grid.columns = 2
	drawer_grid.add_theme_constant_override("h_separation", 2)
	drawer_grid.add_theme_constant_override("v_separation", 2)
	drawer_vbox.add_child(drawer_grid)
	_add_drawer_button("EDITOR_HH_AREA_FILL", _on_area_fill_pressed)
	_add_drawer_button("EDITOR_HH_AREA_ERASE", _on_area_erase_pressed)
	_add_drawer_button("EDITOR_HH_MULTI", _on_multi_select_pressed)
	_add_drawer_button("EDITOR_HH_COPY", _on_copy_pressed)
	_add_drawer_button("EDITOR_HH_CUT", _on_cut_pressed)
	_add_drawer_button("EDITOR_HH_PASTE", _on_paste_pressed)
	_add_drawer_button("EDITOR_HH_SAVE_BP", _on_save_bp_pressed)
	_add_drawer_button("EDITOR_HH_INSPECT", _on_inspect_pressed)
	_add_drawer_button("EDITOR_HH_PICK", _on_pick_pressed)
	_add_drawer_button("EDITOR_HH_MOVE_PLAYER", _on_move_player_pressed)
	_add_drawer_button("EDITOR_HH_CONNECT", _on_connect_pressed)
	var btn_drawer_close := _make_button("EDITOR_HH_CLOSE", _on_drawer_close_pressed, Vector2(52, 18))
	drawer_grid.add_child(btn_drawer_close)
	ui_nodes.append(drawer)

	# --- special state buttons ---
	close_menu_btn = _make_button("EDITOR_HH_CLOSE_MENU", _on_close_menu_pressed, Vector2(52, 18))
	root.add_child(close_menu_btn)
	close_menu_btn.anchor_left = 1.0
	close_menu_btn.anchor_right = 1.0
	close_menu_btn.offset_left = -86
	close_menu_btn.offset_right = -34
	close_menu_btn.offset_top = 2
	close_menu_btn.offset_bottom = 20
	close_menu_btn.visible = false
	ui_nodes.append(close_menu_btn)

	stop_play_btn = _make_button("EDITOR_HH_STOP", _on_stop_play_pressed, Vector2(52, 18))
	root.add_child(stop_play_btn)
	stop_play_btn.anchor_left = 1.0
	stop_play_btn.anchor_right = 1.0
	stop_play_btn.offset_left = -86
	stop_play_btn.offset_right = -34
	stop_play_btn.offset_top = 2
	stop_play_btn.offset_bottom = 20
	stop_play_btn.visible = false
	ui_nodes.append(stop_play_btn)

	cancel_connect_btn = _make_button("EDITOR_HH_CANCEL_CONNECT", _on_cancel_connect_pressed, Vector2(52, 18))
	root.add_child(cancel_connect_btn)
	cancel_connect_btn.anchor_left = 1.0
	cancel_connect_btn.anchor_right = 1.0
	cancel_connect_btn.offset_left = -86
	cancel_connect_btn.offset_right = -34
	cancel_connect_btn.offset_top = 2
	cancel_connect_btn.offset_bottom = 20
	cancel_connect_btn.visible = false
	ui_nodes.append(cancel_connect_btn)

	connect_label = Label.new()
	connect_label.text = tr("EDITOR_HH_CONNECTING")
	connect_label.anchor_left = 0.0
	connect_label.anchor_right = 1.0
	connect_label.offset_left = 2
	connect_label.offset_right = -92
	connect_label.offset_top = 2
	connect_label.offset_bottom = 22
	connect_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	connect_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	connect_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	connect_label.add_theme_font_size_override("font_size", FONT_SIZE)
	connect_label.add_theme_color_override("font_color", Color(1, 0.85, 0.5))
	connect_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	connect_label.add_theme_constant_override("outline_size", 2)
	connect_label.visible = false
	root.add_child(connect_label)
	ui_nodes.append(connect_label)


func _add_drawer_button(key: String, cb: Callable) -> void:
	var b := _make_button(key, cb, Vector2(54, 18))
	drawer_grid.add_child(b)
	drawer_buttons[key] = b


# ---------------------------------------------------------------------------
# helpers
# ---------------------------------------------------------------------------

func is_point_over_ui(pos: Vector2) -> bool:
	for n in ui_nodes:
		if not is_instance_valid(n):
			continue
		if not n.is_visible_in_tree():
			continue
		if n is PanelContainer:
			# drawer only counts when open
			if n == drawer and not drawer_open:
				continue
		if n.get_global_rect().has_point(pos):
			return true
	for b in drawer_buttons.values():
		if is_instance_valid(b) and b.is_visible_in_tree() and b.get_global_rect().has_point(pos):
			return true
	return false


func _set_toast(text: String, seconds := 2.2) -> void:
	toast_text = text
	toast_timer = seconds


func _set_tool(tool: int) -> void:
	editor.set_touch_tool(tool)
	drawer_open = false
	drawer.visible = false
	_refresh_ui()


func _show_drawer(show_it: bool) -> void:
	drawer_open = show_it
	drawer.visible = show_it
	if show_it:
		toast_timer = 0.0


func _refresh_ui() -> void:
	if not enabled or editor == null:
		return
	var state = editor.current_state
	var tile_menu = editor.get_node_or_null("TileMenu")
	var blocking := false
	for path in ["Info/EditorGuide", "Info/SaveLevelDialog", "Info/QuitDialog", "Info/SaveBlueprint", "CanvasLayer/DeletionWarning", "CanvasLayer/AutoSaveMenu", "CanvasLayer/TileModifierMenu"]:
		var n = editor.get_node_or_null(path)
		if n != null and n.visible:
			blocking = true
			break
	var tile_menu_open: bool = tile_menu != null and tile_menu.visible
	var playtesting: bool = state == LevelEditor.EditorState.PLAYTESTING
	var connecting: bool = state == LevelEditor.EditorState.CONNECTING
	var editable: bool = state == LevelEditor.EditorState.IDLE

	main_ui.visible = editable and not blocking and not tile_menu_open and not playtesting
	if not main_ui.visible and drawer_open:
		drawer_open = false
	drawer.visible = drawer_open and main_ui.visible
	close_menu_btn.visible = tile_menu_open and not blocking and not playtesting
	stop_play_btn.visible = playtesting and not blocking
	cancel_connect_btn.visible = connecting and not blocking
	connect_label.visible = connecting and not blocking

	if not main_ui.visible:
		return

	tool_col.visible = not drawer_open
	# tool highlights
	var tool = editor.touch_tool
	_set_button_active(btn_brush, tool == LevelEditor.TouchTool.BRUSH)
	_set_button_active(btn_eraser, tool == LevelEditor.TouchTool.ERASER)
	_set_button_active(btn_pan, tool == LevelEditor.TouchTool.PAN)
	var advanced_tool: bool = tool in [
		LevelEditor.TouchTool.AREA_FILL, LevelEditor.TouchTool.AREA_ERASE,
		LevelEditor.TouchTool.MULTI_SELECT, LevelEditor.TouchTool.INSPECT,
		LevelEditor.TouchTool.PICK, LevelEditor.TouchTool.MOVE_PLAYER,
		LevelEditor.TouchTool.QUICK_CONNECT]
	_set_button_active(btn_more, advanced_tool or drawer_open)

	# tile label
	var selector = editor.current_entity_selector
	var tname := ""
	if selector != null:
		tname = tr(String(selector.tile_name))
	if tname == "":
		tname = "—"
	tile_label.text = tname

	# layer label
	var layer_text: String = tr("EDITOR_HH_LAYER")
	layer_text = layer_text.replace("{LAYER}", str(editor.current_layer + 1))
	layer_text = layer_text.replace("{MAX}", str(editor.entity_layer_nodes.size()))
	layer_label.text = layer_text

	# drawer button availability
	if drawer_open:
		var has_selection: bool = editor.selected_area
		var has_clipboard: bool = editor.copied_tile != null or editor.copied_area.size() > 0
		_set_button_disabled(drawer_buttons["EDITOR_HH_COPY"], not has_selection)
		_set_button_disabled(drawer_buttons["EDITOR_HH_CUT"], not has_selection)
		_set_button_disabled(drawer_buttons["EDITOR_HH_SAVE_BP"], not has_selection)
		_set_button_disabled(drawer_buttons["EDITOR_HH_PASTE"], not has_clipboard)

	# status/hint
	if toast_timer > 0.0:
		status_label.text = toast_text
	else:
		status_label.text = _current_hint()


func _current_hint() -> String:
	if editor.pasting_area:
		return tr("EDITOR_HH_HINT_PASTING")
	match editor.touch_tool:
		LevelEditor.TouchTool.BRUSH:
			return tr("EDITOR_HH_HINT_BRUSH")
		LevelEditor.TouchTool.ERASER:
			return tr("EDITOR_HH_HINT_ERASER")
		LevelEditor.TouchTool.PAN:
			return tr("EDITOR_HH_HINT_PAN")
		LevelEditor.TouchTool.AREA_FILL:
			return tr("EDITOR_HH_HINT_AREA_FILL")
		LevelEditor.TouchTool.AREA_ERASE:
			return tr("EDITOR_HH_HINT_AREA_ERASE")
		LevelEditor.TouchTool.MULTI_SELECT:
			return tr("EDITOR_HH_HINT_MULTI")
		LevelEditor.TouchTool.INSPECT:
			return tr("EDITOR_HH_HINT_INSPECT")
		LevelEditor.TouchTool.PICK:
			return tr("EDITOR_HH_HINT_PICK")
		LevelEditor.TouchTool.MOVE_PLAYER:
			return tr("EDITOR_HH_HINT_MOVE_PLAYER")
		LevelEditor.TouchTool.QUICK_CONNECT:
			return tr("EDITOR_HH_HINT_CONNECT")
	return tr("EDITOR_HH_HINT_BRUSH")


func _set_button_active(b: Button, on: bool) -> void:
	if not is_instance_valid(b):
		return
	if on:
		b.add_theme_stylebox_override("normal", active_style)
		b.add_theme_stylebox_override("hover", active_style)
	else:
		b.add_theme_stylebox_override("normal", normal_style)
		b.add_theme_stylebox_override("hover", hover_style)


func _set_button_disabled(b: Button, disabled: bool) -> void:
	if not is_instance_valid(b):
		return
	b.disabled = disabled
	b.modulate = Color(1, 1, 1, 0.4) if disabled else Color(1, 1, 1, 1)


func _process(delta: float) -> void:
	if not enabled:
		return
	if editor == null or not is_instance_valid(editor):
		return
	if toast_timer > 0.0:
		toast_timer -= delta
	_refresh_ui()
	if not main_ui.visible:
		_reset_touches()


func _reset_touches() -> void:
	touches.clear()
	gesture_active = false
	suppress_paint_until_release = false
	if editor != null and is_instance_valid(editor):
		editor.hh_touch_gesture_active = false
		editor.hh_touch_suppress_paint = false


# ---------------------------------------------------------------------------
# button callbacks
# ---------------------------------------------------------------------------

func _on_menu_pressed() -> void:
	if editor.current_state == LevelEditor.EditorState.IDLE:
		editor.open_tile_menu()


func _on_save_pressed() -> void:
	if editor.current_state == LevelEditor.EditorState.IDLE:
		editor.open_save_dialog()


func _on_play_pressed() -> void:
	if editor.current_state == LevelEditor.EditorState.IDLE:
		editor.play_level()


func _on_stop_play_pressed() -> void:
	if editor.current_state == LevelEditor.EditorState.PLAYTESTING:
		editor.stop_testing()


func _on_close_menu_pressed() -> void:
	if editor.current_state == LevelEditor.EditorState.TILE_MENU:
		editor.close_tile_menu()


func _on_cancel_connect_pressed() -> void:
	if editor.current_state == LevelEditor.EditorState.CONNECTING:
		var tmm = editor.get_node_or_null("CanvasLayer/TileModifierMenu")
		if tmm != null:
			tmm.cancel_connection()


func _on_undo_pressed() -> void:
	editor.undo()


func _on_redo_pressed() -> void:
	editor.redo()


func _on_zoom_in_pressed() -> void:
	editor.set_editor_zoom(editor.get_editor_zoom() + 0.25)


func _on_zoom_out_pressed() -> void:
	editor.set_editor_zoom(editor.get_editor_zoom() - 0.25)


func _on_brush_pressed() -> void:
	_set_tool(LevelEditor.TouchTool.BRUSH)


func _on_eraser_pressed() -> void:
	_set_tool(LevelEditor.TouchTool.ERASER)


func _on_pan_pressed() -> void:
	_set_tool(LevelEditor.TouchTool.PAN)


func _on_more_pressed() -> void:
	_show_drawer(not drawer_open)


func _on_drawer_close_pressed() -> void:
	_show_drawer(false)


func _on_area_fill_pressed() -> void:
	_set_tool(LevelEditor.TouchTool.AREA_FILL)


func _on_area_erase_pressed() -> void:
	_set_tool(LevelEditor.TouchTool.AREA_ERASE)


func _on_multi_select_pressed() -> void:
	_set_tool(LevelEditor.TouchTool.MULTI_SELECT)
	_set_toast(tr("EDITOR_HH_HINT_MULTI"), 1.6)


func _on_copy_pressed() -> void:
	if editor.touch_copy_selected_area(false):
		_show_drawer(false)
		_set_toast(tr("EDITOR_HH_MSG_COPIED"), 2.2)


func _on_cut_pressed() -> void:
	if editor.touch_copy_selected_area(true):
		_show_drawer(false)
		_set_toast(tr("EDITOR_HH_MSG_CUT"), 2.2)


func _on_paste_pressed() -> void:
	if editor.touch_start_paste():
		_show_drawer(false)
		editor.set_touch_tool(LevelEditor.TouchTool.BRUSH)
		_set_toast(tr("EDITOR_HH_MSG_PASTE"), 2.2)
	else:
		_set_toast(tr("EDITOR_HH_MSG_NO_CLIP"), 1.6)


func _on_save_bp_pressed() -> void:
	if editor.touch_save_selected_blueprint():
		_show_drawer(false)


func _on_inspect_pressed() -> void:
	_set_tool(LevelEditor.TouchTool.INSPECT)


func _on_pick_pressed() -> void:
	_set_tool(LevelEditor.TouchTool.PICK)


func _on_move_player_pressed() -> void:
	_set_tool(LevelEditor.TouchTool.MOVE_PLAYER)


func _on_connect_pressed() -> void:
	_set_tool(LevelEditor.TouchTool.QUICK_CONNECT)


func _on_tile_prev_pressed() -> void:
	editor.touch_select_tile_step(-1)


func _on_tile_next_pressed() -> void:
	editor.touch_select_tile_step(1)


func _on_layer_prev_pressed() -> void:
	editor.touch_select_layer_step(-1)


func _on_layer_next_pressed() -> void:
	editor.touch_select_layer_step(1)


# ---------------------------------------------------------------------------
# raw touch input: gestures + tap tools
# ---------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not enabled or editor == null or not is_instance_valid(editor):
		return
	if event is InputEventScreenTouch:
		_handle_screen_touch(event)
	elif event is InputEventScreenDrag:
		_handle_screen_drag(event)
	elif event is InputEventMouseButton:
		editor.hh_pointer_over_ui = is_point_over_ui(event.position)
	elif event is InputEventMouseMotion:
		editor.hh_pointer_over_ui = is_point_over_ui(event.position)


func _handle_screen_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if is_point_over_ui(event.position):
			editor.hh_pointer_over_ui = true
			return
		editor.hh_pointer_over_ui = false
		touches[event.index] = event.position
		if touches.size() == 1:
			gesture_active = false
			if not suppress_paint_until_release:
				_handle_canvas_tap(event.position)
		elif touches.size() == 2:
			gesture_active = true
			editor.hh_touch_gesture_active = true
			suppress_paint_until_release = true
			editor.hh_touch_suppress_paint = true
			pinch_last_mid = _touches_midpoint()
			pinch_last_dist = _touches_distance()
		else:
			editor.hh_touch_suppress_paint = suppress_paint_until_release
	else:
		if touches.has(event.index):
			touches.erase(event.index)
		if touches.size() < 2:
			gesture_active = false
			editor.hh_touch_gesture_active = false
		if touches.is_empty():
			suppress_paint_until_release = false
		editor.hh_touch_suppress_paint = suppress_paint_until_release


func _handle_screen_drag(event: InputEventScreenDrag) -> void:
	if not touches.has(event.index):
		return
	touches[event.index] = event.position
	if touches.size() == 1 and not gesture_active:
		if editor.touch_tool == LevelEditor.TouchTool.PAN and not suppress_paint_until_release:
			editor.pan_camera_screen(event.relative)
		return
	if touches.size() >= 2:
		gesture_active = true
		editor.hh_touch_gesture_active = true
		var mid: Vector2 = _touches_midpoint()
		var dist: float = _touches_distance()
		editor.pan_camera_screen(mid - pinch_last_mid)
		if pinch_last_dist > 0.5 and dist > 0.5:
			var new_zoom: float = clamp(editor.get_editor_zoom() * (dist / pinch_last_dist), MIN_ZOOM, MAX_ZOOM)
			editor.set_editor_zoom(new_zoom, mid)
		pinch_last_mid = mid
		pinch_last_dist = dist


func _touches_midpoint() -> Vector2:
	var keys = touches.keys()
	if keys.size() < 2:
		return Vector2.ZERO
	var p1: Vector2 = touches[keys[0]]
	var p2: Vector2 = touches[keys[1]]
	return (p1 + p2) * 0.5


func _touches_distance() -> float:
	var keys = touches.keys()
	if keys.size() < 2:
		return 0.0
	var p1: Vector2 = touches[keys[0]]
	var p2: Vector2 = touches[keys[1]]
	return p1.distance_to(p2)


func _handle_canvas_tap(screen_pos: Vector2) -> void:
	if editor.current_state != LevelEditor.EditorState.IDLE:
		return
	var tool = editor.touch_tool
	if not (tool in [LevelEditor.TouchTool.PICK, LevelEditor.TouchTool.MOVE_PLAYER, LevelEditor.TouchTool.QUICK_CONNECT]):
		return
	var tile_pos: Vector2i = editor.touch_tile_position_from_screen(screen_pos)
	if tool == LevelEditor.TouchTool.PICK:
		editor.touch_pick_at(tile_pos)
		_set_toast(tr("EDITOR_HH_MSG_PICKED"), 1.6)
		editor.set_touch_tool(LevelEditor.TouchTool.BRUSH)
	elif tool == LevelEditor.TouchTool.MOVE_PLAYER:
		editor.touch_move_player(tile_pos)
		_set_toast(tr("EDITOR_HH_MSG_MOVED_PLAYER"), 1.6)
		editor.set_touch_tool(LevelEditor.TouchTool.BRUSH)
	elif tool == LevelEditor.TouchTool.QUICK_CONNECT:
		if not editor.touch_try_quick_connect(tile_pos):
			_set_toast(tr("EDITOR_HH_MSG_NO_OUTPUT"), 2.0)