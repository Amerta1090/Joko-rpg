extends Control

## Touch-first Side-View Persona-Style Battle Scene with Items, Hit-Stop, Screen Shake & SFX.

@onready var banner_label: Label = %BannerLabel
@onready var log_label: Label = %LogLabel
@onready var enemies_box: VBoxContainer = %EnemiesBox
@onready var party_box: VBoxContainer = %PartyBox
@onready var active_portrait: TextureRect = %ActivePortrait
@onready var active_name: Label = %ActiveName
@onready var skills_box: HBoxContainer = %SkillsBox
@onready var keroyokan_btn: Button = %KeroyokanBtn
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_label: Label = %ResultLabel
@onready var return_btn: Button = %ReturnBtn

var engine: CombatEngine = CombatEngine.new()
var selected_enemy_idx: int = 0
var _busy: bool = false
var _encounter_id: String = "tukang_sayur"
var _showing_items: bool = false


func _ready() -> void:
	result_panel.visible = false
	keroyokan_btn.visible = false
	keroyokan_btn.pressed.connect(_on_keroyokan_pressed)
	return_btn.pressed.connect(_on_return_pressed)

	_encounter_id = GameState.pending_encounter_id
	engine.setup(BattleRoster.create_party(GameState.has_flag("has_handoko")), BattleRoster.create_encounter(_encounter_id))
	AudioManager.play_bgm("battle")
	if _encounter_id == "tukang_sayur":
		AudioManager.play_sfx("bell_sayur")
		log_label.text = "TING-TONG! Tukang Sayur Bel Pagi menghadang!"
	elif _encounter_id == "bike_thief":
		AudioManager.play_sfx("weak")
		log_label.text = "BOSS CH.1: Phantom Bike Thief membawa kabur Jeremy!"
	else:
		log_label.text = "Musuh gang malam menghadang!"
	_advance_turn()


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
		banner_label.text = "Giliran: %s%s" % [actor.display_name, one_more_tag]
	else:
		_busy = true
		_clear_skills()
		banner_label.text = "Giliran Musuh: %s" % actor.display_name
		await get_tree().create_timer(0.5).timeout
		if not is_inside_tree():
			return
		var res: Dictionary = engine.run_enemy_turn(actor)
		AudioManager.play_sfx("hit", 0.08)
		_shake_screen(3.0, 0.14)
		_show_logs(res.get("logs", []))
		_refresh_arena()
		await get_tree().create_timer(0.6).timeout
		if is_inside_tree():
			_advance_turn()


func _render_player_controls(actor: BattlerData) -> void:
	_clear_skills()
	active_name.text = "%s\nHP %d/%d\nSP %d/%d" % [actor.display_name, actor.hp, actor.max_hp, actor.sp, actor.max_sp]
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
			btn.text = "%s (x%d)" % [String(meta["name"]), qty]
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.custom_minimum_size = Vector2(72, 32)
			var iid: String = item_id
			btn.pressed.connect(func() -> void: _on_use_item(actor, iid))
			skills_box.add_child(btn)
		var back_btn: Button = Button.new()
		back_btn.text = "Kembali"
		back_btn.custom_minimum_size = Vector2(56, 32)
		back_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui")
			_showing_items = false
			_render_player_controls(actor)
		)
		skills_box.add_child(back_btn)
		return

	for skill: SkillData in actor.skills:
		var btn: Button = Button.new()
		var cost_txt: String = " (%dSP)" % skill.sp_cost if skill.sp_cost > 0 else ""
		btn.text = "%s%s" % [skill.display_name, cost_txt]
		btn.disabled = actor.sp < skill.sp_cost
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(76, 32)
		btn.pressed.connect(func() -> void: _on_skill_pressed(actor, skill))
		skills_box.add_child(btn)

	var item_btn: Button = Button.new()
	item_btn.text = "Item"
	item_btn.disabled = GameState.inventory.is_empty()
	item_btn.custom_minimum_size = Vector2(46, 32)
	item_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui")
		_showing_items = true
		_render_player_controls(actor)
	)
	skills_box.add_child(item_btn)


func _on_use_item(actor: BattlerData, item_id: String) -> void:
	if _busy or not GameState.consume_item(item_id):
		return
	_busy = true
	_clear_skills()
	AudioManager.play_sfx("ui")
	var meta: Dictionary = GameState.ITEM_CATALOG[item_id]
	var mult: float = 1.30 if actor.id == "majid" else 1.0  # Majid Keranjang Relik bonus!
	var hp_gain: int = int(round(float(meta["hp"]) * mult))
	var sp_gain: int = int(round(float(meta["sp"]) * mult))
	# Heal most injured living ally
	var target: BattlerData = actor
	for p: BattlerData in engine.party:
		if p.is_alive() and (float(p.hp) / float(p.max_hp)) < (float(target.hp) / float(target.max_hp)):
			target = p
	target.hp = mini(target.max_hp, target.hp + hp_gain)
	target.sp = mini(target.max_sp, target.sp + sp_gain)
	var bonus_txt: String = " [Keranjang Relik +30%!]" if actor.id == "majid" else ""
	_show_logs(["%s memberi %s ke %s! (+%d HP, +%d SP)%s" % [actor.display_name, String(meta["name"]), target.display_name, hp_gain, sp_gain, bonus_txt]])
	_refresh_arena()
	await get_tree().create_timer(0.55).timeout
	if is_inside_tree():
		_advance_turn()


func _on_skill_pressed(actor: BattlerData, skill: SkillData) -> void:
	if _busy:
		return
	_busy = true
	_clear_skills()
	var target: BattlerData = engine.enemies[selected_enemy_idx] if selected_enemy_idx < engine.enemies.size() else null
	var res: Dictionary = engine.execute_action(actor, skill, target)
	if bool(res.get("one_more", false)):
		AudioManager.play_sfx("weak")
		_shake_screen(5.0, 0.20)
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
	var res: Dictionary = engine.execute_keroyokan()
	_show_logs(res.get("logs", []))
	_refresh_arena()
	await get_tree().create_timer(0.85).timeout
	if is_inside_tree():
		_advance_turn()


func _shake_screen(strength: float, duration: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var tw: Tween = create_tween()
	var steps: int = 4
	for i in range(steps):
		var off: Vector2 = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		tw.tween_property(self, "position", off, duration / float(steps))
	tw.tween_property(self, "position", Vector2.ZERO, 0.04)


func _refresh_arena() -> void:
	for child: Node in enemies_box.get_children():
		child.queue_free()
	for i in range(engine.enemies.size()):
		var e: BattlerData = engine.enemies[i]
		var btn: Button = Button.new()
		var prefix: String = "> " if (i == selected_enemy_idx and e.is_alive()) else "  "
		var status: String = ""
		if not e.is_alive():
			status = " [KO]"
		elif e.is_down:
			status = " [DOWN!]"
		elif e.analyzed:
			status = " " + _weakness_hint(e)
		btn.text = "%s%s HP:%d/%d%s" % [prefix, e.display_name, e.hp, e.max_hp, status]
		btn.disabled = not e.is_alive()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(205, 34)
		if ResourceLoader.exists(e.sprite_path):
			btn.icon = load(e.sprite_path)
			btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var idx: int = i
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui")
			selected_enemy_idx = idx
			_refresh_arena()
		)
		enemies_box.add_child(btn)

	for child: Node in party_box.get_children():
		child.queue_free()
	for p: BattlerData in engine.party:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		var spr: TextureRect = TextureRect.new()
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.custom_minimum_size = Vector2(18, 26)
		spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(p.sprite_path):
			spr.texture = load(p.sprite_path)
		var badge: String = ""
		if p.agung_diem_mode:
			badge = " [DIEM!]"
		elif p.taunt_turns > 0:
			badge = " [KRUNGU!]"
		elif p.is_guarding:
			badge = " [GUARD]"
		elif not p.is_alive():
			badge = " [KO]"
		var active_mark: String = "* " if engine.current_actor == p else ""
		var lbl: Label = Label.new()
		lbl.text = "%s%s HP:%d/%d SP:%d%s" % [active_mark, p.display_name, p.hp, p.max_hp, p.sp, badge]
		row.add_child(spr)
		row.add_child(lbl)
		party_box.add_child(row)


func _weakness_hint(e: BattlerData) -> String:
	var weaks: Array[String] = []
	for elem in e.affinities.keys():
		if String(e.affinities[elem]) == "WEAK":
			weaks.append(String(SkillData.ELEMENT_LABELS[int(elem)]))
	return "[W:" + ",".join(weaks) + "]" if not weaks.is_empty() else ""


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
	log_label.text = "\n".join(logs.slice(maxi(0, logs.size() - 2)))


func _clear_skills() -> void:
	for child: Node in skills_box.get_children():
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
			story_note = "\nPencuri kabur ke arah rumah Pak Joko! Majid dapat sepeda HANDOKO (CH.1 CLEAR!)"
		SaveManager.save_slot(1)
		result_label.text = "MENANG!!\n+%d XP | +%d RpG%s" % [int(rw["xp"]), int(rw["rpg"]), story_note]
	else:
		result_label.text = "KALAH...\nSemua anak kontrakan pingsan. Coba lagi!"


func _on_return_pressed() -> void:
	AudioManager.play_sfx("ui")
	SceneRouter.goto_scene(GameState.battle_return_scene)
