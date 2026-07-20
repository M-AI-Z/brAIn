extends SceneTree

const DecisionRecord := preload("res://game/simulation/decision_record.gd")
const GuardianPolicy := preload("res://game/simulation/guardian_policy.gd")
const Simulation := preload("res://game/simulation/door_keeper_simulation.gd")

var _assertions := 0
var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_identical_inputs_replay_identically()
	_test_fixed_tick_four_direction_movement()
	_test_threshold_states()
	_test_return_to_post()
	_test_decision_record_contract()
	_test_reset_restores_initial_state()
	_test_wall_collision_bounds()
	_test_invalid_state_is_recovered()

	if _failures.is_empty():
		print("G-001 deterministic tests passed: %d assertions." % _assertions)
		quit(0)
		return
	for failure in _failures:
		push_error(failure)
	print("G-001 deterministic tests failed: %d failure(s), %d assertions." % [_failures.size(), _assertions])
	quit(1)


func _test_identical_inputs_replay_identically() -> void:
	var first := Simulation.new()
	var second := Simulation.new()
	var inputs: Array[Vector2] = []
	for index in 240:
		inputs.append(Vector2.RIGHT)
	for index in 30:
		inputs.append(Vector2.UP)
	for index in 180:
		inputs.append(Vector2.LEFT)
	for input_direction in inputs:
		first.step(input_direction)
		second.step(input_direction)
	_expect(first.player_position == second.player_position, "Replay player positions differ.")
	_expect(first.guardian_position == second.guardian_position, "Replay guardian positions differ.")
	_expect(first.guardian_state == second.guardian_state, "Replay guardian states differ.")
	_expect(
		JSON.stringify(first.decision_records) == JSON.stringify(second.decision_records),
		"Identical inputs produced different decision records."
	)
	var first_run := JSON.stringify(first.decision_records)
	first.reset()
	for input_direction in inputs:
		first.step(input_direction)
	_expect(JSON.stringify(first.decision_records) == first_run, "Reset replay produced different decision records.")


func _test_fixed_tick_four_direction_movement() -> void:
	var expected_distance := Simulation.PLAYER_SPEED * Simulation.FIXED_DELTA
	for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var simulation := Simulation.new()
		var start := simulation.player_position
		simulation.step(direction)
		_expect(
			is_equal_approx(simulation.player_position.distance_to(start), expected_distance),
			"Cardinal movement is not one frame-rate-independent fixed step."
		)
	var diagonal := Simulation.new()
	var diagonal_start := diagonal.player_position
	diagonal.step(Vector2(1.0, 1.0))
	_expect(
		is_equal_approx(diagonal.player_position.distance_to(diagonal_start), expected_distance),
		"Diagonal movement is faster than cardinal movement."
	)


func _test_threshold_states() -> void:
	var simulation := Simulation.new()
	simulation.player_position = Simulation.GUARDED_AREA_POSITION + Vector2(-Simulation.OBSERVATION_RANGE + 1.0, 0.0)
	var observed := simulation.step(Vector2.ZERO)
	_expect(observed["active_guardian_state"] == GuardianPolicy.STATE_OBSERVE, "Observation threshold did not select observe.")

	simulation.reset()
	simulation.player_position = Simulation.GUARDED_AREA_POSITION + Vector2(-Simulation.WARNING_RANGE + 1.0, 0.0)
	var warned := simulation.step(Vector2.ZERO)
	_expect(warned["active_guardian_state"] == GuardianPolicy.STATE_WARN, "Warning threshold did not select warn.")
	_expect(warned["reason_code"] == "player_inside_warning_range", "Warning reason code is incorrect.")
	_expect(warned["inside_warning_range"], "Warning perception was not recorded as active.")
	_expect(not warned["inside_blocking_range"], "Warning record incorrectly reports blocking range.")

	simulation.reset()
	simulation.player_position = Simulation.GUARDED_AREA_POSITION + Vector2(-Simulation.BLOCKING_RANGE + 1.0, 0.0)
	var blocked := simulation.step(Vector2.ZERO)
	_expect(blocked["active_guardian_state"] == GuardianPolicy.STATE_BLOCK, "Blocking threshold did not select block.")
	_expect(blocked["selected_action"] == GuardianPolicy.ACTION_BLOCK, "Blocking threshold did not select move_to_block.")
	_expect(blocked["inside_blocking_range"], "Blocking perception was not recorded as active.")


func _test_return_to_post() -> void:
	var simulation := Simulation.new()
	simulation.player_position = Simulation.GUARDED_AREA_POSITION + Vector2(-Simulation.BLOCKING_RANGE + 1.0, 0.0)
	for index in 40:
		simulation.step(Vector2.ZERO)
	var displaced_position := simulation.guardian_position
	_expect(displaced_position != Simulation.GUARDIAN_POST_POSITION, "Guardian never left its post to block.")

	simulation.player_position = Simulation.PLAYER_INITIAL_POSITION
	var returned := simulation.step(Vector2.ZERO)
	_expect(returned["active_guardian_state"] == GuardianPolicy.STATE_RETURN, "Guardian did not enter return state.")
	_expect(returned["selected_action"] == GuardianPolicy.ACTION_RETURN, "Guardian did not select return_to_post.")
	_expect(
		simulation.guardian_position.distance_to(Simulation.GUARDIAN_POST_POSITION)
		< displaced_position.distance_to(Simulation.GUARDIAN_POST_POSITION),
		"Return action did not move guardian toward its post."
	)
	for index in 90:
		simulation.step(Vector2.ZERO)
	_expect(simulation.guardian_position == Simulation.GUARDIAN_POST_POSITION, "Guardian did not reach its post.")
	_expect(simulation.guardian_state == GuardianPolicy.STATE_IDLE, "Guardian did not become idle after returning.")


func _test_decision_record_contract() -> void:
	var simulation := Simulation.new()
	var record := simulation.step(Vector2.RIGHT)
	_expect(DecisionRecord.is_complete(record), "Decision record is missing a required field.")
	_expect(record["selected_action"] in record["candidate_actions"], "Selected action is absent from candidates.")
	_expect(record["randomness_used"] == false, "Record incorrectly reports randomness.")
	_expect(record["deterministic_seed"] == "none", "Record lacks the no-randomness seed marker.")
	_expect(record["observed_player_position"] is Dictionary, "Player observation is not domain-friendly data.")


func _test_reset_restores_initial_state() -> void:
	var simulation := Simulation.new()
	for index in 120:
		simulation.step(Vector2.RIGHT)
	simulation.reset()
	_expect(simulation.player_position == Simulation.PLAYER_INITIAL_POSITION, "Reset did not restore player position.")
	_expect(simulation.guardian_position == Simulation.GUARDIAN_POST_POSITION, "Reset did not restore guardian position.")
	_expect(simulation.guardian_state == GuardianPolicy.STATE_IDLE, "Reset did not restore guardian state.")
	_expect(simulation.simulation_tick == 0, "Reset did not restore simulation tick.")
	_expect(simulation.decision_sequence == 0, "Reset did not restore decision sequence.")
	_expect(simulation.decision_records.is_empty(), "Reset did not clear decision records.")


func _test_wall_collision_bounds() -> void:
	var simulation := Simulation.new()
	var collided := false
	for index in 300:
		var record := simulation.step(Vector2.LEFT)
		collided = collided or record["player_wall_collision"]
	_expect(simulation.player_position.x == Simulation.ROOM_MIN.x, "Player crossed the left wall bound.")
	_expect(collided, "Wall collision was not recorded.")


func _test_invalid_state_is_recovered() -> void:
	var simulation := Simulation.new()
	simulation.player_position = Vector2(NAN, INF)
	var record := simulation.step(Vector2.ZERO)
	_expect(record["reason_code"] == "invalid_state_restored", "Invalid state did not use safe recovery.")
	_expect(simulation.player_position == Simulation.PLAYER_INITIAL_POSITION, "Invalid player position was not restored.")
	_expect(simulation.guardian_position == Simulation.GUARDIAN_POST_POSITION, "Invalid state changed the guardian post.")
	_expect(DecisionRecord.is_complete(record), "Invalid-state evidence is incomplete.")


func _expect(condition: bool, message: String) -> void:
	_assertions += 1
	if not condition:
		_failures.append(message)
