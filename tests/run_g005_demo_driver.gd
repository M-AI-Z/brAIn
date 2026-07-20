extends SceneTree

## Test-only, headless public-input driver for three complete investigations.
## It uses production input routes and is excluded from exported builds.

const Presentation := preload("res://game/presentation/main.gd")
const GuardianPolicy := preload("res://game/simulation/guardian_policy.gd")

var _assertions := 0
var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var path := "res://.godot/g005-public-driver-notebook.json"
	_remove(path)
	var presentation := Presentation.new()
	presentation.research_notebook_path = path
	root.add_child(presentation)
	await process_frame
	await _tap(KEY_ESCAPE)
	await _tap(KEY_ENTER)
	await _run_investigation(presentation, 1)
	await _prepare_next(presentation, 2, 2)
	await _run_investigation(presentation, 2)
	await _prepare_next(presentation, 3, 1)
	await _run_investigation(presentation, 3)

	var notebook = presentation._research_engine.notebook
	_expect(notebook.entries.size() == 3, "Three public flows did not create three notebook entries.")
	_expect(notebook.research_xp == 115, "Research XP was not bounded across three investigations.")
	_expect(presentation._wonder.reflection.get("ready", false), "Reflection did not derive from the third investigation.")
	_expect(presentation._wonder.reflection.get("supported_count") == 1, "Supported history was not reflected.")
	_expect(presentation._wonder.reflection.get("partial_count") == 1, "Partial history was not reflected.")
	_expect(presentation._wonder.reflection.get("contradicted_count") == 1, "Contradicted history was not reflected.")
	await _tap(KEY_F)
	_expect(presentation._wonder.reflection_visible, "F did not open the evidence-derived reflection.")
	await _tap(KEY_ENTER)
	await _tap(KEY_N)
	await _tap(KEY_COMMA)
	_expect(presentation._wonder.notebook_offset == 1, "Notebook history could not be browsed through public input.")
	await _tap(KEY_PERIOD)
	_expect(presentation._wonder.notebook_offset == 0, "Notebook could not return to latest through public input.")
	await _tap(KEY_K)
	await _tap(KEY_DOWN)
	_expect(presentation._wonder.selected_graph_index == 1, "Knowledge Graph concepts could not be revisited through public input.")
	_expect(FileAccess.file_exists(path), "Three-investigation notebook was not persisted locally.")

	if presentation._ambience_audio != null:
		presentation._ambience_audio.stop()
	if presentation._unlock_audio != null:
		presentation._unlock_audio.stop()
	presentation.queue_free()
	await process_frame
	var restored := Presentation.new()
	restored.research_notebook_path = path
	root.add_child(restored)
	await process_frame
	await _tap(KEY_ESCAPE)
	await _tap(KEY_ENTER)
	await _tap(KEY_F)
	_expect(restored._wonder.reflection_visible, "Reflection was not restored in a fresh application instance.")
	_expect(restored._research_engine.notebook.entries.size() == 3, "Fresh instance lost investigation history.")
	if restored._ambience_audio != null:
		restored._ambience_audio.stop()
	if restored._unlock_audio != null:
		restored._unlock_audio.stop()
	restored.queue_free()
	await process_frame
	_remove(path)
	if _failures.is_empty():
		print("G-005 public-input demo driver passed: %d assertions, 3 complete flows." % _assertions)
		quit(0)
		return
	for failure in _failures:
		push_error(failure)
	print("G-005 public-input demo driver failed: %d failure(s), %d assertions." % [_failures.size(), _assertions])
	quit(1)


func _prepare_next(presentation, flow: int, hypothesis_cycles: int) -> void:
	await _tap(KEY_1)
	await _tap(KEY_BACKSPACE)
	_expect(presentation._simulation.active_configuration.get("profile_name") == "Balanced Guardian", "Flow %d did not restore Balanced." % flow)
	await _tap(KEY_G)
	_expect(presentation._research_engine.requires_hypothesis(), "Flow %d did not open a fresh question." % flow)
	for _cycle in hypothesis_cycles:
		await _tap(KEY_Y)
	await _tap(KEY_ENTER)


func _run_investigation(presentation, flow: int) -> void:
	await _tap(KEY_G)
	await _tap(KEY_2)
	var balanced_frames := await _move_right_until_action(presentation, GuardianPolicy.ACTION_WARN, 360)
	_expect(balanced_frames > 0, "Flow %d Balanced route did not warn." % flow)
	await _tap(KEY_5)
	await _tap(KEY_E)
	await _tap(KEY_B)
	await _tap(KEY_1)
	await _tap(KEY_P)
	await _tap(KEY_ENTER)
	_expect(presentation._simulation.active_configuration.get("profile_name") == "Overprotective Guardian", "Flow %d did not apply Overprotective." % flow)
	await _tap(KEY_2)
	var test_frames := await _move_right_until_action(presentation, GuardianPolicy.ACTION_WARN, 360)
	_expect(test_frames > 0 and test_frames < balanced_frames, "Flow %d did not reproduce the earlier warning." % flow)
	await _tap(KEY_5)
	await _tap(KEY_E)
	await _tap(KEY_C)
	_expect(presentation._research_engine.investigation_complete, "Flow %d did not close the investigation." % flow)
	_expect(presentation._wonder.publication.get("title") == "RESEARCH PUBLISHED", "Flow %d did not publish its discovery." % flow)


func _move_right_until_action(presentation, expected_action: String, maximum_frames: int) -> int:
	await _key(KEY_D, true)
	var reached_at := -1
	for frame_index in maximum_frames:
		await physics_frame
		if presentation._simulation.get_latest_decision().get("selected_action") == expected_action:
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


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _expect(condition: bool, message: String) -> void:
	_assertions += 1
	if not condition:
		_failures.append(message)
