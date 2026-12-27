extends Control

@onready var current_container: Control = $PanelContainer/MarginContainer/VBoxContainer/Video

@export var containers: Array[Control]
@export var disabled_containers: Array[Control]

var category_select_active := false
var category_index := 0

signal closed

var can_move := true

var active = false

static var physics_warning_shown := false

signal opened

# Simplified Chinese glyphs are 12 px tall; the scene's negative row separations
# (-4 / -8) squeeze CJK rows together, while positive spacing looks too loose.
# Neutralise every negative VBoxContainer separation inside the menu for zh only.
const ZH_ROW_SEPARATION := 0
# zh rows are taller than the original 8 px font rows; give the panel nearly the
# full viewport height so the title and bottom hint are no longer clipped.
const ZH_ANCHOR_TOP := 0.02
const ZH_ANCHOR_BOTTOM := 0.98

var _applied_spacing_lang := ""

func _ready() -> void:
	_apply_zh_spacing()
	_connect_reset_bindings()

func _connect_reset_bindings() -> void:
	var root_path := "PanelContainer/MarginContainer/VBoxContainer"
	for page_name in ["KeyboardControls", "Controller"]:
		var page := get_node(root_path + "/" + page_name)
		page.get_node("ResetBindings").button_pressed.connect(page.get_node("InputMapSaving").reset_bindings)

func _apply_zh_spacing() -> void:
	var current_lang := String(Settings.file.game.lang)
	_applied_spacing_lang = current_lang
	var zh := current_lang.begins_with("zh")
	if not has_meta("zh_orig_anchors"):
		set_meta("zh_orig_anchors", [anchor_top, anchor_bottom])
	var anchors: Array = get_meta("zh_orig_anchors")
	if zh:
		anchor_top = ZH_ANCHOR_TOP
		anchor_bottom = ZH_ANCHOR_BOTTOM
	else:
		anchor_top = anchors[0]
		anchor_bottom = anchors[1]
	_apply_zh_separation(self, zh)

func _apply_zh_separation(node: Node, zh: bool) -> void:
	if node is VBoxContainer:
		if not node.has_meta("zh_orig_sep"):
			node.set_meta("zh_orig_sep", node.get_theme_constant("separation"))
		var orig: int = node.get_meta("zh_orig_sep")
		if orig < 0:
			node.add_theme_constant_override("separation", ZH_ROW_SEPARATION if zh else orig)
	for child in node.get_children():
		_apply_zh_separation(child, zh)

func _process(_delta: float) -> void:
	# The language can be changed from inside this menu (WindowChanger.language_changed),
	# which swaps the translated text immediately but leaves the old row spacing behind.
	if String(Settings.file.game.lang) != _applied_spacing_lang:
		_apply_zh_spacing()
	category_select_active = current_container.selected_index == -1 and active
	%Category.text = tr(current_container.category_name)
	%Icon.region_rect.position.x = category_index * 24
	
	for i in [%LeftArrow, %RightArrow]:
		i.modulate.a = int(current_container.selected_index == -1)
	if Global.multibind_action_just_pressed("ui_accept"):
		$CanvasLayer.hide()
	for i in containers.size():
		containers[i].active = category_index == i and active
		if SelectableInputOption.rebinding_input == false:
			containers[i].can_input = can_move
			for x in containers[i].options:
				x.focus_mode = 2 if can_move else 0
	for i in disabled_containers:
		i.active = false
	if category_select_active and active and can_move:
		handle_inputs()
	if Global.multibind_action_just_pressed("ui_back") and active and current_container.can_input and can_move:
		close()

func show_physics_warning(value := 0) -> void:
	if physics_warning_shown:
		return
	$CanvasLayer.visible = not value
	if value == 0:
		physics_warning_shown = true
		AudioManager.play_global_sfx("bump")
		can_move = false
		await $CanvasLayer.visibility_changed
		can_move = true

func handle_inputs() -> void:
	var direction := 0
	if Global.multibind_action_just_pressed("ui_left"):
		category_index -= 1
		direction = -1
		if Settings.file.audio.extra_sfx == 1:
			AudioManager.play_global_sfx("menu_move")
	if Global.multibind_action_just_pressed("ui_right"):
		category_index += 1
		direction += 1
		if Settings.file.audio.extra_sfx == 1:
			AudioManager.play_global_sfx("menu_move")
	category_index = wrap(category_index, 0, containers.size())
	if disabled_containers.has(containers[category_index]):
		category_index = wrap(category_index + direction, 0, containers.size())
	current_container = containers[category_index]

func open_pack_config_menu(pack: ResourcePackContainer) -> void:
	$ResourcePackConfigMenu.config_json = pack.config
	$ResourcePackConfigMenu.json_path = pack.config_path
	$ResourcePackConfigMenu.open()
	can_move = false
	await $ResourcePackConfigMenu.closed
	can_move = true

func open() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_apply_zh_spacing()
	opened.emit()
	update_all_starting()
	$PanelContainer/MarginContainer/VBoxContainer/KeyboardControls.selected_index = -1
	$PanelContainer/MarginContainer/VBoxContainer/Controller.selected_index = -1
	show()
	update_minimum_size()
	current_container.show()
	current_container.active = true
	await get_tree().process_frame
	active = true

func update_all_starting() -> void:
	get_tree().call_group("Options", "update_starting_values")
	%Flag.region_rect.position.x = Global.lang_codes.find(TranslationServer.get_locale()) * 16
	$PanelContainer/MarginContainer/VBoxContainer/Video/Language.selected_index = Global.lang_codes.find(Settings.file.game.lang)

func close() -> void:
	$CanvasLayer.hide()
	hide()
	active = false
	closed.emit()
	await get_tree().process_frame
	Settings.save_settings()
	process_mode = Node.PROCESS_MODE_DISABLED
