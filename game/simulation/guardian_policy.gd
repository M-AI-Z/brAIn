extends RefCounted

## Deterministic scored policy for the bounded Door Keeper guardian.

const STATE_IDLE := "idle"
const STATE_OBSERVE := "observe"
const STATE_WARN := "warn"
const STATE_BLOCK := "block"
const STATE_RETURN := "return"

const ACTION_HOLD_POST := "hold_post"
const ACTION_OBSERVE := "observe_player"
const ACTION_WARN := "issue_warning"
const ACTION_BLOCK := "move_to_block"
const ACTION_RETURN := "return_to_post"

const CANDIDATE_ACTIONS: Array[String] = [
	ACTION_HOLD_POST,
	ACTION_OBSERVE,
	ACTION_WARN,
	ACTION_BLOCK,
	ACTION_RETURN,
]

const SELECTION_ORDER: Array[String] = [
	ACTION_BLOCK,
	ACTION_WARN,
	ACTION_RETURN,
	ACTION_OBSERVE,
	ACTION_HOLD_POST,
]


static func evaluate(
		player_position: Vector2,
		guarded_area_position: Vector2,
		guardian_at_post: bool,
		thresholds: Dictionary,
		brain_configuration: Dictionary = {},
		intrusion_memory_active: bool = false,
) -> Dictionary:
	if not _valid_vector(player_position) or not _valid_vector(guarded_area_position):
		return _safe_result("invalid_observation_safe_hold")
	if not _valid_thresholds(thresholds):
		return _safe_result("invalid_thresholds_safe_hold")

	var warning_priority := float(brain_configuration.get("warning_priority", 0.75))
	var blocking_priority := float(brain_configuration.get("blocking_priority", 1.0))
	var confidence_threshold := float(brain_configuration.get("confidence_threshold", 0.35))
	var remember_intrusion := bool(brain_configuration.get("remember_intrusion", false))
	var distance := player_position.distance_to(guarded_area_position)
	var inside_observation := distance <= float(thresholds["observation_range"])
	var inside_warning := distance <= float(thresholds["warning_range"])
	var inside_blocking := distance <= float(thresholds["blocking_range"])

	var scores := {
		ACTION_HOLD_POST: 0.1,
		ACTION_OBSERVE: 0.4 if inside_observation else 0.0,
		ACTION_WARN: warning_priority if inside_warning else 0.0,
		ACTION_BLOCK: blocking_priority if inside_blocking else 0.0,
		ACTION_RETURN: 1.25 if not guardian_at_post and not inside_observation else 0.0,
	}
	if remember_intrusion and intrusion_memory_active and guardian_at_post:
		scores[ACTION_OBSERVE] = maxf(float(scores[ACTION_OBSERVE]), confidence_threshold + 0.05)

	var selected_action := ACTION_HOLD_POST
	var selected_score := float(scores[ACTION_HOLD_POST])
	for action in SELECTION_ORDER:
		var score := float(scores[action])
		if action != ACTION_HOLD_POST and score < confidence_threshold:
			continue
		if score > selected_score or (is_equal_approx(score, selected_score) and action != ACTION_HOLD_POST):
			selected_action = action
			selected_score = score

	var state := _state_for_action(selected_action)
	var reason := _reason_for_action(
		selected_action,
		inside_observation,
		inside_warning,
		inside_blocking,
		remember_intrusion and intrusion_memory_active,
		guardian_at_post
	)
	return {
		"state": state,
		"selected_action": selected_action,
		"selected_score": selected_score,
		"reason_code": reason,
		"distance_to_guarded_area": distance,
		"candidate_actions": CANDIDATE_ACTIONS.duplicate(),
		"candidate_scores": scores.duplicate(true),
		"confidence_threshold": confidence_threshold,
		"inside_observation_range": inside_observation,
		"inside_warning_range": inside_warning,
		"inside_blocking_range": inside_blocking,
	}


static func _safe_result(reason: String) -> Dictionary:
	return {
		"state": STATE_IDLE,
		"selected_action": ACTION_HOLD_POST,
		"selected_score": 0.1,
		"reason_code": reason,
		"distance_to_guarded_area": 0.0,
		"candidate_actions": CANDIDATE_ACTIONS.duplicate(),
		"candidate_scores": {ACTION_HOLD_POST: 0.1, ACTION_OBSERVE: 0.0, ACTION_WARN: 0.0, ACTION_BLOCK: 0.0, ACTION_RETURN: 0.0},
		"confidence_threshold": 0.35,
		"inside_observation_range": false,
		"inside_warning_range": false,
		"inside_blocking_range": false,
	}


static func _state_for_action(action: String) -> String:
	match action:
		ACTION_OBSERVE:
			return STATE_OBSERVE
		ACTION_WARN:
			return STATE_WARN
		ACTION_BLOCK:
			return STATE_BLOCK
		ACTION_RETURN:
			return STATE_RETURN
		_:
			return STATE_IDLE


static func _reason_for_action(
		action: String,
		inside_observation: bool,
		inside_warning: bool,
		inside_blocking: bool,
		memory_active: bool,
		guardian_at_post: bool,
) -> String:
	match action:
		ACTION_BLOCK:
			return "player_inside_blocking_range" if inside_blocking else "blocking_priority_selected"
		ACTION_WARN:
			return "player_inside_warning_range" if inside_warning else "warning_priority_selected"
		ACTION_RETURN:
			return "player_left_guarded_area"
		ACTION_OBSERVE:
			return "intrusion_memory_active" if memory_active and guardian_at_post and not inside_observation else "observation_score_highest"
		_:
			if inside_blocking or inside_warning or inside_observation:
				return "applicable_scores_below_confidence"
			return "guardian_at_post_player_clear"


static func _valid_thresholds(thresholds: Dictionary) -> bool:
	for field in ["observation_range", "warning_range", "blocking_range"]:
		if not thresholds.has(field):
			return false
		var value := float(thresholds[field])
		if not is_finite(value) or value < 0.0:
			return false
	return (
		float(thresholds["observation_range"]) >= float(thresholds["warning_range"])
		and float(thresholds["warning_range"]) >= float(thresholds["blocking_range"])
	)


static func _valid_vector(value: Vector2) -> bool:
	return is_finite(value.x) and is_finite(value.y)
