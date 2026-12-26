extends Node2D

## Joko Kanthil Residence (Kontrakan) — Sprint 1 Hub Overworld.
## Builds a crisp 16x16 pixel-art layout (Ruang Tengah, Kamar Garasi Majid, Teras)
## with NPCs, interactive objects, 4-phase TimeManager tinting, and Android touch UI.

const TILE_SIZE: int = 16
const MAP_W: int = 24
const MAP_H: int = 16

const PHASE_TINTS: Array = [
	Color(0.95, 0.90, 0.85, 1.0),  # SUBUH_PAGI: warm dawn
	Color(1.00, 1.00, 1.00, 1.0),  # SIANG: crisp daylight
	Color(0.98, 0.78, 0.62, 1.0),  # SORE_MAGRIB: golden sunset
	Color(0.48, 0.54, 0.78, 1.0),  # MALAM: cool eerie night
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


func _ready() -> void:
	_build_map()
	_spawn_npcs_and_objects()
	_connect_ui()
	_apply_time_tint(TimeManager.day, TimeManager.current_phase)
	TimeManager.time_changed.connect(_apply_time_tint)

	# Restore saved position if returning from a save slot.
	if GameState.last_overworld_scene == "res://scenes/overworld/kontrakan.tscn" and GameState.last_overworld_pos != Vector2.ZERO:
		player.global_position = GameState.last_overworld_pos


func _process(_delta: float) -> void:
	if dialogue_box.is_active() or world_map.visible:
		player.movement_locked = true
		return
	player.movement_locked = false
	var target: Node = player.get_nearest_interactable()
	if target != null:
		touch_controls.set_interact_prompt(String(target.display_name))
	else:
		touch_controls.set_interact_prompt("")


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
	world_map.location_selected.connect(func(_loc_id: String) -> void:
		touch_controls.show_toast("Sudah di Kontrakan Joko Kanthil!")
	)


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
	# Tile indices in kontrakan_tiles.png:
	# 0: Wood, 1: Garage concrete, 2: Grass, 3: Wall, 4: Bed, 5: Bike Jeremy, 6: Table, 7: Door mat
	for y in range(MAP_H):
		for x in range(MAP_W):
			var tile_idx: int = 0
			var is_wall: bool = false

			if y >= 13:
				tile_idx = 2  # Outdoor grass yard (Teras)
			elif x == 0 or x == MAP_W - 1 or y == 0 or (y == 12 and x != 11 and x != 12):
				tile_idx = 3
				is_wall = true
			elif x >= 16:
				# Kamar Garasi Majid (right wing)
				if x == 16 and y != 6 and y != 7:
					tile_idx = 3
					is_wall = true
				else:
					tile_idx = 1
			else:
				tile_idx = 0  # Ruang Tengah & Kamar Aan

			_place_tile(x, y, tile_idx)
			if is_wall:
				_add_wall_collider(x, y)

	# Decorative & functional floor props
	_place_tile(11, 12, 7)  # Door mat
	_place_tile(12, 12, 7)
	_place_tile(3, 3, 4)    # Kasur Kontrakan
	_place_tile(19, 3, 4)   # Kasur Garasi Majid
	_place_tile(20, 9, 5)   # Sepeda Jeremy di Garasi!
	_place_tile(9, 6, 6)    # Meja Tongkrongan
	_place_tile(10, 6, 6)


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
	col.position = Vector2(gx * TILE_SIZE + TILE_SIZE * 0.5, gy * TILE_SIZE + TILE_SIZE * 0.5)
	wall_body.add_child(col)


func _spawn_npcs_and_objects() -> void:
	_add_npc(
		"Aan", "aan", "res://assets/sprites/mc_aan_idle.png",
		Vector2(8 * TILE_SIZE, 7 * TILE_SIZE),
		PackedStringArray([
			"Jid, awas ya kalau tukang sayur besok pagi bunyiin bel lagi. Prinsipku jelas: kalau lagi tidur ya jangan diganggu!",
			"Nanti Subuh sama Magrib ke Masjid Muhajirin bareng lagi ya."
		])
	)
	_add_npc(
		"Agung", "agung", "res://assets/sprites/mc_agung_idle.png",
		Vector2(11 * TILE_SIZE, 7 * TILE_SIZE),
		PackedStringArray([
			"Wkwkwk santai An, anak Himpunan Informatika udah siapin strategi buat tukang sayur!",
			"...Eh bentar, HP-ku bunyi. (Agung tiba-tiba diem serius...)"
		])
	)
	_add_npc(
		"Khoirul", "khoirul", "res://assets/sprites/mc_khoirul_idle.png",
		Vector2(6 * TILE_SIZE, 10 * TILE_SIZE),
		PackedStringArray([
			"Habis ini aku mau jogging ke Maguwoharjo. Puasa aja tetep lari, apalagi hari biasa!",
			"Eh nanti malem jangan pada teriak 'AKU KRUNGUUUU' lagi pas aku teleponan ya!"
		])
	)
	_add_npc(
		"Bu Emma", "bu_emma", "res://assets/sprites/npc_bu_emma_idle.png",
		Vector2(11.5 * TILE_SIZE, 14 * TILE_SIZE),
		PackedStringArray([
			"Eh Mas Majid, kontrakan aman to? Kalau ada apa-apa soal rumah langsung bilang Ibu ya.",
			"Ngomong-ngomong, Pak Joko tetangga sebelah akhir-akhir ini kok sering mondar-mandir malem-malem..."
		])
	)
	_add_npc(
		"Pak Joko (RT)", "pak_joko", "res://assets/sprites/enemy_lampu_rt.png",
		Vector2(16 * TILE_SIZE, 14.2 * TILE_SIZE),
		PackedStringArray([
			"Lho Mas Majid... lampu kontrakan kemarin sudah saya ganti sekalian ya pas kalian pulang Lebaran.",
			"Soal sepeda hilang? Wah, itu urusan masing-masing to, saya kan cuma RT..."
		])
	)
	_add_battle_npc(
		"Tukang Sayur!", "res://assets/sprites/enemy_tukang_sayur.png",
		Vector2(7.5 * TILE_SIZE, 14.2 * TILE_SIZE)
	)

	# Interactive objects
	_add_object("Kasur Garasi", Vector2(19.5 * TILE_SIZE, 3.5 * TILE_SIZE), "bed")
	_add_object("Kasur Kontrakan", Vector2(3.5 * TILE_SIZE, 3.5 * TILE_SIZE), "bed")
	_add_object("Sepeda Jeremy", Vector2(20.5 * TILE_SIZE, 9.5 * TILE_SIZE), "jeremy")


func _add_npc(npc_name: String, pid: String, sprite_path: String, pos: Vector2, lines: PackedStringArray) -> void:
	var area: Area2D = Area2D.new()
	area.set_script(preload("res://scripts/overworld/interactable.gd"))
	area.position = pos
	area.display_name = npc_name
	area.portrait_id = pid
	area.dialogue_lines = lines
	area.action_type = "dialogue"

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


func _on_interactable_triggered(item: Area2D) -> void:
	match String(item.action_type):
		"battle_tukang_sayur":
			var lines: Array[Dictionary] = [{
				"speaker": "Aan",
				"portrait": "aan",
				"text": "TING-TONG TING-TONG! Tuh kan Tukang Sayur bunyiin bel lagi! Sikat bareng-bareng, Jid!",
			}]
			var choices: Array[Dictionary] = [
				{"id": "start_battle", "label": "Tantang Tukang Sayur! (Battle)"},
				{"id": "cancel", "label": "Tahan emosi dulu"},
			]
			dialogue_box.start_dialogue(lines, choices)
		"bed":
			var lines: Array[Dictionary] = [{
				"speaker": "Majid",
				"portrait": "majid",
				"text": "Kasur empuk. Mau istirahat untuk maju ke fase waktu berikutnya dan simpan game?",
			}]
			var choices: Array[Dictionary] = [
				{"id": "rest_advance", "label": "Tidur (Maju Waktu + Save)"},
				{"id": "cancel", "label": "Nanti dulu"},
			]
			dialogue_box.start_dialogue(lines, choices)
		"jeremy":
			var lines: Array[Dictionary] = [{
				"speaker": "Majid",
				"portrait": "majid",
				"text": "Ini Jeremy, sepeda gunung andalanku di garasi. Semoga aman terus sampai besok pagi ke Soto Simbok...",
			}]
			dialogue_box.start_dialogue(lines)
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
		_quick_save()
		touch_controls.show_toast("Sekarang: %s (Hari %d)" % [TimeManager.get_phase_label(), TimeManager.day])
	elif choice_id == "start_battle":
		GameState.last_overworld_scene = "res://scenes/overworld/kontrakan.tscn"
		GameState.last_overworld_pos = player.global_position
		SceneRouter.goto_scene("res://scenes/battle/battle_scene.tscn")
