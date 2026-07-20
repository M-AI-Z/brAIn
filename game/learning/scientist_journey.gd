extends RefCounted

## Deterministic Scientist's Journey derived only from the Research Notebook.

const KnowledgeGraph := preload("res://game/learning/knowledge_graph.gd")
const MIN_INVESTIGATIONS := 3


static func create(entries: Array[Dictionary], unlocked_concept_ids: Array[String], research_xp: int) -> Dictionary:
	var outcomes := {"Supported": 0, "Partially Supported": 0, "Contradicted by Evidence": 0}
	var timeline: Array[Dictionary] = []
	var hypotheses_tested := 0
	for index in entries.size():
		var entry: Dictionary = entries[index]
		var outcome := str(entry.get("outcome_classification", ""))
		if outcomes.has(outcome):
			outcomes[outcome] = int(outcomes[outcome]) + 1
		if entry.get("hypothesis", {}) is Dictionary and not str(entry.get("hypothesis", {}).get("text", "")).is_empty():
			hypotheses_tested += 1
		timeline.append(_timeline_milestone(index + 1, entry))

	var discoveries: Array[Dictionary] = []
	var remaining: Array[Dictionary] = []
	for node in KnowledgeGraph.CATALOG:
		var summary := {"id": str(node["id"]), "title": str(node["title"]), "summary": str(node["summary"])}
		if str(node["id"]) in unlocked_concept_ids:
			discoveries.append(summary)
		else:
			remaining.append(summary)
	var recommendations := _recommendations(entries)
	var level := _research_level(entries.size(), discoveries.size())
	var evolution := _evolution(entries, outcomes)
	return {
		"ready": true,
		"reflection_ready": entries.size() >= MIN_INVESTIGATIONS,
		"investigations_remaining": maxi(0, MIN_INVESTIGATIONS - entries.size()),
		"title": "The Scientist's Journey",
		"profile_title": "Door Keeper AI Researcher",
		"research_level": level["title"],
		"research_level_number": level["number"],
		"investigations_completed": entries.size(),
		"hypotheses_tested": hypotheses_tested,
		"supported_count": int(outcomes["Supported"]),
		"partial_count": int(outcomes["Partially Supported"]),
		"contradicted_count": int(outcomes["Contradicted by Evidence"]),
		"concepts_discovered": discoveries.size(),
		"research_xp": maxi(0, research_xp),
		"evidence_records_reviewed": entries.size() * 2,
		"evolution": evolution,
		"journey_summary": _journey_summary(entries.size(), hypotheses_tested, discoveries.size(), evolution),
		"timeline": timeline,
		"discoveries": discoveries,
		"remaining_concepts": remaining,
		"future_investigations": recommendations,
		"final_reflection": _final_reflection(outcomes, entries.size()),
	}


static func _timeline_milestone(sequence: int, entry: Dictionary) -> Dictionary:
	var hypothesis: Dictionary = entry.get("hypothesis", {})
	var evidence: Dictionary = entry.get("evidence", {})
	var concept_titles: Array[String] = []
	var new_ids: Array = entry.get("new_concept_ids", [])
	for concept in entry.get("concepts", []):
		var concept_id := str(concept.get("id", ""))
		if concept_id in new_ids:
			concept_titles.append(str(concept.get("title", concept_id)))
	return {
		"sequence": sequence,
		"question": str(entry.get("research_question", "")),
		"hypothesis": str(hypothesis.get("text", "")),
		"evidence": _evidence_summary(evidence),
		"conclusion": str(entry.get("conclusion", "")),
		"outcome": str(entry.get("outcome_classification", "")),
		"concept_unlocks": concept_titles,
		"research_xp_earned": int(entry.get("research_xp_awarded", 0)),
		"next_investigation": str(entry.get("next_experiment", "")),
	}


static func _evidence_summary(evidence: Dictionary) -> String:
	if evidence.is_empty():
		return "No comparison evidence recorded."
	return "%s: %s at %.1f px; %s: %s at %.1f px" % [
		str(evidence.get("baseline_profile", "Baseline")),
		str(evidence.get("baseline_action", "observed")),
		float(evidence.get("baseline_warning_distance", 0.0)),
		str(evidence.get("experiment_profile", "Experiment")),
		str(evidence.get("experiment_action", "observed")),
		float(evidence.get("experiment_warning_distance", 0.0)),
	]


static func _research_level(investigations: int, concepts: int) -> Dictionary:
	if investigations >= 3 and concepts >= 5:
		return {"number": 4, "title": "Reflective AI Researcher"}
	if investigations >= 2:
		return {"number": 3, "title": "Controlled Experimenter"}
	if investigations >= 1:
		return {"number": 2, "title": "Evidence Collector"}
	return {"number": 1, "title": "Curious Observer"}


static func _evolution(entries: Array[Dictionary], outcomes: Dictionary) -> String:
	if entries.is_empty():
		return "Your first question is still ahead. Curiosity is where research begins."
	if int(outcomes["Supported"]) > 0 and int(outcomes["Contradicted by Evidence"]) > 0:
		return "You moved from making predictions to comparing what evidence confirms, qualifies, and challenges. Confidence became a question to test, not a result to defend."
	if int(outcomes["Contradicted by Evidence"]) > 0:
		return "You kept investigating when evidence challenged a prediction, then used that contradiction to make your understanding more precise."
	if int(outcomes["Partially Supported"]) > 0:
		return "You learned that evidence can support part of an idea without proving all of it, and your next questions became more precise."
	return "You formed hypotheses, compared controlled evidence, and kept one result from becoming the final word."


static func _journey_summary(investigations: int, hypotheses: int, concepts: int, evolution: String) -> String:
	if investigations == 0:
		return evolution
	return "Across %d investigations, you tested %d hypotheses and connected %d AI concepts. %s" % [investigations, hypotheses, concepts, evolution]


static func _final_reflection(outcomes: Dictionary, investigations: int) -> String:
	if investigations < MIN_INVESTIGATIONS:
		return "Keep asking, predicting, and checking. Your journey becomes visible through repeated evidence."
	var challenged := int(outcomes["Contradicted by Evidence"])
	var opening := "When you began, you relied mainly on intuition. Today you form hypotheses, inspect evidence, and revise your understanding."
	if challenged > 0:
		opening = "Your evidence did not always agree with your predictions—and you kept investigating. You learned that revision is progress, not defeat."
	return "%s Great researchers are not defined by always being right. They are defined by continually improving their understanding. That is how AI research progresses." % opening


static func _recommendations(entries: Array[Dictionary]) -> Array[String]:
	var recommendations: Array[String] = []
	for index in range(entries.size() - 1, -1, -1):
		var recommendation := str(entries[index].get("next_experiment", "")).strip_edges()
		if not recommendation.is_empty() and recommendation not in recommendations:
			recommendations.append(recommendation)
		if recommendations.size() == 3:
			break
	return recommendations
