extends Node

## Central runtime state for The Legends of Joko Kanthil.

const SCHEMA_VERSION: int = 1

var chapter: int = 1
var rupiah_gold: int = 50000
var flags: Dictionary = {
	"jeremy_stolen": false,
	"has_handoko": false,
	"lamp_replaced": false,
}
var social_ranks: Dictionary = {
	"alfi": 1,
	"rizki": 1,
	"bryant": 1,
	"ilham": 1,
}
var party_ids: PackedStringArray = PackedStringArray(["majid", "khoirul", "aan", "agung"])
var last_overworld_scene: String = ""
var last_overworld_pos: Vector2 = Vector2.ZERO


func set_flag(key: String, value: Variant = true) -> void:
	flags[key] = value


func has_flag(key: String) -> bool:
	return bool(flags.get(key, false))


func to_dict() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"chapter": chapter,
		"rupiah_gold": rupiah_gold,
		"flags": flags.duplicate(true),
		"social_ranks": social_ranks.duplicate(true),
		"last_overworld_scene": last_overworld_scene,
		"last_overworld_pos": [last_overworld_pos.x, last_overworld_pos.y],
	}


func from_dict(data: Dictionary) -> void:
	chapter = int(data.get("chapter", 1))
	rupiah_gold = int(data.get("rupiah_gold", 50000))
	flags = Dictionary(data.get("flags", {})).duplicate(true)
	social_ranks = Dictionary(data.get("social_ranks", {})).duplicate(true)
	last_overworld_scene = String(data.get("last_overworld_scene", ""))
	var pos_arr: Array = data.get("last_overworld_pos", [0.0, 0.0])
	if pos_arr.size() >= 2:
		last_overworld_pos = Vector2(float(pos_arr[0]), float(pos_arr[1]))
