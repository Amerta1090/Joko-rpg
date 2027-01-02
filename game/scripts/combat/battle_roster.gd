class_name BattleRoster
extends RefCounted

## Factory for the 4 Active MCs and Chapter 1 test enemies.


static func create_party(has_handoko: bool = false) -> Array[BattlerData]:
	return [_make_majid(has_handoko), _make_khoirul(), _make_aan(), _make_agung()]


static func create_encounter(encounter_id: String) -> Array[BattlerData]:
	match encounter_id:
		"bike_thief":
			return [_make_bike_thief(), _make_lampu_rt()]
		"alley_patrol":
			return [_make_kucing_garong(), _make_lampu_rt()]
		_:
			return create_tukang_sayur_encounter()


static func create_tukang_sayur_encounter() -> Array[BattlerData]:
	return [_make_tukang_sayur(), _make_kucing_garong(), _make_lampu_rt()]


static func _make_majid(has_handoko: bool = false) -> BattlerData:
	var b: BattlerData = BattlerData.new()
	b.id = "majid"
	b.display_name = "Majid"
	b.is_player = true
	b.max_hp = 120
	b.max_sp = 50
	b.atk = 19
	b.def = 13
	b.agi = 14
	b.crit_rate = 0.12
	b.sprite_path = "res://assets/sprites/mc_majid_idle.png"
	b.portrait_id = "majid"
	b.affinities = {SkillData.Element.LANTERN: "RESIST"}
	var basic_name: String = "Handoko Overdrive" if has_handoko else "Jeremy Charge"
	var basic_pow: int = 18 if has_handoko else 14
	b.skills = [
		SkillData.make("majid_basic", basic_name, "Serangan fisik cepat dengan momentum sepeda andalan.", SkillData.Element.STRIKE, 0, basic_pow),
		SkillData.make("majid_asdos", "Peer Review", "Analisis dingin ala Asdos: damage Code & ungkap Weakness musuh.", SkillData.Element.CODE, 8, 22, SkillData.TargetType.SINGLE_ENEMY, SkillData.Kind.ANALYZE),
		SkillData.make("majid_barokah", "Daaru Blessing", "Ketenangan 2 tahun pondok; pulihkan HP seluruh party (+30%).", SkillData.Element.LANTERN, 12, 34, SkillData.TargetType.ALL_ALLIES, SkillData.Kind.HEAL),
	]
	b.init_runtime()
	return b


static func _make_khoirul() -> BattlerData:
	var b: BattlerData = BattlerData.new()
	b.id = "khoirul"
	b.display_name = "Khoirul"
	b.is_player = true
	b.max_hp = 100
	b.max_sp = 45
	b.atk = 21
	b.def = 10
	b.agi = 22
	b.crit_rate = 0.18
	b.sprite_path = "res://assets/sprites/mc_khoirul_idle.png"
	b.portrait_id = "khoirul"
	b.affinities = {SkillData.Element.STRIDE: "RESIST"}
	b.skills = [
		SkillData.make("khoirul_basic", "Sprint Kick", "Tendangan cepat tanpa ancang-ancang.", SkillData.Element.STRIKE, 0, 13),
		SkillData.make("khoirul_stride", "Fasting Stride", "Langkah ringan pelari bulan puasa; damage Stride menembus angin.", SkillData.Element.STRIDE, 7, 26),
		SkillData.make("khoirul_krungu", "Eavesdrop Counter", "Pancing musuh 2 giliran; serangan meleset dibalas 'Aku Krunguuuu!'", SkillData.Element.JESTER, 6, 0, SkillData.TargetType.SELF, SkillData.Kind.TAUNT_COUNTER),
	]
	b.init_runtime()
	return b


static func _make_aan() -> BattlerData:
	var b: BattlerData = BattlerData.new()
	b.id = "aan"
	b.display_name = "Aan"
	b.is_player = true
	b.max_hp = 145
	b.max_sp = 40
	b.atk = 18
	b.def = 17
	b.agi = 11
	b.crit_rate = 0.10
	b.sprite_path = "res://assets/sprites/mc_aan_idle.png"
	b.portrait_id = "aan"
	b.affinities = {SkillData.Element.RESOLVE: "RESIST"}
	b.skills = [
		SkillData.make("aan_basic", "Iron Bash", "Hantaman fisik kokoh tanpa kompromi.", SkillData.Element.STRIKE, 0, 15),
		SkillData.make("aan_murka", "Dawn Breaker", "Tekad subuh yang menghancurkan gangguan pagi & musuh berisik.", SkillData.Element.RESOLVE, 8, 28),
		SkillData.make("aan_guard", "Absolute Veto", "Kalau tidak mau ya tidak mau. Damage -50% & kebal DOWN.", SkillData.Element.RESOLVE, 5, 0, SkillData.TargetType.SELF, SkillData.Kind.GUARD_COVER),
	]
	b.init_runtime()
	return b


static func _make_agung() -> BattlerData:
	var b: BattlerData = BattlerData.new()
	b.id = "agung"
	b.display_name = "Agung"
	b.is_player = true
	b.max_hp = 105
	b.max_sp = 60
	b.atk = 22
	b.def = 10
	b.agi = 15
	b.crit_rate = 0.15
	b.sprite_path = "res://assets/sprites/mc_agung_idle.png"
	b.portrait_id = "agung"
	b.affinities = {SkillData.Element.JESTER: "RESIST"}
	b.skills = [
		SkillData.make("agung_basic", "Council Strike", "Serangan cepat penuh improvisasi.", SkillData.Element.STRIKE, 0, 12),
		SkillData.make("agung_lawak", "Jester's Gambit", "Serangan AoE elemen Jester ke seluruh musuh.", SkillData.Element.JESTER, 10, 22, SkillData.TargetType.ALL_ENEMIES),
		SkillData.make("agung_mood", "Silent Wrath", "Mood Swing: beralih ke mode diam mematikan (+40% ATK, +25% Crit).", SkillData.Element.RESOLVE, 4, 0, SkillData.TargetType.SELF, SkillData.Kind.STANCE_TOGGLE),
	]
	b.init_runtime()
	return b


static func _make_tukang_sayur() -> BattlerData:
	var e: BattlerData = BattlerData.new()
	e.id = "tukang_sayur"
	e.display_name = "Tukang Sayur Bel Pagi"
	e.is_player = false
	e.max_hp = 115
	e.max_sp = 30
	e.atk = 18
	e.def = 10
	e.agi = 13
	e.sprite_path = "res://assets/sprites/enemy_tukang_sayur.png"
	e.affinities = {
		SkillData.Element.RESOLVE: "WEAK",
		SkillData.Element.STRIKE: "RESIST",
	}
	e.skills = [
		SkillData.make("bell_blast", "TING-TONG SUBUH!", "Suara bel yang bikin Aan murka.", SkillData.Element.JESTER, 0, 16),
	]
	e.xp_reward = 45
	e.rpg_reward = 15000
	e.init_runtime()
	return e


static func _make_kucing_garong() -> BattlerData:
	var e: BattlerData = BattlerData.new()
	e.id = "kucing_garong"
	e.display_name = "Kucing Garong Gang"
	e.is_player = false
	e.max_hp = 70
	e.max_sp = 20
	e.atk = 15
	e.def = 8
	e.agi = 17
	e.sprite_path = "res://assets/sprites/enemy_kucing_garong.png"
	e.affinities = {
		SkillData.Element.STRIDE: "WEAK",
		SkillData.Element.JESTER: "WEAK",
	}
	e.skills = [
		SkillData.make("scratch", "Cakar Lauk", "Cakaran cepat.", SkillData.Element.STRIKE, 0, 13),
	]
	e.xp_reward = 25
	e.rpg_reward = 7500
	e.init_runtime()
	return e


static func _make_lampu_rt() -> BattlerData:
	var e: BattlerData = BattlerData.new()
	e.id = "lampu_rt"
	e.display_name = "Bayangan Lampu RT"
	e.is_player = false
	e.max_hp = 85
	e.max_sp = 30
	e.atk = 16
	e.def = 9
	e.agi = 12
	e.sprite_path = "res://assets/sprites/enemy_lampu_rt.png"
	e.affinities = {
		SkillData.Element.CODE: "WEAK",
		SkillData.Element.LANTERN: "RESIST",
	}
	e.skills = [
		SkillData.make("neon_glare", "Sorot Lampu Lebaran", "Cahaya aneh yang mengawasi.", SkillData.Element.LANTERN, 0, 15),
	]
	e.xp_reward = 30
	e.rpg_reward = 10000
	e.init_runtime()
	return e


static func _make_bike_thief() -> BattlerData:
	var e: BattlerData = BattlerData.new()
	e.id = "bike_thief"
	e.display_name = "Phantom Bike Thief"
	e.is_player = false
	e.max_hp = 195
	e.max_sp = 50
	e.atk = 21
	e.def = 11
	e.agi = 19
	e.sprite_path = "res://assets/sprites/enemy_bike_thief.png"
	e.affinities = {
		SkillData.Element.STRIDE: "WEAK",
		SkillData.Element.RESOLVE: "WEAK",
		SkillData.Element.STRIKE: "RESIST",
	}
	e.skills = [
		SkillData.make("stolen_drift", "Drift Sepeda Curian!", "Tabrakan kencang memakai Jeremy.", SkillData.Element.STRIDE, 0, 20),
	]
	e.xp_reward = 110
	e.rpg_reward = 35000
	e.init_runtime()
	return e
