extends CanvasLayer

## Android touch-first HUD: Virtual D-Pad, A (Interact), World Map, Save, & Time HUD.

signal move_changed(direction: Vector2)
signal interact_pressed
signal map_pressed
signal save_pressed

@onready var hud_label: Label = %HudLabel
@onready var interact_btn: Button = %InteractBtn
@onready var toast_label: Label = %ToastLabel

var _held: Dictionary = {
	"up": false,
	"down": false,
	"left": false,
	"right": false,
}


func _ready() -> void:
	_bind_dpad(%BtnUp, "up")
	_bind_dpad(%BtnDown, "down")
	_bind_dpad(%BtnLeft, "left")
	_bind_dpad(%BtnRight, "right")
	interact_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui")
		interact_pressed.emit()
	)
	%MapBtn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui")
		map_pressed.emit()
	)
	%SaveBtn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui")
		save_pressed.emit()
	)
	TimeManager.time_changed.connect(_on_time_changed)
	toast_label.visible = false
	_refresh_hud()


func _bind_dpad(btn: Button, key: String) -> void:
	btn.button_down.connect(func() -> void:
		_held[key] = true
		_emit_move()
	)
	btn.button_up.connect(func() -> void:
		_held[key] = false
		_emit_move()
	)
	btn.mouse_exited.connect(func() -> void:
		if _held[key]:
			_held[key] = false
			_emit_move()
	)


func _emit_move() -> void:
	var v: Vector2 = Vector2(
		(1.0 if _held["right"] else 0.0) - (1.0 if _held["left"] else 0.0),
		(1.0 if _held["down"] else 0.0) - (1.0 if _held["up"] else 0.0)
	)
	move_changed.emit(v)


func set_interact_prompt(label_text: String) -> void:
	interact_btn.text = "A: " + label_text if label_text != "" else "A"


func show_toast(msg: String) -> void:
	toast_label.text = msg
	toast_label.visible = true
	await get_tree().create_timer(1.8).timeout
	if is_instance_valid(toast_label) and toast_label.text == msg:
		toast_label.visible = false


func _on_time_changed(_day: int, _phase: int) -> void:
	_refresh_hud()


func _refresh_hud() -> void:
	var jumat_tag: String = " [JUMAT!]" if TimeManager.is_jumat() else ""
	hud_label.text = "Hari %d - %s%s | RpG %d\n%s" % [
		TimeManager.day,
		TimeManager.get_phase_label(),
		jumat_tag,
		GameState.rupiah_gold,
		GameState.get_objective_text(),
	]
