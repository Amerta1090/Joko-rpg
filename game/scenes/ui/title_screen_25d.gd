extends Node3D

## 10/10 Live 2.5D HD-2D Animated Diorama Title Screen!
## Live twilight Kontrakan exterior, flickering Pak Joko streetlamp, drifting fireflies,
## 4 tall MCs hanging out in the yard, Pak Joko watching in shadows, slow cinematic Camera3D pan,
## ornate Pixel Emblem Crest & sleek floating JRPG menu.

@onready var cam: Camera3D = $Camera3D
@onready var joko_lamp: OmniLight3D = $StreetLamp/LampLight
@onready var continue_btn: Button = %ContinueBtn
@onready var info_panel: PanelContainer = %InfoPanel

var _t: float = 0.0
var _mc_sprites: Array[Sprite3D] = []


func _ready() -> void:
	AudioManager.play_bgm("kontrakan")
	info_panel.visible = false
	continue_btn.disabled = not FileAccess.file_exists("user://saves/slot_1.json")
	%NewGameBtn.pressed.connect(_on_new_game)
	continue_btn.pressed.connect(_on_continue)
	%InfoBtn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui")
		info_panel.visible = not info_panel.visible
	)
	%CloseInfoBtn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui")
		info_panel.visible = false
	)
	_build_diorama()
	_spawn_cast()


func _process(delta: float) -> void:
	_t += delta
	# Slow cinematic Octopath camera pan across the Kontrakan diorama
	cam.position = Vector3(sin(_t * 0.28) * 1.4, 2.45 + sin(_t * 0.4) * 0.12, 6.8)
	cam.look_at(Vector3(0.0, 0.95, -0.4), Vector3.UP)

	# Eerie flickering green Pak Joko streetlamp
	if joko_lamp != null:
		joko_lamp.light_energy = 1.65 + 0.35 * sin(_t * 6.5) + 0.15 * sin(_t * 17.0)

	# Subtle idle breathing bob on the 4 MCs
	for i in range(_mc_sprites.size()):
		var s: Sprite3D = _mc_sprites[i]
		s.scale.y = 1.0 + 0.025 * sin(_t * 3.0 + float(i) * 1.1)


func _make_mat(tex_name: String, uv: Vector3, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	var ap: String = "res://assets/textures_3d/%s.png" % tex_name
	var np: String = "res://assets/textures_3d/%s_normal.png" % tex_name
	if ResourceLoader.exists(ap):
		mat.albedo_texture = load(ap)
	if ResourceLoader.exists(np):
		mat.normal_enabled = true
		mat.normal_texture = load(np)
	mat.albedo_color = tint
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.uv1_scale = uv
	mat.roughness = 0.8
	return mat


func _add_box(pos: Vector3, sz: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)
	return mi


func _build_diorama() -> void:
	# Grass yard + wet cobblestone walkway leading to Kontrakan porch
	_add_box(Vector3(0, -0.1, 0.5), Vector3(16, 0.2, 10), _make_mat("tex_grass_yard", Vector3(10, 6, 1), Color(0.62, 0.68, 0.78)))
	_add_box(Vector3(0, -0.05, 1.4), Vector3(2.8, 0.14, 6.2), _make_mat("tex_cobble_alley", Vector3(2, 5, 1), Color(0.75, 0.78, 0.92)))

	# Kontrakan Joko Kanthil facade (warm twilight plaster wall + Javanese clay roof + glowing windows!)
	var wall_m: StandardMaterial3D = _make_mat("tex_plaster_wall", Vector3(5, 1, 1), Color(0.62, 0.60, 0.72))
	var roof_m: StandardMaterial3D = _make_mat("tex_roof_tile", Vector3(8, 2, 1), Color(0.72, 0.60, 0.65))
	_add_box(Vector3(0, 1.4, -2.6), Vector3(10.5, 2.8, 2.4), wall_m)
	var roof: MeshInstance3D = _add_box(Vector3(0, 3.05, -2.1), Vector3(11.6, 0.32, 3.4), roof_m)
	roof.rotation_degrees.x = 20.0

	# Glowing warm windows & wooden porch door
	var win_m: StandardMaterial3D = StandardMaterial3D.new()
	win_m.albedo_color = Color(1.0, 0.88, 0.52)
	win_m.emission_enabled = true
	win_m.emission = Color(1.0, 0.76, 0.30)
	win_m.emission_energy_multiplier = 1.9
	for wx in [-3.1, -1.6, 2.8]:
		_add_box(Vector3(wx, 1.5, -1.36), Vector3(0.95, 0.8, 0.08), win_m)
	var door_m: StandardMaterial3D = _make_mat("tex_wood_floor", Vector3(1, 2, 1), Color(0.65, 0.55, 0.52))
	_add_box(Vector3(0.0, 0.95, -1.36), Vector3(1.15, 1.9, 0.08), door_m)


func _spawn_cast() -> void:
	# 4 MCs hanging out in the yard + Jeremy bike!
	var cast_data: Array = [
		{"path": "res://assets/sprites/mc_aan_idle.png", "pos": Vector3(-2.1, 0.76, 0.4), "flip": false},
		{"path": "res://assets/sprites/mc_majid_idle.png", "pos": Vector3(-0.7, 0.76, 0.9), "flip": false},
		{"path": "res://assets/sprites/mc_agung_idle.png", "pos": Vector3(0.75, 0.76, 0.85), "flip": true},
		{"path": "res://assets/sprites/mc_khoirul_idle.png", "pos": Vector3(2.05, 0.76, 0.35), "flip": true},
	]
	for entry: Dictionary in cast_data:
		var spr: Sprite3D = Sprite3D.new()
		spr.texture = load(String(entry["path"]))
		spr.pixel_size = 0.032
		spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		spr.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		spr.shaded = false
		spr.flip_h = bool(entry["flip"])
		spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		spr.position = entry["pos"]
		add_child(spr)
		_mc_sprites.append(spr)

	# Pak Joko watching ominously under the eerie green streetlamp on the right!
	var joko: Sprite3D = Sprite3D.new()
	joko.texture = load("res://assets/sprites/npc_pak_joko_idle.png")
	joko.pixel_size = 0.032
	joko.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	joko.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	joko.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	joko.shaded = false
	joko.flip_h = true
	joko.modulate = Color(0.82, 0.92, 0.82)
	joko.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	joko.position = Vector3(3.8, 0.76, -0.4)
	add_child(joko)


func _on_new_game() -> void:
	AudioManager.play_sfx("weak")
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
