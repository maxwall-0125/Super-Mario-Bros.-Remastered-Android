class_name FontUpdater
extends Node

var main_font: FontFile = null
var score_font: FontFile = null
var ga_font: Resource = null
var jp_font: Resource = null

var FONT_MAIN = preload("res://Resources/ThemedResources/FontMain.tres")
var SCORE_FONT = preload("res://Resources/ThemedResources/ScoreFont.tres")


static var current_font: Font = null

func _ready() -> void:
	update_fonts()
	Global.level_theme_changed.connect(update_fonts)

func update_fonts() -> void:
	# An incomplete resource pack (e.g. a template missing its font atlas PNGs)
	# yields a FontFile with zero height. Keep the previous working font instead
	# of replacing the global UI font with a broken one.
	if main_font != null and main_font.get_height(16) > 0.0:
		if FONT_MAIN.base_font.get_meta("base_path", "") != main_font.get_meta("base_path", "null"):
			FONT_MAIN.base_font = main_font
	if score_font != null and score_font.get_height(16) > 0.0:
		SCORE_FONT.base_font = score_font
