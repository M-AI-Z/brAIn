extends RefCounted


static func create(
		experiment_id: int,
		label: String,
		snapshot: Dictionary,
		detected_concepts: Array[Dictionary] = [],
		explanation_provider: String = "local_template",
) -> Dictionary:
	var latest_evidence: Dictionary = snapshot.get("latest_evidence", {})
	return {
		"experiment_id": experiment_id,
		"deterministic_sequence_id": experiment_id,
		"label": label,
		"configuration": snapshot.get("active_configuration", {}).duplicate(true),
		"initial_state": snapshot.get("initial_state", {}).duplicate(true),
		"state_transitions": snapshot.get("state_transitions", []).duplicate(true),
		"final_guardian_state": str(snapshot.get("final_guardian_state", "idle")),
		"warning_count": int(snapshot.get("warning_count", 0)),
		"block_count": int(snapshot.get("block_count", 0)),
		"reached_protected_area": bool(snapshot.get("reached_protected_area", false)),
		"first_warning_evidence": snapshot.get("first_warning_evidence", {}).duplicate(true),
		"first_block_evidence": snapshot.get("first_block_evidence", {}).duplicate(true),
		"detected_learning_concepts": detected_concepts.duplicate(true),
		"explanation_provider": explanation_provider,
		"deterministic_seed": str(latest_evidence.get("deterministic_seed", "none")),
		"randomness_used": bool(latest_evidence.get("randomness_used", false)),
		"latest_evidence": latest_evidence.duplicate(true),
	}


static func is_complete(record: Dictionary) -> bool:
	for field in [
		"experiment_id", "deterministic_sequence_id", "configuration", "initial_state",
		"state_transitions", "final_guardian_state", "warning_count", "block_count",
		"reached_protected_area", "detected_learning_concepts", "explanation_provider",
		"deterministic_seed", "randomness_used", "first_warning_evidence",
		"first_block_evidence", "latest_evidence",
	]:
		if not record.has(field):
			return false
	return record["configuration"] is Dictionary and record["state_transitions"] is Array
