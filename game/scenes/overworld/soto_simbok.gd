extends Node2D

## Simbok's Broth Tavern (Soto Simbok) — Chapter 1 Food & Recovery Shop.

const TILE_SIZE: int = 16
const MAP_W: int = 20
const MAP_H: int = 12

@onready var floor_layer: Node2D = $FloorLayer
@onready var wall_body: StaticBody2D = $Walls
@onready var player: CharacterBody2D = $Player
@onready var touch_controls: CanvasLayer = $TouchControls
@onready var dialogue_box: CanvasLayer = $DialogueBox
@onready var world_map: CanvasLayer = $WorldMap

var _tiles_tex: Texture2D = preload("res://assets/tilesets/kontrakan_tiles.png")


func _ready() -> void:
	AudioManager.play_bgm("kontrakan")
	_build_map()
	_spawn_simbok()
	_connect_ui()
	GameState.last_overworld_scene = "res://scenes/overworld/soto_simbok.tscn"


func _process(_delta: float) -> void:
	if dialogue_box.is_active() or world_map.visible:
		player.movement_locked = true
		return
	player.movement_locked = false
	var t: Node = player.get_nearest_interactable()
	touch_controls.set_interact_prompt(String(t.display_name) if t != null else "")


func _connect_ui() -> void:
	touch_controls.move_changed.connect(func(v: Vector2) -> void: player.touch_move_vec = v)
	touch_controls.interact_pressed.connect(_trigger_interact)
	touch_controls.map_pressed.connect(func() -> void:
		if not dialogue_box.is_active():
			world_map.open()
	)
	touch_controls.save_pressed.connect(func() -> void:
		SaveManager.save_slot(1)
		touch_controls.show_toast("Game Tersimpan di Soto Simbok!")
	)
	dialogue_box.choice_selected.connect(_on_shop_choice)


func _trigger_interact() -> void:
	if dialogue_box.is_active():
		dialogue_box.advance()
		return
	var t: Node = player.get_nearest_interactable()
	if t != null and t.has_method("interact"):
		t.interact()


func _build_map() -> void:
	for y in range(MAP_H):
		for x in range(MAP_W):
			var is_wall: bool = (x == 0 or x == MAP_W - 1 or y == 0 or y == MAP_H - 1)
			var idx: int = 3 if is_wall else 0
			var spr: Sprite2D = Sprite2D.new()
			spr.texture = _tiles_tex
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			spr.region_enabled = true
			spr.region_rect = Rect2(idx * TILE_SIZE, 0, TILE_SIZE, TILE_SIZE)
			spr.centered = false
			spr.position = Vector2(x * TILE_SIZE, y * TILE_SIZE)
			floor_layer.add_child(spr)
			if is_wall:
				var col: CollisionShape2D = CollisionShape2D.new()
				var rect: RectangleShape2D = RectangleShape2D.new()
				rect.size = Vector2(TILE_SIZE, TILE_SIZE)
				col.shape = rect
				col.position = Vector2(x * TILE_SIZE + 8, y * TILE_SIZE + 8)
				wall_body.add_child(col)
	# Counter tables
	for tx in [7, 8, 9, 10, 11, 12]:
		var spr: Sprite2D = Sprite2D.new()
		spr.texture = _tiles_tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.region_enabled = true
		spr.region_rect = Rect2(6 * TILE_SIZE, 0, TILE_SIZE, TILE_SIZE)
		spr.centered = false
		spr.position = Vector2(tx * TILE_SIZE, 4 * TILE_SIZE)
		floor_layer.add_child(spr)


func _spawn_simbok() -> void:
	var area: Area2D = Area2D.new()
	area.set_script(preload("res://scripts/overworld/interactable.gd"))
	area.position = Vector2(10 * TILE_SIZE, 5.2 * TILE_SIZE)
	area.display_name = "Simbok (Toko)"
	var spr: Sprite2D = Sprite2D.new()
	spr.texture = load("res://assets/sprites/npc_simbok_idle.png")
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.offset = Vector2(0, -14)
	area.add_child(spr)
	var col: CollisionShape2D = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 16.0
	col.shape = shape
	area.add_child(col)
	area.interacted.connect(func(_item: Area2D) -> void: _open_shop())
	add_child(area)


func _open_shop() -> void:
	var lines: Array[Dictionary] = [{
		"speaker": "Simbok",
		"portrait": "bu_emma",
		"text": "Monggo Mas Majid! Soto anget buat bekal tarung lawan musuh kontrakan. Mau beli apa?",
	}]
	var choices: Array[Dictionary] = [
		{"id": "buy_soto_simbok", "label": "Soto Simbok (+65 HP) — 12.000 RpG"},
		{"id": "buy_es_teh", "label": "Es Teh Manis (+25 SP) — 5.000 RpG"},
		{"id": "buy_kopi_garasi", "label": "Kopi Garasi (+35HP/+15SP) — 8.000 RpG"},
		{"id": "close", "label": "Cukup, Mbok"},
	]
	dialogue_box.start_dialogue(lines, choices)


func _on_shop_choice(choice_id: String) -> void:
	if choice_id.begins_with("buy_"):
		var iid: String = choice_id.substr(4)
		if GameState.buy_item(iid):
			AudioManager.play_sfx("weak")
			touch_controls.show_toast("Beli %s! (Sisa RpG %d)" % [String(GameState.ITEM_CATALOG[iid]["name"]), GameState.rupiah_gold])
			touch_controls._refresh_hud()
		else:
			AudioManager.play_sfx("hit")
			touch_controls.show_toast("RpG tidak cukup!")
