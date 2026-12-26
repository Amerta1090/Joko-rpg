extends CharacterBody2D

## 4/8-direction pixel-art overworld controller supporting both Android touch & keyboard.

@export var move_speed: float = 88.0

var touch_move_vec: Vector2 = Vector2.ZERO
var movement_locked: bool = false
var facing: Vector2 = Vector2.DOWN

@onready var sprite: Sprite2D = $Sprite2D
@onready var interact_area: Area2D = $InteractArea


func _physics_process(_delta: float) -> void:
	if movement_locked:
		velocity = Vector2.ZERO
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
