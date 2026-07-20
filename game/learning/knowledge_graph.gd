extends RefCounted

## Small, expandable concept graph for The Door Keeper. Locked nodes reveal
## names and prerequisites; recorded investigations unlock their full meaning.

const CATALOG: Array[Dictionary] = [
	{
		"id": "hypothesis_testing",
		"title": "Hypothesis testing",
		"summary": "Make a prediction before observing the result, then revise it from evidence.",
		"prerequisites": [],
	},
	{
		"id": "threshold_sensitivity",
		"title": "Threshold sensitivity",
		"summary": "Small threshold changes can move when the same observation triggers action.",
		"prerequisites": ["hypothesis_testing"],
	},
	{
		"id": "controlled_comparison",
		"title": "Controlled comparison",
		"summary": "Replay comparable evidence while changing a known policy setting.",
		"prerequisites": ["hypothesis_testing"],
	},
	{
		"id": "overprotective_behavior",
		"title": "False positives / overprotection",
		"summary": "A policy can intervene too early even when it is following its rules correctly.",
		"prerequisites": ["threshold_sensitivity"],
	},
	{
		"id": "under_protective_behavior",
		"title": "False negatives / underprotection",
		"summary": "A cautious trigger can miss or delay a needed intervention.",
		"prerequisites": ["threshold_sensitivity"],
	},
	{
		"id": "conflicting_priorities",
		"title": "Competing objectives",
		"summary": "When actions can both apply, their scores and confidence gate decide which wins.",
		"prerequisites": ["controlled_comparison"],
	},
	{
		"id": "memory_effect",
		"title": "State and memory",
		"summary": "Past observations can affect a later action when memory is enabled.",
		"prerequisites": ["controlled_comparison"],
	},
]


static func concepts_for_investigation(detected: Array, compared_evidence: bool) -> Array[Dictionary]:
	var requested: Array[String] = ["hypothesis_testing"]
	if compared_evidence:
		requested.append("controlled_comparison")
	for concept in detected:
		var concept_id := str(concept.get("id", ""))
		if not concept_id.is_empty() and concept_id not in requested:
			requested.append(concept_id)
	var result: Array[Dictionary] = []
	for concept_id in requested:
		var node := find_node(concept_id)
		if not node.is_empty():
			result.append(node)
	return result


static func visible_nodes(unlocked_ids: Array[String]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for catalog_node in CATALOG:
		var node := catalog_node.duplicate(true)
		node["unlocked"] = str(node["id"]) in unlocked_ids
		result.append(node)
	return result


static func find_node(concept_id: String) -> Dictionary:
	for node in CATALOG:
		if str(node["id"]) == concept_id:
			return node.duplicate(true)
	return {}
