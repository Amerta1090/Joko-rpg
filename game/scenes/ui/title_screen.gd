extends Control

## Retro Title Screen for The Legends of Joko Kanthil.

@onready var continue_btn: Button = %ContinueBtn
@onready var portraits_box: HBoxContainer = %PortraitsBox


func _ready() -> void:
	AudioManager.play_bgm("kontrakan")
	for id: String in GameState.party_ids:
		var path: String = "res://assets/portraits/portrait_%s.png" % id
		if ResourceLoader.exists(path):
			var tr: TextureRect = TextureRect.new()
			tr.texture = load(path)
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tr.custom_minimum_size = Vector2(48, 48)
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			portraits_box.add_child(tr)

	continue_btn.disabled = not FileAccess.file_exists("user://saves/slot_1.json")
	%NewGameBtn.pressed.connect(_on_new_game)
	continue_btn.pressed.connect(_on_continue)


func _on_new_game() -> void:
	AudioManager.play_sfx("ui")
	GameState.reset_new_game()
	TimeManager.day = 1
	TimeManager.current_phase = TimeManager.Phase.SUBUH_PAGI
	SceneRouter.goto_scene("res://scenes/overworld/kontrakan_25d.tscn")


func _on_continue() -> void:
	AudioManager.play_sfx("ui")
	if SaveManager.load_slot(1) == OK:
		var target: String = GameState.last_overworld_scene
		if target == "" or not ResourceLoader.exists(target):
			target = "res://scenes/overworld/kontrakan_25d.tscn"
		SceneRouter.goto_scene(target)
	else:
		_on_new_game()
