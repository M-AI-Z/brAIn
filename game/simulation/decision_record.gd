extends RefCounted

## Domain-friendly guardian evidence. Records contain only values that can be
## serialized and consumed independently of scene nodes or UI labels.

const REQUIRED_FIELDS: Array[String] = [
	"simulation_tick",
	"sequence_number",
	"observed_player_position",
	"distance_to_guarded_area",
	"inside_observation_range",
	"inside_warning_range",
	"inside_blocking_range",
	"active_guardian_state",
	"candidate_actions",
	"candidate_scores",
	"selected_action",
	"selected_score",
	"reason_code",
	"thresholds",
	"active_configuration",
	"memory_flags",
	"deterministic_seed",
	"randomness_used",
]


static func create(
		simulation_tick: int,
		sequence_number: int,
		player_position: Vector2,
		distance_to_guarded_area: float,
		guardian_state: String,
		candidate_actions: Array[String],
		selected_action: String,
		reason_code: String,
		thresholds: Dictionary,
		player_wall_collision: bool,
		guardian_position: Vector2,
		candidate_scores: Dictionary = {},
		selected_score: float = 0.0,
		active_configuration: Dictionary = {},
		memory_flags: Dictionary = {},
) -> Dictionary:
	return {
		"simulation_tick": simulation_tick,
		"sequence_number": sequence_number,
		"observed_player_position": _vector_to_data(player_position),
		"distance_to_guarded_area": distance_to_guarded_area,
		"inside_observation_range": distance_to_guarded_area <= float(thresholds["observation_range"]),
		"inside_warning_range": distance_to_guarded_area <= float(thresholds["warning_range"]),
		"inside_blocking_range": distance_to_guarded_area <= float(thresholds["blocking_range"]),
		"active_guardian_state": guardian_state,
		"candidate_actions": candidate_actions.duplicate(),
		"candidate_scores": candidate_scores.duplicate(true),
		"selected_action": selected_action,
		"selected_score": selected_score,
		"reason_code": reason_code,
		"thresholds": thresholds.duplicate(true),
		"active_configuration": active_configuration.duplicate(true),
		"memory_flags": memory_flags.duplicate(true),
		"deterministic_seed": "none",
		"randomness_used": false,
		"player_wall_collision": player_wall_collision,
		"guardian_position": _vector_to_data(guardian_position),
	}


static func is_complete(record: Dictionary) -> bool:
	for field in REQUIRED_FIELDS:
		if not record.has(field):
			return false
	if not record["candidate_actions"] is Array:
		return false
	return record["selected_action"] in record["candidate_actions"]


static func _vector_to_data(value: Vector2) -> Dictionary:
	return {"x": value.x, "y": value.y}
