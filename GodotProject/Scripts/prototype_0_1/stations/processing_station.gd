class_name ProcessingStation
extends Interactable

@export var prototype_processing_time: float = 1.0

var hold_progress := HoldProgress.new()

# Feet relative to the work surface, matching the eight rows in bake_chef.cjs.
# Back views reach past the chef's right shoulder. Leave the inner corner clear.
const WORK_OFFSETS := [
	Vector2(0, -49), Vector2(-49, -49), Vector2(-58, 3), Vector2(-49, 50),
	Vector2(-27, 68), Vector2(49, 50), Vector2(58, 3), Vector2(49, -49)
]


func work_offset(row: int) -> Vector2:
	return WORK_OFFSETS[row]


# A side-effect-free preview. An empty action leaves taps (e.g. flip) immediate.
func work_action(_player: Node) -> StringName:
	return &""


func cancel_processing(player: Node, message: String) -> void:
	if hold_progress.active:
		hold_progress.cancel()
		player.notify_feedback(message)


func get_progress_ratio() -> float:
	return hold_progress.get_ratio()
