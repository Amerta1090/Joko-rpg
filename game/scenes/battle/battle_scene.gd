extends Control

## Touch-first Side-View Persona-Style Battle Scene (480x270 Landscape).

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


func _ready() -> void:
	result_panel.visible = false
	keroyokan_btn.visible = false
	keroyokan_btn.pressed.connect(_on_keroyokan_pressed)
	return_btn.pressed.connect(_on_return_pressed)

	engine.setup(BattleRoster.create_party(), BattleRoster.create_tukang_sayur_encounter())
	log_label.text = "Tukang Sayur Bel Pagi & geng gang menghadang!"
	_advance_turn()


func _advance_turn() -> void:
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
		await get_tree().create_timer(0.55).timeout
		if not is_inside_tree():
			return
		var res: Dictionary = engine.run_enemy_turn(actor)
		_show_logs(res.get("logs", []))
		_refresh_arena()
		await get_tree().create_timer(0.65).timeout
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

	for skill: SkillData in actor.skills:
		var btn: Button = Button.new()
		var cost_txt: String = " (%d SP)" % skill.sp_cost if skill.sp_cost > 0 else ""
		btn.text = "%s%s" % [skill.display_name, cost_txt]
		btn.disabled = actor.sp < skill.sp_cost
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(90, 34)
		btn.pressed.connect(func() -> void: _on_skill_pressed(actor, skill))
		skills_box.add_child(btn)


func _on_skill_pressed(actor: BattlerData, skill: SkillData) -> void:
	if _busy:
		return
	_busy = true
	_clear_skills()
	var target: BattlerData = engine.enemies[selected_enemy_idx] if selected_enemy_idx < engine.enemies.size() else null
	var res: Dictionary = engine.execute_action(actor, skill, target)
	_show_logs(res.get("logs", []))
	_refresh_arena()
	keroyokan_btn.visible = engine.can_keroyokan()
	if engine.can_keroyokan():
		_busy = false
		return
	await get_tree().create_timer(0.55).timeout
	if is_inside_tree():
		_advance_turn()


func _on_keroyokan_pressed() -> void:
	if _busy and not engine.can_keroyokan():
		return
	_busy = true
	keroyokan_btn.visible = false
	_clear_skills()
	var res: Dictionary = engine.execute_keroyokan()
	_show_logs(res.get("logs", []))
	_refresh_arena()
	await get_tree().create_timer(0.85).timeout
	if is_inside_tree():
		_advance_turn()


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
		btn.text = "%s%s  HP %d/%d%s" % [prefix, e.display_name, e.hp, e.max_hp, status]
		btn.disabled = not e.is_alive()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(210, 34)
		if ResourceLoader.exists(e.sprite_path):
			btn.icon = load(e.sprite_path)
			btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var idx: int = i
		btn.pressed.connect(func() -> void:
			selected_enemy_idx = idx
			_refresh_arena()
		)
		enemies_box.add_child(btn)

	for child: Node in party_box.get_children():
		child.queue_free()
	for p: BattlerData in engine.party:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var spr: TextureRect = TextureRect.new()
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.custom_minimum_size = Vector2(20, 28)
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
	return "[WEAK:" + ",".join(weaks) + "]" if not weaks.is_empty() else ""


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
		var rw: Dictionary = engine.total_rewards()
		GameState.rupiah_gold += int(rw["rpg"])
		result_label.text = "MENANG!!\nTukang Sayur & Geng Gang K.O.!\n+%d XP | +%d RpG" % [int(rw["xp"]), int(rw["rpg"])]
	else:
		result_label.text = "KALAH...\nSemua anak kontrakan pingsan. Coba lagi!"


func _on_return_pressed() -> void:
	SceneRouter.goto_scene("res://scenes/overworld/kontrakan.tscn")
