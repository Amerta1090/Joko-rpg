extends Node3D

## Immersive 2.5D HD-2D Persona / Octopath Tactical Battle Arena!
## Features:
## - 2-Step Tactical Flow: MAIN_CMD (Attack/Skill/Item/Guard w/ pixel icons) -> SKILL/ITEM -> TARGET_SELECT (3D overhead WEAK badge + EXECUTE!)
## - World-projected Ornate Overhead Enemy HP Bars with smooth Yellow Trailing Damage Bars!
## - Party HP (green) & SP (cyan) visual pixel bars in Bottom Dock!
## - Floating 3D-projected Damage Pop-ups, Dynamic Camera3D, Hit-Stop, Cut-Ins, Baton Pass & Relic Drops!

enum UiMode { MAIN_CMD, SKILL_LIST, ITEM_LIST, TARGET_SELECT }

const ENEMY_POS: Array = [
	Vector3(-2.95, 0.65, -0.45),
	Vector3(-1.95, 0.65, 0.25),
	Vector3(-0.95, 0.65, 0.85),
]
const PARTY_POS: Array = [
	Vector3(1.15, 0.76, -0.85),
	Vector3(1.75, 0.76, -0.25),
	Vector3(2.25, 0.76, 0.35),
	Vector3(2.75, 0.76, 0.95),
]
const CAM_DEFAULT_POS: Vector3 = Vector3(0.0, 3.15, 7.6)
const CAM_DEFAULT_LOOK: Vector3 = Vector3(0.0, 0.72, 0.0)

const ELEM_ICONS: Dictionary = {
	SkillData.Element.STRIKE: "res://assets/ui/icons/icon_attack.png",
	SkillData.Element.STRIDE: "res://assets/ui/icons/elem_stride.png",
	SkillData.Element.RESOLVE: "res://assets/ui/icons/elem_resolve.png",
	SkillData.Element.JESTER: "res://assets/ui/icons/elem_jester.png",
	SkillData.Element.CODE: "res://assets/ui/icons/elem_code.png",
	SkillData.Element.LANTERN: "res://assets/ui/icons/elem_lantern.png",
}

@onready var cam: Camera3D = $Camera3D
@onready var street_lamp: OmniLight3D = $AlleyLamp/LampLight
@onready var hit_particles: CPUParticles3D = $HitParticles
@onready var world_hud: Control = %WorldHudLayer
@onready var banner_label: Label = %BannerLabel
@onready var log_label: Label = %LogLabel
@onready var party_strip: VBoxContainer = %PartyStrip
@onready var active_portrait: TextureRect = %ActivePortrait
@onready var desc_label: Label = %DescLabel
@onready var cmd_grid: GridContainer = %CmdGrid
@onready var keroyokan_btn: Button = %KeroyokanBtn
@onready var baton_btn: Button = %BatonBtn
@onready var cut_in_panel: PanelContainer = %CutInPanel
@onready var cut_in_label: Label = %CutInLabel
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_label: Label = %ResultLabel
@onready var return_btn: Button = %ReturnBtn

var engine: CombatEngine = CombatEngine.new()
var selected_enemy_idx: int = 0
var _ui_mode: UiMode = UiMode.MAIN_CMD
var _pending_skill: SkillData = null
var _busy: bool = false
var _encounter_id: String = "tukang_sayur"
var _enemy_sprites: Array[Sprite3D] = []
var _enemy_huds: Array[Control] = []
var _party_sprites: Array[Sprite3D] = []
var _cam_target_pos: Vector3 = CAM_DEFAULT_POS
var _cam_target_look: Vector3 = CAM_DEFAULT_LOOK
var _flicker_t: float = 0.0
var _anim_t: float = 0.0
var _party_pose_lock: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _battle_tex_cache: Dictionary = {}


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
	_build_overhead_enemy_huds()
	AudioManager.play_bgm("battle")
	if _encounter_id == "tukang_sayur":
		AudioManager.play_sfx("bell_sayur")
		_show_cut_in("TING-TONG!! DAWN BELL PEDDLER!")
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
	_anim_t += delta
	if street_lamp != null:
		street_lamp.light_energy = 1.45 + 0.3 * sin(_flicker_t) + 0.15 * sin(_flicker_t * 3.1)
	cam.position = cam.position.lerp(_cam_target_pos, 5.5 * delta)
	cam.look_at(_cam_target_look, Vector3.UP)
	_update_overhead_hud_positions(delta)
	_animate_battlers(delta)


func _get_hero_pose_tex(hero_id: String, pose: String) -> Texture2D:
	var key: String = "%s_%s" % [hero_id, pose]
	if _battle_tex_cache.has(key):
		return _battle_tex_cache[key]
	var path: String = "res://assets/sprites/battle/battle_%s_%s.png" % [hero_id, pose]
	if ResourceLoader.exists(path):
		var tex: Texture2D = load(path)
		_battle_tex_cache[key] = tex
		return tex
	return null


func _set_party_pose(p_idx: int, pose: String, hold_sec: float = 0.45) -> void:
	if p_idx < 0 or p_idx >= _party_sprites.size() or p_idx >= engine.party.size():
		return
	var tex: Texture2D = _get_hero_pose_tex(engine.party[p_idx].id, pose)
	if tex != null:
		_party_sprites[p_idx].texture = tex
		_party_pose_lock[p_idx] = hold_sec


func _animate_battlers(delta: float) -> void:
	# 2-frame alive JRPG combat ready stance for all 4 MCs!
	var idle_pose: String = "idle1" if int(_anim_t * 2.4) % 2 == 0 else "idle2"
	for i in range(_party_sprites.size()):
		if i >= engine.party.size() or not engine.party[i].is_alive():
			continue
		if _party_pose_lock[i] > 0.0:
			_party_pose_lock[i] -= delta
		else:
			var tex: Texture2D = _get_hero_pose_tex(engine.party[i].id, idle_pose)
			if tex != null:
				_party_sprites[i].texture = tex

	# Alive idle motion for enemies (Tukang Sayur engine vibration, Kucing bounce, Lampu hover!)
	for i in range(_enemy_sprites.size()):
		if i >= engine.enemies.size() or not engine.enemies[i].is_alive():
			continue
		var e: BattlerData = engine.enemies[i]
		var base_y: float = float(ENEMY_POS[i % ENEMY_POS.size()].y)
		if e.id == "lampu_rt":
			_enemy_sprites[i].position.y = base_y + 0.14 * sin(_anim_t * 3.2 + float(i))
		elif e.id == "tukang_sayur":
			_enemy_sprites[i].position.y = base_y + 0.03 * sin(_anim_t * 24.0)
		else:
			_enemy_sprites[i].scale.y = 1.0 + 0.04 * sin(_anim_t * 4.5 + float(i))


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
		var hd_tex: Texture2D = _get_hero_pose_tex(p.id, "idle1")
		spr.texture = hd_tex if hd_tex != null else load(p.sprite_path)
		spr.pixel_size = 0.024
		spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		spr.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		spr.shaded = false
		spr.flip_h = false  # HD battle sprites already face LEFT!
		spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		spr.position = PARTY_POS[i % PARTY_POS.size()]
		add_child(spr)
		_party_sprites.append(spr)


func _build_overhead_enemy_huds() -> void:
	for c: Node in world_hud.get_children():
		c.queue_free()
	_enemy_huds.clear()

	for i in range(engine.enemies.size()):
		var e: BattlerData = engine.enemies[i]
		var box: Control = Control.new()
		box.custom_minimum_size = Vector2(74, 34)
		box.size = Vector2(74, 34)

		var badge: Label = Label.new()
		badge.name = "Badge"
		badge.position = Vector2(0, -10)
		badge.size = Vector2(74, 11)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.add_theme_color_override("font_color", Color(0.996, 0.906, 0.38, 1))
		box.add_child(badge)

		var name_lbl: Label = Label.new()
		name_lbl.name = "Name"
		name_lbl.position = Vector2(0, 1)
		name_lbl.size = Vector2(74, 10)
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.text = e.display_name.split(" ")[0]
		box.add_child(name_lbl)

		# Trailing yellow damage bar behind crimson HP bar!
		var bar_bg: ColorRect = ColorRect.new()
		bar_bg.position = Vector2(5, 13)
		bar_bg.size = Vector2(64, 7)
		bar_bg.color = Color(0.06, 0.05, 0.1, 0.95)
		box.add_child(bar_bg)

		var trail: ColorRect = ColorRect.new()
		trail.name = "Trail"
		trail.position = Vector2(6, 14)
		trail.size = Vector2(62, 5)
		trail.color = Color(0.996, 0.906, 0.38, 1)
		box.add_child(trail)

		var fill: ColorRect = ColorRect.new()
		fill.name = "Fill"
		fill.position = Vector2(6, 14)
		fill.size = Vector2(62, 5)
		fill.color = Color(0.894, 0.231, 0.267, 1)
		box.add_child(fill)

		# Clickable target area over enemy HUD + body
		var tap: Button = Button.new()
		tap.position = Vector2(0, 0)
		tap.size = Vector2(74, 62)
		tap.flat = true
		var idx: int = i
		tap.pressed.connect(func() -> void: _on_enemy_tapped(idx))
		box.add_child(tap)

		world_hud.add_child(box)
		_enemy_huds.append(box)


func _update_overhead_hud_positions(delta: float) -> void:
	for i in range(engine.enemies.size()):
		if i >= _enemy_huds.size() or i >= _enemy_sprites.size():
			continue
		var e: BattlerData = engine.enemies[i]
		var box: Control = _enemy_huds[i]
		box.visible = e.is_alive()
		if not e.is_alive():
			continue
		var world_top: Vector3 = _enemy_sprites[i].position + Vector3(0.0, 1.12, 0.0)
		var screen_pt: Vector2 = cam.unproject_position(world_top)
		box.position = Vector2(screen_pt.x - 37.0, clampf(screen_pt.y - 24.0, 38.0, 140.0))

		var ratio: float = clampf(float(e.hp) / float(maxi(1, e.max_hp)), 0.0, 1.0)
		var target_w: float = 62.0 * ratio
		var fill: ColorRect = box.get_node("Fill")
		var trail: ColorRect = box.get_node("Trail")
		fill.size.x = target_w
		trail.size.x = lerpf(trail.size.x, target_w, 4.5 * delta)


func _on_enemy_tapped(idx: int) -> void:
	if _busy or idx >= engine.enemies.size() or not engine.enemies[idx].is_alive():
		return
	AudioManager.play_sfx("ui")
	if _ui_mode == UiMode.TARGET_SELECT and selected_enemy_idx == idx and _pending_skill != null:
		_execute_pending_skill()
	else:
		selected_enemy_idx = idx
		_refresh_ui()
		if _ui_mode == UiMode.TARGET_SELECT and engine.current_actor != null:
			_render_controls(engine.current_actor)


func _advance_turn() -> void:
	_ui_mode = UiMode.MAIN_CMD
	_pending_skill = null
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
			_cam_target_pos = Vector3(clampf(ppos.x * 0.22, -0.5, 0.55), 3.05, 7.2)
			_cam_target_look = Vector3(0.0, 0.72, 0.0)
		baton_btn.visible = was_one_more and _find_baton_partner(actor) != null
		_render_controls(actor)
		var b_tag: String = " [BATON +%d%%!]" % (engine.baton_stacks * 30) if engine.baton_stacks > 0 else ""
		banner_label.text = "GILIRAN: %s%s" % [actor.display_name.to_upper(), b_tag]
	else:
		_busy = true
		_clear_cmd()
		_cam_target_pos = CAM_DEFAULT_POS
		_cam_target_look = CAM_DEFAULT_LOOK
		banner_label.text = "MUSUH: %s" % actor.display_name.to_upper()
		desc_label.text = "%s bersiap menyerang..." % actor.display_name
		await get_tree().create_timer(0.45).timeout
		if not is_inside_tree():
			return
		var e_idx: int = engine.enemies.find(actor)
		if e_idx >= 0:
			_lunge_3d(_enemy_sprites[e_idx], 0.85)
		var hp_before: Array[int] = []
		for p: BattlerData in engine.party:
			hp_before.append(p.hp)
		var res: Dictionary = engine.run_enemy_turn(actor)
		for pi in range(engine.party.size()):
			var d: int = hp_before[pi] - engine.party[pi].hp
			if d > 0 and pi < _party_sprites.size():
				if e_idx >= 0:
					BattleVFX.play_enemy_vfx(self, actor, _enemy_sprites[e_idx].position, _party_sprites[pi].position)
				_set_party_pose(pi, "hurt", 0.5)
				_lunge_3d(_party_sprites[pi], 0.35)
				_spawn_3d_popup(_party_sprites[pi].position + Vector3(0, 1.0, 0), "-%d" % d, Color(1.0, 0.42, 0.42))
		AudioManager.play_sfx("hit", 0.08)
		_show_logs(res.get("logs", []))
		_refresh_ui()
		await get_tree().create_timer(0.55).timeout
		if is_inside_tree():
			_advance_turn()


func _render_controls(actor: BattlerData) -> void:
	_clear_cmd()
	var p_path: String = "res://assets/portraits/portrait_%s.png" % actor.portrait_id
	if ResourceLoader.exists(p_path):
		active_portrait.texture = load(p_path)
		active_portrait.visible = true

	match _ui_mode:
		UiMode.MAIN_CMD:
			desc_label.text = "%s siap beraksi. Pilih komando:" % actor.display_name
			_add_cmd_btn("ATTACK", "res://assets/ui/icons/icon_attack.png", false, func() -> void:
				AudioManager.play_sfx("ui")
				_enter_target_select(actor, actor.skills[0])
			)
			_add_cmd_btn("SKILL", "res://assets/ui/icons/icon_skill.png", false, func() -> void:
				AudioManager.play_sfx("ui")
				_ui_mode = UiMode.SKILL_LIST
				_render_controls(actor)
			)
			_add_cmd_btn("ITEM (%d)" % GameState.inventory.size(), "res://assets/ui/icons/icon_item.png", GameState.inventory.is_empty(), func() -> void:
				AudioManager.play_sfx("ui")
				_ui_mode = UiMode.ITEM_LIST
				_render_controls(actor)
			)
			_add_cmd_btn("GUARD", "res://assets/ui/icons/icon_guard.png", false, func() -> void:
				AudioManager.play_sfx("ui")
				_execute_guard(actor)
			)

		UiMode.SKILL_LIST:
			desc_label.text = "Pilih Skill (%s - %d SP):" % [actor.display_name, actor.sp]
			for s_idx in range(1, actor.skills.size()):
				var sk: SkillData = actor.skills[s_idx]
				var icon_p: String = String(ELEM_ICONS.get(sk.element, "res://assets/ui/icons/icon_skill.png"))
				var lbl: String = "%s (%dSP)" % [sk.display_name, sk.sp_cost]
				_add_cmd_btn(lbl, icon_p, actor.sp < sk.sp_cost, func() -> void:
					AudioManager.play_sfx("ui")
					_enter_target_select(actor, sk)
				)
			_add_cmd_btn("< KEMBALI", "", false, func() -> void:
				AudioManager.play_sfx("ui")
				_ui_mode = UiMode.MAIN_CMD
				_render_controls(actor)
			)

		UiMode.ITEM_LIST:
			desc_label.text = "Pilih Item Konsumsi:"
			for item_id: String in GameState.inventory.keys():
				var qty: int = int(GameState.inventory[item_id])
				if qty <= 0 or not GameState.ITEM_CATALOG.has(item_id):
					continue
				var meta: Dictionary = GameState.ITEM_CATALOG[item_id]
				var iid: String = item_id
				_add_cmd_btn("%s x%d" % [String(meta["name"]), qty], "res://assets/ui/icons/icon_item.png", false, func() -> void:
					_on_use_item(actor, iid)
				)
			_add_cmd_btn("< KEMBALI", "", false, func() -> void:
				AudioManager.play_sfx("ui")
				_ui_mode = UiMode.MAIN_CMD
				_render_controls(actor)
			)

		UiMode.TARGET_SELECT:
			if _pending_skill == null:
				return
			var target_e: BattlerData = engine.enemies[selected_enemy_idx] if selected_enemy_idx < engine.enemies.size() else null
			var aff_str: String = ""
			if target_e != null and _pending_skill.target_type == SkillData.TargetType.SINGLE_ENEMY:
				var aff: String = DamageCalc.get_affinity(target_e, _pending_skill.element)
				aff_str = " -> %s [%s]" % [target_e.display_name.split(" ")[0], aff]
			desc_label.text = "%s%s | %s" % [_pending_skill.display_name, aff_str, _pending_skill.description]
			var icon_p: String = String(ELEM_ICONS.get(_pending_skill.element, "res://assets/ui/icons/icon_attack.png"))
			_add_cmd_btn("EXECUTE!", icon_p, false, func() -> void: _execute_pending_skill(), Color(0.996, 0.906, 0.38, 1))
			_add_cmd_btn("GANTI TARGET", "", _pending_skill.target_type != SkillData.TargetType.SINGLE_ENEMY, func() -> void:
				AudioManager.play_sfx("ui")
				_cycle_enemy_target()
				_render_controls(actor)
			)
			_add_cmd_btn("< BATAL", "", false, func() -> void:
				AudioManager.play_sfx("ui")
				_pending_skill = null
				_ui_mode = UiMode.MAIN_CMD
				_cam_target_pos = CAM_DEFAULT_POS
				_cam_target_look = CAM_DEFAULT_LOOK
				_refresh_ui()
				_render_controls(actor)
			)


func _add_cmd_btn(label: String, icon_path: String, is_disabled: bool, cb: Callable, text_col: Color = Color.WHITE) -> void:
	var btn: Button = Button.new()
	btn.text = label
	btn.disabled = is_disabled
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 22)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if icon_path != "" and ResourceLoader.exists(icon_path):
		btn.icon = load(icon_path)
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if text_col != Color.WHITE:
		btn.add_theme_color_override("font_color", text_col)
	btn.pressed.connect(cb)
	cmd_grid.add_child(btn)


func _enter_target_select(actor: BattlerData, skill: SkillData) -> void:
	_pending_skill = skill
	# Self/Allies skills execute cleanly with 1 confirm step too!
	_ui_mode = UiMode.TARGET_SELECT
	if skill.target_type == SkillData.TargetType.SINGLE_ENEMY and selected_enemy_idx < _enemy_sprites.size():
		var epos: Vector3 = _enemy_sprites[selected_enemy_idx].position
		_cam_target_pos = Vector3(epos.x * 0.25, 2.85, 6.4)
		_cam_target_look = Vector3(epos.x * 0.45, 0.72, 0.0)
	_refresh_ui()
	_render_controls(actor)


func _cycle_enemy_target() -> void:
	for step in range(1, engine.enemies.size() + 1):
		var cand: int = (selected_enemy_idx + step) % engine.enemies.size()
		if engine.enemies[cand].is_alive():
			selected_enemy_idx = cand
			break
	_refresh_ui()


func _execute_guard(actor: BattlerData) -> void:
	if _busy:
		return
	_busy = true
	_clear_cmd()
	actor.is_guarding = true
	AudioManager.play_sfx("ui")
	_show_logs(["%s bertahan! (Damage masuk -50%)" % actor.display_name])
	_refresh_ui()
	await get_tree().create_timer(0.4).timeout
	if is_inside_tree():
		_advance_turn()


func _execute_pending_skill() -> void:
	if _busy or engine.current_actor == null or _pending_skill == null:
		return
	var actor: BattlerData = engine.current_actor
	var skill: SkillData = _pending_skill
	_pending_skill = null
	_busy = true
	_clear_cmd()
	baton_btn.visible = false

	var p_idx: int = engine.party.find(actor)
	if p_idx >= 0:
		var use_pose: String = "attack" if skill.sp_cost == 0 else "cast"
		_set_party_pose(p_idx, use_pose, 0.55)
		_lunge_3d(_party_sprites[p_idx], -0.95)

	var target: BattlerData = engine.enemies[selected_enemy_idx] if selected_enemy_idx < engine.enemies.size() else null
	var target_pos: Vector3 = _enemy_sprites[selected_enemy_idx].position if selected_enemy_idx < _enemy_sprites.size() else Vector3(-1.9, 0.65, 0.2)
	if p_idx >= 0:
		BattleVFX.play_skill_vfx(self, actor, skill, _party_sprites[p_idx].position, target_pos, PARTY_POS, GameState.has_flag("has_handoko"))
	if skill.target_type == SkillData.TargetType.SINGLE_ENEMY and selected_enemy_idx < _enemy_sprites.size():
		_cam_target_pos = Vector3(target_pos.x * 0.35, 2.6, 5.7)
		_cam_target_look = Vector3(target_pos.x * 0.55, 0.72, target_pos.z * 0.5)

	var hp_before: Array[int] = []
	for e: BattlerData in engine.enemies:
		hp_before.append(e.hp)

	var res: Dictionary = engine.execute_action(actor, skill, target)
	var is_one_more: bool = bool(res.get("one_more", false))

	for i in range(engine.enemies.size()):
		var diff: int = hp_before[i] - engine.enemies[i].hp
		if diff > 0 and i < _enemy_sprites.size():
			hit_particles.position = _enemy_sprites[i].position
			hit_particles.restart()
			hit_particles.emitting = true
			var pop_txt: String = "-%d%s" % [diff, " WEAK!" if is_one_more else ""]
			var pop_col: Color = Color(0.996, 0.906, 0.38) if is_one_more else Color.WHITE
			_spawn_3d_popup(_enemy_sprites[i].position + Vector3(0, 1.0, 0), pop_txt, pop_col)

	if is_one_more:
		AudioManager.play_sfx("weak")
		_show_cut_in("WEAK!! ONE MORE!!")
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


func _on_use_item(actor: BattlerData, item_id: String) -> void:
	if _busy or not GameState.consume_item(item_id):
		return
	_busy = true
	_clear_cmd()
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
	var t_idx: int = engine.party.find(target)
	if t_idx >= 0 and t_idx < _party_sprites.size():
		_spawn_3d_popup(_party_sprites[t_idx].position + Vector3(0, 1.0, 0), "+%dHP" % hp_gain if hp_gain > 0 else "+%dSP" % sp_gain, Color(0.39, 0.78, 0.3))
	_show_logs(["%s memakai %s -> %s!" % [actor.display_name, String(meta["name"]), target.display_name]])
	_refresh_ui()
	await get_tree().create_timer(0.45).timeout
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
		_ui_mode = UiMode.MAIN_CMD
		_pending_skill = null
		_render_controls(partner)
		_refresh_ui()
		banner_label.text = "BATON PASS -> %s (+%d%%!)" % [partner.display_name.to_upper(), engine.baton_stacks * 30]


func _on_keroyokan_pressed() -> void:
	if _busy and not engine.can_keroyokan():
		return
	_busy = true
	keroyokan_btn.visible = false
	baton_btn.visible = false
	_clear_cmd()
	AudioManager.play_sfx("keroyokan")
	_show_cut_in("KEROYOKAN KONTRAKAN!!")
	_cam_target_pos = Vector3(-0.6, 2.2, 4.4)
	_cam_target_look = Vector3(-1.8, 0.7, 0.2)
	for ps: Sprite3D in _party_sprites:
		_lunge_3d(ps, -2.2)
	hit_particles.position = Vector3(-1.8, 0.8, 0.2)
	hit_particles.restart()
	hit_particles.emitting = true
	var res: Dictionary = engine.execute_keroyokan()
	var dmg: int = int(res.get("damage", 0))
	for es: Sprite3D in _enemy_sprites:
		if es.visible:
			_spawn_3d_popup(es.position + Vector3(0, 1.0, 0), "-%d ALL-OUT!" % dmg, Color(0.996, 0.682, 0.204))
	_show_logs(res.get("logs", []))
	_refresh_ui()
	await get_tree().create_timer(0.85).timeout
	if is_inside_tree():
		_advance_turn()


func _spawn_3d_popup(world_pos: Vector3, text: String, col: Color) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var pt: Vector2 = cam.unproject_position(world_pos)
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.position = pt - Vector2(24, 12)
	lbl.add_theme_color_override("font_color", col)
	world_hud.add_child(lbl)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 24.0, 0.7)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.7)
	tw.chain().tween_callback(lbl.queue_free)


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
	for i in range(engine.enemies.size()):
		var e: BattlerData = engine.enemies[i]
		if i < _enemy_sprites.size():
			_enemy_sprites[i].visible = e.is_alive()
			_enemy_sprites[i].modulate = Color(1.0, 0.88, 0.5) if (i == selected_enemy_idx) else (Color(0.65, 0.65, 0.85) if e.is_down else Color.WHITE)
		if i < _enemy_huds.size():
			var badge: Label = _enemy_huds[i].get_node("Badge")
			if e.is_down:
				badge.text = "DOWN!"
				badge.add_theme_color_override("font_color", Color(0.996, 0.682, 0.204))
			elif _ui_mode == UiMode.TARGET_SELECT and _pending_skill != null and i == selected_enemy_idx:
				var aff: String = DamageCalc.get_affinity(e, _pending_skill.element)
				badge.text = "v " + aff + "!"
				badge.add_theme_color_override("font_color", Color(0.996, 0.906, 0.38) if aff == "WEAK" else Color(0.75, 0.88, 1.0))
			elif i == selected_enemy_idx:
				badge.text = "v"
				badge.add_theme_color_override("font_color", Color(0.996, 0.906, 0.38))
			else:
				badge.text = ""

	for i in range(engine.party.size()):
		if i < _party_sprites.size():
			_party_sprites[i].modulate = Color(0.45, 0.45, 0.55) if not engine.party[i].is_alive() else Color.WHITE

	# Build sleek Party HP (green) & SP (cyan) visual bar rows!
	for c: Node in party_strip.get_children():
		c.queue_free()
	for p: BattlerData in engine.party:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		var name_l: Label = Label.new()
		var mark: String = ">" if engine.current_actor == p else " "
		name_l.text = "%s%-7s" % [mark, p.display_name.left(7)]
		name_l.custom_minimum_size = Vector2(60, 0)
		if engine.current_actor == p:
			name_l.add_theme_color_override("font_color", Color(0.996, 0.906, 0.38))
		row.add_child(name_l)

		var hp_bg: ColorRect = ColorRect.new()
		hp_bg.custom_minimum_size = Vector2(46, 7)
		hp_bg.color = Color(0.06, 0.05, 0.1)
		var hp_fill: ColorRect = ColorRect.new()
		hp_fill.position = Vector2(1, 1)
		hp_fill.size = Vector2(44.0 * clampf(float(p.hp) / float(maxi(1, p.max_hp)), 0.0, 1.0), 5)
		hp_fill.color = Color(0.388, 0.78, 0.302) if p.hp * 3 > p.max_hp else Color(0.894, 0.231, 0.267)
		hp_bg.add_child(hp_fill)
		row.add_child(hp_bg)

		var sp_bg: ColorRect = ColorRect.new()
		sp_bg.custom_minimum_size = Vector2(30, 7)
		sp_bg.color = Color(0.06, 0.05, 0.1)
		var sp_fill: ColorRect = ColorRect.new()
		sp_fill.position = Vector2(1, 1)
		sp_fill.size = Vector2(28.0 * clampf(float(p.sp) / float(maxi(1, p.max_sp)), 0.0, 1.0), 5)
		sp_fill.color = Color(0.0, 0.6, 0.86)
		sp_bg.add_child(sp_fill)
		row.add_child(sp_bg)

		party_strip.add_child(row)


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


func _clear_cmd() -> void:
	for c: Node in cmd_grid.get_children():
		c.queue_free()


func _show_result(victory: bool) -> void:
	_clear_cmd()
	keroyokan_btn.visible = false
	baton_btn.visible = false
	result_panel.visible = true
	if victory:
		AudioManager.play_sfx("weak")
		for pi in range(engine.party.size()):
			if engine.party[pi].is_alive():
				_set_party_pose(pi, "victory", 10.0)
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
