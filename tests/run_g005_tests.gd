extends SceneTree

const Reflection := preload("res://game/learning/research_reflection.gd")
const WonderState := preload("res://game/presentation/wonder_state.gd")
const LaboratoryAudio := preload("res://game/presentation/laboratory_audio.gd")
const KnowledgeGraph := preload("res://game/learning/knowledge_graph.gd")

var _assertions := 0
var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var entries: Array[Dictionary] = [_entry(1, "Supported"), _entry(2, "Partially Supported"), _entry(3, "Contradicted by Evidence")]
	var concepts: Array[String] = ["hypothesis_testing", "controlled_comparison", "threshold_sensitivity", "overprotective_behavior", "memory_effect"]
	_test_reflection(entries, concepts)
	_test_wonder_state(entries, concepts)
	_test_audio()
	if _failures.is_empty():
		print("G-005 Wonder & Reflection tests passed: %d assertions." % _assertions)
		quit(0)
		return
	for failure in _failures:
		push_error(failure)
	print("G-005 tests failed: %d failure(s), %d assertions." % [_failures.size(), _assertions])
	quit(1)


func _test_reflection(entries: Array[Dictionary], concepts: Array[String]) -> void:
	var early := Reflection.create(entries.slice(0, 2), concepts)
	_expect(not early.get("ready", true), "Reflection appeared before three investigations.")
	_expect(early.get("investigations_remaining") == 1, "Reflection remaining-count is incorrect.")
	var reflection := Reflection.create(entries, concepts)
	_expect(reflection.get("ready", false), "Reflection did not unlock after three investigations.")
	_expect(reflection.get("supported_count") == 1, "Supported outcomes were counted incorrectly.")
	_expect(reflection.get("partial_count") == 1, "Partial outcomes were counted incorrectly.")
	_expect(reflection.get("contradicted_count") == 1, "Contradicted outcomes were counted incorrectly.")
	_expect(reflection.get("investigation_count") == 3, "Investigation count was not derived from history.")
	_expect(reflection.get("evidence_records_reviewed") == 6, "Evidence record count was not derived from comparisons.")
	_expect(reflection.get("concepts_mastered") == concepts.size(), "Concept mastery count was not derived from unlocks.")
	_expect(str(reflection.get("evolution", "")).contains("confirmed and challenged"), "Mixed outcomes did not produce personalized evolution text.")
	_expect(str(reflection.get("encouragement", "")).contains("changes their mind"), "Reflection does not normalize evidence-based revision.")
	_expect(reflection == Reflection.create(entries, concepts), "Reflection is not deterministic for identical history.")


func _test_wonder_state(entries: Array[Dictionary], concepts: Array[String]) -> void:
	var wonder := WonderState.new()
	var nodes := KnowledgeGraph.visible_nodes(concepts)
	var result := entries[-1].duplicate(true)
	result["new_concept_ids"] = ["overprotective_behavior", "memory_effect"]
	result["research_xp_awarded"] = 40
	wonder.publish(result, nodes, entries, concepts)
	_expect(wonder.publication_ticks == WonderState.PUBLICATION_TICKS, "Discovery publication duration is not bounded.")
	_expect(wonder.publication.get("title") == "RESEARCH PUBLISHED", "Publication lacks its restrained discovery title.")
	_expect(wonder.publication.get("concept_title") == "False positives / overprotection", "Publication did not feature the evidenced concept.")
	_expect(str(wonder.publication.get("evidence", "")).contains("241.7 px"), "Publication does not show concrete evidence.")
	_expect(wonder.publication.get("xp_earned") == 40, "Publication XP differs from recorded research XP.")
	_expect(wonder.publication.get("important", false), "Contradicted investigation was not emphasized as important.")
	_expect(wonder.node_pulse("memory_effect") > 0.0, "New graph node does not receive a bounded pulse.")
	_expect(wonder.reflection_pending and wonder.reflection.get("ready", false), "Third publication did not prepare the reflection.")
	wonder.dismiss_publication()
	_expect(wonder.publication_ticks == 0 and wonder.reflection_visible, "Archiving the third publication did not reveal reflection.")
	wonder.dismiss_reflection()
	_expect(not wonder.reflection_visible and wonder.open_reflection(), "Completed reflection cannot be revisited.")
	wonder.browse_notebook(99, entries.size())
	_expect(wonder.notebook_offset == 2 and wonder.notebook_entry(entries).get("investigation_id") == "investigation-1", "Notebook browsing exceeded its bounded history.")
	wonder.browse_notebook(-99, entries.size())
	_expect(wonder.notebook_offset == 0 and wonder.notebook_entry(entries).get("investigation_id") == "investigation-3", "Notebook did not return to latest entry.")
	wonder.select_graph(-1, nodes.size())
	_expect(wonder.selected_graph_index == nodes.size() - 1, "Graph selection did not wrap deterministically.")
	var start_motion := wonder.motion_tick
	wonder.tick()
	_expect(wonder.motion_tick == start_motion + 1 and wonder.new_entry_ticks == WonderState.ENTRY_ANIMATION_TICKS - 1, "Presentation motion did not advance by one bounded tick.")


func _test_audio() -> void:
	var unlock := LaboratoryAudio.create_unlock_stream()
	var unlock_again := LaboratoryAudio.create_unlock_stream()
	var ambience := LaboratoryAudio.create_ambience_stream()
	_expect(unlock is AudioStreamWAV and ambience is AudioStreamWAV, "Procedural audio did not create Godot WAV streams.")
	_expect(unlock.mix_rate == LaboratoryAudio.MIX_RATE and ambience.mix_rate == LaboratoryAudio.MIX_RATE, "Procedural audio mix rate is inconsistent.")
	_expect(unlock.data.size() > 1000 and ambience.data.size() > unlock.data.size(), "Procedural audio streams are empty or unbounded incorrectly.")
	_expect(unlock.data == unlock_again.data, "Discovery sound is not deterministic.")
	_expect(unlock.loop_mode == AudioStreamWAV.LOOP_DISABLED, "Discovery cue loops and could become grinding celebration.")
	_expect(ambience.loop_mode == AudioStreamWAV.LOOP_FORWARD, "Laboratory ambience is not a seamless local loop.")
	_expect(ambience.loop_end == int(4.0 * LaboratoryAudio.MIX_RATE), "Ambience loop boundary is incorrect.")


func _entry(index: int, outcome: String) -> Dictionary:
	return {
		"investigation_id": "investigation-%d" % index,
		"research_question": "Will Overprotective warn earlier than Balanced?",
		"hypothesis": {"id": "hypothesis-%d" % index, "text": "A pre-registered prediction."},
		"evidence": {"baseline_profile": "Balanced Guardian", "experiment_profile": "Overprotective Guardian", "baseline_warning_distance": 241.7, "experiment_warning_distance": 321.7},
		"outcome_classification": outcome,
		"conclusion": "Evidence changed what this prediction can support.",
		"concepts": [{"id": "hypothesis_testing"}],
		"next_experiment": "Test one variable again.",
		"research_xp_awarded": 30,
	}


func _expect(condition: bool, message: String) -> void:
	_assertions += 1
	if not condition:
		_failures.append(message)
