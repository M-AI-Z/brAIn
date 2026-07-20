extends SceneTree

const ScientistJourney := preload("res://game/learning/scientist_journey.gd")
const ResearchReport := preload("res://game/learning/research_report.gd")

var _assertions := 0
var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var entries: Array[Dictionary] = [
		_entry(1, "Supported", "Will <Balanced> warn later?", ["hypothesis_testing", "controlled_comparison"]),
		_entry(2, "Partially Supported", "Will the same action trigger?", ["threshold_sensitivity"]),
		_entry(3, "Contradicted by Evidence", "Will Balanced warn earlier?", ["overprotective_behavior", "memory_effect"]),
	]
	var concepts: Array[String] = ["hypothesis_testing", "controlled_comparison", "threshold_sensitivity", "overprotective_behavior", "memory_effect"]
	_test_journey(entries, concepts)
	_test_report(entries, concepts)
	if _failures.is_empty():
		print("G-006 Scientist's Journey tests passed: %d assertions." % _assertions)
		quit(0)
		return
	for failure in _failures:
		push_error(failure)
	print("G-006 tests failed: %d failure(s), %d assertions." % [_failures.size(), _assertions])
	quit(1)


func _test_journey(entries: Array[Dictionary], concepts: Array[String]) -> void:
	var early := ScientistJourney.create(entries.slice(0, 2), concepts, 85)
	_expect(early.get("ready", false) and not early.get("reflection_ready", true) and early.get("investigations_remaining") == 1, "Early progress did not receive an honest journey before the culminating reflection.")
	var journey := ScientistJourney.create(entries, concepts, 115)
	_expect(journey.get("ready", false), "Journey did not become ready after three investigations.")
	_expect(journey.get("investigations_completed") == 3, "Investigation count was fabricated or lost.")
	_expect(journey.get("hypotheses_tested") == 3, "Hypothesis count was not derived from stored hypotheses.")
	_expect(journey.get("supported_count") == 1 and journey.get("partial_count") == 1 and journey.get("contradicted_count") == 1, "Outcome counts do not match notebook history.")
	_expect(journey.get("concepts_discovered") == 5, "Concept count does not match unlocked IDs.")
	_expect(journey.get("research_xp") == 115, "Research XP was recalculated or fabricated.")
	_expect(journey.get("evidence_records_reviewed") == 6, "Evidence reviewed does not match three controlled comparisons.")
	_expect(journey.get("research_level") == "Reflective AI Researcher", "Research Level does not reflect proven progress.")
	_expect(journey.get("timeline", []).size() == 3, "Timeline does not contain every investigation.")
	var first: Dictionary = journey["timeline"][0]
	_expect(first.get("question") == "Will <Balanced> warn later?", "Timeline question differs from notebook source.")
	_expect(first.get("hypothesis") == "Prediction 1", "Timeline hypothesis differs from notebook source.")
	_expect(str(first.get("evidence", "")).contains("299.0 px") and str(first.get("evidence", "")).contains("419.0 px"), "Timeline omitted measured evidence.")
	_expect(first.get("outcome") == "Supported", "Timeline outcome differs from notebook source.")
	_expect(first.get("concept_unlocks", []).size() == 2, "Timeline concept unlocks differ from the recorded entry.")
	_expect(journey.get("remaining_concepts", []).size() == 2, "Remaining concepts are not catalog minus discoveries.")
	_expect(journey.get("future_investigations", []).size() == 3, "Future recommendations were not derived from notebook entries.")
	_expect(str(journey.get("evolution", "")).contains("confirms, qualifies, and challenges"), "Mixed evidence did not personalize intellectual growth.")
	_expect(str(journey.get("final_reflection", "")).contains("not defined by always being right"), "Final reflection celebrates correctness instead of improvement.")
	_expect(journey == ScientistJourney.create(entries, concepts, 115), "Scientist's Journey is not deterministic.")


func _test_report(entries: Array[Dictionary], concepts: Array[String]) -> void:
	var path := "res://.godot/g006-research-report-test.html"
	_remove(path)
	var no_entries: Array[Dictionary] = []
	var no_concepts: Array[String] = []
	var empty := ScientistJourney.create(no_entries, no_concepts, 0)
	var empty_export := ResearchReport.export_to_path(empty, path)
	_expect(empty_export.get("ok", false), "A player without completed investigations could not export an honest journey.")
	var empty_html := FileAccess.get_file_as_string(path)
	_expect(empty_html.contains("Your first investigation is still ahead") and empty_html.contains("<strong>Investigations</strong>0"), "Empty report fabricated progress or omitted the invitation to begin.")
	var journey := ScientistJourney.create(entries, concepts, 115)
	var exported := ResearchReport.export_to_path(journey, path)
	_expect(exported.get("ok", false) and FileAccess.file_exists(path), "Local Research Report did not export.")
	var html := FileAccess.get_file_as_string(path)
	for heading in ["Scientist Profile", "Research Timeline", "Knowledge Graph Progress", "Key discoveries", "Remaining concepts", "Future Recommended Investigations", "Final Reflection"]:
		_expect(html.contains(heading), "Research Report is missing section: %s" % heading)
	_expect(html.contains("Research Level 4: Reflective AI Researcher"), "Report omitted the evidence-derived Research Level.")
	_expect(html.contains("Evidence Records") and html.contains("Concepts"), "Report profile omitted evidence or concept progress.")
	_expect(html.contains("115") and html.contains("Investigation 3"), "Report omitted exact XP or timeline history.")
	_expect(html.contains("Will &lt;Balanced&gt; warn later?") and not html.contains("Will <Balanced> warn later?"), "Report did not safely escape notebook text.")
	_expect(html.contains("No achievement or evidence was fabricated"), "Report lacks its provenance statement.")
	var hash_before := str(exported.get("sha256", ""))
	var repeated := ResearchReport.export_to_path(journey, path)
	_expect(hash_before == repeated.get("sha256") and hash_before.length() == 64, "Identical report export is not deterministic.")
	_expect(int(exported.get("bytes", 0)) > 3000, "Exported report is unexpectedly empty.")
	_remove(path)


func _entry(index: int, outcome: String, question: String, new_ids: Array[String]) -> Dictionary:
	var concepts: Array[Dictionary] = []
	for concept_id in new_ids:
		concepts.append({"id": concept_id, "title": concept_id.replace("_", " ").capitalize()})
	return {
		"investigation_id": "journey-%d" % index,
		"research_question": question,
		"hypothesis": {"id": "h-%d" % index, "text": "Prediction %d" % index},
		"evidence": {"baseline_profile": "Balanced Guardian", "baseline_action": "issue_warning", "baseline_warning_distance": 299.0, "experiment_profile": "Overprotective Guardian", "experiment_action": "issue_warning", "experiment_warning_distance": 419.0},
		"outcome_classification": outcome,
		"conclusion": "Conclusion %d came from evidence." % index,
		"concepts": concepts,
		"new_concept_ids": new_ids.duplicate(),
		"next_experiment": "Future investigation %d" % index,
		"research_xp_awarded": 30,
	}


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _expect(condition: bool, message: String) -> void:
	_assertions += 1
	if not condition:
		_failures.append(message)
