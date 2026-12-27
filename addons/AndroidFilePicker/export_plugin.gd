@tool
extends EditorPlugin

# Export plugin that registers the prebuilt GodotFilePicker AAR with the Android exporter.
var export_plugin : AndroidExportPlugin

func _enter_tree():
	export_plugin = AndroidExportPlugin.new()
	add_export_plugin(export_plugin)

func _exit_tree():
	remove_export_plugin(export_plugin)
	export_plugin = null

class AndroidExportPlugin extends EditorExportPlugin:
	var _plugin_name = "AndroidFilePicker"

	func _supports_platform(platform):
		if platform is EditorExportPlatformAndroid:
			return true
		return false

	func _get_android_libraries(platform, debug):
		if debug:
			return PackedStringArray(["AndroidFilePicker/app-debug.aar"])
		else:
			return PackedStringArray(["AndroidFilePicker/app-release.aar"])

	func _get_name():
		return _plugin_name
