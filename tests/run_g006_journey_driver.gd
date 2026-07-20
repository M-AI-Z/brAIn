extends SceneTree

## Headless public-input journey/export driver. The notebook fixture is created
## through the production bounded ledger and remains outside exported behavior.

const Presentation := preload("res://game/presentation/main.gd")
const ResearchNotebook := preload("res://game/learning/research_notebook.gd")

const NOTEBOOK := "res://.godot/g006-journey-notebook.json"
const REPORT := "res://.godot/g006-scientist-report.html"

var _assertions := 0
var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_remove(NOTEBOOK)
	_remove(REPORT)
	var empty_presentation := Presentation.new()
	empty_presentation.research_notebook_path = NOTEBOOK
	empty_presentation.research_report_path = REPORT
	root.add_child(empty_presentation)
	await process_frame
	await _tap(KEY_ESCAPE)
	await _tap(KEY_ENTER)
	await _tap(KEY_F)
	_expect(empty_presentation._wonder.reflection_visible, "A player with no completed investigation could not open their honest Journey.")
	_expect(empty_presentation._journey.get("investigations_completed") == 0 and empty_presentation._journey.get("research_level") == "Curious Observer", "Empty Journey fabricated research progress.")
	await _tap(KEY_X)
	_expect(empty_presentation._last_report_export.get("ok", false) and FileAccess.file_exists(REPORT), "Empty Journey could not export its honest local report.")
	empty_presentation.queue_free()
	await process_frame
	_remove(REPORT)

	var notebook := ResearchNotebook.new()
	_expect(notebook.record_investigation(_entry(1, "Supported", ["hypothesis_testing", "controlled_comparison"])).get("ok", false), "Supported fixture was rejected by production notebook.")
	_expect(notebook.record_investigation(_entry(2, "Partially Supported", ["threshold_sensitivity"])).get("ok", false), "Partial fixture was rejected by production notebook.")
	_expect(notebook.record_investigation(_entry(3, "Contradicted by Evidence", ["overprotective_behavior", "memory_effect"])).get("ok", false), "Contradicted fixture was rejected by production notebook.")
	_expect(notebook.save_to_path(NOTEBOOK), "Production notebook could not persist the journey fixture.")

	var presentation := Presentation.new()
	presentation.research_notebook_path = NOTEBOOK
	presentation.research_report_path = REPORT
	root.add_child(presentation)
	await process_frame
	await _tap(KEY_ESCAPE)
	await _tap(KEY_ENTER)
	_expect(presentation._journey.get("ready", false), "Fresh presentation did not derive a journey from its notebook.")
	_expect(presentation._journey.get("research_xp") == notebook.research_xp, "Journey XP differs from the production ledger.")
	await _tap(KEY_F)
	_expect(presentation._wonder.reflection_visible and presentation._journey_page == 0, "F did not open Scientist Profile page.")
	await _tap(KEY_RIGHT)
	_expect(presentation._journey_page == 1, "Right input did not open Research Timeline.")
	await _tap(KEY_RIGHT)
	_expect(presentation._journey_page == 2, "Right input did not open Final Reflection.")
	await _tap(KEY_RIGHT)
	_expect(presentation._journey_page == 0, "Journey pages did not wrap safely.")
	await _tap(KEY_LEFT)
	_expect(presentation._journey_page == 2, "Journey reverse navigation did not wrap safely.")
	await _tap(KEY_X)
	_expect(presentation._last_report_export.get("ok", false), "Public X action did not export the Research Report.")
	_expect(FileAccess.file_exists(REPORT), "Public report export did not create a local file.")
	var html := FileAccess.get_file_as_string(REPORT)
	_expect(html.contains("Scientist Profile") and html.contains("Investigation 1") and html.contains("Final Reflection"), "Exported report does not contain the complete journey.")
	_expect(html.contains(str(notebook.research_xp)), "Exported report does not contain exact ledger XP.")
	await _tap(KEY_ENTER)
	_expect(not presentation._wonder.reflection_visible, "Enter did not return from the journey to the lab.")

	var expected_reflection := str(presentation._journey.get("final_reflection", ""))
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
	_expect(restored._journey.get("timeline", []).size() == 3 and restored._wonder.reflection_visible, "Fresh application state did not restore the complete journey.")
	_expect(restored._journey.get("final_reflection") == expected_reflection, "Fresh state changed the evidence-derived ending.")
	restored.queue_free()
	await process_frame
	_remove(NOTEBOOK)
	_remove(REPORT)
	if _failures.is_empty():
		print("G-006 public-input journey driver passed: %d assertions." % _assertions)
		quit(0)
		return
	for failure in _failures:
		push_error(failure)
	quit(1)


func _entry(index: int, outcome: String, concept_ids: Array[String]) -> Dictionary:
	var concepts: Array[Dictionary] = []
	for concept_id in concept_ids:
		concepts.append({"id": concept_id, "title": concept_id.replace("_", " ").capitalize()})
	return {
		"investigation_id": "g006-%d" % index,
		"research_question": "Question %d: will the changed guardian warn earlier?" % index,
		"hypothesis": {"id": "h-%d" % index, "text": "Hypothesis %d about warning evidence." % index},
		"evidence": {"baseline_profile": "Balanced Guardian", "baseline_action": "issue_warning", "baseline_warning_distance": 299.0, "experiment_profile": "Overprotective Guardian", "experiment_action": "issue_warning", "experiment_warning_distance": 419.0},
		"outcome_classification": outcome,
		"conclusion": "Conclusion %d follows the recorded trigger evidence." % index,
		"concepts": concepts,
		"compared_evidence": true,
		"next_experiment": "Recommended controlled investigation %d." % index,
	}


func _tap(keycode: Key) -> void:
	var press := InputEventKey.new()
	press.keycode = keycode
	press.physical_keycode = keycode
	press.pressed = true
	Input.parse_input_event(press)
	await process_frame
	var release := InputEventKey.new()
	release.keycode = keycode
	release.physical_keycode = keycode
	release.pressed = false
	Input.parse_input_event(release)
	await process_frame


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _expect(condition: bool, message: String) -> void:
	_assertions += 1
	if not condition:
		_failures.append(message)
