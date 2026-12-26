extends CharacterBody2D

## 4/8-direction pixel-art overworld controller with 3-frame walk animation & Android touch input.

@export var move_speed: float = 92.0

var touch_move_vec: Vector2 = Vector2.ZERO
var movement_locked: bool = false
var facing: Vector2 = Vector2.DOWN

var _tex_idle: Texture2D = preload("res://assets/sprites/mc_majid_idle.png")
var _tex_walk1: Texture2D = preload("res://assets/sprites/mc_majid_walk1.png")
var _tex_walk2: Texture2D = preload("res://assets/sprites/mc_majid_walk2.png")
var _walk_timer: float = 0.0
var _walk_step: int = 0

@onready var sprite: Sprite2D = $Sprite2D
@onready var interact_area: Area2D = $InteractArea


func _physics_process(delta: float) -> void:
	if movement_locked:
		velocity = Vector2.ZERO
		sprite.texture = _tex_idle
		return

	var kb_vec: Vector2 = Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	var dir: Vector2 = touch_move_vec if touch_move_vec.length_squared() > 0.01 else kb_vec
	if dir.length() > 1.0:
		dir = dir.normalized()

	velocity = dir * move_speed
	move_and_slide()

	if dir.length_squared() > 0.01:
		facing = dir.normalized()
		if absf(facing.x) > 0.1:
			sprite.flip_h = facing.x < 0.0
		interact_area.position = facing * 14.0
		_walk_timer += delta
		if _walk_timer >= 0.14:
			_walk_timer = 0.0
			_walk_step = 1 - _walk_step
			sprite.texture = _tex_walk1 if _walk_step == 0 else _tex_walk2
	else:
		_walk_timer = 0.0
		sprite.texture = _tex_idle


func get_nearest_interactable() -> Node:
	var best: Node = null
	var best_dist: float = INF
	for area: Area2D in interact_area.get_overlapping_areas():
		if area.has_method("interact"):
			var d: float = global_position.distance_squared_to(area.global_position)
			if d < best_dist:
				best_dist = d
				best = area
	return best
