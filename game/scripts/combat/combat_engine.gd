class_name CombatEngine
extends RefCounted

## Streamlined Persona-style turn-based combat engine (Weakness -> One More -> Keroyokan Kontrakan).

var party: Array[BattlerData] = []
var enemies: Array[BattlerData] = []
var turn_queue: Array[BattlerData] = []
var current_actor: BattlerData = null
var one_more_pending: bool = false
var baton_stacks: int = 0
var _one_more_used_on: Dictionary = {}  # enemy.id -> bool (resets each round)
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(p_party: Array[BattlerData], p_enemies: Array[BattlerData], seed_val: int = 0, party_lv: int = 1, relics: Array = []) -> void:
	party = p_party
	enemies = p_enemies
	baton_stacks = 0
	var lv_bonus: int = maxi(0, party_lv - 1)
	for p: BattlerData in party:
		p.max_hp += lv_bonus * 12
		p.max_sp += lv_bonus * 5
		p.atk += lv_bonus * 2
		p.def += lv_bonus
		for r_id in relics:
			if String(r_id) == "sandal_swallow":
				p.agi += 4
			elif String(r_id) == "kacamata_joko":
				p.def += 4
			elif String(r_id) == "lanyard_himti":
				p.atk += 5
			elif String(r_id) == "gembok_jeremy":
				p.max_hp += 20
		p.hp = p.max_hp
		p.sp = p.max_sp
	if seed_val != 0:
		_rng.seed = seed_val
	else:
		_rng.randomize()
	_one_more_used_on.clear()
	_rebuild_turn_queue()


func baton_pass(next_actor: BattlerData) -> bool:
	if not one_more_pending or next_actor == null or not next_actor.is_alive() or not next_actor.is_player:
		return false
	current_actor = next_actor
	baton_stacks = mini(2, baton_stacks + 1)
	return true


func _rebuild_turn_queue() -> void:
	turn_queue.clear()
	for b: BattlerData in party:
		if b.is_alive():
			turn_queue.append(b)
	for e: BattlerData in enemies:
		if e.is_alive():
			turn_queue.append(e)
	turn_queue.sort_custom(func(a: BattlerData, b: BattlerData) -> bool:
		return a.effective_agi() > b.effective_agi()
	)
	_one_more_used_on.clear()


func next_turn() -> BattlerData:
	if is_victory() or is_defeat():
		current_actor = null
		return null
	if one_more_pending and current_actor != null and current_actor.is_alive():
		one_more_pending = false
		return current_actor

	baton_stacks = 0

	while true:
		if turn_queue.is_empty():
			_rebuild_turn_queue()
			if turn_queue.is_empty():
				return null
		var actor: BattlerData = turn_queue.pop_front()
		if not actor.is_alive():
			continue
		actor.is_guarding = false
		if actor.taunt_turns > 0:
			actor.taunt_turns -= 1
		if not actor.is_player and actor.is_down:
			# Recover from DOWN on their own turn instead of acting.
			actor.is_down = false
		current_actor = actor
		return actor
	return null


func can_keroyokan() -> bool:
	var living_enemies: int = 0
	for e: BattlerData in enemies:
		if e.is_alive():
			living_enemies += 1
			if not e.is_down:
				return false
	return living_enemies > 0


func execute_action(actor: BattlerData, skill: SkillData, target: BattlerData = null, deterministic: bool = false) -> Dictionary:
	var logs: Array[String] = []
	var granted_one_more: bool = false

	if actor.sp < skill.sp_cost:
		return {"ok": false, "logs": ["SP tidak cukup!"], "one_more": false, "can_keroyokan": can_keroyokan()}

	actor.sp -= skill.sp_cost

	match skill.kind:
		SkillData.Kind.HEAL:
			var amount: int = DamageCalc.compute_heal(actor, skill)
			var allies: Array[BattlerData] = party if skill.target_type == SkillData.TargetType.ALL_ALLIES else [target if target != null else actor]
			for ally: BattlerData in allies:
				if ally.is_alive():
					ally.hp = mini(ally.max_hp, ally.hp + amount)
			logs.append("%s memakai %s! (+%d HP)" % [actor.display_name, skill.display_name, amount])

		SkillData.Kind.TAUNT_COUNTER:
			actor.taunt_turns = 2
			logs.append("%s berteriak '%s'! Musuh terpancing & Evasion naik!" % [actor.display_name, skill.display_name])

		SkillData.Kind.GUARD_COVER:
			actor.is_guarding = true
			logs.append("%s memasang %s! (Damage -50%)" % [actor.display_name, skill.display_name])

		SkillData.Kind.STANCE_TOGGLE:
			actor.agung_diem_mode = not actor.agung_diem_mode
			var mode_txt: String = "MODE DIEM MARAH (+40% ATK, +25% Crit!)" if actor.agung_diem_mode else "Mode Melucu (Normal)"
			logs.append("%s berubah ke %s!" % [actor.display_name, mode_txt])

		SkillData.Kind.DAMAGE, SkillData.Kind.ANALYZE:
			var targets: Array[BattlerData] = _resolve_targets(actor, skill, target)
			for t: BattlerData in targets:
				if not t.is_alive():
					continue
				if skill.kind == SkillData.Kind.ANALYZE:
					t.analyzed = true
				var eva_r: float = 0.99 if deterministic else _rng.randf()
				var crit_r: float = 0.99 if deterministic else _rng.randf()
				var res: Dictionary = DamageCalc.compute_attack(actor, t, skill, eva_r, crit_r)

				if res["missed"]:
					logs.append("%s meleset menyerang %s!" % [actor.display_name, t.display_name])
					if res["counter_khoirul"] and actor.is_alive():
						var c_dmg: int = maxi(8, int(round(float(t.atk) * 1.1)))
						actor.hp = maxi(0, actor.hp - c_dmg)
						logs.append("COUNTER 'AKU KRUNGUUUU'! %s kena %d dmg!" % [actor.display_name, c_dmg])
					continue

				var dmg: int = int(res["damage"])
				if actor.is_player and baton_stacks > 0:
					dmg = int(round(float(dmg) * (1.0 + 0.30 * float(baton_stacks))))
				t.hp = maxi(0, t.hp - dmg)
				var tag: String = ""
				if res["affinity"] == "WEAK":
					tag = " [WEAK!]"
				elif res["affinity"] == "RESIST":
					tag = " [RESIST]"
				if res["is_crit"]:
					tag += " [CRIT!]"
				logs.append("%s -> %s (%s): %d dmg%s" % [actor.display_name, t.display_name, skill.display_name, dmg, tag])

				if res["triggers_down"] and t.is_alive():
					var was_down: bool = t.is_down
					t.is_down = true
					if actor.is_player and not was_down and not bool(_one_more_used_on.get(t.id, false)):
						_one_more_used_on[t.id] = true
						granted_one_more = true

	if granted_one_more and not is_victory():
		one_more_pending = true
		logs.append("ONE MORE!! %s dapat giliran ekstra!" % actor.display_name)

	return {
		"ok": true,
		"logs": logs,
		"one_more": granted_one_more,
		"can_keroyokan": can_keroyokan(),
	}


func execute_keroyokan() -> Dictionary:
	if not can_keroyokan():
		return {"ok": false, "logs": ["Semua musuh harus DOWN dulu!"]}
	var total_atk: int = 0
	for p: BattlerData in party:
		if p.is_alive():
			total_atk += p.atk
	var burst_dmg: int = maxi(35, int(round(float(total_atk) * 0.95)))
	var logs: Array[String] = ["KEROYOKAN KONTRAKAN!! 4 Sekawan menghajar bersamaan!"]
	for e: BattlerData in enemies:
		if e.is_alive():
			e.hp = maxi(0, e.hp - burst_dmg)
			e.is_down = false
			logs.append("  -> %s kena %d damage masif!" % [e.display_name, burst_dmg])
	one_more_pending = false
	return {"ok": true, "logs": logs, "damage": burst_dmg}


func run_enemy_turn(enemy: BattlerData) -> Dictionary:
	var target: BattlerData = null
	# Prioritize taunting Khoirul if alive
	for p: BattlerData in party:
		if p.is_alive() and p.taunt_turns > 0:
			target = p
			break
	if target == null:
		var living: Array[BattlerData] = []
		for p: BattlerData in party:
			if p.is_alive():
				living.append(p)
		if living.is_empty():
			return {"ok": false, "logs": []}
		target = living[_rng.randi() % living.size()]
	var skill: SkillData = enemy.skills[0] if not enemy.skills.is_empty() else SkillData.make("e_hit", "Serang", "", SkillData.Element.STRIKE, 0, 12)
	return execute_action(enemy, skill, target)


func _resolve_targets(actor: BattlerData, skill: SkillData, chosen: BattlerData) -> Array[BattlerData]:
	if skill.target_type == SkillData.TargetType.ALL_ENEMIES:
		return enemies if actor.is_player else party
	if chosen != null and chosen.is_alive():
		return [chosen]
	var pool: Array[BattlerData] = enemies if actor.is_player else party
	for b: BattlerData in pool:
		if b.is_alive():
			return [b]
	return []


func is_victory() -> bool:
	for e: BattlerData in enemies:
		if e.is_alive():
			return false
	return true


func is_defeat() -> bool:
	for p: BattlerData in party:
		if p.is_alive():
			return false
	return true


func total_rewards() -> Dictionary:
	var xp: int = 0
	var rpg: int = 0
	for e: BattlerData in enemies:
		xp += e.xp_reward
		rpg += e.rpg_reward
	return {"xp": xp, "rpg": rpg}
