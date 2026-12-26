extends Node2D

## Joko Kanthil Residence (Kontrakan) — Chapter 1 Hub & Story Progression Controller.

const TILE_SIZE: int = 16
const MAP_W: int = 30
const MAP_H: int = 17

const PHASE_TINTS: Array = [
	Color(0.95, 0.90, 0.85, 1.0),  # SUBUH_PAGI
	Color(1.00, 1.00, 1.00, 1.0),  # SIANG
	Color(0.98, 0.78, 0.62, 1.0),  # SORE_MAGRIB
	Color(0.48, 0.54, 0.78, 1.0),  # MALAM
]

@onready var floor_layer: Node2D = $FloorLayer
@onready var wall_body: StaticBody2D = $Walls
@onready var player: CharacterBody2D = $Player
@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var touch_controls: CanvasLayer = $TouchControls
@onready var dialogue_box: CanvasLayer = $DialogueBox
@onready var world_map: CanvasLayer = $WorldMap

var _tiles_tex: Texture2D = preload("res://assets/tilesets/kontrakan_tiles.png")
var _interactables: Array[Area2D] = []
var _garage_bike_sprite: Sprite2D = null


func _ready() -> void:
	AudioManager.play_bgm("kontrakan")
	_build_map()
	_spawn_npcs_and_objects()
	_connect_ui()
	_apply_time_tint(TimeManager.day, TimeManager.current_phase)
	TimeManager.time_changed.connect(_apply_time_tint)

	if GameState.last_overworld_scene == "res://scenes/overworld/kontrakan.tscn" and GameState.last_overworld_pos != Vector2.ZERO:
		player.global_position = GameState.last_overworld_pos
	GameState.last_overworld_scene = "res://scenes/overworld/kontrakan.tscn"
	touch_controls._refresh_hud()


func _process(_delta: float) -> void:
	if dialogue_box.is_active() or world_map.visible:
		player.movement_locked = true
		return
	player.movement_locked = false
	var target: Node = player.get_nearest_interactable()
	touch_controls.set_interact_prompt(String(target.display_name) if target != null else "")


func _unhandled_input(event: InputEvent) -> void:
	if dialogue_box.is_active() or world_map.visible:
		return
	if event.is_action_pressed("ui_accept"):
		_trigger_interact()
		get_viewport().set_input_as_handled()


func _connect_ui() -> void:
	touch_controls.move_changed.connect(func(v: Vector2) -> void: player.touch_move_vec = v)
	touch_controls.interact_pressed.connect(_trigger_interact)
	touch_controls.map_pressed.connect(func() -> void:
		if not dialogue_box.is_active():
			world_map.open()
	)
	touch_controls.save_pressed.connect(_quick_save)
	dialogue_box.choice_selected.connect(_on_dialogue_choice)


func _trigger_interact() -> void:
	if dialogue_box.is_active():
		dialogue_box.advance()
		return
	var target: Node = player.get_nearest_interactable()
	if target != null and target.has_method("interact"):
		target.interact()


func _quick_save() -> void:
	GameState.last_overworld_scene = "res://scenes/overworld/kontrakan.tscn"
	GameState.last_overworld_pos = player.global_position
	var err: Error = SaveManager.save_slot(1)
	touch_controls.show_toast("Game Tersimpan (Slot 1)!" if err == OK else "Gagal menyimpan!")


func _apply_time_tint(_day: int, phase: int) -> void:
	canvas_modulate.color = PHASE_TINTS[clampi(phase, 0, PHASE_TINTS.size() - 1)]


func _build_map() -> void:
	for y in range(MAP_H):
		for x in range(MAP_W):
			var tile_idx: int = 0
			var is_wall: bool = false
			if y >= 13:
				tile_idx = 10 if (x == 11 or x == 12) else 2  # Cobblestone walkway + grass yard
			elif x == 0 or x == MAP_W - 1 or y == 0 or (y == 12 and x != 11 and x != 12):
				tile_idx = 9 if (y == 0 and x in [5, 10, 15, 23]) else 3  # Windows on north wall!
				is_wall = true
			elif x >= 19:
				if x == 19 and y != 6 and y != 7:
					tile_idx = 3
					is_wall = true
				else:
					tile_idx = 1
			else:
				tile_idx = 0
			_place_tile(x, y, tile_idx)
			if is_wall:
				_add_wall_collider(x, y)

	# Cozy woven rug in Ruang Tengah
	for ry in range(5, 9):
		for rx in range(8, 14):
			_place_tile(rx, ry, 8)
	_place_tile(11, 12, 7)
	_place_tile(12, 12, 7)
	_place_tile(3, 3, 4)
	_place_tile(24, 3, 4)
	_place_tile(10, 6, 6)  # Table w/ laptop & mug
	_place_tile(11, 6, 6)
	_place_tile(2, 11, 11) # Potted plants
	_place_tile(17, 11, 11)
	_place_tile(17, 2, 11)

	# Garage bike prop dynamically reflects Jeremy -> Stolen -> Handoko!
	_garage_bike_sprite = Sprite2D.new()
	_garage_bike_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_garage_bike_sprite.centered = false
	_garage_bike_sprite.position = Vector2(24 * TILE_SIZE, 9 * TILE_SIZE)
	floor_layer.add_child(_garage_bike_sprite)
	_refresh_garage_bike()


func _refresh_garage_bike() -> void:
	if _garage_bike_sprite == null:
		return
	if GameState.has_flag("has_handoko"):
		_garage_bike_sprite.texture = load("res://assets/sprites/prop_handoko.png")
		_garage_bike_sprite.region_enabled = false
		_garage_bike_sprite.visible = true
	elif GameState.has_flag("jeremy_stolen"):
		_garage_bike_sprite.visible = false
	else:
		_garage_bike_sprite.texture = _tiles_tex
		_garage_bike_sprite.region_enabled = true
		_garage_bike_sprite.region_rect = Rect2(5 * TILE_SIZE, 0, TILE_SIZE, TILE_SIZE)
		_garage_bike_sprite.visible = true


func _place_tile(gx: int, gy: int, tile_idx: int) -> void:
	var spr: Sprite2D = Sprite2D.new()
	spr.texture = _tiles_tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.region_enabled = true
	spr.region_rect = Rect2(tile_idx * TILE_SIZE, 0, TILE_SIZE, TILE_SIZE)
	spr.centered = false
	spr.position = Vector2(gx * TILE_SIZE, gy * TILE_SIZE)
	floor_layer.add_child(spr)


func _add_wall_collider(gx: int, gy: int) -> void:
	var col: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(TILE_SIZE, TILE_SIZE)
	col.shape = rect
	col.position = Vector2(gx * TILE_SIZE + 8, gy * TILE_SIZE + 8)
	wall_body.add_child(col)


func _spawn_npcs_and_objects() -> void:
	_add_npc(
		"Aan", "aan", "res://assets/sprites/mc_aan_idle.png",
		Vector2(8 * TILE_SIZE, 7 * TILE_SIZE),
		PackedStringArray([
			"Jid, kalau tukang sayur bunyiin bel lagi, langsung kita sikat! Prinsipku jelas: tidur pagi itu sakral!",
			"Kalau butuh bekal HP/SP, mampir dulu ke Soto Simbok lewat MAP ya."
		])
	)
	_add_npc(
		"Agung", "agung", "res://assets/sprites/mc_agung_idle.png",
		Vector2(11 * TILE_SIZE, 7 * TILE_SIZE),
		PackedStringArray([
			"Wkwkwk tenang Jid, anak Himpunan Informatika selalu punya solusi... kecuali kalau HP-ku bunyi.",
			"(Agung tiba-tiba diem melotot ke HP-nya...)"
		])
	)
	_add_npc(
		"Khoirul", "khoirul", "res://assets/sprites/mc_khoirul_idle.png",
		Vector2(6 * TILE_SIZE, 10 * TILE_SIZE),
		PackedStringArray([
			"Habis ini aku mau jogging. Puasa aja tetep lari, apalagi ngejar maling!",
			"Awas nanti malem jangan teriak 'AKU KRUNGUUUU' lagi pas aku teleponan!"
		])
	)
	_add_npc(
		"Bu Emma", "bu_emma", "res://assets/sprites/npc_bu_emma_idle.png",
		Vector2(11.5 * TILE_SIZE, 14 * TILE_SIZE),
		PackedStringArray([
			"Eh Mas Majid, kontrakan aman to? Kalau ada masalah langsung bilang Ibu ya.",
			"Ibu juga heran sama Pak Joko, kok rasanya ada yang disembunyikan di gang gelap sebelah..."
		])
	)
	_add_npc(
		"Pak Joko (RT)", "pak_joko", "res://assets/sprites/npc_pak_joko_idle.png",
		Vector2(17 * TILE_SIZE, 14.2 * TILE_SIZE),
		PackedStringArray([]),
		"pak_joko"
	)
	_add_battle_npc(
		"Tukang Sayur!", "res://assets/sprites/enemy_tukang_sayur.png",
		Vector2(7.5 * TILE_SIZE, 14.2 * TILE_SIZE)
	)

	_add_object("Kasur Garasi", Vector2(24.5 * TILE_SIZE, 3.5 * TILE_SIZE), "bed")
	_add_object("Kasur Kontrakan", Vector2(3.5 * TILE_SIZE, 3.5 * TILE_SIZE), "bed")
	_add_object("Parkiran Sepeda", Vector2(24.5 * TILE_SIZE, 9.5 * TILE_SIZE), "garage_bike")


func _add_npc(npc_name: String, pid: String, sprite_path: String, pos: Vector2, lines: PackedStringArray, act_type: String = "dialogue") -> void:
	var area: Area2D = Area2D.new()
	area.set_script(preload("res://scripts/overworld/interactable.gd"))
	area.position = pos
	area.display_name = npc_name
	area.portrait_id = pid
	area.dialogue_lines = lines
	area.action_type = act_type
	var spr: Sprite2D = Sprite2D.new()
	spr.texture = load(sprite_path)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.offset = Vector2(0, -4)
	area.add_child(spr)
	var col: CollisionShape2D = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 12.0
	col.shape = shape
	area.add_child(col)
	area.interacted.connect(_on_interactable_triggered)
	add_child(area)
	_interactables.append(area)


func _add_battle_npc(npc_name: String, sprite_path: String, pos: Vector2) -> void:
	var area: Area2D = Area2D.new()
	area.set_script(preload("res://scripts/overworld/interactable.gd"))
	area.position = pos
	area.display_name = npc_name
	area.action_type = "battle_tukang_sayur"
	var spr: Sprite2D = Sprite2D.new()
	spr.texture = load(sprite_path)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.scale = Vector2(0.75, 0.75)
	spr.offset = Vector2(0, -4)
	area.add_child(spr)
	var col: CollisionShape2D = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 14.0
	col.shape = shape
	area.add_child(col)
	area.interacted.connect(_on_interactable_triggered)
	add_child(area)
	_interactables.append(area)


func _add_object(obj_name: String, pos: Vector2, act_type: String) -> void:
	var area: Area2D = Area2D.new()
	area.set_script(preload("res://scripts/overworld/interactable.gd"))
	area.position = pos
	area.display_name = obj_name
	area.action_type = act_type
	var col: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(20, 20)
	col.shape = shape
	area.add_child(col)
	area.interacted.connect(_on_interactable_triggered)
	add_child(area)
	_interactables.append(area)


func _on_interactable_triggered(item: Area2D) -> void:
	match String(item.action_type):
		"battle_tukang_sayur":
			AudioManager.play_sfx("bell_sayur")
			var lines: Array[Dictionary] = [{
				"speaker": "Aan",
				"portrait": "aan",
				"text": "TING-TONG TING-TONG! Tuh kan Tukang Sayur bunyiin bel pagi lagi! Sikat pakai Murka Bel Pagi, Jid!",
			}]
			var choices: Array[Dictionary] = [
				{"id": "start_tukang_sayur", "label": "Tantang Tukang Sayur! (Battle)"},
				{"id": "cancel", "label": "Tahan emosi dulu"},
			]
			dialogue_box.start_dialogue(lines, choices)

		"pak_joko":
			if GameState.ch1_stage == 2:
				GameState.ch1_stage = 3
				touch_controls._refresh_hud()
				SaveManager.save_slot(1)
				dialogue_box.start_dialogue([
					{"speaker": "Majid", "portrait": "majid", "text": "Pak Joko! Sepeda gunung Jeremy saya hilang dicuri semalam dari garasi!"},
					{"speaker": "Pak Joko (RT)", "portrait": "pak_joko", "text": "Lho... ya salah sendiri to Mas nggak digembok dobel. Saya kan cuma RT, mana sempat ngurusin sepeda hilang."},
					{"speaker": "Aan", "portrait": "aan", "text": "Lha kok dingin banget jawabnya?! Jid, ada jejak ban lari ke Gang Gelap! Buka MAP dan kejar sekarang!"},
				])
			elif GameState.ch1_stage >= 4:
				dialogue_box.start_dialogue([
					{"speaker": "Pak Joko (RT)", "portrait": "pak_joko", "text": "Oh, sudah beli sepeda keranjang baru ya Mas? Bagus... ngomong-ngomong, lampu kontrakan nanti saya 'cek' lagi pas Lebaran."},
					{"speaker": "Majid", "portrait": "majid", "text": "(Firasatku makin nggak enak soal Pak Joko... Bersambung ke Chapter 2!)"},
				])
			else:
				dialogue_box.start_dialogue([
					{"speaker": "Pak Joko (RT)", "portrait": "pak_joko", "text": "Pagi Mas Majid. Jangan lupa patuhi peraturan RT ya... saya selalu mengawasi lingkungan sini."},
				])

		"bed":
			var lines: Array[Dictionary] = [{
				"speaker": "Majid",
				"portrait": "majid",
				"text": "Kasur garasi empuk. Mau tidur untuk maju ke fase waktu berikutnya dan simpan game?",
			}]
			var choices: Array[Dictionary] = [
				{"id": "rest_advance", "label": "Tidur (Maju Waktu + Save)"},
				{"id": "cancel", "label": "Nanti dulu"},
			]
			dialogue_box.start_dialogue(lines, choices)

		"garage_bike":
			if GameState.has_flag("has_handoko"):
				dialogue_box.start_dialogue([
					{"speaker": "Majid", "portrait": "majid", "text": "Ini HANDOKO! Sepeda keranjang Jepang legendaris pengganti Jeremy. Efek item & seranganku naik drastis!"},
				])
			elif GameState.has_flag("jeremy_stolen"):
				dialogue_box.start_dialogue([
					{"speaker": "Majid", "portrait": "majid", "text": "Kosong... Jeremy benar-benar dicuri semalam! Kita harus lapor Pak Joko dan cari jejaknya!"},
				])
			else:
				dialogue_box.start_dialogue([
					{"speaker": "Majid", "portrait": "majid", "text": "Ini Jeremy, sepeda gunung andalanku di garasi. Besok pagi mau kupakai ke Soto Simbok."},
				])

		_:
			var lines: Array[Dictionary] = []
			for t: String in item.dialogue_lines:
				lines.append({
					"speaker": String(item.display_name),
					"portrait": String(item.portrait_id),
					"text": t,
				})
			dialogue_box.start_dialogue(lines)


func _on_dialogue_choice(choice_id: String) -> void:
	if choice_id == "rest_advance":
		TimeManager.advance_phase()
		if GameState.ch1_stage == 1:
			# Trigger Tragedi Jeremy Hilang!
			TimeManager.current_phase = TimeManager.Phase.SUBUH_PAGI
			GameState.ch1_stage = 2
			GameState.set_flag("jeremy_stolen", true)
			_refresh_garage_bike()
			_quick_save()
			touch_controls._refresh_hud()
			AudioManager.play_sfx("hit")
			dialogue_box.start_dialogue([
				{"speaker": "Majid", "portrait": "majid", "text": "Pagi-pagi enak nih sarapan ke Soto Simbok... LHO?! SEPEDAKU JEREMY MANA?!"},
				{"speaker": "Khoirul", "portrait": "khoirul", "text": "HAH?! Hilang dari garasi?! Padahal semalem masih ada pas kamu pulang!"},
				{"speaker": "Aan", "portrait": "aan", "text": "Cepat lapor Pak Joko di halaman depan, dia kan RT sini!"},
			])
		else:
			_quick_save()
			touch_controls.show_toast("Sekarang: %s (Hari %d)" % [TimeManager.get_phase_label(), TimeManager.day])
	elif choice_id == "start_tukang_sayur":
		GameState.last_overworld_scene = "res://scenes/overworld/kontrakan.tscn"
		GameState.last_overworld_pos = player.global_position
		GameState.pending_encounter_id = "tukang_sayur"
		GameState.battle_return_scene = "res://scenes/overworld/kontrakan.tscn"
		SceneRouter.goto_scene("res://scenes/battle/battle_scene.tscn")
