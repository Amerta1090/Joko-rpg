extends Node3D

## True 2.5D HD-2D Persona-Style Battle Arena!
## Features: 3D Jogja Night Alley Diorama, Dynamic Camera3D zoom/pan, 3D Burst Particles,
## Hit-Stop freeze frames, Persona Cut-In Banners, "OPER KE TEMAN!" Baton Pass (+30% DMG),
## Level-Up Fanfare & Funny Relic Loot Drops!

const ENEMY_POS: Array = [
	Vector3(-2.5, 0.65, -0.75),
	Vector3(-1.45, 0.65, 0.15),
	Vector3(-2.3, 0.65, 0.95),
]
const PARTY_POS: Array = [
	Vector3(1.15, 0.62, -0.85),
	Vector3(1.75, 0.62, -0.25),
	Vector3(2.25, 0.62, 0.35),
	Vector3(2.75, 0.62, 0.95),
]
const CAM_DEFAULT_POS: Vector3 = Vector3(0.0, 3.15, 7.6)
const CAM_DEFAULT_LOOK: Vector3 = Vector3(0.0, 0.72, 0.0)

@onready var cam: Camera3D = $Camera3D
@onready var street_lamp: OmniLight3D = $AlleyLamp/LampLight
@onready var hit_particles: CPUParticles3D = $HitParticles
@onready var banner_label: Label = %BannerLabel
@onready var log_label: Label = %LogLabel
@onready var party_strip: VBoxContainer = %PartyStrip
@onready var active_portrait: TextureRect = %ActivePortrait
@onready var skills_grid: GridContainer = %SkillsGrid
@onready var keroyokan_btn: Button = %KeroyokanBtn
@onready var baton_btn: Button = %BatonBtn
@onready var cut_in_panel: PanelContainer = %CutInPanel
@onready var cut_in_label: Label = %CutInLabel
@onready var enemy_bar_box: HBoxContainer = %EnemyBarBox
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_label: Label = %ResultLabel
@onready var return_btn: Button = %ReturnBtn

var engine: CombatEngine = CombatEngine.new()
var selected_enemy_idx: int = 0
var _busy: bool = false
var _encounter_id: String = "tukang_sayur"
var _showing_items: bool = false
var _enemy_sprites: Array[Sprite3D] = []
var _party_sprites: Array[Sprite3D] = []
var _cam_target_pos: Vector3 = CAM_DEFAULT_POS
var _cam_target_look: Vector3 = CAM_DEFAULT_LOOK
var _flicker_t: float = 0.0


func _ready() -> void:
	result_panel.visible = false
	keroyokan_btn.visible = false
	baton_btn.visible = false
	cut_in_panel.visible = false
	keroyokan_btn.pressed.connect(_on_keroyokan_pressed)
	baton_btn.pressed.connect(_on_baton_pass_pressed)
	return_btn.pressed.connect(_on_return_pressed)

	_encounter_id = GameState.pending_encounter_id
	engine.setup(
		BattleRoster.create_party(GameState.has_flag("has_handoko")),
		BattleRoster.create_encounter(_encounter_id),
		0,
		GameState.party_level,
		GameState.unlocked_relics
	)
	_build_3d_alley_stage()
	_spawn_3d_battlers()
	AudioManager.play_bgm("battle")
	if _encounter_id == "tukang_sayur":
		AudioManager.play_sfx("bell_sayur")
		_show_cut_in("TING-TONG!! TUKANG SAYUR HADANG!")
		log_label.text = "Tukang Sayur Bel Pagi & geng gang menghadang!"
	elif _encounter_id == "bike_thief":
		AudioManager.play_sfx("weak")
		_show_cut_in("BOSS CH.1: PHANTOM BIKE THIEF!")
		log_label.text = "Pencuri membawa kabur sepeda gunung Jeremy!"
	else:
		log_label.text = "Musuh gang malam menghadang!"
	_advance_turn()


func _process(delta: float) -> void:
	_flicker_t += delta * 6.5
	if street_lamp != null:
		street_lamp.light_energy = 1.45 + 0.3 * sin(_flicker_t) + 0.15 * sin(_flicker_t * 3.1)
	cam.position = cam.position.lerp(_cam_target_pos, 5.5 * delta)
	cam.look_at(_cam_target_look, Vector3.UP)


func _make_mat(tex_name: String, uv: Vector3) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	var ap: String = "res://assets/textures_3d/%s.png" % tex_name
	var np: String = "res://assets/textures_3d/%s_normal.png" % tex_name
	if ResourceLoader.exists(ap):
		mat.albedo_texture = load(ap)
	if ResourceLoader.exists(np):
		mat.normal_enabled = true
		mat.normal_texture = load(np)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.uv1_scale = uv
	mat.roughness = 0.72
	return mat


func _build_3d_alley_stage() -> void:
	var floor_m: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(14.0, 0.2, 8.0)
	floor_m.mesh = bm
	floor_m.material_override = _make_mat("tex_cobble_alley", Vector3(8, 5, 1))
	floor_m.position = Vector3(0.0, -0.1, 0.0)
	add_child(floor_m)

	# Back Jogja brick/plaster houses (moody night tint!) + Javanese roofs + glowing windows
	var wall_m: StandardMaterial3D = _make_mat("tex_plaster_wall", Vector3(4, 1, 1))
	wall_m.albedo_color = Color(0.42, 0.44, 0.58)
	var roof_m: StandardMaterial3D = _make_mat("tex_roof_tile", Vector3(6, 2, 1))
	roof_m.albedo_color = Color(0.55, 0.50, 0.60)
	var win_m: StandardMaterial3D = StandardMaterial3D.new()
	win_m.albedo_color = Color(1.0, 0.85, 0.45)
	win_m.emission_enabled = true
	win_m.emission = Color(1.0, 0.75, 0.30)
	win_m.emission_energy_multiplier = 1.6

	for hx in [-4.0, 0.0, 4.0]:
		var house: MeshInstance3D = MeshInstance3D.new()
		var hbm: BoxMesh = BoxMesh.new()
		hbm.size = Vector3(3.6, 2.8, 1.4)
		house.mesh = hbm
		house.material_override = wall_m
		house.position = Vector3(hx, 1.4, -3.6)
		add_child(house)

		var roof: MeshInstance3D = MeshInstance3D.new()
		var rbm: BoxMesh = BoxMesh.new()
		rbm.size = Vector3(4.0, 0.3, 2.2)
		roof.mesh = rbm
		roof.material_override = roof_m
		roof.position = Vector3(hx, 2.95, -3.4)
		roof.rotation_degrees.x = 20.0
		add_child(roof)

		var win: MeshInstance3D = MeshInstance3D.new()
		var wbm: BoxMesh = BoxMesh.new()
		wbm.size = Vector3(0.9, 0.7, 0.08)
		win.mesh = wbm
		win.material_override = win_m
		win.position = Vector3(hx, 1.5, -2.88)
		add_child(win)


func _spawn_3d_battlers() -> void:
	for i in range(engine.enemies.size()):
		var e: BattlerData = engine.enemies[i]
		var spr: Sprite3D = Sprite3D.new()
		spr.texture = load(e.sprite_path)
		spr.pixel_size = 0.044
		spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		spr.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		spr.shaded = false
		spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		spr.position = ENEMY_POS[i % ENEMY_POS.size()]
		add_child(spr)
		_enemy_sprites.append(spr)

	for i in range(engine.party.size()):
		var p: BattlerData = engine.party[i]
		var spr: Sprite3D = Sprite3D.new()
		spr.texture = load(p.sprite_path)
		spr.pixel_size = 0.042
		spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		spr.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		spr.shaded = true
		spr.flip_h = true
		spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		spr.position = PARTY_POS[i % PARTY_POS.size()]
		add_child(spr)
		_party_sprites.append(spr)


func _advance_turn() -> void:
	_showing_items = false
	baton_btn.visible = false
	_refresh_ui()
	if engine.is_victory():
		_show_result(true)
		return
	if engine.is_defeat():
		_show_result(false)
		return

	keroyokan_btn.visible = engine.can_keroyokan()
	var was_one_more: bool = engine.one_more_pending
	var actor: BattlerData = engine.next_turn()
	if actor == null:
		return

	_ensure_valid_enemy_target()
	_refresh_ui()

	if actor.is_player:
		_busy = false
		var p_idx: int = engine.party.find(actor)
		if p_idx >= 0:
			var ppos: Vector3 = _party_sprites[p_idx].position
			_cam_target_pos = Vector3(clampf(ppos.x * 0.22, -0.5, 0.55), 3.05, 7.1)
			_cam_target_look = Vector3(0.0, 0.72, 0.0)
		baton_btn.visible = was_one_more and _find_baton_partner(actor) != null
		_render_player_controls(actor)
		var b_tag: String = " [BATON +%d%%!]" % (engine.baton_stacks * 30) if engine.baton_stacks > 0 else ""
		banner_label.text = "GILIRAN: %s%s" % [actor.display_name.to_upper(), b_tag]
	else:
		_busy = true
		_clear_skills()
		_cam_target_pos = CAM_DEFAULT_POS
		_cam_target_look = CAM_DEFAULT_LOOK
		banner_label.text = "MUSUH: %s" % actor.display_name.to_upper()
		await get_tree().create_timer(0.45).timeout
		if not is_inside_tree():
			return
		var e_idx: int = engine.enemies.find(actor)
		if e_idx >= 0:
			_lunge_3d(_enemy_sprites[e_idx], 0.85)
		var res: Dictionary = engine.run_enemy_turn(actor)
		AudioManager.play_sfx("hit", 0.08)
		_show_logs(res.get("logs", []))
		_refresh_ui()
		await get_tree().create_timer(0.55).timeout
		if is_inside_tree():
			_advance_turn()


func _find_baton_partner(actor: BattlerData) -> BattlerData:
	var start: int = engine.party.find(actor)
	for offset in range(1, engine.party.size()):
		var cand: BattlerData = engine.party[(start + offset) % engine.party.size()]
		if cand.is_alive():
			return cand
	return null


func _on_baton_pass_pressed() -> void:
	if _busy or engine.current_actor == null:
		return
	var partner: BattlerData = _find_baton_partner(engine.current_actor)
	if partner == null:
		return
	engine.one_more_pending = true
	if engine.baton_pass(partner):
		engine.one_more_pending = false
		AudioManager.play_sfx("weak")
		_show_cut_in("OPER KE %s! (+%d%% DMG!)" % [partner.display_name.to_upper(), engine.baton_stacks * 30])
		baton_btn.visible = false
		_render_player_controls(partner)
		_refresh_ui()
		banner_label.text = "BATON PASS -> %s (+%d%%!)" % [partner.display_name.to_upper(), engine.baton_stacks * 30]


func _render_player_controls(actor: BattlerData) -> void:
	_clear_skills()
	var p_path: String = "res://assets/portraits/portrait_%s.png" % actor.portrait_id
	if ResourceLoader.exists(p_path):
		active_portrait.texture = load(p_path)
		active_portrait.visible = true

	if _showing_items:
		for item_id: String in GameState.inventory.keys():
			var qty: int = int(GameState.inventory[item_id])
			if qty <= 0 or not GameState.ITEM_CATALOG.has(item_id):
				continue
			var meta: Dictionary = GameState.ITEM_CATALOG[item_id]
			var btn: Button = Button.new()
			btn.text = "%s x%d" % [String(meta["name"]), qty]
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.custom_minimum_size = Vector2(0, 22)
			var iid: String = item_id
			btn.pressed.connect(func() -> void: _on_use_item(actor, iid))
			skills_grid.add_child(btn)
		var back_btn: Button = Button.new()
		back_btn.text = "< Kembali"
		back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		back_btn.custom_minimum_size = Vector2(0, 22)
		back_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui")
			_showing_items = false
			_render_player_controls(actor)
		)
		skills_grid.add_child(back_btn)
		return

	for skill: SkillData in actor.skills:
		var btn: Button = Button.new()
		var cost_txt: String = " %dSP" % skill.sp_cost if skill.sp_cost > 0 else ""
		btn.text = "%s%s" % [skill.display_name, cost_txt]
		btn.disabled = actor.sp < skill.sp_cost
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 22)
		btn.pressed.connect(func() -> void: _on_skill_pressed(actor, skill))
		skills_grid.add_child(btn)

	var item_btn: Button = Button.new()
	item_btn.text = "Item (%d)" % GameState.inventory.size()
	item_btn.disabled = GameState.inventory.is_empty()
	item_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item_btn.custom_minimum_size = Vector2(0, 22)
	item_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui")
		_showing_items = true
		_render_player_controls(actor)
	)
	skills_grid.add_child(item_btn)


func _on_use_item(actor: BattlerData, item_id: String) -> void:
	if _busy or not GameState.consume_item(item_id):
		return
	_busy = true
	_clear_skills()
	AudioManager.play_sfx("ui")
	var meta: Dictionary = GameState.ITEM_CATALOG[item_id]
	var mult: float = 1.30 if actor.id == "majid" else 1.0
	var hp_gain: int = int(round(float(meta["hp"]) * mult))
	var sp_gain: int = int(round(float(meta["sp"]) * mult))
	var target: BattlerData = actor
	for p: BattlerData in engine.party:
		if p.is_alive() and (float(p.hp) / float(p.max_hp)) < (float(target.hp) / float(target.max_hp)):
			target = p
	target.hp = mini(target.max_hp, target.hp + hp_gain)
	target.sp = mini(target.max_sp, target.sp + sp_gain)
	_show_logs(["%s pakai %s -> %s!" % [actor.display_name, String(meta["name"]), target.display_name]])
	_refresh_ui()
	await get_tree().create_timer(0.45).timeout
	if is_inside_tree():
		_advance_turn()


func _on_skill_pressed(actor: BattlerData, skill: SkillData) -> void:
	if _busy:
		return
	_busy = true
	_clear_skills()
	baton_btn.visible = false
	var p_idx: int = engine.party.find(actor)
	if p_idx >= 0:
		_lunge_3d(_party_sprites[p_idx], -0.9)

	var target: BattlerData = engine.enemies[selected_enemy_idx] if selected_enemy_idx < engine.enemies.size() else null
	if selected_enemy_idx < _enemy_sprites.size():
		var epos: Vector3 = _enemy_sprites[selected_enemy_idx].position
		_cam_target_pos = Vector3(epos.x * 0.35, 2.65, 5.8)
		_cam_target_look = Vector3(epos.x * 0.55, 0.72, epos.z * 0.5)

	var res: Dictionary = engine.execute_action(actor, skill, target)
	var is_one_more: bool = bool(res.get("one_more", false))

	if selected_enemy_idx < _enemy_sprites.size():
		hit_particles.position = _enemy_sprites[selected_enemy_idx].position
		hit_particles.restart()
		hit_particles.emitting = true

	if is_one_more:
		AudioManager.play_sfx("weak")
		_show_cut_in("WEAK!! ONE MORE!!")
		# Punchy hit-stop freeze frame
		if DisplayServer.get_name() != "headless":
			Engine.time_scale = 0.25
			await get_tree().create_timer(0.06, true, false, true).timeout
			Engine.time_scale = 1.0
	else:
		AudioManager.play_sfx("hit", 0.08)

	_show_logs(res.get("logs", []))
	_refresh_ui()
	keroyokan_btn.visible = engine.can_keroyokan()
	if engine.can_keroyokan():
		_busy = false
		return
	await get_tree().create_timer(0.45).timeout
	if is_inside_tree():
		_advance_turn()


func _on_keroyokan_pressed() -> void:
	if _busy and not engine.can_keroyokan():
		return
	_busy = true
	keroyokan_btn.visible = false
	baton_btn.visible = false
	_clear_skills()
	AudioManager.play_sfx("keroyokan")
	_show_cut_in("KEROYOKAN KONTRAKAN!!")
	_cam_target_pos = Vector3(-0.6, 2.1, 3.6)
	_cam_target_look = Vector3(-1.8, 0.7, 0.2)
	for ps: Sprite3D in _party_sprites:
		_lunge_3d(ps, -2.2)
	hit_particles.position = Vector3(-1.8, 0.8, 0.2)
	hit_particles.restart()
	hit_particles.emitting = true
	var res: Dictionary = engine.execute_keroyokan()
	_show_logs(res.get("logs", []))
	_refresh_ui()
	await get_tree().create_timer(0.85).timeout
	if is_inside_tree():
		_advance_turn()


func _lunge_3d(spr: Sprite3D, dx: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var ox: float = spr.position.x
	var tw: Tween = create_tween()
	tw.tween_property(spr, "position:x", ox + dx, 0.09)
	tw.tween_property(spr, "position:x", ox, 0.14)


func _show_cut_in(text: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	cut_in_label.text = text
	cut_in_panel.visible = true
	await get_tree().create_timer(0.95).timeout
	if is_instance_valid(cut_in_panel) and cut_in_label.text == text:
		cut_in_panel.visible = false


func _refresh_ui() -> void:
	for c: Node in enemy_bar_box.get_children():
		c.queue_free()
	for i in range(engine.enemies.size()):
		var e: BattlerData = engine.enemies[i]
		if i < _enemy_sprites.size():
			_enemy_sprites[i].visible = e.is_alive()
			_enemy_sprites[i].modulate = Color(1.0, 0.85, 0.45) if (i == selected_enemy_idx) else (Color(0.65, 0.65, 0.85) if e.is_down else Color.WHITE)
		var btn: Button = Button.new()
		var sel: String = "> " if (i == selected_enemy_idx and e.is_alive()) else ""
		var st: String = " [KO]" if not e.is_alive() else (" [DOWN!]" if e.is_down else "")
		btn.text = "%s%s %d/%d%s" % [sel, e.display_name.split(" ")[0], e.hp, e.max_hp, st]
		btn.disabled = not e.is_alive()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx: int = i
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui")
			selected_enemy_idx = idx
			_refresh_ui()
		)
		enemy_bar_box.add_child(btn)

	for i in range(engine.party.size()):
		if i < _party_sprites.size():
			_party_sprites[i].modulate = Color(0.45, 0.45, 0.55) if not engine.party[i].is_alive() else Color.WHITE

	for c: Node in party_strip.get_children():
		c.queue_free()
	for p: BattlerData in engine.party:
		var lbl: Label = Label.new()
		var mark: String = ">" if engine.current_actor == p else " "
		var st: String = " DIEM" if p.agung_diem_mode else (" KRUNG" if p.taunt_turns > 0 else (" GRD" if p.is_guarding else ""))
		lbl.text = "%s%-7s %3dHP %2dSP%s" % [mark, p.display_name, p.hp, p.sp, st]
		if engine.current_actor == p:
			lbl.add_theme_color_override("font_color", Color(0.996, 0.906, 0.38, 1))
		party_strip.add_child(lbl)


func _ensure_valid_enemy_target() -> void:
	if selected_enemy_idx < engine.enemies.size() and engine.enemies[selected_enemy_idx].is_alive():
		return
	for i in range(engine.enemies.size()):
		if engine.enemies[i].is_alive():
			selected_enemy_idx = i
			return


func _show_logs(logs: Array) -> void:
	if not logs.is_empty():
		log_label.text = " | ".join(logs.slice(maxi(0, logs.size() - 2)))


func _clear_skills() -> void:
	for c: Node in skills_grid.get_children():
		c.queue_free()


func _show_result(victory: bool) -> void:
	_clear_skills()
	keroyokan_btn.visible = false
	baton_btn.visible = false
	result_panel.visible = true
	if victory:
		AudioManager.play_sfx("weak")
		var rw: Dictionary = engine.total_rewards()
		var prog: Dictionary = GameState.grant_battle_rewards(int(rw["xp"]), int(rw["rpg"]), _encounter_id)
		var extra: String = ""
		if bool(prog["leveled_up"]):
			extra += "\nLEVEL UP!! Party sekarang Lv.%d!" % int(prog["new_level"])
		if String(prog["dropped_relic"]) != "":
			extra += "\nLOOT RELIK: %s!" % String(prog["dropped_relic"])
		if _encounter_id == "tukang_sayur" and GameState.ch1_stage == 0:
			GameState.ch1_stage = 1
			extra += "\nBalik ke Kasur Garasi untuk tidur."
		elif _encounter_id == "bike_thief" and GameState.ch1_stage == 3:
			GameState.ch1_stage = 4
			GameState.set_flag("has_handoko", true)
			extra += "\nMajid dapat sepeda HANDOKO! (CH.1 CLEAR!)"
		SaveManager.save_slot(1)
		result_label.text = "MENANG!!\n+%d XP | +%d RpG%s" % [int(rw["xp"]), int(rw["rpg"]), extra]
	else:
		result_label.text = "KALAH...\nSemua anak kontrakan pingsan. Coba lagi!"


func _on_return_pressed() -> void:
	AudioManager.play_sfx("ui")
	SceneRouter.goto_scene(GameState.battle_return_scene)
