extends RefCounted

const ResearchReflection := preload("res://game/learning/research_reflection.gd")

const PUBLICATION_TICKS := 240
const NEW_NODE_TICKS := 240
const ENTRY_ANIMATION_TICKS := 90
const PANEL_TRANSITION_TICKS := 18

var publication: Dictionary = {}
var publication_ticks: int = 0
var newly_unlocked_ticks: Dictionary = {}
var new_entry_ticks: int = 0
var panel_transition_ticks: int = 0
var notebook_offset: int = 0
var selected_graph_index: int = 0
var reflection: Dictionary = {}
var reflection_visible: bool = false
var reflection_pending: bool = false
var motion_tick: int = 0


func publish(result: Dictionary, knowledge_nodes: Array[Dictionary], entries: Array[Dictionary], unlocked_ids: Array[String]) -> void:
	var new_ids: Array = result.get("new_concept_ids", [])
	for concept_id in new_ids:
		newly_unlocked_ticks[str(concept_id)] = NEW_NODE_TICKS
	var featured_id := _featured_concept_id(new_ids)
	var featured := _find_node(knowledge_nodes, featured_id)
	var evidence: Dictionary = result.get("evidence", {})
	publication = {
		"title": "RESEARCH PUBLISHED",
		"concept_id": featured_id,
		"concept_title": str(featured.get("title", "Controlled discovery")),
		"evidence": "%s warned at %.1f px; %s warned at %.1f px." % [
			evidence.get("baseline_profile", "Baseline"),
			float(evidence.get("baseline_warning_distance", 0.0)),
			evidence.get("experiment_profile", "Test"),
			float(evidence.get("experiment_warning_distance", 0.0)),
		],
		"why_it_matters": str(featured.get("summary", result.get("conclusion", "The comparison changed what the evidence can support."))),
		"xp_earned": int(result.get("research_xp_awarded", 0)),
		"concept_count": new_ids.size(),
		"important": str(result.get("outcome_classification", "")) == "Contradicted by Evidence" or new_ids.size() >= 3,
	}
	publication_ticks = PUBLICATION_TICKS if not new_ids.is_empty() else 90
	new_entry_ticks = ENTRY_ANIMATION_TICKS
	notebook_offset = 0
	reflection = ResearchReflection.create(entries, unlocked_ids)
	reflection_pending = bool(reflection.get("ready", false))


func tick() -> void:
	motion_tick = (motion_tick + 1) % 3600
	if publication_ticks > 0:
		publication_ticks -= 1
		if publication_ticks == 0 and reflection_pending:
			reflection_visible = true
			reflection_pending = false
	if new_entry_ticks > 0:
		new_entry_ticks -= 1
	if panel_transition_ticks > 0:
		panel_transition_ticks -= 1
	for concept_id in newly_unlocked_ticks.keys():
		var remaining := int(newly_unlocked_ticks[concept_id]) - 1
		if remaining <= 0:
			newly_unlocked_ticks.erase(concept_id)
		else:
			newly_unlocked_ticks[concept_id] = remaining


func dismiss_publication() -> void:
	publication_ticks = 0
	if reflection_pending:
		reflection_visible = true
		reflection_pending = false


func open_reflection() -> bool:
	if not bool(reflection.get("ready", false)):
		return false
	publication_ticks = 0
	reflection_pending = false
	reflection_visible = true
	return true


func dismiss_reflection() -> void:
	reflection_visible = false


func view_changed() -> void:
	panel_transition_ticks = PANEL_TRANSITION_TICKS


func refresh_reflection(entries: Array[Dictionary], unlocked_ids: Array[String]) -> void:
	reflection = ResearchReflection.create(entries, unlocked_ids)


func browse_notebook(delta: int, entry_count: int) -> void:
	notebook_offset = clampi(notebook_offset + delta, 0, maxi(0, entry_count - 1))
	panel_transition_ticks = PANEL_TRANSITION_TICKS


func notebook_entry(entries: Array[Dictionary]) -> Dictionary:
	if entries.is_empty():
		return {}
	var index := clampi(entries.size() - 1 - notebook_offset, 0, entries.size() - 1)
	return entries[index].duplicate(true)


func select_graph(delta: int, node_count: int) -> void:
	if node_count <= 0:
		selected_graph_index = 0
		return
	selected_graph_index = wrapi(selected_graph_index + delta, 0, node_count)
	panel_transition_ticks = PANEL_TRANSITION_TICKS


func node_pulse(concept_id: String) -> float:
	var remaining := int(newly_unlocked_ticks.get(concept_id, 0))
	if remaining <= 0:
		return 0.0
	return 0.5 + 0.5 * sin(float(remaining) * 0.18)


func _featured_concept_id(new_ids: Array) -> String:
	for preferred in ["overprotective_behavior", "controlled_comparison", "threshold_sensitivity", "hypothesis_testing"]:
		if preferred in new_ids:
			return preferred
	return "" if new_ids.is_empty() else str(new_ids[-1])


func _find_node(nodes: Array[Dictionary], concept_id: String) -> Dictionary:
	for node in nodes:
		if str(node.get("id", "")) == concept_id:
			return node.duplicate(true)
	return {}
