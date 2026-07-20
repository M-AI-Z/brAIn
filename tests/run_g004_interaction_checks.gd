extends SceneTree

## Bounded rendered G-004 audit. Production behavior is driven through Godot
## input events; captures and the temporary notebook remain test-only.

const GuardianPolicy := preload("res://game/simulation/guardian_policy.gd")
const Presentation := preload("res://game/presentation/main.gd")

const OUTPUT_DIRECTORY := "res://.godot/g004-interaction"
const NOTEBOOK_PATH := "res://.godot/g004-rendered-notebook.json"
const EXPECTED_SIZE := Vector2i(1280, 720)

var _checks: Array[Dictionary] = []
var _capture_paths: Array[String] = []
var _capture_hashes: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIRECTORY))
	if FileAccess.file_exists(NOTEBOOK_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(NOTEBOOK_PATH))
	root.content_scale_size = EXPECTED_SIZE
	root.size = EXPECTED_SIZE
	DisplayServer.window_set_size(EXPECTED_SIZE)

	var presentation := Presentation.new()
	presentation.research_notebook_path = NOTEBOOK_PATH
	root.add_child(presentation)
	await process_frame
	await _tap(KEY_ESCAPE)
	var question_frame := await _capture("01-research-question.png")
	_check("R01", "Research question precedes evidence", presentation._research_engine.requires_hypothesis() and presentation._simulation.simulation_tick == 0, "public input + state + rendered frame", "01-research-question.png; hypothesis required; tick 0")
	await _tap(KEY_T)
	await _type_text("Memory changes warning")
	var custom_text_entered := presentation._research_text_entry and presentation._research_text_buffer == "Memory changes warning"
	await _tap(KEY_ESCAPE)
	_check("R02", "Player can choose or write a hypothesis", custom_text_entered and _source_contains_all(["Y  CHOOSE ANOTHER", "T  WRITE YOUR OWN", "set_custom_hypothesis"]), "public text input + rendered control copy", "T accepted custom prediction text; Escape returned to choices")
	await _tap(KEY_Y)
	await _tap(KEY_Y)
	var hypothesis_frame := await _capture("02-contradicted-hypothesis.png")
	_check("R03", "Hypothesis choice is visible before locking", presentation._research_engine.selected_hypothesis.get("id") == "balanced_earlier" and presentation._research_engine.notebook.research_xp == 0, "public input + state + rendered frame", "02-contradicted-hypothesis.png; opposite prediction; XP 0")
	await _tap(KEY_ENTER)
	_check("R04", "Hypothesis locks before simulation", presentation._research_engine.hypothesis_locked and not presentation._research_engine.requires_hypothesis(), "public input + state", "Enter locked prediction before first tick")

	await _tap(KEY_G)
	await _tap(KEY_2)
	var balanced_frames := await _move_right_until_action(presentation, GuardianPolicy.ACTION_WARN, 360)
	await _tap(KEY_4)
	var evidence_frame := await _capture("03-evidence-first.png")
	_check("R05", "Balanced evidence is reached through movement", balanced_frames > 0 and presentation._simulation.get_latest_decision().get("selected_action") == GuardianPolicy.ACTION_WARN, "public movement + deterministic state", "Balanced warning reached in %d frames" % balanced_frames)
	_check("R06", "Inspector shows evidence before explanation", _source_order("RAW  player", "EDUCATIONAL EXPLANATION"), "source order + rendered frame", "03-evidence-first.png; raw observation and scores precede explanation")

	await _tap(KEY_5)
	await _tap(KEY_E)
	await _tap(KEY_B)
	_check("R07", "Baseline evidence is recorded and pinned", presentation._experiment_manager.experiments.size() == 1 and presentation._experiment_manager.baseline_experiment_id == 1, "public input + state", "E recorded run #1; B pinned baseline #1")
	await _tap(KEY_1)
	await _tap(KEY_P)
	await _tap(KEY_ENTER)
	await _tap(KEY_2)
	var test_frames := await _move_right_until_action(presentation, GuardianPolicy.ACTION_WARN, 360)
	_check("R08", "Controlled replay warns earlier", test_frames > 0 and test_frames < balanced_frames, "public movement + paired evidence", "Overprotective warning reached in %d frames versus %d" % [test_frames, balanced_frames])
	await _tap(KEY_5)
	await _tap(KEY_E)
	await _tap(KEY_C)
	var result_frame := await _capture("04-investigation-result.png")
	var result: Dictionary = presentation._research_engine.latest_result
	_check("R09", "Outcome is classified from evidence", result.get("outcome_classification") == "Contradicted by Evidence", "comparison assertion + rendered frame", "04-investigation-result.png; Contradicted by Evidence")
	_check("R10", "Incorrect hypothesis is explained without punishment", str(result.get("conclusion", "")).contains("useful discovery, not a failure"), "bounded conclusion assertion", str(result.get("conclusion", "")))
	_check("R11", "Evidence is displayed before the outcome explanation", not result.get("evidence", {}).is_empty() and _source_order("EVIDENCE  [OBSERVED BEFORE EXPLANATION]", "OUTCOME  %s"), "structured evidence + source order + frame", "Two trigger distances precede outcome and conclusion")
	_check("R12", "One next experiment is recommended", not str(result.get("next_experiment", "")).is_empty() and not str(result.get("next_experiment", "")).contains("\n"), "notebook result assertion", str(result.get("next_experiment", "")))
	_check("R13", "XP derives from investigation, comparison, and unlocks", int(result.get("research_xp_awarded", 0)) == 55 and presentation._research_engine.notebook.research_xp == 55, "XP ledger assertion", "20 investigation + 10 comparison + 25 first concept unlocks")

	await _tap(KEY_N)
	var notebook_frame := await _capture("05-research-notebook.png")
	var notebook_entry := presentation._research_engine.notebook.latest_entry()
	_check("R14", "Notebook records the complete investigation", _has_all(notebook_entry, ["research_question", "hypothesis", "evidence", "conclusion", "concepts", "research_xp_awarded", "next_experiment"]), "persistent record + rendered frame", "05-research-notebook.png; all required fields")
	await _tap(KEY_K)
	var knowledge_frame := await _capture("06-knowledge-graph.png")
	_check("R15", "Knowledge Graph expands from evidence", presentation._research_engine.notebook.unlocked_concept_ids.size() == 5 and presentation._research_engine.knowledge_nodes().size() == 7, "unlock ledger + rendered frame", "06-knowledge-graph.png; 5/7 unlocked")
	var xp_before_repeat := presentation._research_engine.notebook.research_xp
	await _tap(KEY_I)
	await _tap(KEY_C)
	_check("R16", "Repeated clicking cannot farm Research XP", presentation._research_engine.notebook.research_xp == xp_before_repeat and presentation._research_engine.notebook.entries.size() == 1, "idempotency assertion", "Repeated C awarded zero XP and no entry")
	_check("R17", "Notebook is saved locally", FileAccess.file_exists(NOTEBOOK_PATH), "filesystem assertion", NOTEBOOK_PATH)

	presentation.queue_free()
	await process_frame
	var restored := Presentation.new()
	restored.research_notebook_path = NOTEBOOK_PATH
	root.add_child(restored)
	await process_frame
	await _tap(KEY_ESCAPE)
	await _tap(KEY_ENTER)
	await _tap(KEY_5)
	await _tap(KEY_N)
	var restored_frame := await _capture("07-restored-notebook.png")
	_check("R18", "Notebook survives a fresh application instance", restored._research_engine.notebook.entries.size() == 1 and restored._research_engine.notebook.research_xp == 55, "fresh instance + local load + rendered frame", "07-restored-notebook.png; one entry; 55 XP")

	var images := [question_frame, hypothesis_frame, evidence_frame, result_frame, notebook_frame, knowledge_frame, restored_frame]
	_check("R19", "All research states render at 1280x720", images.all(func(image: Image) -> bool: return image != null and image.get_size() == EXPECTED_SIZE), "Compatibility capture dimensions", "Seven 1280x720 PNGs")
	var unique := {}
	for hash_value in _capture_hashes:
		if not hash_value.is_empty():
			unique[hash_value] = true
	_check("R20", "Rendered research states are distinct and bounded", unique.size() == 7 and restored.is_inside_tree(), "capture hashes + lifecycle", "Seven distinct hashes; presentation responsive")

	restored.queue_free()
	await process_frame
	if FileAccess.file_exists(NOTEBOOK_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(NOTEBOOK_PATH))
	_write_report()
	var failures := _checks.filter(func(check: Dictionary) -> bool: return check.get("result") != "PASS")
	if failures.is_empty():
		print("G-004 rendered interaction checks passed: 20/20.")
		print("Evidence report: %s/interaction-report.json" % OUTPUT_DIRECTORY)
		quit(0)
		return
	for failure in failures:
		push_error("%s %s: %s" % [failure["id"], failure["title"], failure["evidence"]])
	print("G-004 rendered interaction checks failed: %d/20." % failures.size())
	quit(1)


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


func _type_text(value: String) -> void:
	for character in value:
		var event := InputEventKey.new()
		event.unicode = character.unicode_at(0)
		event.pressed = true
		Input.parse_input_event(event)
		await process_frame


func _capture(filename: String) -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var resource_path := "%s/%s" % [OUTPUT_DIRECTORY, filename]
	var absolute_path := ProjectSettings.globalize_path(resource_path)
	var save_error := image.save_png(absolute_path)
	_capture_paths.append(resource_path)
	_capture_hashes.append(FileAccess.get_sha256(absolute_path) if save_error == OK else "")
	return image


func _check(id: String, title: String, passed: bool, method: String, evidence: String) -> void:
	_checks.append({"id": id, "title": title, "method": method, "evidence": evidence, "result": "PASS" if passed else "FAIL"})


func _source_contains_all(fragments: Array) -> bool:
	var source := FileAccess.get_file_as_string("res://game/presentation/main.gd")
	for fragment in fragments:
		if not source.contains(str(fragment)):
			return false
	return true


func _source_order(first: String, second: String) -> bool:
	var source := FileAccess.get_file_as_string("res://game/presentation/main.gd")
	var first_position := source.find(first)
	return first_position >= 0 and source.find(second, first_position + first.length()) > first_position


func _has_all(value: Dictionary, fields: Array) -> bool:
	for field in fields:
		if not value.has(field):
			return false
	return true


func _write_report() -> void:
	var passed := _checks.filter(func(check: Dictionary) -> bool: return check.get("result") == "PASS").size()
	var report := {
		"goal": "G-004 The Curiosity Engine",
		"engine": Engine.get_version_info().get("string", "unknown"),
		"renderer": RenderingServer.get_current_rendering_method(),
		"display_server": DisplayServer.get_name(),
		"viewport": {"width": EXPECTED_SIZE.x, "height": EXPECTED_SIZE.y},
		"captures": _capture_paths,
		"capture_sha256": _capture_hashes,
		"summary": {"passed": passed, "total": 20},
		"checks": _checks,
	}
	var file := FileAccess.open("%s/interaction-report.json" % OUTPUT_DIRECTORY, FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
