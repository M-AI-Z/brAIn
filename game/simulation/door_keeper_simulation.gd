extends RefCounted

const DecisionRecord := preload("res://game/simulation/decision_record.gd")
const GuardianPolicy := preload("res://game/simulation/guardian_policy.gd")
const BrainConfiguration := preload("res://game/simulation/brain_configuration.gd")

const FIXED_DELTA := 1.0 / 60.0
const PLAYER_SPEED := 180.0
const GUARDIAN_SPEED := 120.0

const PLAYER_INITIAL_POSITION := Vector2(220.0, 360.0)
const GUARDIAN_POST_POSITION := Vector2(760.0, 360.0)
const GUARDIAN_BLOCK_POSITION := Vector2(820.0, 360.0)
const GUARDED_AREA_POSITION := Vector2(900.0, 360.0)

# These are center-position limits. The presentation draws solid walls around
# the same interior, while the domain clamp remains authoritative for collision.
const ROOM_MIN := Vector2(122.0, 162.0)
const ROOM_MAX := Vector2(858.0, 598.0)

const OBSERVATION_RANGE := 480.0
const WARNING_RANGE := 300.0
const BLOCKING_RANGE := 150.0
const MAX_DECISION_RECORDS := 3600

var simulation_tick: int = 0
var decision_sequence: int = 0
var player_position: Vector2 = PLAYER_INITIAL_POSITION
var guardian_position: Vector2 = GUARDIAN_POST_POSITION
var guardian_state: String = GuardianPolicy.STATE_IDLE
var decision_records: Array[Dictionary] = []
var active_configuration: Dictionary = {}
var intrusion_memory_active: bool = false
var state_transitions: Array[Dictionary] = []
var warning_count: int = 0
var block_count: int = 0
var reached_protected_area: bool = false
var _previous_guardian_state: String = GuardianPolicy.STATE_IDLE


func _init(configuration: Dictionary = {}) -> void:
	active_configuration = BrainConfiguration.validate(configuration)["configuration"]
	reset()


func reset() -> void:
	simulation_tick = 0
	decision_sequence = 0
	player_position = PLAYER_INITIAL_POSITION
	guardian_position = GUARDIAN_POST_POSITION
	guardian_state = GuardianPolicy.STATE_IDLE
	_previous_guardian_state = GuardianPolicy.STATE_IDLE
	decision_records.clear()
	intrusion_memory_active = false
	state_transitions.clear()
	warning_count = 0
	block_count = 0
	reached_protected_area = false


func apply_configuration(configuration: Dictionary) -> Dictionary:
	var validation := BrainConfiguration.validate(configuration)
	active_configuration = validation["configuration"].duplicate(true)
	reset()
	return validation


func restore_defaults() -> Dictionary:
	return apply_configuration(BrainConfiguration.defaults())


func step(input_direction: Vector2) -> Dictionary:
	simulation_tick += 1
	if not _valid_vector(player_position) or not _valid_vector(guardian_position):
		return _recover_invalid_state()

	var safe_input := _sanitize_input(input_direction)
	var requested_position := player_position + safe_input * PLAYER_SPEED * FIXED_DELTA
	var clamped_position := Vector2(
		clampf(requested_position.x, ROOM_MIN.x, ROOM_MAX.x),
		clampf(requested_position.y, ROOM_MIN.y, ROOM_MAX.y)
	)
	var wall_collision := not requested_position.is_equal_approx(clamped_position)
	player_position = clamped_position

	var thresholds := get_thresholds()
	var distance := player_position.distance_to(GUARDED_AREA_POSITION)
	if bool(active_configuration["remember_intrusion"]) and distance <= float(thresholds["blocking_range"]):
		intrusion_memory_active = true
	var guardian_at_post := guardian_position.is_equal_approx(GUARDIAN_POST_POSITION)
	var policy_result := GuardianPolicy.evaluate(
		player_position,
		GUARDED_AREA_POSITION,
		guardian_at_post,
		thresholds,
		active_configuration,
		intrusion_memory_active
	)
	guardian_state = policy_result["state"]
	_record_transition_if_needed(guardian_state, policy_result["reason_code"])
	_apply_guardian_action(policy_result["selected_action"])
	reached_protected_area = reached_protected_area or distance <= 50.0

	decision_sequence += 1
	var record := DecisionRecord.create(
		simulation_tick,
		decision_sequence,
		player_position,
		policy_result["distance_to_guarded_area"],
		guardian_state,
		policy_result["candidate_actions"],
		policy_result["selected_action"],
		policy_result["reason_code"],
		thresholds,
		wall_collision,
		guardian_position,
		policy_result["candidate_scores"],
		policy_result["selected_score"],
		active_configuration,
		{"intrusion_remembered": intrusion_memory_active}
	)
	decision_records.append(record.duplicate(true))
	_trim_decision_records()
	return record


func get_thresholds() -> Dictionary:
	return {
		"observation_range": active_configuration.get("observation_range", OBSERVATION_RANGE),
		"warning_range": active_configuration.get("warning_range", WARNING_RANGE),
		"blocking_range": active_configuration.get("blocking_range", BLOCKING_RANGE),
	}


func get_experiment_snapshot() -> Dictionary:
	return {
		"active_configuration": active_configuration.duplicate(true),
		"initial_state": {
			"player_position": {"x": PLAYER_INITIAL_POSITION.x, "y": PLAYER_INITIAL_POSITION.y},
			"guardian_position": {"x": GUARDIAN_POST_POSITION.x, "y": GUARDIAN_POST_POSITION.y},
		},
		"state_transitions": state_transitions.duplicate(true),
		"final_guardian_state": guardian_state,
		"warning_count": warning_count,
		"block_count": block_count,
		"reached_protected_area": reached_protected_area,
		"first_warning_evidence": _first_decision_for_action(GuardianPolicy.ACTION_WARN),
		"first_block_evidence": _first_decision_for_action(GuardianPolicy.ACTION_BLOCK),
		"latest_evidence": get_latest_decision(),
	}


func get_latest_decision() -> Dictionary:
	if decision_records.is_empty():
		return {}
	return decision_records[-1].duplicate(true)


func _first_decision_for_action(action: String) -> Dictionary:
	for record in decision_records:
		if str(record.get("selected_action", "")) == action:
			return record.duplicate(true)
	return {}


func _apply_guardian_action(action: String) -> void:
	if action == GuardianPolicy.ACTION_BLOCK:
		guardian_position = guardian_position.move_toward(
			GUARDIAN_BLOCK_POSITION,
			GUARDIAN_SPEED * FIXED_DELTA
		)
	elif action == GuardianPolicy.ACTION_RETURN:
		guardian_position = guardian_position.move_toward(
			GUARDIAN_POST_POSITION,
			GUARDIAN_SPEED * FIXED_DELTA
		)


func _recover_invalid_state() -> Dictionary:
	player_position = PLAYER_INITIAL_POSITION
	guardian_position = GUARDIAN_POST_POSITION
	guardian_state = GuardianPolicy.STATE_IDLE
	decision_sequence += 1
	var record := DecisionRecord.create(
		simulation_tick,
		decision_sequence,
		player_position,
		player_position.distance_to(GUARDED_AREA_POSITION),
		guardian_state,
		GuardianPolicy.CANDIDATE_ACTIONS,
		GuardianPolicy.ACTION_HOLD_POST,
		"invalid_state_restored",
		get_thresholds(),
		false,
		guardian_position,
		{GuardianPolicy.ACTION_HOLD_POST: 0.1},
		0.1,
		active_configuration,
		{"intrusion_remembered": intrusion_memory_active}
	)
	decision_records.append(record.duplicate(true))
	_trim_decision_records()
	return record


func _sanitize_input(input_direction: Vector2) -> Vector2:
	if not _valid_vector(input_direction):
		return Vector2.ZERO
	if input_direction.length_squared() > 1.0:
		return input_direction.normalized()
	return input_direction


func _valid_vector(value: Vector2) -> bool:
	return is_finite(value.x) and is_finite(value.y)


func _trim_decision_records() -> void:
	while decision_records.size() > MAX_DECISION_RECORDS:
		decision_records.pop_front()


func _record_transition_if_needed(next_state: String, reason_code: String) -> void:
	if next_state == _previous_guardian_state:
		return
	state_transitions.append({
		"simulation_tick": simulation_tick,
		"from_state": _previous_guardian_state,
		"to_state": next_state,
		"reason_code": reason_code,
	})
	if next_state == GuardianPolicy.STATE_WARN:
		warning_count += 1
	elif next_state == GuardianPolicy.STATE_BLOCK:
		block_count += 1
	_previous_guardian_state = next_state
