extends "res://game/learning/explanation_provider.gd"

## Offline, deterministic, evidence-grounded explanation templates.


func provider_name() -> String:
	return "local_template"


func is_available() -> bool:
	return true


func explain(record: Dictionary, audience: String, concepts: Array[Dictionary]) -> Dictionary:
	if record.is_empty():
		return {"ok": true, "text": "Run the simulation to collect decision evidence.", "provider": provider_name(), "error": ""}
	var distance := float(record.get("distance_to_guarded_area", 0.0))
	var action := str(record.get("selected_action", "hold_post"))
	var reason := str(record.get("reason_code", "no_reason"))
	var threshold := float(record.get("selected_score", 0.0))
	var confidence := float(record.get("active_configuration", {}).get("confidence_threshold", 0.35))
	var concept_title := "threshold sensitivity"
	var suggested_experiment := "Change one range by one step, then replay the same route."
	if not concepts.is_empty():
		concept_title = str(concepts[0].get("title", concept_title)).to_lower()
		suggested_experiment = str(concepts[0].get("suggested_experiment", suggested_experiment))
	var text_value := ""
	match audience:
		"Teacher":
			text_value = "Learning objective: explain how observable thresholds and scores select an action. At %.1f px the policy chose %s because %s; score %.2f met the %.2f confidence gate. Misconception to watch: the guardian is following rules, not thinking or feeling. Discussion question: how would %s change after one controlled edit?" % [distance, action, reason, threshold, confidence, concept_title]
		"Professional":
			text_value = "Policy mechanics: distance=%.1f, selected=%s, reason=%s, score=%.2f, confidence_gate=%.2f. Failure mode to evaluate: %s. Robustness check: replay identical inputs, compare transitions and protected-area outcome, and avoid inferring facts beyond this record." % [distance, action, reason, threshold, confidence, concept_title]
		_:
			text_value = "The player was %.1f px from the protected door, so the guardian policy chose %s. The recorded rule was %s. Its %.2f score passed the %.2f confidence setting. This shows %s. Try: %s" % [distance, action, reason, threshold, confidence, concept_title, suggested_experiment]
	return {"ok": true, "text": text_value, "provider": provider_name(), "error": ""}


func suggest_experiment(concepts: Array[Dictionary], audience: String) -> Dictionary:
	var suggestion := "Change one bounded setting and replay the same route."
	if not concepts.is_empty():
		suggestion = str(concepts[0].get("suggested_experiment", suggestion))
	return {"ok": true, "text": "%s next experiment: %s" % [audience, suggestion], "provider": provider_name(), "error": ""}


func explain_concept(concept: Dictionary, audience: String) -> Dictionary:
	var explanation := str(concept.get("student_explanation", "This concept needs recorded evidence before it can be explained."))
	return {"ok": true, "text": "%s: %s" % [audience, explanation], "provider": provider_name(), "error": ""}


func compare_experiments(comparison: Dictionary, audience: String) -> Dictionary:
	var conclusion := str(comparison.get("educational_conclusion", "No evidence-based comparison is available."))
	return {"ok": true, "text": "%s comparison: %s" % [audience, conclusion], "provider": provider_name(), "error": ""}
