extends CanvasLayer

## Fast-travel World Map overlay showing Jogja <-> Medieval Fantasy locations.

signal location_selected(location_id: String)
signal closed

const LOCATIONS: Array = [
	{"id": "kontrakan", "name": "Joko Kanthil Residence (Kontrakan)", "unlocked": true, "note": "Base Camp & Kamar Garasi Majid"},
	{"id": "soto_simbok", "name": "Simbok's Broth Tavern (Soto Simbok)", "unlocked": false, "note": "Buka di Sprint 3 (Ch.1)"},
	{"id": "masjid_muhajirin", "name": "Sanctuary of Muhajirin (Masjid)", "unlocked": false, "note": "Buka di Sprint 4 (Ch.2)"},
	{"id": "amikom", "name": "Citadel of Amikom (Kampus)", "unlocked": false, "note": "Buka di Sprint 4 (Ch.2)"},
	{"id": "maguwo", "name": "Colosseum of Maguwo (Maguwoharjo)", "unlocked": false, "note": "Buka di Sprint 5 (Ch.4)"},
]

@onready var list_box: VBoxContainer = %LocationsBox


func _ready() -> void:
	visible = false
	%CloseBtn.pressed.connect(close)
	_build_list()


func open() -> void:
	visible = true


func close() -> void:
	visible = false
	closed.emit()


func _build_list() -> void:
	for loc: Dictionary in LOCATIONS:
		var btn: Button = Button.new()
		var unlocked: bool = bool(loc["unlocked"])
		btn.text = "%s — %s" % [String(loc["name"]), String(loc["note"])]
		btn.disabled = not unlocked
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(340, 26)
		var loc_id: String = String(loc["id"])
		btn.pressed.connect(func() -> void:
			close()
			location_selected.emit(loc_id)
		)
		list_box.add_child(btn)
