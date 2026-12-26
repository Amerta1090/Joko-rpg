extends Node

## Central runtime state: Chapter 1 progression, inventory, RpG, and battle routing.

const SCHEMA_VERSION: int = 2

const ITEM_CATALOG: Dictionary = {
	"soto_simbok": {"name": "Soto Simbok", "price": 12000, "hp": 65, "sp": 0, "desc": "Pulihkan 65 HP ke 1 teman."},
	"es_teh": {"name": "Es Teh Manis", "price": 5000, "hp": 0, "sp": 25, "desc": "Pulihkan 25 SP ke 1 teman."},
	"kopi_garasi": {"name": "Kopi Sachet Garasi", "price": 8000, "hp": 35, "sp": 15, "desc": "Pulihkan 35 HP & 15 SP."},
}

var chapter: int = 1
var ch1_stage: int = 0
# ch1_stage:
# 0 = Awal Ch.1 (Tantang Tukang Sayur Bel Pagi)
# 1 = Tukang Sayur kalah -> Tidur di kasur garasi Majid
# 2 = Pagi: Sepeda Jeremy HILANG! Lapor ke Pak Joko (RT) di halaman
# 3 = Pak Joko mengelak -> Kejar jejak ke Gang Gelap (World Map) & lawan Phantom Bike Thief
# 4 = Bike Thief kabur ke arah rumah Pak Joko -> Majid dapat Handoko (Ch.1 CLEAR!)

var rupiah_gold: int = 50000
var total_xp: int = 0
var inventory: Dictionary = {
	"soto_simbok": 2,
	"es_teh": 2,
}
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
var last_overworld_scene: String = "res://scenes/overworld/kontrakan.tscn"
var last_overworld_pos: Vector2 = Vector2.ZERO
var pending_encounter_id: String = "tukang_sayur"
var battle_return_scene: String = "res://scenes/overworld/kontrakan.tscn"


func reset_new_game() -> void:
	chapter = 1
	ch1_stage = 0
	rupiah_gold = 50000
	total_xp = 0
	inventory = {"soto_simbok": 2, "es_teh": 2}
	flags = {"jeremy_stolen": false, "has_handoko": false, "lamp_replaced": false}
	last_overworld_scene = "res://scenes/overworld/kontrakan.tscn"
	last_overworld_pos = Vector2.ZERO
	pending_encounter_id = "tukang_sayur"


func set_flag(key: String, value: Variant = true) -> void:
	flags[key] = value


func has_flag(key: String) -> bool:
	return bool(flags.get(key, false))


func add_item(item_id: String, qty: int = 1) -> void:
	inventory[item_id] = int(inventory.get(item_id, 0)) + qty


func consume_item(item_id: String) -> bool:
	var count: int = int(inventory.get(item_id, 0))
	if count <= 0:
		return false
	inventory[item_id] = count - 1
	if inventory[item_id] <= 0:
		inventory.erase(item_id)
	return true


func buy_item(item_id: String) -> bool:
	if not ITEM_CATALOG.has(item_id):
		return false
	var price: int = int(ITEM_CATALOG[item_id]["price"])
	if rupiah_gold < price:
		return false
	rupiah_gold -= price
	add_item(item_id, 1)
	return true


func get_objective_text() -> String:
	match ch1_stage:
		0:
			return "Ch.1: Hadapi Tukang Sayur di halaman depan!"
		1:
			return "Ch.1: Tidur di Kasur Garasi sebelum ke Soto Simbok."
		2:
			return "Ch.1: JEREMY HILANG! Lapor ke Pak Joko di halaman."
		3:
			return "Ch.1: Buka MAP -> Kejar jejak ke Gang Gelap!"
		_:
			return "Ch.1 CLEAR! Handoko aktif — siap lanjut Chapter 2."


func to_dict() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"chapter": chapter,
		"ch1_stage": ch1_stage,
		"rupiah_gold": rupiah_gold,
		"total_xp": total_xp,
		"inventory": inventory.duplicate(true),
		"flags": flags.duplicate(true),
		"social_ranks": social_ranks.duplicate(true),
		"last_overworld_scene": last_overworld_scene,
		"last_overworld_pos": [last_overworld_pos.x, last_overworld_pos.y],
	}


func from_dict(data: Dictionary) -> void:
	chapter = int(data.get("chapter", 1))
	ch1_stage = int(data.get("ch1_stage", 0))
	rupiah_gold = int(data.get("rupiah_gold", 50000))
	total_xp = int(data.get("total_xp", 0))
	inventory = Dictionary(data.get("inventory", {"soto_simbok": 2, "es_teh": 2})).duplicate(true)
	flags = Dictionary(data.get("flags", {})).duplicate(true)
	social_ranks = Dictionary(data.get("social_ranks", {})).duplicate(true)
	last_overworld_scene = String(data.get("last_overworld_scene", "res://scenes/overworld/kontrakan.tscn"))
	var pos_arr: Array = data.get("last_overworld_pos", [0.0, 0.0])
	if pos_arr.size() >= 2:
		last_overworld_pos = Vector2(float(pos_arr[0]), float(pos_arr[1]))
