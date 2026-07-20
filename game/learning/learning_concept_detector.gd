extends RefCounted

## Detects teachable policy patterns from configuration and run evidence only.

const CONCEPT_THRESHOLD_SENSITIVITY := "threshold_sensitivity"
const CONCEPT_OVERPROTECTIVE := "overprotective_behavior"
const CONCEPT_UNDER_PROTECTIVE := "under_protective_behavior"
const CONCEPT_CONFLICTING_PRIORITIES := "conflicting_priorities"
const CONCEPT_MEMORY_EFFECT := "memory_effect"


static func detect(configuration: Dictionary, run_snapshot: Dictionary = {}) -> Array[Dictionary]:
	var concepts: Array[Dictionary] = []
	var observation := float(configuration.get("observation_range", 480.0))
	var warning := float(configuration.get("warning_range", 300.0))
	var blocking := float(configuration.get("blocking_range", 150.0))
	var confidence := float(configuration.get("confidence_threshold", 0.35))
	var warning_priority := float(configuration.get("warning_priority", 0.75))
	var blocking_priority := float(configuration.get("blocking_priority", 1.0))

	concepts.append({
		"id": CONCEPT_THRESHOLD_SENSITIVITY,
		"title": "Threshold sensitivity",
		"evidence": "The guardian changes actions at %.0f / %.0f / %.0f px." % [observation, warning, blocking],
		"student_explanation": "Small threshold changes can move the point where the same observation triggers a different action.",
		"suggested_experiment": "Change only the warning range by 50 px, then replay the same approach.",
	})
	if observation >= 540.0 or warning >= 380.0 or confidence <= 0.25 or bool(configuration.get("remember_intrusion", false)):
		concepts.append({
			"id": CONCEPT_OVERPROTECTIVE,
			"title": "Overprotective behavior",
			"evidence": "Early ranges, low confidence, or memory can make intervention more frequent.",
			"student_explanation": "The guardian may challenge safe behavior too early. This is like a false positive in a simplified rule system.",
			"suggested_experiment": "Reduce one range or raise confidence, then compare warning and block counts.",
		})
	if observation <= 390.0 or blocking <= 100.0 or confidence >= 0.60 or (warning_priority < confidence and blocking_priority < confidence):
		concepts.append({
			"id": CONCEPT_UNDER_PROTECTIVE,
			"title": "Under-protective behavior",
			"evidence": "Late ranges or a high confidence gate can delay intervention.",
			"student_explanation": "The guardian may miss risky behavior or react too late. This is like a false negative in a simplified rule system.",
			"suggested_experiment": "Increase one range or lower confidence, then check whether the protected-area outcome changes.",
		})
	if bool(run_snapshot.get("reached_protected_area", false)):
		concepts.append({
			"id": CONCEPT_UNDER_PROTECTIVE,
			"title": "Under-protective outcome",
			"evidence": "The run reached the protected area; compare earlier or stronger intervention.",
			"student_explanation": "The recorded outcome shows that this rule configuration did not intervene before the target was reached.",
			"suggested_experiment": "Raise the blocking range by one step and replay the same route.",
		})
	if warning_priority > blocking_priority and warning >= blocking:
		concepts.append({
			"id": CONCEPT_CONFLICTING_PRIORITIES,
			"title": "Conflicting priorities",
			"evidence": "Warning priority %.2f exceeds blocking priority %.2f where both actions can apply." % [warning_priority, blocking_priority],
			"student_explanation": "When two rules apply, their priorities decide which wins; a stronger warning can prevent blocking.",
			"suggested_experiment": "Swap warning and blocking priorities, then approach inside blocking range again.",
		})
	if bool(configuration.get("remember_intrusion", false)):
		concepts.append({
			"id": CONCEPT_MEMORY_EFFECT,
			"title": "Memory effect",
			"evidence": "Intrusion memory is enabled for this run.",
			"student_explanation": "A past observation can keep affecting later actions even after the player moves away.",
			"suggested_experiment": "Enter blocking range, retreat, then compare the same run with memory disabled.",
		})
	return _unique_by_id(concepts)


static func _unique_by_id(concepts: Array[Dictionary]) -> Array[Dictionary]:
	var unique: Array[Dictionary] = []
	var seen := {}
	for concept in concepts:
		if seen.has(concept["id"]):
			continue
		seen[concept["id"]] = true
		unique.append(concept)
	return unique
