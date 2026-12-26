extends Area2D

## Reusable interactable trigger for NPCs and Kontrakan objects.

signal interacted(interactable: Area2D)

@export var display_name: String = "NPC"
@export var portrait_id: String = ""
@export var dialogue_lines: PackedStringArray = PackedStringArray(["Halo!"])
@export var action_type: String = "dialogue"  # "dialogue" | "bed" | "lamp" | "jeremy"


func interact() -> void:
	interacted.emit(self)
