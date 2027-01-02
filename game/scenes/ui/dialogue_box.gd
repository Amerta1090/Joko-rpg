extends CanvasLayer

## Expressive JRPG Dialogue Box: Typewriter text, portrait pop-in bounce, gold nameplate & choices.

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
var _full_text: String = ""
var _revealed: float = 0.0
var _typing: bool = false
var _last_char_int: int = 0
var _last_speaker: String = ""


func _ready() -> void:
	visible = false


func is_active() -> bool:
	return _active


func _process(delta: float) -> void:
	if not _active or not _typing:
		return
	_revealed += delta * 52.0
	var count: int = mini(int(_revealed), _full_text.length())
	if count > _last_char_int:
		if count % 3 == 0:
			AudioManager.play_sfx("blip", 0.14)
		_last_char_int = count
		text_label.visible_characters = count
	if count >= _full_text.length():
		_finish_typing()


func start_dialogue(lines: Array[Dictionary], choices: Array[Dictionary] = []) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_choices = choices
	_index = 0
	_active = true
	_last_speaker = ""
	visible = true
	_clear_choices()
	_show_current_line()


func advance() -> void:
	if not _active:
		return
	if _typing:
		_finish_typing()
		return
	if not _choices.is_empty() and _index >= _lines.size() - 1 and choices_box.get_child_count() > 0:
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
	_typing = false
	visible = false
	_clear_choices()
	dialogue_finished.emit()


func _finish_typing() -> void:
	_typing = false
	text_label.visible_characters = -1
	if _index == _lines.size() - 1 and not _choices.is_empty():
		_render_choices()


func _show_current_line() -> void:
	var entry: Dictionary = _lines[_index]
	var spk: String = String(entry.get("speaker", ""))
	speaker_label.text = spk.to_upper()
	_full_text = String(entry.get("text", ""))
	text_label.text = _full_text
	_revealed = 0.0
	_last_char_int = 0

	if DisplayServer.get_name() == "headless":
		_typing = false
		text_label.visible_characters = -1
	else:
		_typing = true
		text_label.visible_characters = 0

	var pid: String = String(entry.get("portrait", ""))
	var tex_path: String = "res://assets/portraits/portrait_%s.png" % pid
	if pid != "" and ResourceLoader.exists(tex_path):
		portrait_rect.texture = load(tex_path)
		portrait_rect.visible = true
		if spk != _last_speaker and DisplayServer.get_name() != "headless":
			portrait_rect.scale = Vector2(0.82, 0.82)
			var tw: Tween = create_tween()
			tw.tween_property(portrait_rect, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		portrait_rect.visible = false
	_last_speaker = spk
	next_hint.visible = true
	if not _typing and _index == _lines.size() - 1 and not _choices.is_empty():
		_render_choices()


func _render_choices() -> void:
	_clear_choices()
	next_hint.visible = false
	for ch: Dictionary in _choices:
		var btn: Button = Button.new()
		btn.text = String(ch.get("label", "Pilih"))
		btn.custom_minimum_size = Vector2(196, 24)
		var cid: String = String(ch.get("id", ""))
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui")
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
