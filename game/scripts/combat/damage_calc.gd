class_name DamageCalc
extends RefCounted

## Pure damage, affinity, and MC passive calculations (headless unit-testable).


static func get_affinity(defender: BattlerData, element: SkillData.Element) -> String:
	return String(defender.affinities.get(element, "NEUTRAL"))


static func compute_attack(
	attacker: BattlerData,
	defender: BattlerData,
	skill: SkillData,
	eva_roll: float = 0.99,
	crit_roll: float = 0.99
) -> Dictionary:
	# Check evasion (especially Khoirul's Stamina Puasa / Aku Krunguuuu!)
	if eva_roll < defender.effective_evasion():
		return {
			"missed": true,
			"damage": 0,
			"affinity": "MISS",
			"is_crit": false,
			"triggers_down": false,
			"counter_khoirul": defender.id == "khoirul" and defender.taunt_turns > 0,
		}

	var affinity: String = get_affinity(defender, skill.element)
	if affinity == "IMMUNE":
		return {
			"missed": false,
			"damage": 0,
			"affinity": "IMMUNE",
			"is_crit": false,
			"triggers_down": false,
			"counter_khoirul": false,
		}

	var atk_val: float = float(attacker.atk)
	var crit_chance: float = attacker.crit_rate
	# Agung Mood Swing: Mode Diem Marah -> +40% ATK, +25% Crit
	if attacker.id == "agung" and attacker.agung_diem_mode:
		atk_val *= 1.40
		crit_chance += 0.25

	var raw: float = maxf(4.0, (atk_val * 1.35 + float(skill.power)) - float(defender.def) * 0.75)
	if affinity == "WEAK":
		raw *= 1.5
	elif affinity == "RESIST":
		raw *= 0.5

	var is_crit: bool = crit_roll < crit_chance
	if is_crit:
		raw *= 1.35

	if defender.is_guarding:
		raw *= 0.5

	var final_dmg: int = maxi(1, int(round(raw)))
	var triggers_down: bool = (affinity == "WEAK" or is_crit) and not defender.is_guarding
	return {
		"missed": false,
		"damage": final_dmg,
		"affinity": affinity,
		"is_crit": is_crit,
		"triggers_down": triggers_down,
		"counter_khoirul": false,
	}


static func compute_heal(caster: BattlerData, skill: SkillData) -> int:
	var amount: float = float(skill.power)
	# Majid passive: Keranjang Relik (+30% heal/support effectiveness)
	if caster.id == "majid":
		amount *= 1.30
	return maxi(1, int(round(amount)))
