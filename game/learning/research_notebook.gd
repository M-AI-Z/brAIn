extends RefCounted

## Persistent, bounded research history. XP is awarded only when a new,
## completed investigation is recorded from evidence.

const MAX_ENTRIES := 50
const XP_INVESTIGATION := 20
const XP_EVIDENCE_COMPARISON := 10
const XP_CONCEPT_UNLOCK := 5

var entries: Array[Dictionary] = []
var research_xp: int = 0
var unlocked_concept_ids: Array[String] = []
var completed_investigation_ids: Array[String] = []


func record_investigation(investigation: Dictionary) -> Dictionary:
	if not _is_complete(investigation):
		return {"ok": false, "error": "incomplete_investigation", "xp_awarded": 0}
	var investigation_id := str(investigation["investigation_id"])
	if investigation_id in completed_investigation_ids:
		return {"ok": false, "error": "already_recorded", "xp_awarded": 0}

	var new_concepts: Array[String] = []
	for concept in investigation["concepts"]:
		var concept_id := str(concept.get("id", ""))
		if concept_id.is_empty() or concept_id in unlocked_concept_ids:
			continue
		unlocked_concept_ids.append(concept_id)
		new_concepts.append(concept_id)

	var xp_awarded := XP_INVESTIGATION
	if bool(investigation.get("compared_evidence", false)):
		xp_awarded += XP_EVIDENCE_COMPARISON
	xp_awarded += new_concepts.size() * XP_CONCEPT_UNLOCK

	var entry := investigation.duplicate(true)
	entry["research_xp_awarded"] = xp_awarded
	entry["new_concept_ids"] = new_concepts.duplicate()
	entries.append(entry)
	completed_investigation_ids.append(investigation_id)
	research_xp += xp_awarded
	while entries.size() > MAX_ENTRIES:
		var removed: Dictionary = entries.pop_front()
		completed_investigation_ids.erase(str(removed.get("investigation_id", "")))
	return {
		"ok": true,
		"entry": entry.duplicate(true),
		"xp_awarded": xp_awarded,
		"new_concept_ids": new_concepts.duplicate(),
		"research_xp": research_xp,
	}


func latest_entry() -> Dictionary:
	return {} if entries.is_empty() else entries[-1].duplicate(true)


func to_dictionary() -> Dictionary:
	return {
		"format_version": 1,
		"research_xp": research_xp,
		"entries": entries.duplicate(true),
		"unlocked_concept_ids": unlocked_concept_ids.duplicate(),
		"completed_investigation_ids": completed_investigation_ids.duplicate(),
	}


func restore(data: Dictionary) -> bool:
	if int(data.get("format_version", -1)) != 1:
		return false
	if not data.get("entries", []) is Array or not data.get("unlocked_concept_ids", []) is Array:
		return false
	entries.clear()
	for entry in data.get("entries", []):
		if entry is Dictionary and _is_complete(entry):
			entries.append(entry.duplicate(true))
	while entries.size() > MAX_ENTRIES:
		entries.pop_front()
	unlocked_concept_ids.clear()
	for concept_id in data.get("unlocked_concept_ids", []):
		var normalized := str(concept_id)
		if not normalized.is_empty() and normalized not in unlocked_concept_ids:
			unlocked_concept_ids.append(normalized)
	completed_investigation_ids.clear()
	for investigation_id in data.get("completed_investigation_ids", []):
		var normalized := str(investigation_id)
		if not normalized.is_empty() and normalized not in completed_investigation_ids:
			completed_investigation_ids.append(normalized)
	while completed_investigation_ids.size() > MAX_ENTRIES:
		completed_investigation_ids.pop_front()
	research_xp = maxi(0, int(data.get("research_xp", 0)))
	return true


func save_to_path(path: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(to_dictionary(), "\t", false))
	return file.get_error() == OK


func load_from_path(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var parsed = JSON.parse_string(file.get_as_text())
	return parsed is Dictionary and restore(parsed)


func _is_complete(investigation: Dictionary) -> bool:
	for field in [
		"investigation_id", "research_question", "hypothesis", "evidence",
		"outcome_classification", "conclusion", "concepts", "next_experiment",
	]:
		if not investigation.has(field):
			return false
	return (
		not str(investigation["investigation_id"]).is_empty()
		and investigation["evidence"] is Dictionary
		and investigation["concepts"] is Array
	)
