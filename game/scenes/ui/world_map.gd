extends CanvasLayer

## Fast-travel World Map overlay with real scene transitions.

signal location_selected(location_id: String)
signal closed

@onready var list_box: VBoxContainer = %LocationsBox


func _ready() -> void:
	visible = false
	%CloseBtn.pressed.connect(close)


func open() -> void:
	_build_list()
	visible = true


func close() -> void:
	visible = false
	closed.emit()


func _build_list() -> void:
	for c: Node in list_box.get_children():
		c.queue_free()

	var locs: Array = [
		{"id": "kontrakan", "scene": "res://scenes/overworld/kontrakan_25d.tscn", "name": "Joko Kanthil Residence (2.5D HD-2D)", "unlocked": true, "note": "Base Camp & Garasi Majid"},
		{"id": "soto_simbok", "scene": "res://scenes/overworld/soto_simbok.tscn", "name": "Simbok's Broth Tavern (Soto Simbok)", "unlocked": true, "note": "Toko Makanan Buff HP/SP"},
		{"id": "ch1_alley", "scene": "res://scenes/dungeons/ch1_alley.tscn", "name": "Gang Gelap Pemburu Jeremy [DUNGEON CH.1]", "unlocked": GameState.ch1_stage >= 3, "note": "Buka setelah lapor Pak Joko" if GameState.ch1_stage < 3 else "Kejar Phantom Bike Thief!"},
		{"id": "amikom", "scene": "", "name": "Citadel of Amikom (Kampus)", "unlocked": false, "note": "Chapter 2 (Sprint 4)"},
		{"id": "maguwo", "scene": "", "name": "Colosseum of Maguwo (Stadion)", "unlocked": false, "note": "Chapter 4 (Sprint 5)"},
	]

	for loc: Dictionary in locs:
		var btn: Button = Button.new()
		var unlocked: bool = bool(loc["unlocked"])
		btn.text = "%s — %s" % [String(loc["name"]), String(loc["note"])]
		btn.disabled = not unlocked
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(360, 24)
		var scene_path: String = String(loc["scene"])
		var loc_id: String = String(loc["id"])
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui")
			close()
			location_selected.emit(loc_id)
			if scene_path != "" and ResourceLoader.exists(scene_path):
				GameState.last_overworld_pos = Vector2.ZERO
				SceneRouter.goto_scene(scene_path)
		)
		list_box.add_child(btn)
