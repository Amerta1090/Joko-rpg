extends Node

## Visual QA screenshot harness: renders Kontrakan 2.5D & Battle 2.5D and saves PNGs for inspection.

func _ready() -> void:
	call_deferred("_capture_all")


func _capture_all() -> void:
	var out_dir: String = "/home/amerta/.gemini/antigravity/brain/a6e396b2-39d1-4612-b009-6994dcb2a2cc"
	await _snap("res://scenes/ui/title_screen_25d.tscn", out_dir + "/qa_title_25d.png", 16)
	await _snap("res://scenes/overworld/kontrakan_25d.tscn", out_dir + "/qa_kontrakan_25d.png", 12)
	await _snap("res://scenes/battle/battle_scene_25d.tscn", out_dir + "/qa_battle_25d.png", 20)
	print("QA_CAPTURE_DONE")
	get_tree().quit(0)


func _snap(scene_path: String, out_path: String, frames: int) -> void:
	var packed: PackedScene = load(scene_path)
	var inst: Node = packed.instantiate()
	get_tree().root.add_child(inst)
	for i in range(frames):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png(out_path)
	print("Saved: " + out_path)
	inst.queue_free()
	await get_tree().process_frame
