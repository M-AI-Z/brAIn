extends RefCounted

const ExperimentRecord := preload("res://game/learning/experiment_record.gd")
const ConceptDetector := preload("res://game/learning/learning_concept_detector.gd")

const MAX_EXPERIMENTS := 20

var experiments: Array[Dictionary] = []
var baseline_experiment_id: int = -1
var _next_id: int = 1


func save(label: String, snapshot: Dictionary, explanation_provider: String = "local_template") -> Dictionary:
	var configuration: Dictionary = snapshot.get("active_configuration", {})
	var concepts := ConceptDetector.detect(configuration, snapshot)
	var record := ExperimentRecord.create(_next_id, label, snapshot, concepts, explanation_provider)
	_next_id += 1
	experiments.append(record.duplicate(true))
	while experiments.size() > MAX_EXPERIMENTS:
		var removed: Dictionary = experiments.pop_front()
		if int(removed["experiment_id"]) == baseline_experiment_id:
			baseline_experiment_id = -1
	return record


func pin_baseline(experiment_id: int) -> bool:
	if _find(experiment_id).is_empty():
		return false
	baseline_experiment_id = experiment_id
	return true


func compare(experiment_id: int, against_id: int = -1) -> Dictionary:
	var target := _find(experiment_id)
	var comparison_id := against_id if against_id >= 0 else baseline_experiment_id
	var baseline := _find(comparison_id)
	if target.is_empty() or baseline.is_empty():
		return {"ok": false, "error": "experiment_not_found"}
	return {
		"ok": true,
		"baseline_id": comparison_id,
		"experiment_id": experiment_id,
		"configuration_changes": _configuration_changes(baseline["configuration"], target["configuration"]),
		"changed_state_transitions": {
			"baseline": baseline["state_transitions"].duplicate(true),
			"experiment": target["state_transitions"].duplicate(true),
		},
		"transition_count_delta": target["state_transitions"].size() - baseline["state_transitions"].size(),
		"warning_count_delta": int(target["warning_count"]) - int(baseline["warning_count"]),
		"block_count_delta": int(target["block_count"]) - int(baseline["block_count"]),
		"protected_area_outcome_changed": bool(target["reached_protected_area"]) != bool(baseline["reached_protected_area"]),
		"final_state": {"baseline": baseline["final_guardian_state"], "experiment": target["final_guardian_state"]},
		"educational_conclusion": _educational_conclusion(baseline, target),
	}


func _find(experiment_id: int) -> Dictionary:
	for experiment in experiments:
		if int(experiment["experiment_id"]) == experiment_id:
			return experiment.duplicate(true)
	return {}


func _configuration_changes(before: Dictionary, after: Dictionary) -> Dictionary:
	var changes := {}
	for key in after:
		if key == "profile_name" or before.get(key) == after[key]:
			continue
		changes[key] = {"before": before.get(key), "after": after[key]}
	return changes


func _educational_conclusion(baseline: Dictionary, target: Dictionary) -> String:
	var before: Dictionary = baseline["configuration"]
	var after: Dictionary = target["configuration"]
	if float(after.get("warning_range", 0.0)) < float(before.get("warning_range", 0.0)):
		return "Lowering the warning range delayed when warning could apply; compare the recorded transitions and warning count."
	if float(after.get("warning_range", 0.0)) > float(before.get("warning_range", 0.0)):
		return "Raising the warning range allowed warning to apply earlier; compare the recorded transitions and warning count."
	if float(after.get("confidence_threshold", 0.0)) > float(before.get("confidence_threshold", 0.0)):
		return "Raising the confidence gate suppressed more low-scoring actions; compare warning and block counts."
	if bool(after.get("remember_intrusion", false)) != bool(before.get("remember_intrusion", false)):
		return "Changing intrusion memory altered whether earlier evidence could affect later actions in the run."
	if bool(target["reached_protected_area"]) != bool(baseline["reached_protected_area"]):
		return "The protected-area outcome changed under the recorded configuration, showing that this policy edit affected effectiveness."
	return "The recorded policy edit did not change the protected-area outcome; inspect transition and action-count differences before drawing a stronger conclusion."
