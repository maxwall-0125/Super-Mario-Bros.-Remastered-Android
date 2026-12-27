class_name ROMVerifier
extends Node
const VALID_HASHES := [
	"6a54024d5abe423b53338c9b418e0c2ffd86fed529556348e52ffca6f9b53b1a",
	"c9b34443c0414f3b91ef496d8cfee9fdd72405d673985afa11fb56732c96152b"
]

# --- Android port additions (unofficial Duo Lite build) ---
# Directories scanned for an SMB1 ROM on Android so the ROM can be imported automatically.
# The first entry is inside the app's private storage; the rest are shared storage folders the
# user can drop the ROM into (adb push / file manager / MTP).
const ANDROID_ROM_SEARCH_DIRS := [
	"user://roms",
	"/storage/emulated/0/Android/data/io.github.maxwall.smb1r/files",
	"/storage/emulated/0/Android/data/io.github.maxwall.smb1r/files/roms",
	"/storage/emulated/0/Download",
	"/storage/emulated/0/Downloads",
	"/storage/emulated/0/roms",
	"/storage/emulated/0/SMB1R",
	"/sdcard/Download",
	"/sdcard/roms",
	"/sdcard/SMB1R",
]
var android_picker = null

var args: PackedStringArray
var rom_arg: String = ""
@onready var file_dialog = $FileDialog

func _is_android() -> bool:
	return OS.has_feature("android")

func _is_zh() -> bool:
	return String(Settings.file.game.lang).begins_with("zh")

# Simplified Chinese wording for the boot/verification screens (these strings live in the
# scene instead of the locale JSONs, so they are swapped here at runtime).
func localize_zh() -> void:
	var default_text := $BG/Border/MarginContainer/DefaultText
	%SelectRom.text = "选择文件..."
	default_text.get_node("Label").text = "需要验证！"
	default_text.get_node("Label2").text = "请提供原版《超级马力欧兄弟》ROM：在文件中选择该 ROM，或将 ROM 文件拖到游戏窗口上。"
	default_text.get_node("Error").text = "无效的 ROM 文件头！\n\n你确定这是原版 SMB1 的 ROM 吗？"
	default_text.get_node("ZipError").text = "解压 ROM 出错！\n\n请确保 ROM 没有存放在压缩文件里！"
	default_text.get_node("ExtensionError").text = "校验 ROM 出错！\n\n你确定这是 ROM 镜像文件吗？"
	%SuccessMSG.text = "ROM 校验通过！谢谢！\n\n正在进入游戏..."
	file_dialog.ok_button_text = "确定"
	file_dialog.cancel_button_text = "取消"

func _ready() -> void:
	args = OS.get_cmdline_args()
	Global.get_node("GameHUD").hide()

	if _is_zh():
		localize_zh()
	if _is_android():
		setup_android()
	
	# Try command line ROMs first
	for i in range(args.size()):
		match args[i]:
			"-rom":
				if i + 1 < args.size():
					rom_arg = args[i + 1].replace("\\", "/")
					print("ROM argument found: ", rom_arg)
	if rom_arg != "" and handle_rom(rom_arg):
		return
	
	# Fallback: local ROM
	var local_rom := find_local_rom()
	if local_rom != "" and handle_rom(local_rom):
		return
	
	# Fallback (Android): auto-import a ROM found in the known folders
	if _is_android() and auto_import_android_rom():
		return
	
	# Otherwise wait for dropped/selected files
	# SkyanUltra: Added button to select files for convenience
	get_window().files_dropped.connect(on_file_dropped)
	file_dialog.canceled.connect(file_prompt_closed)
	%SelectRom.pressed.connect(file_prompt_open)
	await get_tree().physics_frame
	# Window setup
	if not _is_android():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)

func setup_android() -> void:
	# Swap the desktop wordings (drag & drop over the window) for Android friendly instructions
	var instructions := $BG/Border/MarginContainer/DefaultText/Label2
	if instructions:
		if _is_zh():
			instructions.text = "请提供原版《超级马力欧兄弟》ROM。\n\n把任意 .nes ROM 放入 Download 文件夹（或 /sdcard/roms），重启游戏即可自动导入；也可以点击“选择文件...”手动选取。"
		else:
			instructions.text = "PLEASE PROVIDE A VANILLA ROM FILE FOR \"SUPER MARIO BROS.\"\n\nPUT ANY .nes ROM INTO THE DOWNLOAD FOLDER (OR /sdcard/roms) AND RESTART THE GAME TO AUTO IMPORT, OR TAP BROWSE FILES TO PICK IT MANUALLY."
	if Engine.has_singleton("GodotFilePicker"):
		android_picker = Engine.get_singleton("GodotFilePicker")
		android_picker.connect("file_picked", Callable(self, "_on_android_file_picked"))
	else:
		push_warning("GodotFilePicker singleton not found - native file picker unavailable")

func auto_import_android_rom() -> bool:
	for dir_path: String in ANDROID_ROM_SEARCH_DIRS:
		if not DirAccess.dir_exists_absolute(dir_path):
			continue
		var dir := DirAccess.open(dir_path)
		if dir == null:
			continue
		var candidates: Array[String] = []
		for file_name in dir.get_files():
			if file_name.to_lower().ends_with(".nes"):
				candidates.append(dir_path.path_join(file_name))
		for rom_file: String in candidates:
			if is_valid_rom(rom_file):
				print("Auto-importing ROM from: ", rom_file)
				return handle_rom(rom_file)
	return false

func _on_android_file_picked(temp_path: String, _mime_type: String) -> void:
	print("Android file picker returned: ", temp_path)
	var ok := handle_rom(temp_path)
	if FileAccess.file_exists(temp_path):
		DirAccess.remove_absolute(temp_path)
	if not ok:
		%SelectRom.disabled = false

func find_local_rom() -> String:
	var exe_dir := OS.get_executable_path().get_base_dir()
	var dir := DirAccess.open(exe_dir)
	if not dir:
		return ""
	for file_name in dir.get_files():
		if file_name.to_lower().ends_with(".nes"):
			return exe_dir.path_join(file_name)
	return ""
  
func on_file_dropped(files: PackedStringArray) -> void:
	for file in files:
		if handle_rom(file):
			return
	error()
	
func file_prompt_open() -> void:
	if android_picker != null:
		%SelectRom.disabled = true
		android_picker.openFilePicker("*/*")
		return
	$FileDialog.show()
	%SelectRom.disabled = true
	
func file_prompt_closed() -> void:
	%SelectRom.disabled = false
func handle_rom(path: String) -> bool:
	file_prompt_closed()
	if path.get_extension() in ["zip", "7z", "rar", "tar", "gz", "gzip", "bz2"]:
		zip_error()
		return false
	if not is_valid_rom(path):
		if path.get_extension() in ["nes", "nez", "fds", "qd", "unf", "unif", "nsf", "nsfe"]:
			error()
		else: extension_error()
		return false
	Global.rom_path = path
	copy_rom(path)
	if _is_android():
		# Always point to the private copy on Android: picked temp files get deleted,
		# and shared storage paths may not stay readable for later asset generation.
		Global.rom_path = Global.ROM_PATH
	verified()
	return true
func copy_rom(file_path: String) -> void:
	DirAccess.copy_absolute(file_path, Global.ROM_PATH)
static func get_hash(file_path: String) -> String:
	var file := FileAccess.open(file_path, FileAccess.READ)
	if not file:
		return ""
	var file_bytes := file.get_buffer(40976)
	var data := file_bytes.slice(16)
	return Marshalls.raw_to_base64(data).sha256_text()
static func is_valid_rom(rom_path := "") -> bool:
	return get_hash(rom_path) in VALID_HASHES
func error() -> void:
	%Error.show()
	%ZipError.hide()
	%ExtensionError.hide()
	$ErrorSFX.play()
func zip_error() -> void:
	%ZipError.show()
	%Error.hide()
	%ExtensionError.hide()
	$ErrorSFX.play()
	
func extension_error() -> void:
	%ExtensionError.show()
	%Error.hide()
	%ZipError.hide()
	$ErrorSFX.play()
func verified() -> void:
	$BGM.queue_free()
	%DefaultText.queue_free()
	%SuccessMSG.show()
	$SuccessSFX.play()
	await get_tree().create_timer(3, false).timeout
	
	var target_scene := "res://Scenes/Levels/TitleScreen.tscn"
	if not Global.rom_assets_exist:
		target_scene = "res://Scenes/Levels/RomResourceGenerator.tscn"
	Global.transition_to_scene(target_scene)
func _exit_tree() -> void:
	Global.get_node("GameHUD").show()
func create_file_pointer(file_path: String) -> void:
	var pointer := FileAccess.open(Global.ROM_POINTER_PATH, FileAccess.WRITE)
	if pointer:
		pointer.store_string(file_path)
		pointer.close()