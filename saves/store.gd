extends RefCounted

const PATH := "user://island.json"
const VERSION := 1

static func read(path: String = PATH) -> Dictionary:
	for candidate in [path, path + ".bak"]:
		if not FileAccess.file_exists(candidate):
			continue
		var document := JSON.new()
		if document.parse(FileAccess.get_file_as_string(candidate)) != OK:
			continue
		var data = document.data
		if data is Dictionary and data.get("version") == VERSION and data.get("seed") is String and data.get("position") is Array and data.position.size() == 3 and data.get("inventory") is Dictionary and data.get("removed") is Array and data.get("fires") is Array:
			return data
	return {}

static func write(data: Dictionary, path: String = PATH) -> Error:
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data))
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK:
		return error
	var target := ProjectSettings.globalize_path(path)
	var staging := ProjectSettings.globalize_path(temporary)
	if FileAccess.file_exists(path):
		error = DirAccess.copy_absolute(target, target + ".bak")
		if error != OK:
			return error
	return DirAccess.rename_absolute(staging, target)
