extends SceneTree

## Test-only public-input driver for the complete canonical demo. It is excluded
## from export_presets.cfg and never participates in production behavior.

const Presentation := preload("res://game/presentation/main.gd")
const GuardianPolicy := preload("res://game/simulation/guardian_policy.gd")

var _assertions := 0
var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var presentation := Presentation.new()
	root.add_child(presentation)
	await process_frame
	_expect(presentation._ux.onboarding_visible, "Fresh application did not start with onboarding.")
	await _tap(KEY_ESCAPE)
	_expect(not presentation._ux.onboarding_visible, "Public Escape input did not dismiss onboarding.")

	await _run_canonical_flow(presentation, 1)
	await _prepare_repeat(presentation)
	await _run_canonical_flow(presentation, 2)

	_expect(presentation._experiment_manager.experiments.size() == 4, "Repeated flow leaked or lost experiment records.")
	_expect(presentation._experiment_manager.baseline_experiment_id == 3, "Repeated flow did not replace the baseline with run #3.")
	_expect(int(presentation._latest_comparison.get("experiment_id", -1)) == 4, "Repeated flow did not compare run #4.")
	_expect(presentation._ux.guide_complete, "Repeated flow did not complete the guide.")

	presentation.queue_free()
	await process_frame
	if _failures.is_empty():
		print("G-003B public-input demo driver passed: %d assertions, 2 complete flows." % _assertions)
		quit(0)
		return
	for failure in _failures:
		push_error(failure)
	print("G-003B public-input demo driver failed: %d failure(s), %d assertions." % [_failures.size(), _assertions])
	quit(1)


func _run_canonical_flow(presentation, flow_number: int) -> void:
	await _tap(KEY_G)
	_expect(presentation._ux.guide_step == 1, "Flow %d did not confirm applied Balanced." % flow_number)
	await _tap(KEY_2)
	var balanced_frames := await _move_right_until_action(presentation, GuardianPolicy.ACTION_WARN, 360)
	_expect(balanced_frames > 0, "Flow %d Balanced route did not reach warning through movement input." % flow_number)
	var balanced_record: Dictionary = presentation._simulation.get_latest_decision()
	_expect(balanced_record.get("selected_action") == GuardianPolicy.ACTION_WARN, "Flow %d Balanced action was not warning." % flow_number)
	await _tap(KEY_4)
	_expect(presentation._ux.guide_step == 3, "Flow %d Inspect gate did not advance from real evidence." % flow_number)
	await _tap(KEY_5)
	await _tap(KEY_E)
	var expected_baseline_id := 1 if flow_number == 1 else 3
	_expect(presentation._experiment_manager.baseline_experiment_id != expected_baseline_id, "Flow %d recording alone pinned the baseline." % flow_number)
	await _tap(KEY_B)
	_expect(presentation._experiment_manager.baseline_experiment_id == expected_baseline_id, "Flow %d did not pin its Balanced baseline." % flow_number)

	await _tap(KEY_1)
	await _tap(KEY_P)
	_expect(presentation._builder_draft.get("profile_name") == "Overprotective Guardian", "Flow %d did not select Overprotective through public input." % flow_number)
	await _tap(KEY_ENTER)
	_expect(presentation._simulation.active_configuration.get("profile_name") == "Overprotective Guardian" and presentation._simulation.simulation_tick == 0, "Flow %d did not apply/reset Overprotective." % flow_number)
	await _tap(KEY_2)
	var overprotective_frames := await _move_right_until_action(presentation, GuardianPolicy.ACTION_WARN, 360)
	_expect(overprotective_frames > 0, "Flow %d Overprotective route did not reach warning." % flow_number)
	_expect(overprotective_frames < balanced_frames, "Flow %d Overprotective did not warn earlier than Balanced." % flow_number)
	await _tap(KEY_5)
	await _tap(KEY_E)
	await _tap(KEY_C)
	_expect(presentation._latest_comparison.get("ok", false), "Flow %d comparison was unavailable." % flow_number)
	_expect(presentation._ux.guide_complete, "Flow %d guide did not complete." % flow_number)
	var conclusion := str(presentation._latest_comparison.get("educational_conclusion", ""))
	_expect(conclusion.contains("warning range") and conclusion.contains("earlier"), "Flow %d conclusion did not explain earlier warning from range evidence." % flow_number)


func _prepare_repeat(presentation) -> void:
	await _tap(KEY_1)
	await _tap(KEY_BACKSPACE)
	_expect(presentation._simulation.active_configuration.get("profile_name") == "Balanced Guardian", "Repeat preparation did not restore Balanced.")
	_expect(presentation._simulation.simulation_tick == 0, "Repeat preparation did not reset simulation state.")


func _move_right_until_action(presentation, expected_action: String, maximum_frames: int) -> int:
	await _key(KEY_D, true)
	var reached_at := -1
	for frame_index in maximum_frames:
		await physics_frame
		var record: Dictionary = presentation._simulation.get_latest_decision()
		if record.get("selected_action") == expected_action:
			reached_at = frame_index + 1
			break
	await _key(KEY_D, false)
	return reached_at


func _tap(keycode: Key) -> void:
	await _key(keycode, true)
	await _key(keycode, false)


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	await process_frame


func _expect(condition: bool, message: String) -> void:
	_assertions += 1
	if not condition:
		_failures.append(message)
