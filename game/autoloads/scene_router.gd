extends Node

## Manages scene transitions between overworld, dungeon, and battle.

signal scene_changing(target_path: String)


func goto_scene(scene_path: String) -> Error:
	scene_changing.emit(scene_path)
	return get_tree().change_scene_to_file(scene_path)
