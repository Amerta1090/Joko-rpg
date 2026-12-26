extends Node

## Atomic JSON save/load to user://saves/ (survives Android exports).

const SAVE_DIR: String = "user://saves"


func _slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, slot]


func save_slot(slot: int) -> Error:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var payload: Dictionary = {
		"game_state": GameState.to_dict(),
		"time_manager": TimeManager.to_dict(),
	}
	var target: String = _slot_path(slot)
	var tmp: String = target + ".tmp"
	var file: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(payload, "\t"))
	file.flush()
	file.close()
	# Atomic rename prevents corrupt saves on Android crash/kill.
	return DirAccess.rename_absolute(
		ProjectSettings.globalize_path(tmp),
		ProjectSettings.globalize_path(target)
	)


func load_slot(slot: int) -> Error:
	var target: String = _slot_path(slot)
	if not FileAccess.file_exists(target):
		return ERR_FILE_NOT_FOUND
	var file: FileAccess = FileAccess.open(target, FileAccess.READ)
	if file == null:
		return FileAccess.get_open_error()
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return ERR_PARSE_ERROR
	var data: Dictionary = parsed
	if data.has("game_state"):
		GameState.from_dict(data["game_state"])
	if data.has("time_manager"):
		TimeManager.from_dict(data["time_manager"])
	return OK
