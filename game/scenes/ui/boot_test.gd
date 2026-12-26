extends Control

## Sprint 0 boot verification scene (480x270 landscape + MC sprites + touch check).

@onready var status_label: Label = %StatusLabel
@onready var phase_btn: Button = %PhaseButton
@onready var party_sprites: HBoxContainer = %PartySprites


func _ready() -> void:
	_load_party_preview()
	_refresh_status()
	phase_btn.pressed.connect(_on_phase_pressed)


func _load_party_preview() -> void:
	for id: String in GameState.party_ids:
		var path: String = "res://assets/sprites/mc_%s_idle.png" % id
		if not ResourceLoader.exists(path):
			continue
		var vbox: VBoxContainer = VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		var tex: TextureRect = TextureRect.new()
		tex.texture = load(path)
		tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.custom_minimum_size = Vector2(32, 48)
		var lbl: Label = Label.new()
		lbl.text = id.capitalize()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(tex)
		vbox.add_child(lbl)
		party_sprites.add_child(vbox)


func _on_phase_pressed() -> void:
	TimeManager.advance_phase()
	_refresh_status()


func _refresh_status() -> void:
	var vp: Vector2i = get_viewport().get_visible_rect().size
	status_label.text = "Hari %d - %s | Viewport %dx%d | RpG %d" % [
		TimeManager.day,
		TimeManager.get_phase_label(),
		vp.x,
		vp.y,
		GameState.rupiah_gold,
	]
