extends HBoxContainer

# A selectable settings row that resets the bindings of the page it lives in.
# Works with the regular confirm action, with a raw physical gamepad A press
# (so a broken confirm binding can still be repaired), and with a screen tap.

@export var title := "SETTINGS_RESET_BINDINGS"
@export var selected := false
@export var press_sfx := "beep"

signal button_pressed

var _last_press_ms := -1000

func _ready() -> void:
	_update_text()

func _process(_delta: float) -> void:
	if selected and Global.multibind_action_just_pressed("ui_accept"):
		_trigger()
	$Cursor.modulate.a = int(selected)
	_update_text()

func _update_text() -> void:
	var text := String(tr(title))
	if text == title:
		# Locales without this key fall back to English instead of the raw key.
		text = "Reset Bindings"
	$Title.text = text

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_trigger()

func _input(event: InputEvent) -> void:
	# Direct touch handling: works even when mouse-from-touch emulation is off.
	if event is InputEventScreenTouch and event.pressed and is_visible_in_tree():
		var local_event := make_input_local(event)
		if Rect2(Vector2.ZERO, size).has_point(local_event.position):
			get_viewport().set_input_as_handled()
			_trigger()

func _unhandled_input(event: InputEvent) -> void:
	if selected and event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_A:
		get_viewport().set_input_as_handled()
		_trigger()

func _trigger() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_press_ms < 300:
		return
	_last_press_ms = now
	button_pressed.emit()
	if press_sfx != "":
		play_sfx()

func play_sfx(sfx := press_sfx) -> void:
	await get_tree().process_frame
	AudioManager.play_global_sfx(sfx)