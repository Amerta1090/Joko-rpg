extends Control

## Real Side-View JRPG Battle Stage (FF6 / Sea of Stars / Persona style) for 480x270 Android.

const ENEMY_SLOTS: Array = [
	Vector2(66, 114),
	Vector2(138, 134),
	Vector2(76, 152),
]

const PARTY_SLOTS: Array = [
	Vector2(318, 108),
	Vector2(354, 124),
	Vector2(390, 140),
	Vector2(426, 154),
]

@onready var stage_layer: Control = %StageLayer
@onready var banner_label: Label = %BannerLabel
@onready var log_label: Label = %LogLabel
@onready var party_strip: VBoxContainer = %PartyStrip
@onready var active_portrait: TextureRect = %ActivePortrait
@onready var skills_grid: GridContainer = %SkillsGrid
@onready var keroyokan_btn: Button = %KeroyokanBtn
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_label: Label = %ResultLabel
@onready var return_btn: Button = %ReturnBtn

var engine: CombatEngine = CombatEngine.new()
var selected_enemy_idx: int = 0
var _busy: bool = false
var _encounter_id: String = "tukang_sayur"
var _showing_items: bool = false
var _enemy_nodes: Array[Control] = []
var _party_nodes: Array[Control] = []
var _hit_shader: Shader = preload("res://assets/shaders/hit_flash.gdshader")


func _ready() -> void:
	result_panel.visible = false
	keroyokan_btn.visible = false
	keroyokan_btn.pressed.connect(_on_keroyokan_pressed)
	return_btn.pressed.connect(_on_return_pressed)

	_encounter_id = GameState.pending_encounter_id
	engine.setup(BattleRoster.create_party(GameState.has_flag("has_handoko")), BattleRoster.create_encounter(_encounter_id))
	_build_stage_actors()
	AudioManager.play_bgm("battle")
	if _encounter_id == "tukang_sayur":
		AudioManager.play_sfx("bell_sayur")
		log_label.text = "TING-TONG! Tukang Sayur Bel Pagi & geng gang menghadang!"
	elif _encounter_id == "bike_thief":
		AudioManager.play_sfx("weak")
		log_label.text = "BOSS CH.1: Phantom Bike Thief membawa kabur sepeda Jeremy!"
	else:
		log_label.text = "Musuh gang malam menghadang!"
	_advance_turn()


func _build_stage_actors() -> void:
	for c: Node in stage_layer.get_children():
		c.queue_free()
	_enemy_nodes.clear()
	_party_nodes.clear()

	# Spawn enemies on left ground with tap-to-target, HP bar, shadow & pointer
	for i in range(engine.enemies.size()):
		var e: BattlerData = engine.enemies[i]
		var slot: Vector2 = ENEMY_SLOTS[i % ENEMY_SLOTS.size()]
		var holder: Control = Control.new()
		holder.position = slot
		holder.custom_minimum_size = Vector2(56, 56)

		var shadow: ColorRect = ColorRect.new()
		shadow.color = Color(0.05, 0.04, 0.09, 0.55)
		shadow.position = Vector2(8, 42)
		shadow.size = Vector2(36, 7)
		holder.add_child(shadow)

		var spr: TextureRect = TextureRect.new()
		spr.name = "Sprite"
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(4, 4)
		spr.custom_minimum_size = Vector2(44, 44)
		spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(e.sprite_path):
			spr.texture = load(e.sprite_path)
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = _hit_shader
		spr.material = mat
		holder.add_child(spr)

		var ptr: Label = Label.new()
		ptr.name = "Pointer"
		ptr.text = "v"
		ptr.position = Vector2(20, -16)
		ptr.add_theme_color_override("font_color", Color(0.996, 0.906, 0.38, 1))
		holder.add_child(ptr)

		var hp_bar: ProgressBar = ProgressBar.new()
		hp_bar.name = "HpBar"
		hp_bar.position = Vector2(2, -4)
		hp_bar.size = Vector2(48, 5)
		hp_bar.show_percentage = false
		hp_bar.max_value = e.max_hp
		hp_bar.value = e.hp
		var fill: StyleBoxFlat = StyleBoxFlat.new()
		fill.bg_color = Color(0.894, 0.231, 0.267, 1)
		hp_bar.add_theme_stylebox_override("fill", fill)
		holder.add_child(hp_bar)

		var tag: Label = Label.new()
		tag.name = "Tag"
		tag.position = Vector2(-10, 48)
		tag.size = Vector2(76, 12)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.text = e.display_name.split(" ")[0]
		holder.add_child(tag)

		var tap: Button = Button.new()
		tap.name = "TapArea"
		tap.position = Vector2(0, 0)
		tap.size = Vector2(52, 52)
		tap.flat = true
		var idx: int = i
		tap.pressed.connect(func() -> void:
			if engine.enemies[idx].is_alive():
				AudioManager.play_sfx("ui")
				selected_enemy_idx = idx
				_refresh_arena()
		)
		holder.add_child(tap)

		stage_layer.add_child(holder)
		_enemy_nodes.append(holder)

	# Spawn 4 MCs on right ground in FF6 diagonal formation facing left
	for i in range(engine.party.size()):
		var p: BattlerData = engine.party[i]
		var slot: Vector2 = PARTY_SLOTS[i % PARTY_SLOTS.size()]
		var holder: Control = Control.new()
		holder.position = slot

		var shadow: ColorRect = ColorRect.new()
		shadow.color = Color(0.05, 0.04, 0.09, 0.55)
		shadow.position = Vector2(4, 34)
		shadow.size = Vector2(24, 6)
		holder.add_child(shadow)

		var spr: TextureRect = TextureRect.new()
		spr.name = "Sprite"
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0, 0)
		spr.custom_minimum_size = Vector2(28, 40)
		spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		spr.flip_h = true
		if ResourceLoader.exists(p.sprite_path):
			spr.texture = load(p.sprite_path)
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = _hit_shader
		spr.material = mat
		holder.add_child(spr)

		var active_ptr: Label = Label.new()
		active_ptr.name = "ActivePtr"
		active_ptr.text = "v"
		active_ptr.position = Vector2(10, -12)
		active_ptr.add_theme_color_override("font_color", Color(0.173, 0.91, 0.96, 1))
		holder.add_child(active_ptr)

		stage_layer.add_child(holder)
		_party_nodes.append(holder)


func _advance_turn() -> void:
	_showing_items = false
	_refresh_arena()
	if engine.is_victory():
		_show_result(true)
		return
	if engine.is_defeat():
		_show_result(false)
		return

	keroyokan_btn.visible = engine.can_keroyokan()
	var actor: BattlerData = engine.next_turn()
	if actor == null:
		return

	_ensure_valid_enemy_target()
	_refresh_arena()

	if actor.is_player:
		_busy = false
		_render_player_controls(actor)
		var one_more_tag: String = " [ONE MORE!]" if engine.one_more_pending else ""
		banner_label.text = "GILIRAN: %s%s" % [actor.display_name.to_upper(), one_more_tag]
	else:
		_busy = true
		_clear_skills()
		banner_label.text = "MUSUH: %s" % actor.display_name.to_upper()
		await get_tree().create_timer(0.45).timeout
		if not is_inside_tree():
			return
		var e_idx: int = engine.enemies.find(actor)
		if e_idx >= 0:
			_lunge_node(_enemy_nodes[e_idx], 16.0)
		var res: Dictionary = engine.run_enemy_turn(actor)
		AudioManager.play_sfx("hit", 0.08)
		_shake_screen(3.0, 0.14)
		_show_logs(res.get("logs", []))
		_refresh_arena()
		await get_tree().create_timer(0.55).timeout
		if is_inside_tree():
			_advance_turn()


func _render_player_controls(actor: BattlerData) -> void:
	_clear_skills()
	var p_path: String = "res://assets/portraits/portrait_%s.png" % actor.portrait_id
	if ResourceLoader.exists(p_path):
		active_portrait.texture = load(p_path)
		active_portrait.visible = true
	else:
		active_portrait.visible = false

	if _showing_items:
		for item_id: String in GameState.inventory.keys():
			var qty: int = int(GameState.inventory[item_id])
			if qty <= 0 or not GameState.ITEM_CATALOG.has(item_id):
				continue
			var meta: Dictionary = GameState.ITEM_CATALOG[item_id]
			var btn: Button = Button.new()
			btn.text = "%s x%d" % [String(meta["name"]), qty]
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.custom_minimum_size = Vector2(0, 24)
			var iid: String = item_id
			btn.pressed.connect(func() -> void: _on_use_item(actor, iid))
			skills_grid.add_child(btn)
		var back_btn: Button = Button.new()
		back_btn.text = "< Kembali"
		back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		back_btn.custom_minimum_size = Vector2(0, 24)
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
		btn.custom_minimum_size = Vector2(0, 24)
		btn.pressed.connect(func() -> void: _on_skill_pressed(actor, skill))
		skills_grid.add_child(btn)

	var item_btn: Button = Button.new()
	item_btn.text = "Item (%d)" % GameState.inventory.size()
	item_btn.disabled = GameState.inventory.is_empty()
	item_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item_btn.custom_minimum_size = Vector2(0, 24)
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
	var t_idx: int = engine.party.find(target)
	if t_idx >= 0:
		_spawn_popup(_party_nodes[t_idx].position + Vector2(0, -10), "+%dHP" % hp_gain if hp_gain > 0 else "+%dSP" % sp_gain, Color(0.39, 0.78, 0.3, 1))
	_show_logs(["%s pakai %s -> %s!" % [actor.display_name, String(meta["name"]), target.display_name]])
	_refresh_arena()
	await get_tree().create_timer(0.5).timeout
	if is_inside_tree():
		_advance_turn()


func _on_skill_pressed(actor: BattlerData, skill: SkillData) -> void:
	if _busy:
		return
	_busy = true
	_clear_skills()
	var p_idx: int = engine.party.find(actor)
	if p_idx >= 0:
		_lunge_node(_party_nodes[p_idx], -18.0)

	var target: BattlerData = engine.enemies[selected_enemy_idx] if selected_enemy_idx < engine.enemies.size() else null
	var hp_before: Array[int] = []
	for e: BattlerData in engine.enemies:
		hp_before.append(e.hp)

	var res: Dictionary = engine.execute_action(actor, skill, target)
	var is_one_more: bool = bool(res.get("one_more", false))

	for i in range(engine.enemies.size()):
		var diff: int = hp_before[i] - engine.enemies[i].hp
		if diff > 0 and i < _enemy_nodes.size():
			_flash_node(_enemy_nodes[i])
			var pop_txt: String = "-%d%s" % [diff, " WEAK!" if is_one_more else ""]
			var pop_col: Color = Color(0.996, 0.906, 0.38, 1) if is_one_more else Color(1, 0.96, 0.96, 1)
			_spawn_popup(_enemy_nodes[i].position + Vector2(6, -12), pop_txt, pop_col)

	if is_one_more:
		AudioManager.play_sfx("weak")
		_shake_screen(5.0, 0.18)
	else:
		AudioManager.play_sfx("hit", 0.08)
		_shake_screen(2.5, 0.12)

	_show_logs(res.get("logs", []))
	_refresh_arena()
	keroyokan_btn.visible = engine.can_keroyokan()
	if engine.can_keroyokan():
		_busy = false
		return
	await get_tree().create_timer(0.5).timeout
	if is_inside_tree():
		_advance_turn()


func _on_keroyokan_pressed() -> void:
	if _busy and not engine.can_keroyokan():
		return
	_busy = true
	keroyokan_btn.visible = false
	_clear_skills()
	AudioManager.play_sfx("keroyokan")
	_shake_screen(8.0, 0.35)
	for pn: Control in _party_nodes:
		_lunge_node(pn, -28.0)
	var res: Dictionary = engine.execute_keroyokan()
	var dmg: int = int(res.get("damage", 0))
	for i in range(_enemy_nodes.size()):
		_flash_node(_enemy_nodes[i])
		_spawn_popup(_enemy_nodes[i].position + Vector2(0, -14), "-%d ALL-OUT!" % dmg, Color(0.996, 0.682, 0.204, 1))
	_show_logs(res.get("logs", []))
	_refresh_arena()
	await get_tree().create_timer(0.85).timeout
	if is_inside_tree():
		_advance_turn()


func _lunge_node(node: Control, dx: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var orig_x: float = node.position.x
	var tw: Tween = create_tween()
	tw.tween_property(node, "position:x", orig_x + dx, 0.08)
	tw.tween_property(node, "position:x", orig_x, 0.12)


func _flash_node(node: Control) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var spr: TextureRect = node.get_node_or_null("Sprite")
	if spr == null or spr.material == null:
		return
	var mat: ShaderMaterial = spr.material as ShaderMaterial
	mat.set_shader_parameter("flash_amount", 1.0)
	var tw: Tween = create_tween()
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("flash_amount", v), 1.0, 0.0, 0.18)


func _spawn_popup(pos: Vector2, text: String, col: Color) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.position = pos
	lbl.add_theme_color_override("font_color", col)
	stage_layer.add_child(lbl)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", pos.y - 22.0, 0.65)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.65)
	tw.chain().tween_callback(lbl.queue_free)


func _shake_screen(strength: float, duration: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var tw: Tween = create_tween()
	for i in range(4):
		var off: Vector2 = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		tw.tween_property(self, "position", off, duration / 4.0)
	tw.tween_property(self, "position", Vector2.ZERO, 0.04)


func _refresh_arena() -> void:
	for i in range(engine.enemies.size()):
		if i >= _enemy_nodes.size():
			continue
		var e: BattlerData = engine.enemies[i]
		var holder: Control = _enemy_nodes[i]
		holder.visible = e.is_alive()
		if not e.is_alive():
			continue
		var bar: ProgressBar = holder.get_node("HpBar")
		bar.value = e.hp
		var ptr: Label = holder.get_node("Pointer")
		ptr.visible = (i == selected_enemy_idx)
		var tag: Label = holder.get_node("Tag")
		var status: String = " DOWN!" if e.is_down else (" " + _weakness_hint(e) if e.analyzed else "")
		tag.text = e.display_name.split(" ")[0] + status

	for i in range(engine.party.size()):
		if i >= _party_nodes.size():
			continue
		var p: BattlerData = engine.party[i]
		var holder: Control = _party_nodes[i]
		holder.modulate = Color(0.45, 0.45, 0.55, 0.7) if not p.is_alive() else Color.WHITE
		var ptr: Label = holder.get_node("ActivePtr")
		ptr.visible = (engine.current_actor == p)

	for child: Node in party_strip.get_children():
		child.queue_free()
	for p: BattlerData in engine.party:
		var lbl: Label = Label.new()
		var mark: String = ">" if engine.current_actor == p else " "
		var st: String = " DIEM" if p.agung_diem_mode else (" KRUNG" if p.taunt_turns > 0 else (" GRD" if p.is_guarding else ""))
		lbl.text = "%s%-7s %3dHP %2dSP%s" % [mark, p.display_name, p.hp, p.sp, st]
		if engine.current_actor == p:
			lbl.add_theme_color_override("font_color", Color(0.996, 0.906, 0.38, 1))
		party_strip.add_child(lbl)


func _weakness_hint(e: BattlerData) -> String:
	var weaks: Array[String] = []
	for elem in e.affinities.keys():
		if String(e.affinities[elem]) == "WEAK":
			weaks.append(String(SkillData.ELEMENT_LABELS[int(elem)]))
	return "W:" + ",".join(weaks) if not weaks.is_empty() else ""


func _ensure_valid_enemy_target() -> void:
	if selected_enemy_idx < engine.enemies.size() and engine.enemies[selected_enemy_idx].is_alive():
		return
	for i in range(engine.enemies.size()):
		if engine.enemies[i].is_alive():
			selected_enemy_idx = i
			return


func _show_logs(logs: Array) -> void:
	if logs.is_empty():
		return
	log_label.text = " | ".join(logs.slice(maxi(0, logs.size() - 2)))


func _clear_skills() -> void:
	for child: Node in skills_grid.get_children():
		child.queue_free()


func _show_result(victory: bool) -> void:
	_clear_skills()
	keroyokan_btn.visible = false
	result_panel.visible = true
	if victory:
		AudioManager.play_sfx("weak")
		var rw: Dictionary = engine.total_rewards()
		GameState.rupiah_gold += int(rw["rpg"])
		GameState.total_xp += int(rw["xp"])
		var story_note: String = ""
		if _encounter_id == "tukang_sayur" and GameState.ch1_stage == 0:
			GameState.ch1_stage = 1
			story_note = "\nTukang Sayur kabur! Balik ke Kasur Garasi untuk tidur."
		elif _encounter_id == "bike_thief" and GameState.ch1_stage == 3:
			GameState.ch1_stage = 4
			GameState.set_flag("has_handoko", true)
			story_note = "\nPencuri kabur ke arah rumah Pak Joko! Majid dapat HANDOKO (CH.1 CLEAR!)"
		SaveManager.save_slot(1)
		result_label.text = "MENANG!!\n+%d XP | +%d RpG%s" % [int(rw["xp"]), int(rw["rpg"]), story_note]
	else:
		result_label.text = "KALAH...\nSemua anak kontrakan pingsan. Coba lagi!"


func _on_return_pressed() -> void:
	AudioManager.play_sfx("ui")
	SceneRouter.goto_scene(GameState.battle_return_scene)
