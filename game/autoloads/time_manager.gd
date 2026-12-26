extends Node

## Non-punitive 4-phase time-of-day cycle matching kontrakan routines.

enum Phase { SUBUH_PAGI, SIANG, SORE_MAGRIB, MALAM }

signal time_changed(day: int, phase: Phase)

const PHASE_NAMES: Array = [
	"Subuh / Pagi",
	"Siang",
	"Sore / Magrib",
	"Malam",
]

var day: int = 1
var current_phase: Phase = Phase.SUBUH_PAGI


func advance_phase() -> void:
	var next_val: int = int(current_phase) + 1
	if next_val >= Phase.size():
		current_phase = Phase.SUBUH_PAGI
		day += 1
	else:
		current_phase = next_val as Phase
	time_changed.emit(day, current_phase)


func is_jumat() -> bool:
	# Every 5th cycle is Jumat (Masjid Terbaik event).
	return day % 5 == 0


func get_phase_label() -> String:
	return PHASE_NAMES[int(current_phase)]


func to_dict() -> Dictionary:
	return {
		"day": day,
		"current_phase": int(current_phase),
	}


func from_dict(data: Dictionary) -> void:
	day = int(data.get("day", 1))
	current_phase = clampi(int(data.get("current_phase", 0)), 0, Phase.size() - 1) as Phase
	time_changed.emit(day, current_phase)
