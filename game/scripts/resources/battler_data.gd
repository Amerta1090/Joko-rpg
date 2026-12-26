class_name BattlerData
extends Resource

## Runtime + template battler model for both the 4 MCs and enemies.

@export var id: String = ""
@export var display_name: String = ""
@export var is_player: bool = true
@export var max_hp: int = 100
@export var max_sp: int = 40
@export var atk: int = 18
@export var def: int = 10
@export var agi: int = 12
@export var crit_rate: float = 0.10
@export var sprite_path: String = ""
@export var portrait_id: String = ""
@export var affinities: Dictionary = {}  # SkillData.Element -> "WEAK"|"RESIST"|"IMMUNE"
@export var skills: Array[SkillData] = []
@export var xp_reward: int = 0
@export var rpg_reward: int = 0

# Runtime battle state
var hp: int = 100
var sp: int = 40
var is_down: bool = false
var is_guarding: bool = false
var taunt_turns: int = 0
var agung_diem_mode: bool = false  # Agung's Mood Swing stance (Melucu <-> Diem Marah)
var analyzed: bool = false


func init_runtime() -> void:
	hp = max_hp
	sp = max_sp
	is_down = false
	is_guarding = false
	taunt_turns = 0
	agung_diem_mode = false
	analyzed = is_player


func is_alive() -> bool:
	return hp > 0


func effective_agi() -> int:
	# Khoirul passive: Stamina Puasa (+15% AGI when HP < 50%)
	if id == "khoirul" and hp * 2 < max_hp:
		return int(round(float(agi) * 1.15))
	return agi


func effective_evasion() -> float:
	var base_eva: float = 0.05
	if id == "khoirul" and hp * 2 < max_hp:
		base_eva += 0.20
	if taunt_turns > 0 and id == "khoirul":
		base_eva += 0.25
	return base_eva
