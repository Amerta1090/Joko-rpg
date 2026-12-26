extends CanvasLayer

## Touch-friendly JRPG dialogue box with 64x64 pixel-art portraits and choices.

signal dialogue_finished
signal choice_selected(choice_id: String)

@onready var root_panel: PanelContainer = %DialoguePanel
@onready var portrait_rect: TextureRect = %PortraitRect
@onready var speaker_label: Label = %SpeakerLabel
@onready var text_label: Label = %TextLabel
@onready var choices_box: VBoxContainer = %ChoicesBox
@onready var next_hint: Label = %NextHint

var _lines: Array[Dictionary] = []
var _index: int = 0
var _active: bool = false
var _choices: Array[Dictionary] = []


func _ready() -> void:
	visible = false


func is_active() -> bool:
	return _active


func start_dialogue(lines: Array[Dictionary], choices: Array[Dictionary] = []) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_choices = choices
	_index = 0
	_active = true
	visible = true
	_clear_choices()
	_show_current_line()


func advance() -> void:
	if not _active or not _choices.is_empty() and _index >= _lines.size() - 1 and choices_box.get_child_count() > 0:
		return
	_index += 1
	if _index < _lines.size():
		_show_current_line()
	elif not _choices.is_empty():
		_render_choices()
	else:
		close()


func close() -> void:
	_active = false
	visible = false
	_clear_choices()
	dialogue_finished.emit()


func _show_current_line() -> void:
	AudioManager.play_sfx("blip", 0.12)
	var entry: Dictionary = _lines[_index]
	speaker_label.text = String(entry.get("speaker", ""))
	text_label.text = String(entry.get("text", ""))
	var pid: String = String(entry.get("portrait", ""))
	var tex_path: String = "res://assets/portraits/portrait_%s.png" % pid
	if pid != "" and ResourceLoader.exists(tex_path):
		portrait_rect.texture = load(tex_path)
		portrait_rect.visible = true
	else:
		portrait_rect.visible = false
	next_hint.visible = true
	if _index == _lines.size() - 1 and not _choices.is_empty():
		_render_choices()


func _render_choices() -> void:
	_clear_choices()
	next_hint.visible = false
	for ch: Dictionary in _choices:
		var btn: Button = Button.new()
		btn.text = String(ch.get("label", "Pilih"))
		btn.custom_minimum_size = Vector2(180, 24)
		var cid: String = String(ch.get("id", ""))
		btn.pressed.connect(func() -> void:
			close()
			choice_selected.emit(cid)
		)
		choices_box.add_child(btn)


func _clear_choices() -> void:
	for child: Node in choices_box.get_children():
		child.queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	if event.is_action_pressed("ui_accept"):
		advance()
		get_viewport().set_input_as_handled()


func _on_dialogue_panel_gui_input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance()
	elif event is InputEventScreenTouch and event.pressed:
		advance()
