extends Node2D

## Dungeon Ch.1: Gang Gelap Pemburu Jeremy — leads to Boss Phantom Bike Thief!

const TILE_SIZE: int = 16
const MAP_W: int = 28
const MAP_H: int = 10

@onready var floor_layer: Node2D = $FloorLayer
@onready var wall_body: StaticBody2D = $Walls
@onready var player: CharacterBody2D = $Player
@onready var touch_controls: CanvasLayer = $TouchControls
@onready var dialogue_box: CanvasLayer = $DialogueBox
@onready var world_map: CanvasLayer = $WorldMap

var _tiles_tex: Texture2D = preload("res://assets/tilesets/kontrakan_tiles.png")


func _ready() -> void:
	AudioManager.play_bgm("kontrakan")
	_build_alley()
	_spawn_encounters()
	_connect_ui()
	GameState.last_overworld_scene = "res://scenes/dungeons/ch1_alley.tscn"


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
		touch_controls.show_toast("Game Tersimpan di Gang Gelap!")
	)
	dialogue_box.choice_selected.connect(_on_choice)


func _trigger_interact() -> void:
	if dialogue_box.is_active():
		dialogue_box.advance()
		return
	var t: Node = player.get_nearest_interactable()
	if t != null and t.has_method("interact"):
		t.interact()


func _build_alley() -> void:
	for y in range(MAP_H):
		for x in range(MAP_W):
			var is_wall: bool = (x == 0 or x == MAP_W - 1 or y == 0 or y == MAP_H - 1)
			var idx: int = 3 if is_wall else 1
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


func _spawn_encounters() -> void:
	_add_enemy("Patroli Gang", "res://assets/sprites/enemy_kucing_garong.png", Vector2(12 * TILE_SIZE, 5 * TILE_SIZE), "alley_patrol")
	if GameState.ch1_stage < 4:
		_add_enemy("BOSS: Bike Thief!", "res://assets/sprites/enemy_bike_thief.png", Vector2(23 * TILE_SIZE, 5 * TILE_SIZE), "bike_thief")


func _add_enemy(label: String, sprite_path: String, pos: Vector2, enc_id: String) -> void:
	var area: Area2D = Area2D.new()
	area.set_script(preload("res://scripts/overworld/interactable.gd"))
	area.position = pos
	area.display_name = label
	area.action_type = enc_id
	var spr: Sprite2D = Sprite2D.new()
	spr.texture = load(sprite_path)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	area.add_child(spr)
	var col: CollisionShape2D = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 16.0
	col.shape = shape
	area.add_child(col)
	area.interacted.connect(_on_enemy_interact)
	add_child(area)


func _on_enemy_interact(item: Area2D) -> void:
	var enc: String = String(item.action_type)
	if enc == "bike_thief":
		var lines: Array[Dictionary] = [
			{"speaker": "Majid", "portrait": "majid", "text": "WOI! Itu sepeda gunung JEREMY milikku! Berhenti kau!!"},
			{"speaker": "Khoirul", "portrait": "khoirul", "text": "Tenang Jid, aku kejar pakai kecepatan lari bulan puasa!"},
			{"speaker": "Agung", "portrait": "agung", "text": "Sikat bareng! Awas kabur ke arah rumah Pak Joko!"},
		]
		dialogue_box.start_dialogue(lines, [{"id": "fight_bike_thief", "label": "Hadapi BOSS: Phantom Bike Thief!"}])
	else:
		dialogue_box.start_dialogue(
			[{"speaker": "Aan", "portrait": "aan", "text": "Kucing garong sama bayangan lampu aneh menghadang gang!"}],
			[{"id": "fight_alley_patrol", "label": "Lawan Patroli Gang!"}, {"id": "cancel", "label": "Mundur dulu"}]
		)


func _on_choice(cid: String) -> void:
	if cid == "fight_bike_thief":
		GameState.pending_encounter_id = "bike_thief"
		GameState.battle_return_scene = "res://scenes/overworld/kontrakan_25d.tscn"
		SceneRouter.goto_scene("res://scenes/battle/battle_scene_25d.tscn")
	elif cid == "fight_alley_patrol":
		GameState.pending_encounter_id = "alley_patrol"
		GameState.battle_return_scene = "res://scenes/dungeons/ch1_alley.tscn"
		SceneRouter.goto_scene("res://scenes/battle/battle_scene_25d.tscn")
