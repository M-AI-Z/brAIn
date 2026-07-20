extends RefCounted

const ResearchNotebook := preload("res://game/learning/research_notebook.gd")
const KnowledgeGraph := preload("res://game/learning/knowledge_graph.gd")

const OUTCOME_SUPPORTED := "Supported"
const OUTCOME_PARTIAL := "Partially Supported"
const OUTCOME_CONTRADICTED := "Contradicted by Evidence"

const CANONICAL_QUESTION := {
	"id": "warning_range_comparison",
	"question": "Will Overprotective warn earlier than Balanced on the same approach?",
	"hypotheses": [
		{"id": "overprotective_earlier", "text": "Overprotective will warn earlier than Balanced."},
		{"id": "same_trigger", "text": "Both policies will warn at the same point."},
		{"id": "balanced_earlier", "text": "Balanced will warn earlier than Overprotective."},
	],
}

var notebook := ResearchNotebook.new()
var active_question: Dictionary = {}
var selected_hypothesis_index: int = 0
var selected_hypothesis: Dictionary = {}
var hypothesis_locked: bool = false
var investigation_complete: bool = false
var latest_result: Dictionary = {}
var _next_investigation_number: int = 1


func _init() -> void:
	begin_canonical_question()


func begin_canonical_question() -> void:
	active_question = CANONICAL_QUESTION.duplicate(true)
	selected_hypothesis_index = 0
	selected_hypothesis = active_question["hypotheses"][0].duplicate(true)
	hypothesis_locked = false
	investigation_complete = false
	latest_result = {}


func cycle_hypothesis() -> Dictionary:
	if hypothesis_locked:
		return selected_hypothesis.duplicate(true)
	selected_hypothesis_index = (selected_hypothesis_index + 1) % active_question["hypotheses"].size()
	selected_hypothesis = active_question["hypotheses"][selected_hypothesis_index].duplicate(true)
	return selected_hypothesis.duplicate(true)


func set_custom_hypothesis(text: String) -> bool:
	var normalized := text.strip_edges()
	if normalized.length() < 3 or normalized.length() > 140:
		return false
	selected_hypothesis_index = -1
	selected_hypothesis = {"id": "custom", "text": normalized}
	return true


func lock_hypothesis() -> bool:
	if selected_hypothesis.is_empty() or str(selected_hypothesis.get("text", "")).strip_edges().is_empty():
		return false
	hypothesis_locked = true
	return true


func requires_hypothesis() -> bool:
	return not hypothesis_locked and not investigation_complete


func complete_investigation(baseline: Dictionary, experiment: Dictionary, comparison: Dictionary) -> Dictionary:
	if investigation_complete:
		return {"ok": false, "error": "already_completed"}
	if not hypothesis_locked:
		return {"ok": false, "error": "hypothesis_required"}
	if baseline.is_empty() or experiment.is_empty() or not bool(comparison.get("ok", false)):
		return {"ok": false, "error": "comparable_evidence_required"}

	var evidence := _comparison_evidence(baseline, experiment, comparison)
	var assessment := _assess(evidence)
	var detected: Array = []
	for record in [baseline, experiment]:
		for concept in record.get("detected_learning_concepts", []):
			if not _contains_concept(detected, str(concept.get("id", ""))):
				detected.append(concept.duplicate(true))
	var concepts := KnowledgeGraph.concepts_for_investigation(detected, true)
	var investigation_id := "%s-%d" % [active_question["id"], _next_investigation_number]
	var entry := {
		"investigation_id": investigation_id,
		"research_question": str(active_question["question"]),
		"hypothesis": selected_hypothesis.duplicate(true),
		"evidence": evidence,
		"outcome_classification": assessment["classification"],
		"conclusion": assessment["conclusion"],
		"concepts": concepts,
		"compared_evidence": true,
		"next_experiment": _recommend_next(assessment["classification"], concepts),
	}
	var recorded := notebook.record_investigation(entry)
	if not bool(recorded.get("ok", false)):
		return recorded
	_next_investigation_number += 1
	investigation_complete = true
	latest_result = recorded["entry"].duplicate(true)
	latest_result["research_xp_total"] = recorded["research_xp"]
	latest_result["ok"] = true
	return latest_result.duplicate(true)


func load_notebook(path: String) -> bool:
	var loaded := notebook.load_from_path(path)
	var highest_sequence := 0
	for investigation_id in notebook.completed_investigation_ids:
		var parts := investigation_id.split("-")
		if not parts.is_empty() and str(parts[-1]).is_valid_int():
			highest_sequence = maxi(highest_sequence, int(parts[-1]))
	_next_investigation_number = highest_sequence + 1
	return loaded


func save_notebook(path: String) -> bool:
	return notebook.save_to_path(path)


func knowledge_nodes() -> Array[Dictionary]:
	return KnowledgeGraph.visible_nodes(notebook.unlocked_concept_ids)


func _comparison_evidence(baseline: Dictionary, experiment: Dictionary, comparison: Dictionary) -> Dictionary:
	var baseline_latest: Dictionary = baseline.get("first_warning_evidence", baseline.get("latest_evidence", {}))
	var experiment_latest: Dictionary = experiment.get("first_warning_evidence", experiment.get("latest_evidence", {}))
	if baseline_latest.is_empty():
		baseline_latest = baseline.get("latest_evidence", {})
	if experiment_latest.is_empty():
		experiment_latest = experiment.get("latest_evidence", {})
	return {
		"baseline_experiment_id": int(baseline.get("experiment_id", -1)),
		"experiment_id": int(experiment.get("experiment_id", -1)),
		"baseline_profile": str(baseline.get("configuration", {}).get("profile_name", "")),
		"experiment_profile": str(experiment.get("configuration", {}).get("profile_name", "")),
		"baseline_action": str(baseline_latest.get("selected_action", "")),
		"experiment_action": str(experiment_latest.get("selected_action", "")),
		"baseline_warning_distance": float(baseline_latest.get("distance_to_guarded_area", 0.0)),
		"experiment_warning_distance": float(experiment_latest.get("distance_to_guarded_area", 0.0)),
		"baseline_warning_range": float(baseline.get("configuration", {}).get("warning_range", 0.0)),
		"experiment_warning_range": float(experiment.get("configuration", {}).get("warning_range", 0.0)),
		"warning_count_delta": int(comparison.get("warning_count_delta", 0)),
		"configuration_changes": comparison.get("configuration_changes", {}).duplicate(true),
		"state_transitions": comparison.get("changed_state_transitions", {}).duplicate(true),
	}


func _assess(evidence: Dictionary) -> Dictionary:
	var baseline_distance := float(evidence["baseline_warning_distance"])
	var experiment_distance := float(evidence["experiment_warning_distance"])
	var baseline_action := str(evidence["baseline_action"])
	var experiment_action := str(evidence["experiment_action"])
	var earlier_difference := experiment_distance - baseline_distance
	var hypothesis_id := str(selected_hypothesis.get("id", "custom"))
	var classification := OUTCOME_PARTIAL
	match hypothesis_id:
		"overprotective_earlier":
			classification = OUTCOME_SUPPORTED if earlier_difference > 1.0 else (OUTCOME_PARTIAL if absf(earlier_difference) <= 1.0 else OUTCOME_CONTRADICTED)
		"same_trigger":
			classification = OUTCOME_SUPPORTED if absf(earlier_difference) <= 1.0 and baseline_action == experiment_action else (OUTCOME_PARTIAL if baseline_action == experiment_action else OUTCOME_CONTRADICTED)
		"balanced_earlier":
			classification = OUTCOME_SUPPORTED if earlier_difference < -1.0 else (OUTCOME_PARTIAL if absf(earlier_difference) <= 1.0 else OUTCOME_CONTRADICTED)
		_:
			classification = OUTCOME_PARTIAL

	var measured := "%s warned at %.1f px; %s warned at %.1f px." % [
		evidence["baseline_profile"], baseline_distance,
		evidence["experiment_profile"], experiment_distance,
	]
	var conclusion := ""
	match classification:
		OUTCOME_SUPPORTED:
			conclusion = "Supported by evidence. %s The recorded range change explains the earlier trigger." % measured
		OUTCOME_PARTIAL:
			conclusion = "Partially supported. %s Some predicted behavior matched, but the trigger evidence adds an important difference." % measured
		_:
			conclusion = "Contradicted by evidence—and that is a useful discovery, not a failure. %s Revise the hypothesis using the recorded trigger distances." % measured
	return {"classification": classification, "conclusion": conclusion}


func _recommend_next(classification: String, concepts: Array[Dictionary]) -> String:
	if _contains_concept(concepts, "overprotective_behavior"):
		return "Lower only Overprotective's warning range by 50 px, then replay the same route to test whether false positives decrease."
	if classification == OUTCOME_CONTRADICTED:
		return "Repeat the same comparison with Easily Distracted and predict whether its higher confidence gate delays warning."
	return "Change only the warning range by 50 px, keep every other setting fixed, and replay the same approach."


func _contains_concept(concepts: Array, concept_id: String) -> bool:
	for concept in concepts:
		if str(concept.get("id", "")) == concept_id:
			return true
	return false
