class_name BattleVFX
extends RefCounted

## Modular 3D Signature Skill & Enemy Attack VFX Director for BattleScene25D.


static func play_skill_vfx(
	host: Node3D,
	actor: BattlerData,
	skill: SkillData,
	actor_pos: Vector3,
	target_pos: Vector3,
	party_positions: Array,
	has_handoko: bool = false
) -> void:
	if DisplayServer.get_name() == "headless":
		return
	match skill.id:
		"majid_basic":
			_spawn_bike_charge(host, actor_pos, target_pos, has_handoko)
		"majid_asdos":
			_spawn_pillar(host, target_pos, Color(0.17, 0.91, 0.96), 0.55)
		"majid_barokah":
			for pp in party_positions:
				_spawn_pillar(host, pp, Color(1.0, 0.88, 0.35), 0.65)
		"khoirul_stride", "khoirul_basic":
			_spawn_afterimages(host, actor_pos, target_pos)
		"khoirul_krungu":
			_spawn_ring(host, actor_pos, Color(0.17, 0.91, 0.96), 1.6, 0.55)
		"aan_murka":
			_spawn_ring(host, target_pos, Color(1.0, 0.72, 0.2), 2.2, 0.5)
			_spawn_pillar(host, target_pos, Color(1.0, 0.85, 0.32), 0.45)
		"aan_guard":
			_spawn_ring(host, actor_pos, Color(1.0, 0.82, 0.25), 1.35, 0.55)
		"agung_lawak":
			_spawn_chaos_rain(host, target_pos)
		"agung_mood":
			_spawn_pillar(host, actor_pos, Color(0.88, 0.18, 0.42), 0.65)
		_:
			_spawn_ring(host, target_pos, Color(1.0, 0.92, 0.5), 1.3, 0.35)


static func play_enemy_vfx(host: Node3D, enemy: BattlerData, enemy_pos: Vector3, target_pos: Vector3) -> void:
	if DisplayServer.get_name() == "headless":
		return
	match enemy.id:
		"tukang_sayur":
			# Expanding golden bell soundwave rings!
			_spawn_ring(host, enemy_pos + Vector3(0, 0.5, 0), Color(1.0, 0.86, 0.28), 2.8, 0.55)
			_spawn_ring(host, target_pos, Color(1.0, 0.55, 0.2), 1.4, 0.4)
		"lampu_rt":
			# Eerie green Pak Joko neon beam!
			_spawn_beam(host, enemy_pos + Vector3(0, 0.2, 0), target_pos + Vector3(0, 0.2, 0), Color(0.78, 1.0, 0.32))
		_:
			_spawn_ring(host, target_pos, Color(0.95, 0.28, 0.32), 1.3, 0.38)


static func _spawn_bike_charge(host: Node3D, start_pos: Vector3, target_pos: Vector3, is_handoko: bool) -> void:
	var spr: Sprite3D = Sprite3D.new()
	var tex_path: String = "res://assets/sprites/battle/vfx_bike_%s.png" % ("handoko" if is_handoko else "jeremy")
	if ResourceLoader.exists(tex_path):
		spr.texture = load(tex_path)
	spr.pixel_size = 0.036
	spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	spr.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	spr.shaded = false
	spr.position = Vector3(start_pos.x + 1.2, 0.65, target_pos.z)
	host.add_child(spr)

	var tw: Tween = host.create_tween()
	tw.tween_property(spr, "position:x", target_pos.x, 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void: _spawn_ring(host, target_pos, Color(0.17, 0.91, 0.96) if is_handoko else Color(1.0, 0.85, 0.3), 1.8, 0.4))
	tw.tween_property(spr, "position:x", target_pos.x - 2.6, 0.22)
	tw.parallel().tween_property(spr, "modulate:a", 0.0, 0.22)
	tw.tween_callback(spr.queue_free)


static func _spawn_afterimages(host: Node3D, start_pos: Vector3, target_pos: Vector3) -> void:
	var tex_path: String = "res://assets/sprites/battle/battle_khoirul_attack.png"
	if not ResourceLoader.exists(tex_path):
		return
	var tex: Texture2D = load(tex_path)
	for i in range(3):
		var clone: Sprite3D = Sprite3D.new()
		clone.texture = tex
		clone.pixel_size = 0.025
		clone.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		clone.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		clone.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		clone.shaded = false
		clone.modulate = Color(0.35, 0.92, 1.0, 0.85)
		var t_frac: float = float(i + 1) / 3.0
		clone.position = start_pos.lerp(target_pos, t_frac) + Vector3(0.0, 0.0, (0.35 if i % 2 == 0 else -0.35))
		host.add_child(clone)
		var tw: Tween = host.create_tween()
		tw.tween_interval(float(i) * 0.06)
		tw.tween_property(clone, "modulate:a", 0.0, 0.32)
		tw.tween_callback(clone.queue_free)


static func _spawn_ring(host: Node3D, pos: Vector3, col: Color, end_scale: float, dur: float) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.6
	cm.bottom_radius = 0.6
	cm.height = 0.08
	mi.mesh = cm
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(col.r, col.g, col.b, 0.78)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 2.2
	mi.material_override = mat
	mi.position = Vector3(pos.x, 0.08, pos.z)
	mi.scale = Vector3(0.25, 1.0, 0.25)
	host.add_child(mi)
	var tw: Tween = host.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3(end_scale, 1.0, end_scale), dur).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, dur)
	tw.chain().tween_callback(mi.queue_free)


static func _spawn_pillar(host: Node3D, pos: Vector3, col: Color, dur: float) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.45
	cm.bottom_radius = 0.45
	cm.height = 2.8
	mi.mesh = cm
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(col.r, col.g, col.b, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 2.4
	mi.material_override = mat
	mi.position = Vector3(pos.x, 1.4, pos.z)
	mi.scale = Vector3(0.3, 1.0, 0.3)
	host.add_child(mi)
	var tw: Tween = host.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3(1.15, 1.0, 1.15), dur)
	tw.tween_property(mat, "albedo_color:a", 0.0, dur)
	tw.chain().tween_callback(mi.queue_free)


static func _spawn_chaos_rain(host: Node3D, center: Vector3) -> void:
	for i in range(5):
		var mi: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.28, 0.28, 0.28)
		mi.mesh = bm
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		var col: Color = Color(0.95, 0.22, 0.35) if i % 2 == 0 else Color(1.0, 0.85, 0.25)
		mat.albedo_color = col
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = 2.4
		mi.material_override = mat
		var off: Vector3 = Vector3(randf_range(-1.1, 1.1), 2.8 + float(i) * 0.25, randf_range(-0.8, 0.8))
		mi.position = center + off
		host.add_child(mi)
		var tw: Tween = host.create_tween()
		tw.tween_property(mi, "position:y", 0.15, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(mi.queue_free)


static func _spawn_beam(host: Node3D, from_pos: Vector3, to_pos: Vector3, col: Color) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var dist: float = from_pos.distance_to(to_pos)
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.16, 0.16, maxf(0.2, dist))
	mi.mesh = bm
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = col
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 3.0
	mi.material_override = mat
	mi.position = (from_pos + to_pos) * 0.5
	host.add_child(mi)
	mi.look_at(to_pos, Vector3.UP)
	var tw: Tween = host.create_tween()
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.38)
	tw.tween_callback(mi.queue_free)
