class_name SkillData
extends Resource

## Data-driven skill definition for 6 parody-fantasy elements.

enum Element { STRIKE, STRIDE, RESOLVE, JESTER, CODE, LANTERN }
enum TargetType { SINGLE_ENEMY, ALL_ENEMIES, SINGLE_ALLY, ALL_ALLIES, SELF }
enum Kind { DAMAGE, HEAL, TAUNT_COUNTER, GUARD_COVER, STANCE_TOGGLE, ANALYZE }

const ELEMENT_LABELS: Array = ["Fisik", "Stride", "Prinsip", "Lawak", "Code", "Lampu"]

@export var id: String = ""
@export var display_name: String = "Serang"
@export var description: String = ""
@export var element: Element = Element.STRIKE
@export var sp_cost: int = 0
@export var power: int = 20
@export var target_type: TargetType = TargetType.SINGLE_ENEMY
@export var kind: Kind = Kind.DAMAGE


static func make(
	p_id: String,
	p_name: String,
	p_desc: String,
	p_elem: Element,
	p_sp: int,
	p_power: int,
	p_target: TargetType = TargetType.SINGLE_ENEMY,
	p_kind: Kind = Kind.DAMAGE
) -> SkillData:
	var s: SkillData = SkillData.new()
	s.id = p_id
	s.display_name = p_name
	s.description = p_desc
	s.element = p_elem
	s.sp_cost = p_sp
	s.power = p_power
	s.target_type = p_target
	s.kind = p_kind
	return s
