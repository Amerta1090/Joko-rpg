extends SceneTree

## Headless smoke/unit test runner:
##   godot --headless --path game --script res://tests/run_tests.gd

var _failures: int = 0


func _init() -> void:
	call_deferred("_run_all")


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		push_error("FAIL: " + msg)
		printerr("FAIL: " + msg)
		_failures += 1
	else:
		print("PASS: " + msg)


func _run_all() -> void:
	print("=== Joko Kanthil Headless Tests ===")
	_test_autoloads_and_time()
	_test_save_load_roundtrip()
	_test_boot_scene_loads()
	_test_combat_engine()
	if _failures > 0:
		printerr("Tests failed: %d" % _failures)
		quit(1)
	else:
		print("All tests passed!")
		quit(0)


func _test_autoloads_and_time() -> void:
	var gs: Node = root.get_node_or_null("GameState")
	var tm: Node = root.get_node_or_null("TimeManager")
	_assert(gs != null, "GameState autoload loaded")
	_assert(tm != null, "TimeManager autoload loaded")
	if tm == null:
		return
	var start_day: int = tm.day
	for i in range(4):
		tm.advance_phase()
	_assert(tm.day == start_day + 1, "4 phase advances increment day by 1")
	_assert(tm.current_phase == tm.Phase.SUBUH_PAGI, "Cycle wraps to SUBUH_PAGI")


func _test_save_load_roundtrip() -> void:
	var gs: Node = root.get_node_or_null("GameState")
	var tm: Node = root.get_node_or_null("TimeManager")
	var sm: Node = root.get_node_or_null("SaveManager")
	if gs == null or tm == null or sm == null:
		_assert(false, "SaveManager/GameState/TimeManager available")
		return
	gs.chapter = 2
	gs.rupiah_gold = 77700
	gs.set_flag("jeremy_stolen", true)
	tm.day = 5
	var err_save: Error = sm.save_slot(99)
	_assert(err_save == OK, "SaveManager.save_slot(99) succeeds")

	gs.chapter = 1
	gs.rupiah_gold = 0
	gs.set_flag("jeremy_stolen", false)
	tm.day = 1

	var err_load: Error = sm.load_slot(99)
	_assert(err_load == OK, "SaveManager.load_slot(99) succeeds")
	_assert(gs.chapter == 2 and gs.rupiah_gold == 77700, "GameState restored from save")
	_assert(gs.has_flag("jeremy_stolen"), "Story flag restored from save")
	_assert(tm.day == 5 and tm.is_jumat(), "TimeManager day & Jumat flag restored")


func _test_boot_scene_loads() -> void:
	for path: String in [
		"res://scenes/ui/title_screen.tscn",
		"res://scenes/ui/title_screen_25d.tscn",
		"res://scenes/ui/boot_test.tscn",
		"res://scenes/ui/dialogue_box.tscn",
		"res://scenes/ui/touch_controls.tscn",
		"res://scenes/ui/world_map.tscn",
		"res://scenes/overworld/kontrakan.tscn",
		"res://scenes/overworld/kontrakan_25d.tscn",
		"res://scenes/overworld/soto_simbok.tscn",
		"res://scenes/dungeons/ch1_alley.tscn",
		"res://scenes/battle/battle_scene.tscn",
		"res://scenes/battle/battle_scene_25d.tscn",
	]:
		var packed: PackedScene = load(path)
		_assert(packed != null, "%s loads cleanly" % path)
		if packed != null:
			var inst: Node = packed.instantiate()
			_assert(inst != null, "%s instantiates" % path)
			inst.free()


func _test_combat_engine() -> void:
	var eng: CombatEngine = CombatEngine.new()
	var party: Array[BattlerData] = BattleRoster.create_party()
	var enemies: Array[BattlerData] = BattleRoster.create_tukang_sayur_encounter()
	eng.setup(party, enemies, 42)

	var majid: BattlerData = party[0]
	var khoirul: BattlerData = party[1]
	var aan: BattlerData = party[2]
	var agung: BattlerData = party[3]
	var tukang: BattlerData = enemies[0]
	var kucing: BattlerData = enemies[1]
	var lampu: BattlerData = enemies[2]

	# 1. Weakness hit triggers DOWN & ONE MORE!
	var res1: Dictionary = eng.execute_action(aan, aan.skills[1], tukang, true)  # Murka Bel Pagi (RESOLVE)
	_assert(res1["ok"] and res1["one_more"] and tukang.is_down, "Aan RESOLVE weakness triggers DOWN + ONE MORE on Tukang Sayur")

	# 2. Down remaining 2 enemies -> unlocks KEROYOKAN KONTRAKAN!
	eng.execute_action(khoirul, khoirul.skills[1], kucing, true)  # STRIDE weak
	eng.execute_action(majid, majid.skills[1], lampu, true)       # CODE weak + Analyze
	_assert(lampu.analyzed, "Majid Asdos Lecture analyzes enemy")
	_assert(eng.can_keroyokan(), "All 3 enemies DOWN unlocks KEROYOKAN KONTRAKAN")

	# 3. Execute KEROYOKAN KONTRAKAN
	var hp_before: int = tukang.hp
	var kres: Dictionary = eng.execute_keroyokan()
	_assert(kres["ok"] and tukang.hp < hp_before, "KEROYOKAN KONTRAKAN deals massive AoE damage")

	# 4. Agung Mood Swing Stance boosts damage
	var dmg_normal: int = int(DamageCalc.compute_attack(agung, tukang, agung.skills[0], 0.99, 0.99)["damage"])
	eng.execute_action(agung, agung.skills[2], agung, true)  # Toggle Diem Marah
	var dmg_diem: int = int(DamageCalc.compute_attack(agung, tukang, agung.skills[0], 0.99, 0.99)["damage"])
	_assert(agung.agung_diem_mode and dmg_diem > dmg_normal, "Agung Mode Diem Marah boosts attack damage")

	# 5. Khoirul Stamina Puasa boosts AGI/Evasion when HP < 50%
	var agi_full: int = khoirul.effective_agi()
	khoirul.hp = 40
	_assert(khoirul.effective_agi() > agi_full, "Khoirul Stamina Puasa boosts AGI below 50% HP")

	# 6. Shop & Item system + Bike Thief Boss encounter
	var gs: Node = root.get_node_or_null("GameState")
	gs.rupiah_gold = 20000
	_assert(gs.buy_item("soto_simbok"), "GameState.buy_item('soto_simbok') succeeds")
	_assert(gs.rupiah_gold == 8000, "RpG deducted accurately after buying Soto Simbok")
	_assert(gs.consume_item("soto_simbok"), "GameState.consume_item succeeds")
	var boss_enc: Array[BattlerData] = BattleRoster.create_encounter("bike_thief")
	_assert(boss_enc.size() == 2 and boss_enc[0].id == "bike_thief", "Phantom Bike Thief Boss encounter builds cleanly")

	# 7. Baton Pass ("OPER KE TEMAN!") + Level-Up & Funny Relic Loot Drops
	eng.one_more_pending = true
	_assert(eng.baton_pass(khoirul) and eng.baton_stacks == 1, "Baton Pass transfers extra turn with +30% stack")
	var rw: Dictionary = gs.grant_battle_rewards(120, 15000, "tukang_sayur")
	_assert(bool(rw["leveled_up"]) and int(rw["new_level"]) >= 2, "XP >= 100 triggers Party Level Up")
	_assert(String(rw["dropped_relic"]).find("Sandal Swallow") != -1, "Tukang Sayur drops Sandal Swallow Sakti relic")

	# 8. Regression test: DialogueBox accepts untyped array literals (fixes Tukang Sayur tap/A bug!)
	var dlg_packed: PackedScene = load("res://scenes/ui/dialogue_box.tscn")
	var dlg: Node = dlg_packed.instantiate()
	root.add_child(dlg)
	dlg.start_dialogue(
		[{"speaker": "Aan", "portrait": "aan", "text": "Tes dialog Tukang Sayur!"}],
		[{"id": "start_tukang_sayur", "label": "Tantang!"}]
	)
	_assert(dlg.is_active(), "DialogueBox activates cleanly with untyped Array literals")
	dlg.close()
	dlg.queue_free()
