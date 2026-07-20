extends SceneTree

## Bounded Compatibility-renderer audit for G-005. Production behavior is
## driven through public input; frames and notebook are test-only artifacts.

const Presentation := preload("res://game/presentation/main.gd")
const GuardianPolicy := preload("res://game/simulation/guardian_policy.gd")
const OUTPUT := "res://.godot/g005-interaction"
const NOTEBOOK := "res://.godot/g005-rendered-notebook.json"
const SIZE := Vector2i(1280, 720)

var _checks: Array[Dictionary] = []
var _hashes: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	_remove(NOTEBOOK)
	root.content_scale_size = SIZE
	root.size = SIZE
	DisplayServer.window_set_size(SIZE)
	var presentation := Presentation.new()
	presentation.research_notebook_path = NOTEBOOK
	root.add_child(presentation)
	await process_frame
	await _tap(KEY_ESCAPE)
	await _tap(KEY_ENTER)
	await _run_flow(presentation)
	var publication := await _capture("01-research-published.png")
	_check("W01", "Discovery publication renders from evidence", presentation._wonder.publication_ticks > 0 and presentation._wonder.publication.get("concept_count") == 5, "public input + state + rendered frame", "RESEARCH PUBLISHED; five first concepts")
	await _tap(KEY_SPACE)
	await _tap(KEY_N)
	var first_notebook := await _capture("02-living-notebook.png")
	_check("W02", "Notebook renders a complete living entry", presentation._research_engine.notebook.entries.size() == 1 and presentation._wonder.notebook_offset == 0, "public input + rendered frame", "Entry 1/1 with question, evidence, conclusion")

	await _prepare(presentation, 2)
	await _run_flow(presentation)
	await _tap(KEY_SPACE)
	await _tap(KEY_N)
	await _tap(KEY_COMMA)
	var history := await _capture("03-notebook-history.png")
	_check("W03", "Earlier notebook discoveries are browsable", presentation._wonder.notebook_offset == 1, "public input + rendered frame", "Comma opened entry 1/2")
	await _tap(KEY_K)
	await _tap(KEY_DOWN)
	var graph := await _capture("04-connected-knowledge-graph.png")
	_check("W04", "Connected graph is navigable", presentation._wonder.selected_graph_index == 1 and presentation._research_engine.notebook.unlocked_concept_ids.size() == 5, "public input + graph state + rendered frame", "Selected relationship 2; 5/7 unlocked")

	await _prepare(presentation, 1)
	await _run_flow(presentation)
	await _tap(KEY_F)
	var reflection := await _capture("05-research-reflection.png")
	var reflected: Dictionary = presentation._wonder.reflection
	_check("W05", "Reflection summarizes actual investigation history", reflected.get("supported_count") == 1 and reflected.get("partial_count") == 1 and reflected.get("contradicted_count") == 1, "three public flows + rendered frame", "1 supported; 1 partial; 1 contradicted")
	_check("W06", "Reflection rewards revision rather than correctness", str(reflected.get("encouragement", "")).contains("changes their mind"), "bounded deterministic copy", str(reflected.get("encouragement", "")))

	presentation.queue_free()
	await process_frame
	var restored := Presentation.new()
	restored.research_notebook_path = NOTEBOOK
	root.add_child(restored)
	await process_frame
	await _tap(KEY_ESCAPE)
	await _tap(KEY_ENTER)
	await _tap(KEY_F)
	var restored_frame := await _capture("06-reflection-restored.png")
	_check("W07", "Reflection survives a fresh application state", restored._wonder.reflection_visible and restored._research_engine.notebook.entries.size() == 3, "fresh instance + local persistence + rendered frame", "Three investigations restored")
	var images := [publication, first_notebook, history, graph, reflection, restored_frame]
	_check("W08", "All G-005 evidence frames are 1280x720", images.all(func(image: Image) -> bool: return image != null and image.get_size() == SIZE), "captured frame dimensions", "Six 1280x720 PNGs")
	var unique := {}
	for hash_value in _hashes:
		unique[hash_value] = true
	_check("W09", "Rendered discovery states are distinct", unique.size() == 6, "SHA-256 capture hashes", "Six unique rendered states")
	restored.queue_free()
	await process_frame
	_remove(NOTEBOOK)
	_write_report()
	var failed := _checks.filter(func(check: Dictionary) -> bool: return check["result"] == "FAIL")
	if failed.is_empty():
		print("G-005 rendered interaction checks passed: 9/9.")
		print("Evidence report: %s/interaction-report.json" % OUTPUT)
		quit(0)
		return
	for check in failed:
		push_error("%s %s: %s" % [check["id"], check["title"], check["evidence"]])
	quit(1)


func _prepare(presentation, cycles: int) -> void:
	await _tap(KEY_1)
	await _tap(KEY_BACKSPACE)
	await _tap(KEY_G)
	for _cycle in cycles:
		await _tap(KEY_Y)
	await _tap(KEY_ENTER)


func _run_flow(presentation) -> void:
	await _tap(KEY_G)
	await _tap(KEY_2)
	await _move_right_until_action(presentation, GuardianPolicy.ACTION_WARN, 360)
	await _tap(KEY_5)
	await _tap(KEY_E)
	await _tap(KEY_B)
	await _tap(KEY_1)
	await _tap(KEY_P)
	await _tap(KEY_ENTER)
	await _tap(KEY_2)
	await _move_right_until_action(presentation, GuardianPolicy.ACTION_WARN, 360)
	await _tap(KEY_5)
	await _tap(KEY_E)
	await _tap(KEY_C)


func _move_right_until_action(presentation, action: String, maximum_frames: int) -> void:
	await _key(KEY_D, true)
	for _frame in maximum_frames:
		await physics_frame
		if presentation._simulation.get_latest_decision().get("selected_action") == action:
			break
	await _key(KEY_D, false)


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


func _capture(filename: String) -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var absolute := ProjectSettings.globalize_path("%s/%s" % [OUTPUT, filename])
	image.save_png(absolute)
	_hashes.append(FileAccess.get_sha256(absolute))
	return image


func _check(id: String, title: String, passed: bool, method: String, evidence: String) -> void:
	_checks.append({"id": id, "title": title, "method": method, "evidence": evidence, "result": "PASS" if passed else "FAIL"})


func _write_report() -> void:
	var file := FileAccess.open("%s/interaction-report.json" % OUTPUT, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"goal": "G-005", "classification": "RENDERED", "checks": _checks, "capture_hashes": _hashes}, "\t"))


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
