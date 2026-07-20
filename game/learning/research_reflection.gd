extends RefCounted

## Deterministic, offline reflection derived only from notebook records.

const MIN_INVESTIGATIONS := 3


static func create(entries: Array[Dictionary], unlocked_concept_ids: Array[String]) -> Dictionary:
	if entries.size() < MIN_INVESTIGATIONS:
		return {
			"ready": false,
			"investigations_remaining": MIN_INVESTIGATIONS - entries.size(),
		}

	var supported := 0
	var partial := 0
	var contradicted := 0
	for entry in entries:
		match str(entry.get("outcome_classification", "")):
			"Supported":
				supported += 1
			"Partially Supported":
				partial += 1
			"Contradicted by Evidence":
				contradicted += 1

	var first: Dictionary = entries[0]
	var latest: Dictionary = entries[-1]
	var evolution := _evolution_text(first, latest, supported, partial, contradicted)
	return {
		"ready": true,
		"title": "Your Research Reflection",
		"opening": "You began by predicting outcomes from intuition. You now use evidence to refine your understanding.",
		"evolution": evolution,
		"outcome_summary": "%d supported • %d partial • %d contradicted" % [supported, partial, contradicted],
		"supported_count": supported,
		"partial_count": partial,
		"contradicted_count": contradicted,
		"investigation_count": entries.size(),
		"evidence_records_reviewed": entries.size() * 2,
		"concepts_mastered": unlocked_concept_ids.size(),
		"mastery_summary": "You connected %d investigations, %d evidence records, and %d AI concepts." % [entries.size(), entries.size() * 2, unlocked_concept_ids.size()],
		"latest_question": str(latest.get("research_question", "")),
		"encouragement": "A strong researcher is not always right. A strong researcher changes their mind when the evidence earns it.",
		"closing": "That is how AI research progresses. Keep the question; release the need to be right.",
	}


static func _evolution_text(first: Dictionary, latest: Dictionary, supported: int, partial: int, contradicted: int) -> String:
	var first_outcome := str(first.get("outcome_classification", "evidence"))
	var latest_outcome := str(latest.get("outcome_classification", "evidence"))
	if supported > 0 and contradicted > 0:
		return "Your notebook includes both confirmed and challenged predictions. You learned to separate confidence from proof."
	if contradicted > 0:
		return "Your predictions were challenged, and you kept investigating. You turned contradiction into a more precise next question."
	if partial > 0:
		return "You found that evidence can support part of an idea without proving all of it. Your questions became more precise."
	return "Your first result was %s and your latest was %s. You kept testing instead of treating one result as final." % [first_outcome, latest_outcome]
