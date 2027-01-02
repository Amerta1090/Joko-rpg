extends Node

## Central runtime state: Chapter 1 progression, inventory, RpG, and battle routing.

const SCHEMA_VERSION: int = 2

const ITEM_CATALOG: Dictionary = {
	"soto_simbok": {"name": "Soto Simbok", "price": 12000, "hp": 65, "sp": 0, "desc": "Pulihkan 65 HP ke 1 teman."},
	"es_teh": {"name": "Es Teh Manis", "price": 5000, "hp": 0, "sp": 25, "desc": "Pulihkan 25 SP ke 1 teman."},
	"kopi_garasi": {"name": "Kopi Sachet Garasi", "price": 8000, "hp": 35, "sp": 15, "desc": "Pulihkan 35 HP & 15 SP."},
}

const RELIC_CATALOG: Dictionary = {
	"sandal_swallow": {"name": "Sandal Swallow Sakti", "bonus": "+4 AGI seluruh party", "atk": 0, "def": 0, "agi": 4, "hp": 0},
	"kacamata_joko": {"name": "Kacamata Anti-Silau RT", "bonus": "+4 DEF seluruh party", "atk": 0, "def": 4, "agi": 0, "hp": 0},
	"lanyard_himti": {"name": "Lanyard Himpunan Agung", "bonus": "+5 ATK seluruh party", "atk": 5, "def": 0, "agi": 0, "hp": 0},
	"gembok_jeremy": {"name": "Gembok Relik Jeremy", "bonus": "+20 Max HP seluruh party", "atk": 0, "def": 0, "agi": 0, "hp": 20},
}

var chapter: int = 1
var ch1_stage: int = 0
var party_level: int = 1
var unlocked_relics: Array = []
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
var last_overworld_scene: String = "res://scenes/overworld/kontrakan_25d.tscn"
var last_overworld_pos: Vector2 = Vector2.ZERO
var pending_encounter_id: String = "tukang_sayur"
var battle_return_scene: String = "res://scenes/overworld/kontrakan_25d.tscn"


func reset_new_game() -> void:
	chapter = 1
	ch1_stage = 0
	party_level = 1
	unlocked_relics = []
	rupiah_gold = 50000
	total_xp = 0
	inventory = {"soto_simbok": 2, "es_teh": 2}
	flags = {"jeremy_stolen": false, "has_handoko": false, "lamp_replaced": false}
	last_overworld_scene = "res://scenes/overworld/kontrakan_25d.tscn"
	last_overworld_pos = Vector2.ZERO
	pending_encounter_id = "tukang_sayur"


func grant_battle_rewards(xp: int, rpg: int, encounter_id: String) -> Dictionary:
	rupiah_gold += rpg
	total_xp += xp
	var new_lv: int = 1 + (total_xp / 100)
	var leveled_up: bool = new_lv > party_level
	party_level = new_lv

	var drop_map: Dictionary = {
		"tukang_sayur": "sandal_swallow",
		"alley_patrol": "kacamata_joko",
		"bike_thief": "gembok_jeremy",
	}
	var drop_id: String = String(drop_map.get(encounter_id, "lanyard_himti"))
	var dropped_name: String = ""
	if not unlocked_relics.has(drop_id) and RELIC_CATALOG.has(drop_id):
		unlocked_relics.append(drop_id)
		dropped_name = "%s (%s)" % [String(RELIC_CATALOG[drop_id]["name"]), String(RELIC_CATALOG[drop_id]["bonus"])]
	return {
		"leveled_up": leveled_up,
		"new_level": party_level,
		"dropped_relic": dropped_name,
	}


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
		"party_level": party_level,
		"unlocked_relics": unlocked_relics.duplicate(),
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
	party_level = int(data.get("party_level", 1))
	unlocked_relics = Array(data.get("unlocked_relics", [])).duplicate()
	rupiah_gold = int(data.get("rupiah_gold", 50000))
	total_xp = int(data.get("total_xp", 0))
	inventory = Dictionary(data.get("inventory", {"soto_simbok": 2, "es_teh": 2})).duplicate(true)
	flags = Dictionary(data.get("flags", {})).duplicate(true)
	social_ranks = Dictionary(data.get("social_ranks", {})).duplicate(true)
	last_overworld_scene = String(data.get("last_overworld_scene", "res://scenes/overworld/kontrakan.tscn"))
	var pos_arr: Array = data.get("last_overworld_pos", [0.0, 0.0])
	if pos_arr.size() >= 2:
		last_overworld_pos = Vector2(float(pos_arr[0]), float(pos_arr[1]))
