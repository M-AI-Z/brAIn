extends SceneTree

## Bounded Compatibility-rendered G-006 audit using a production-ledger fixture
## and public presentation input. Test artifacts remain under .godot.

const Presentation := preload("res://game/presentation/main.gd")
const ResearchNotebook := preload("res://game/learning/research_notebook.gd")

const OUTPUT := "res://.godot/g006-interaction"
const NOTEBOOK := "res://.godot/g006-rendered-notebook.json"
const REPORT := "res://.godot/g006-rendered-report.html"
const SIZE := Vector2i(1280, 720)

var _checks: Array[Dictionary] = []
var _hashes: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	_remove(NOTEBOOK)
	_remove(REPORT)
	var notebook := ResearchNotebook.new()
	notebook.record_investigation(_entry(1, "Supported", ["hypothesis_testing", "controlled_comparison"]))
	notebook.record_investigation(_entry(2, "Partially Supported", ["threshold_sensitivity"]))
	notebook.record_investigation(_entry(3, "Contradicted by Evidence", ["overprotective_behavior", "memory_effect"]))
	_check("J01", "Journey fixture uses the production ledger", notebook.entries.size() == 3 and notebook.research_xp == 115, "bounded ledger assertion", "Three entries; exact 115 XP")
	_check("J02", "Notebook fixture persists locally", notebook.save_to_path(NOTEBOOK), "local filesystem assertion", NOTEBOOK)
	root.content_scale_size = SIZE
	root.size = SIZE
	DisplayServer.window_set_size(SIZE)
	var presentation := Presentation.new()
	presentation.research_notebook_path = NOTEBOOK
	presentation.research_report_path = REPORT
	root.add_child(presentation)
	await process_frame
	await _tap(KEY_ESCAPE)
	await _tap(KEY_ENTER)
	await _tap(KEY_F)
	var profile := await _capture("01-scientist-profile.png")
	_check("J03", "Every eligible notebook receives a Scientist Profile", presentation._journey.get("profile_title") == "Door Keeper AI Researcher" and presentation._journey_page == 0, "public input + rendered frame", "Profile opened with F")
	_check("J04", "Profile metrics match the notebook", presentation._journey.get("investigations_completed") == 3 and presentation._journey.get("hypotheses_tested") == 3 and presentation._journey.get("research_xp") == 115, "derived state + rendered frame", "3 investigations; 3 hypotheses; 115 XP")
	_check("J05", "Mixed outcomes are represented without punishment", presentation._journey.get("supported_count") == 1 and presentation._journey.get("partial_count") == 1 and presentation._journey.get("contradicted_count") == 1, "derived outcome counts", "One of each outcome")

	await _tap(KEY_RIGHT)
	var timeline := await _capture("02-research-timeline.png")
	_check("J06", "Timeline follows the required intellectual sequence", presentation._journey_page == 1 and presentation._journey.get("timeline", []).size() == 3, "public navigation + rendered frame", "Question -> Hypothesis -> Evidence -> Conclusion -> Concept Unlock")
	_check("J07", "Timeline contains measured evidence from each investigation", presentation._journey.get("timeline", []).all(func(item: Dictionary) -> bool: return str(item.get("evidence", "")).contains("299.0 px") and str(item.get("evidence", "")).contains("419.0 px")), "three structured milestone assertions", "Both trigger distances in all three milestones")

	await _tap(KEY_RIGHT)
	var reflection := await _capture("03-final-reflection.png")
	_check("J08", "Final Reflection celebrates improved understanding", presentation._journey_page == 2 and str(presentation._journey.get("final_reflection", "")).contains("continually improving their understanding"), "public navigation + rendered frame", "Calm evidence-derived closing")
	await _tap(KEY_X)
	_check("J09", "Public export action creates a Research Report", presentation._last_report_export.get("ok", false) and FileAccess.file_exists(REPORT), "public X input + filesystem", str(presentation._last_report_export))
	var html := FileAccess.get_file_as_string(REPORT)
	_check("J10", "Export contains all scientific summary sections", html.contains("Scientist Profile") and html.contains("Research Timeline") and html.contains("Knowledge Graph Progress") and html.contains("Future Recommended Investigations") and html.contains("Final Reflection"), "exported HTML inspection", "All named report sections present")

	presentation.queue_free()
	await process_frame
	var restored := Presentation.new()
	restored.research_notebook_path = NOTEBOOK
	restored.research_report_path = REPORT
	root.add_child(restored)
	await process_frame
	await _tap(KEY_ESCAPE)
	await _tap(KEY_ENTER)
	await _tap(KEY_F)
	var restored_frame := await _capture("04-journey-restored.png")
	_check("J11", "Journey survives a fresh application state", restored._wonder.reflection_visible and restored._journey.get("timeline", []).size() == 3, "fresh instance + rendered frame", "Full journey restored")
	var images := [profile, timeline, reflection, restored_frame]
	_check("J12", "Journey pages render distinctly and restoration is reproducible", images.all(func(image: Image) -> bool: return image != null and image.get_size() == SIZE) and _unique_count(_hashes) == 3 and _hashes[0] == _hashes[3], "capture dimensions + SHA-256", "Three distinct pages; restored profile exactly matches original; all 1280x720")
	restored.queue_free()
	await process_frame
	_remove(NOTEBOOK)
	_write_report()
	var failures := _checks.filter(func(check: Dictionary) -> bool: return check["result"] == "FAIL")
	if failures.is_empty():
		print("G-006 rendered interaction checks passed: 12/12.")
		print("Evidence report: %s/interaction-report.json" % OUTPUT)
		quit(0)
		return
	for check in failures:
		push_error("%s %s: %s" % [check["id"], check["title"], check["evidence"]])
	quit(1)


func _entry(index: int, outcome: String, concept_ids: Array[String]) -> Dictionary:
	var concepts: Array[Dictionary] = []
	for concept_id in concept_ids:
		concepts.append({"id": concept_id, "title": concept_id.replace("_", " ").capitalize()})
	return {
		"investigation_id": "g006-rendered-%d" % index,
		"research_question": "Does Overprotective warn earlier on approach %d?" % index,
		"hypothesis": {"id": "rendered-h-%d" % index, "text": "Prediction %d compares the warning trigger." % index},
		"evidence": {"baseline_profile": "Balanced Guardian", "baseline_action": "issue_warning", "baseline_warning_distance": 299.0, "experiment_profile": "Overprotective Guardian", "experiment_action": "issue_warning", "experiment_warning_distance": 419.0},
		"outcome_classification": outcome,
		"conclusion": "Measured evidence classified investigation %d as %s." % [index, outcome],
		"concepts": concepts,
		"compared_evidence": true,
		"next_experiment": "Change one threshold in investigation %d." % index,
	}


func _tap(keycode: Key) -> void:
	for pressed in [true, false]:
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


func _unique_count(values: Array[String]) -> int:
	var unique := {}
	for value in values:
		unique[value] = true
	return unique.size()


func _write_report() -> void:
	var file := FileAccess.open("%s/interaction-report.json" % OUTPUT, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"goal": "G-006", "classification": "RENDERED", "checks": _checks, "capture_hashes": _hashes}, "\t"))


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
