extends Node3D

## True 2.5D HD-2D Kontrakan Joko Kanthil Diorama (Octopath Traveler style in Godot 4.8).
## 3D textured architecture + Normal Maps + Dynamic Directional/Omni Lights + Real Shadows + Sprite3D!

const PHASE_SUN_COLORS: Array = [
	Color(1.00, 0.78, 0.58),  # SUBUH_PAGI: warm golden dawn
	Color(1.00, 0.96, 0.88),  # SIANG: bright tropical sun
	Color(1.00, 0.56, 0.34),  # SORE_MAGRIB: deep orange sunset
	Color(0.32, 0.42, 0.76),  # MALAM: cool moonlit night
]
const PHASE_SUN_ENERGY: Array = [0.62, 0.85, 0.58, 0.25]
const PHASE_SPRITE_TINTS: Array = [
	Color(1.0, 0.96, 0.92),
	Color(1.0, 1.0, 1.0),
	Color(1.0, 0.88, 0.78),
	Color(0.76, 0.82, 0.96),
]
const PHASE_FOG_COLORS: Array = [
	Color(0.24, 0.18, 0.28),
	Color(0.30, 0.42, 0.58),
	Color(0.28, 0.16, 0.22),
	Color(0.06, 0.06, 0.13),
]

@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var sun_light: DirectionalLight3D = $SunLight
@onready var joko_lamp: OmniLight3D = $JokoStreetLamp/LampLight
@onready var player: CharacterBody3D = $Player
@onready var player_sprite: Sprite3D = $Player/Sprite3D
@onready var cam: Camera3D = $Camera3D
@onready var touch_controls: CanvasLayer = $TouchControls
@onready var dialogue_box: CanvasLayer = $DialogueBox
@onready var world_map: CanvasLayer = $WorldMap

var _tex_idle: Texture2D = preload("res://assets/sprites/mc_majid_idle.png")
var _tex_walk1: Texture2D = preload("res://assets/sprites/mc_majid_walk1.png")
var _tex_walk2: Texture2D = preload("res://assets/sprites/mc_majid_walk2.png")

var _touch_vec: Vector2 = Vector2.ZERO
var _walk_timer: float = 0.0
var _walk_step: int = 0
var _flicker_t: float = 0.0
var _interactables: Array[Dictionary] = []
var _bike_sprite: Sprite3D = null


func _ready() -> void:
	AudioManager.play_bgm("kontrakan")
	_build_3d_diorama()
	_spawn_hd2d_characters()
	_connect_ui()
	_apply_time_atmosphere(TimeManager.day, TimeManager.current_phase)
	TimeManager.time_changed.connect(_apply_time_atmosphere)
	GameState.last_overworld_scene = "res://scenes/overworld/kontrakan_25d.tscn"
	touch_controls._refresh_hud()


func _physics_process(delta: float) -> void:
	# Flickering Pak Joko eerie green streetlamp
	_flicker_t += delta * 7.0
	if joko_lamp != null:
		joko_lamp.light_energy = 1.35 + 0.3 * sin(_flicker_t) + 0.15 * sin(_flicker_t * 3.7)

	if dialogue_box.is_active() or world_map.visible:
		player.velocity = Vector3.ZERO
		player_sprite.texture = _tex_idle
		return

	var kb: Vector2 = Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	var dir: Vector2 = _touch_vec if _touch_vec.length_squared() > 0.01 else kb
	if dir.length() > 1.0:
		dir = dir.normalized()

	player.velocity = Vector3(dir.x * 4.2, 0.0, dir.y * 4.2)
	player.move_and_slide()
	player.position.x = clampf(player.position.x, -6.2, 6.2)
	player.position.z = clampf(player.position.z, -4.0, 5.2)

	if dir.length_squared() > 0.01:
		if absf(dir.x) > 0.1:
			player_sprite.flip_h = dir.x < 0.0
		_walk_timer += delta
		if _walk_timer >= 0.14:
			_walk_timer = 0.0
			_walk_step = 1 - _walk_step
			player_sprite.texture = _tex_walk1 if _walk_step == 0 else _tex_walk2
	else:
		_walk_timer = 0.0
		player_sprite.texture = _tex_idle

	# Smooth tilted HD-2D follow camera (pulled slightly back for full diorama view)
	var target_cam: Vector3 = Vector3(
		clampf(player.position.x * 0.65, -3.5, 3.5),
		5.8,
		player.position.z + 7.2
	)
	cam.position = cam.position.lerp(target_cam, 6.0 * delta)
	cam.look_at(Vector3(player.position.x * 0.75, 0.45, player.position.z - 0.2), Vector3.UP)

	var nearest: Dictionary = _get_nearest_interactable()
	touch_controls.set_interact_prompt(String(nearest.get("name", "")) if not nearest.is_empty() else "")


func _unhandled_input(event: InputEvent) -> void:
	if dialogue_box.is_active() or world_map.visible:
		return
	if event.is_action_pressed("ui_accept"):
		_trigger_interact()
		get_viewport().set_input_as_handled()


func _connect_ui() -> void:
	touch_controls.move_changed.connect(func(v: Vector2) -> void: _touch_vec = v)
	touch_controls.interact_pressed.connect(_trigger_interact)
	touch_controls.map_pressed.connect(func() -> void:
		if not dialogue_box.is_active():
			world_map.open()
	)
	touch_controls.save_pressed.connect(_quick_save)
	dialogue_box.choice_selected.connect(_on_dialogue_choice)


func _quick_save() -> void:
	GameState.last_overworld_scene = "res://scenes/overworld/kontrakan_25d.tscn"
	var err: Error = SaveManager.save_slot(1)
	touch_controls.show_toast("Game Tersimpan (Slot 1)!" if err == OK else "Gagal menyimpan!")


func _apply_time_atmosphere(_day: int, phase: int) -> void:
	var idx: int = clampi(phase, 0, 3)
	sun_light.light_color = PHASE_SUN_COLORS[idx]
	sun_light.light_energy = float(PHASE_SUN_ENERGY[idx])
	if world_env.environment != null:
		world_env.environment.fog_light_color = PHASE_FOG_COLORS[idx]
		world_env.environment.background_color = PHASE_FOG_COLORS[idx]
		world_env.environment.ambient_light_color = PHASE_SUN_COLORS[idx]
		world_env.environment.ambient_light_energy = 0.32 if idx != 3 else 0.18
	player_sprite.modulate = PHASE_SPRITE_TINTS[idx]


func _make_pixel_mat(tex_name: String, uv_scale: Vector3 = Vector3.ONE, emissive: Color = Color.BLACK) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	var albedo_path: String = "res://assets/textures_3d/%s.png" % tex_name
	var normal_path: String = "res://assets/textures_3d/%s_normal.png" % tex_name
	if ResourceLoader.exists(albedo_path):
		mat.albedo_texture = load(albedo_path)
	if ResourceLoader.exists(normal_path):
		mat.normal_enabled = true
		mat.normal_texture = load(normal_path)
		mat.normal_scale = 0.9
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.uv1_scale = uv_scale
	mat.roughness = 0.85
	if emissive != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emissive
		mat.emission_energy_multiplier = 1.6
	return mat


func _add_box(pos: Vector3, sz: Vector3, mat: Material, with_col: bool = false) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)
	if with_col:
		var sb: StaticBody3D = StaticBody3D.new()
		sb.position = pos
		var cs: CollisionShape3D = CollisionShape3D.new()
		var bs: BoxShape3D = BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		sb.add_child(cs)
		add_child(sb)
	return mi


func _build_3d_diorama() -> void:
	# 1. Floors: Ruang Tengah (wood), Kamar Garasi Majid (concrete), Yard (grass) & Walkway (cobble)
	_add_box(Vector3(-1.5, -0.1, -1.2), Vector3(9.0, 0.2, 6.8), _make_pixel_mat("tex_wood_floor", Vector3(6, 5, 1)))
	_add_box(Vector3(4.8, -0.1, -1.2), Vector3(3.8, 0.2, 6.8), _make_pixel_mat("tex_garage_floor", Vector3(3, 5, 1)))
	_add_box(Vector3(0.0, -0.15, 4.4), Vector3(16.0, 0.2, 4.8), _make_pixel_mat("tex_grass_yard", Vector3(10, 3, 1)))
	_add_box(Vector3(-0.2, -0.08, 4.2), Vector3(2.2, 0.16, 4.2), _make_pixel_mat("tex_cobble_alley", Vector3(2, 3, 1)))

	# 2. Volume 3D Plaster-and-Brick Walls + Javanese Clay Roof Overhang!
	var wall_mat: StandardMaterial3D = _make_pixel_mat("tex_plaster_wall", Vector3(4, 1, 1))
	var wall_side_mat: StandardMaterial3D = _make_pixel_mat("tex_plaster_wall", Vector3(3, 1, 1))
	var roof_mat: StandardMaterial3D = _make_pixel_mat("tex_roof_tile", Vector3(8, 2, 1))

	_add_box(Vector3(0.2, 1.1, -4.6), Vector3(13.2, 2.2, 0.4), wall_mat, true)     # Back north wall
	_add_box(Vector3(-6.2, 1.1, -1.2), Vector3(0.4, 2.2, 6.8), wall_side_mat, true)# West wall
	_add_box(Vector3(6.6, 1.1, -1.2), Vector3(0.4, 2.2, 6.8), wall_side_mat, true) # East garage wall
	# Interior divider between Ruang Tengah & Garage (with doorway gap at z = -0.5..1.2)
	_add_box(Vector3(2.9, 1.0, -2.7), Vector3(0.3, 2.0, 3.6), wall_side_mat, true)
	# Front porch low cutaway wall (height 0.42 so camera sees entire room, bike & yard cleanly!)
	_add_box(Vector3(-3.6, 0.21, 2.2), Vector3(5.2, 0.42, 0.3), wall_mat, true)
	_add_box(Vector3(3.8, 0.21, 2.2), Vector3(5.6, 0.42, 0.3), wall_mat, true)

	# Slanted Javanese Clay Roof Overhang on North Wall
	var roof: MeshInstance3D = _add_box(Vector3(0.2, 2.45, -4.2), Vector3(14.0, 0.28, 2.2), roof_mat)
	roof.rotation_degrees.x = 18.0

	# Glowing warm windows on North Wall
	var win_mat: StandardMaterial3D = StandardMaterial3D.new()
	win_mat.albedo_color = Color(1.0, 0.88, 0.55)
	win_mat.emission_enabled = true
	win_mat.emission = Color(1.0, 0.78, 0.35)
	win_mat.emission_energy_multiplier = 1.4
	for wx in [-3.8, -0.8, 4.8]:
		_add_box(Vector3(wx, 1.25, -4.35), Vector3(1.1, 0.85, 0.08), win_mat)

	# 3. 3D Furniture: Cozy Rug, Wooden Table + Glowing Amikom Laptop, Beds!
	var rug_mat: StandardMaterial3D = StandardMaterial3D.new()
	rug_mat.albedo_color = Color(0.68, 0.18, 0.22)
	_add_box(Vector3(-1.4, 0.02, -0.6), Vector3(3.4, 0.04, 2.4), rug_mat)

	var table_mat: StandardMaterial3D = _make_pixel_mat("tex_wood_floor", Vector3(1, 1, 1))
	_add_box(Vector3(-1.4, 0.32, -0.6), Vector3(1.5, 0.55, 0.9), table_mat, true)
	var laptop_mat: StandardMaterial3D = StandardMaterial3D.new()
	laptop_mat.albedo_color = Color(0.15, 0.85, 0.98)
	laptop_mat.emission_enabled = true
	laptop_mat.emission = Color(0.15, 0.85, 0.98)
	laptop_mat.emission_energy_multiplier = 1.8
	_add_box(Vector3(-1.5, 0.72, -0.65), Vector3(0.45, 0.28, 0.06), laptop_mat)  # Glowing Amikom Laptop!

	# Two 3D Beds (Ruang Tengah & Kamar Garasi Majid)
	var bed_mat: StandardMaterial3D = StandardMaterial3D.new()
	bed_mat.albedo_color = Color(0.84, 0.24, 0.27)
	var pillow_mat: StandardMaterial3D = StandardMaterial3D.new()
	pillow_mat.albedo_color = Color(0.95, 0.95, 0.98)
	for bx in [-4.8, 5.1]:
		_add_box(Vector3(bx, 0.22, -3.2), Vector3(1.2, 0.35, 1.8), bed_mat, true)
		_add_box(Vector3(bx, 0.44, -3.75), Vector3(0.85, 0.14, 0.45), pillow_mat)

	# Garage Bike Sprite3D (Jeremy -> Stolen -> Handoko!)
	_bike_sprite = Sprite3D.new()
	_bike_sprite.pixel_size = 0.048
	_bike_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_bike_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_bike_sprite.shaded = false
	_bike_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_bike_sprite.position = Vector3(5.0, 0.42, 0.6)
	add_child(_bike_sprite)
	_refresh_garage_bike()


func _refresh_garage_bike() -> void:
	if _bike_sprite == null:
		return
	if GameState.has_flag("has_handoko"):
		_bike_sprite.texture = load("res://assets/sprites/prop_handoko.png")
		_bike_sprite.visible = true
	elif GameState.has_flag("jeremy_stolen"):
		_bike_sprite.visible = false
	else:
		_bike_sprite.texture = load("res://assets/sprites/prop_handoko.png")
		_bike_sprite.modulate = Color(0.45, 0.68, 1.0)  # Blue Jeremy MTB tint
		_bike_sprite.visible = true


func _spawn_hd2d_characters() -> void:
	_add_npc_3d("Aan", "aan", "res://assets/sprites/mc_aan_idle.png", Vector3(-2.6, 0.62, -0.5), [
		"Jid, kalau tukang sayur bunyiin bel lagi, langsung kita sikat! Prinsipku jelas: tidur pagi itu sakral!",
		"Coba deh battle sekarang — kalau kena WEAK kamu bisa OPER KE TEMAN (+30% damage)!",
	])
	_add_npc_3d("Agung", "agung", "res://assets/sprites/mc_agung_idle.png", Vector3(-0.2, 0.62, -0.5), [
		"Wkwkwk gila sekarang kontrakan kita jadi 2.5D HD-2D kayak Octopath Traveler!",
		"Eh bentar HP-ku bunyi... (Agung tiba-tiba diem serius...)",
	])
	_add_npc_3d("Khoirul", "khoirul", "res://assets/sprites/mc_khoirul_idle.png", Vector3(-3.4, 0.62, 1.1), [
		"Habis ini aku mau jogging. Puasa aja tetep lari, apalagi ngejar maling sepeda!",
		"Awas nanti malem jangan teriak 'AKU KRUNGUUUU' lagi pas aku teleponan!",
	])
	_add_npc_3d("Bu Emma", "bu_emma", "res://assets/sprites/npc_bu_emma_idle.png", Vector3(-0.2, 0.62, 3.6), [
		"Eh Mas Majid, kontrakan aman to? Kalau ada masalah langsung bilang Ibu ya.",
		"Ibu juga heran sama Pak Joko, lampu hijau di sebelah itu kok makin aneh...",
	])
	_add_npc_3d("Pak Joko (RT)", "pak_joko", "res://assets/sprites/npc_pak_joko_idle.png", Vector3(3.2, 0.62, 3.9), [], "pak_joko")
	_add_npc_3d("Tukang Sayur!", "", "res://assets/sprites/enemy_tukang_sayur.png", Vector3(-3.0, 0.65, 3.9), [], "battle_tukang_sayur")

	# Object interactables (no sprite needed, attached to 3D beds & bike)
	_interactables.append({"name": "Kasur Garasi", "pos": Vector3(5.1, 0.0, -3.2), "type": "bed"})
	_interactables.append({"name": "Kasur Kontrakan", "pos": Vector3(-4.8, 0.0, -3.2), "type": "bed"})
	_interactables.append({"name": "Parkiran Sepeda", "pos": Vector3(5.0, 0.0, 0.6), "type": "garage_bike"})


func _add_npc_3d(npc_name: String, pid: String, sprite_path: String, pos: Vector3, lines: Array, act_type: String = "dialogue") -> void:
	var spr: Sprite3D = Sprite3D.new()
	spr.texture = load(sprite_path)
	spr.pixel_size = 0.042
	spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	spr.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	spr.shaded = false
	spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	spr.position = pos
	add_child(spr)
	_interactables.append({
		"name": npc_name,
		"portrait": pid,
		"pos": pos,
		"lines": lines,
		"type": act_type,
	})


func _get_nearest_interactable() -> Dictionary:
	var best: Dictionary = {}
	var best_d: float = 1.85 * 1.85
	var p2: Vector2 = Vector2(player.position.x, player.position.z)
	for item: Dictionary in _interactables:
		var ip: Vector3 = item["pos"]
		var d: float = p2.distance_squared_to(Vector2(ip.x, ip.z))
		if d < best_d:
			best_d = d
			best = item
	return best


func _trigger_interact() -> void:
	if dialogue_box.is_active():
		dialogue_box.advance()
		return
	var item: Dictionary = _get_nearest_interactable()
	if item.is_empty():
		return
	match String(item.get("type", "dialogue")):
		"battle_tukang_sayur":
			AudioManager.play_sfx("bell_sayur")
			dialogue_box.start_dialogue(
				[{"speaker": "Aan", "portrait": "aan", "text": "TING-TONG TING-TONG! Tuh kan Tukang Sayur bunyiin bel pagi lagi! Sikat di Arena 2.5D, Jid!"}],
				[{"id": "start_tukang_sayur", "label": "Tantang Tukang Sayur! (2.5D Battle)"}, {"id": "cancel", "label": "Nanti dulu"}]
			)
		"pak_joko":
			if GameState.ch1_stage == 2:
				GameState.ch1_stage = 3
				touch_controls._refresh_hud()
				SaveManager.save_slot(1)
				dialogue_box.start_dialogue([
					{"speaker": "Majid", "portrait": "majid", "text": "Pak Joko! Sepeda gunung Jeremy saya hilang dicuri semalam dari garasi!"},
					{"speaker": "Pak Joko (RT)", "portrait": "pak_joko", "text": "Lho... ya salah sendiri to Mas nggak digembok dobel. Saya kan cuma RT, mana sempat ngurusin sepeda hilang."},
					{"speaker": "Aan", "portrait": "aan", "text": "Dingin banget jawabnya! Jid, ada jejak ban lari ke Gang Gelap! Buka MAP dan kejar sekarang!"},
				])
			else:
				dialogue_box.start_dialogue([
					{"speaker": "Pak Joko (RT)", "portrait": "pak_joko", "text": "Pagi Mas Majid. Lampu hijau baru saya bagus kan? Saya selalu mengawasi kontrakan kalian..."},
				])
		"bed":
			dialogue_box.start_dialogue(
				[{"speaker": "Majid", "portrait": "majid", "text": "Kasur empuk. Tidur untuk maju fase waktu & simpan game?"}],
				[{"id": "rest_advance", "label": "Tidur (Maju Waktu + Save)"}, {"id": "cancel", "label": "Batal"}]
			)
		"garage_bike":
			var txt: String = "Ini HANDOKO! Sepeda keranjang Jepang legendaris!" if GameState.has_flag("has_handoko") else (
				"Kosong... Jeremy benar-benar dicuri semalam!" if GameState.has_flag("jeremy_stolen") else "Ini Jeremy, sepeda gunung andalanku di garasi."
			)
			dialogue_box.start_dialogue([{"speaker": "Majid", "portrait": "majid", "text": txt}])
		_:
			var lines: Array[Dictionary] = []
			for t: String in item.get("lines", []):
				lines.append({"speaker": String(item["name"]), "portrait": String(item.get("portrait", "")), "text": t})
			dialogue_box.start_dialogue(lines)


func _on_dialogue_choice(choice_id: String) -> void:
	if choice_id == "rest_advance":
		TimeManager.advance_phase()
		if GameState.ch1_stage == 1:
			TimeManager.current_phase = TimeManager.Phase.SUBUH_PAGI
			GameState.ch1_stage = 2
			GameState.set_flag("jeremy_stolen", true)
			_refresh_garage_bike()
			_quick_save()
			touch_controls._refresh_hud()
			AudioManager.play_sfx("hit")
			dialogue_box.start_dialogue([
				{"speaker": "Majid", "portrait": "majid", "text": "Pagi-pagi enak nih ke Soto Simbok... LHO?! SEPEDAKU JEREMY MANA?!"},
				{"speaker": "Khoirul", "portrait": "khoirul", "text": "HAH?! Hilang dari garasi?! Cepat lapor Pak Joko di halaman depan!"},
			])
		else:
			_quick_save()
			touch_controls.show_toast("Sekarang: %s (Hari %d)" % [TimeManager.get_phase_label(), TimeManager.day])
	elif choice_id == "start_tukang_sayur":
		GameState.pending_encounter_id = "tukang_sayur"
		GameState.battle_return_scene = "res://scenes/overworld/kontrakan_25d.tscn"
		SceneRouter.goto_scene("res://scenes/battle/battle_scene_25d.tscn")
