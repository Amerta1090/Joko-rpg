extends CanvasLayer

## Sleek Android RPG HUD: Floating 360° Virtual Analog Stick + Tap-to-Walk/Interact pass-through + A/MAP/SAVE.

signal move_changed(direction: Vector2)
signal world_tapped(screen_pos: Vector2)
signal interact_pressed
signal map_pressed
signal save_pressed

const ANALOG_RADIUS: float = 28.0
const DRAG_THRESHOLD: float = 8.0

@onready var hud_label: Label = %HudLabel
@onready var interact_btn: Button = %InteractBtn
@onready var toast_label: Label = %ToastLabel
@onready var touch_pad: Control = %TouchPad
@onready var analog_base: Panel = %AnalogBase
@onready var analog_knob: Panel = %AnalogKnob

var _dragging: bool = false
var _analog_active: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _touch_index: int = -1


func _ready() -> void:
	analog_base.visible = false
	toast_label.visible = false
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
	touch_pad.gui_input.connect(_on_touch_pad_input)
	TimeManager.time_changed.connect(_on_time_changed)
	_refresh_hud()


func _on_touch_pad_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var ev: InputEventScreenTouch = event
		if ev.pressed and _touch_index == -1:
			_begin_pointer(ev.index, ev.position)
		elif not ev.pressed and ev.index == _touch_index:
			_end_pointer(ev.position)
	elif event is InputEventScreenDrag:
		var ev: InputEventScreenDrag = event
		if ev.index == _touch_index:
			_drag_pointer(ev.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _touch_index == -1:
			_begin_pointer(0, event.position)
		elif not event.pressed and _touch_index == 0:
			_end_pointer(event.position)
	elif event is InputEventMouseMotion and _touch_index == 0 and _dragging:
		_drag_pointer(event.position)


func _begin_pointer(idx: int, pos: Vector2) -> void:
	_touch_index = idx
	_dragging = true
	_analog_active = false
	_press_pos = pos


func _drag_pointer(pos: Vector2) -> void:
	if not _dragging:
		return
	var delta: Vector2 = pos - _press_pos
	if not _analog_active and delta.length() >= DRAG_THRESHOLD:
		_analog_active = true
		analog_base.visible = true
		analog_base.position = _press_pos - analog_base.size * 0.5
	if _analog_active:
		var clamped: Vector2 = delta.limit_length(ANALOG_RADIUS)
		analog_knob.position = (analog_base.size - analog_knob.size) * 0.5 + clamped
		move_changed.emit(clamped / ANALOG_RADIUS)


func _end_pointer(pos: Vector2) -> void:
	var was_tap: bool = _dragging and not _analog_active
	_dragging = false
	_analog_active = false
	_touch_index = -1
	analog_base.visible = false
	move_changed.emit(Vector2.ZERO)
	if was_tap:
		world_tapped.emit(pos)


func set_interact_prompt(label_text: String) -> void:
	interact_btn.text = "A: " + label_text if label_text != "" else "A"
	interact_btn.visible = label_text != ""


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
