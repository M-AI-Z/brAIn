extends SceneTree

const Simulation := preload("res://game/simulation/door_keeper_simulation.gd")
const BrainConfiguration := preload("res://game/simulation/brain_configuration.gd")
const GuardianPolicy := preload("res://game/simulation/guardian_policy.gd")
const ExperimentManager := preload("res://game/learning/experiment_manager.gd")
const ResearchEngine := preload("res://game/learning/research_engine.gd")
const ResearchNotebook := preload("res://game/learning/research_notebook.gd")
const KnowledgeGraph := preload("res://game/learning/knowledge_graph.gd")

var _assertions := 0
var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var evidence := _canonical_evidence()
	_test_question_and_hypothesis(evidence)
	_test_outcome_classifications(evidence)
	_test_notebook_xp_and_idempotency(evidence)
	_test_knowledge_graph(evidence)
	_test_persistence(evidence)
	_test_custom_hypothesis(evidence)
	_test_first_warning_evidence()
	_test_notebook_bound(evidence)

	if _failures.is_empty():
		print("G-004 Curiosity Engine tests passed: %d assertions." % _assertions)
		quit(0)
		return
	for failure in _failures:
		push_error(failure)
	print("G-004 Curiosity Engine tests failed: %d failure(s), %d assertions." % [_failures.size(), _assertions])
	quit(1)


func _test_question_and_hypothesis(evidence: Dictionary) -> void:
	var engine := ResearchEngine.new()
	_expect(engine.requires_hypothesis(), "A research question did not require a pre-registered hypothesis.")
	_expect(str(engine.active_question.get("question", "")).contains("earlier"), "Canonical research question is missing.")
	_expect(engine.notebook.research_xp == 0, "Opening a question awarded XP.")
	engine.cycle_hypothesis()
	_expect(engine.selected_hypothesis.get("id") == "same_trigger", "Hypothesis choice did not cycle deterministically.")
	_expect(engine.notebook.research_xp == 0, "Choosing a hypothesis awarded XP.")
	_expect(engine.lock_hypothesis(), "Chosen hypothesis could not be locked.")
	_expect(not engine.requires_hypothesis(), "Locked hypothesis still blocked evidence collection.")
	var result := engine.complete_investigation(evidence["baseline"], evidence["target"], evidence["comparison"])
	_expect(result.get("ok", false), "Locked investigation could not be completed from comparable evidence.")
	_expect(result.get("research_question") == engine.active_question["question"], "Notebook result lost the research question.")
	_expect(result.get("hypothesis", {}).get("id") == "same_trigger", "Notebook result lost the player hypothesis.")


func _test_outcome_classifications(evidence: Dictionary) -> void:
	var supported := _complete_with_hypothesis(evidence, 0)
	_expect(supported.get("outcome_classification") == ResearchEngine.OUTCOME_SUPPORTED, "Earlier-warning hypothesis was not supported by its evidence.")
	_expect(str(supported.get("conclusion", "")).contains("recorded range change"), "Supported conclusion does not explain why.")
	var partial := _complete_with_hypothesis(evidence, 1)
	_expect(partial.get("outcome_classification") == ResearchEngine.OUTCOME_PARTIAL, "Same-action hypothesis was not classified as partially supported.")
	_expect(str(partial.get("conclusion", "")).contains("trigger evidence"), "Partial conclusion does not explain the mismatch.")
	var contradicted := _complete_with_hypothesis(evidence, 2)
	_expect(contradicted.get("outcome_classification") == ResearchEngine.OUTCOME_CONTRADICTED, "Opposite hypothesis was not contradicted by evidence.")
	_expect(str(contradicted.get("conclusion", "")).contains("useful discovery, not a failure"), "Contradicted conclusion punishes or fails to normalize revision.")
	for result in [supported, partial, contradicted]:
		var observed: Dictionary = result["evidence"]
		_expect(float(observed["experiment_warning_distance"]) > float(observed["baseline_warning_distance"]), "Investigation evidence did not preserve the earlier Overprotective trigger.")
		_expect(not str(result.get("next_experiment", "")).is_empty(), "Completed investigation lacks exactly one next-experiment recommendation.")


func _test_notebook_xp_and_idempotency(evidence: Dictionary) -> void:
	var engine := ResearchEngine.new()
	engine.lock_hypothesis()
	var result := engine.complete_investigation(evidence["baseline"], evidence["target"], evidence["comparison"])
	_expect(result.get("ok", false), "Evidence-based investigation did not enter the notebook.")
	_expect(engine.notebook.entries.size() == 1, "Notebook did not record exactly one investigation.")
	_expect(int(result.get("research_xp_awarded", 0)) == 55, "Research XP does not equal investigation + comparison + five first concept unlocks.")
	_expect(engine.notebook.research_xp == 55, "Notebook total XP is incorrect.")
	var entry := engine.notebook.latest_entry()
	for field in ["research_question", "hypothesis", "evidence", "conclusion", "concepts", "research_xp_awarded", "next_experiment"]:
		_expect(entry.has(field), "Notebook entry is missing %s." % field)
	var repeated := engine.complete_investigation(evidence["baseline"], evidence["target"], evidence["comparison"])
	_expect(repeated.get("error") == "already_completed", "Repeated comparison did not reject XP farming.")
	_expect(engine.notebook.research_xp == 55 and engine.notebook.entries.size() == 1, "Repeated action changed XP or notebook history.")
	var contradicted_engine := ResearchEngine.new()
	contradicted_engine.cycle_hypothesis()
	contradicted_engine.cycle_hypothesis()
	contradicted_engine.lock_hypothesis()
	var contradicted := contradicted_engine.complete_investigation(evidence["baseline"], evidence["target"], evidence["comparison"])
	_expect(contradicted.get("outcome_classification") == ResearchEngine.OUTCOME_CONTRADICTED, "Incorrect prediction setup failed.")
	_expect(contradicted_engine.notebook.research_xp == engine.notebook.research_xp, "Incorrect hypothesis earned different XP from a supported one.")


func _test_knowledge_graph(evidence: Dictionary) -> void:
	var engine := ResearchEngine.new()
	var before := engine.knowledge_nodes()
	_expect(before.size() == KnowledgeGraph.CATALOG.size(), "Knowledge graph does not expose its bounded catalog.")
	_expect(_count_unlocked(before) == 0, "Concepts unlocked before experimentation.")
	engine.lock_hypothesis()
	engine.complete_investigation(evidence["baseline"], evidence["target"], evidence["comparison"])
	var after := engine.knowledge_nodes()
	_expect(_count_unlocked(after) == 5, "Canonical investigation did not unlock the five evidenced concepts.")
	for concept_id in ["hypothesis_testing", "controlled_comparison", "threshold_sensitivity", "overprotective_behavior", "memory_effect"]:
		_expect(concept_id in engine.notebook.unlocked_concept_ids, "Knowledge graph did not unlock %s." % concept_id)
	_expect("under_protective_behavior" not in engine.notebook.unlocked_concept_ids, "Knowledge graph unlocked an unevidenced underprotection concept.")


func _test_persistence(evidence: Dictionary) -> void:
	var path := "res://.godot/g004-notebook-test.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var engine := ResearchEngine.new()
	engine.lock_hypothesis()
	engine.complete_investigation(evidence["baseline"], evidence["target"], evidence["comparison"])
	_expect(engine.save_notebook(path), "Notebook could not be saved locally.")
	var restored := ResearchEngine.new()
	_expect(restored.load_notebook(path), "Notebook could not be loaded locally.")
	_expect(restored.notebook.latest_entry().get("research_question") == engine.notebook.latest_entry().get("research_question"), "Persistent notebook lost the research question.")
	_expect(restored.notebook.research_xp == 55, "Persistent notebook lost Research XP.")
	_expect(restored.notebook.entries.size() == 1, "Persistent notebook lost its investigation.")
	_expect(DirAccess.remove_absolute(ProjectSettings.globalize_path(path)) == OK, "Notebook test fixture could not be removed.")


func _test_custom_hypothesis(evidence: Dictionary) -> void:
	var engine := ResearchEngine.new()
	_expect(not engine.set_custom_hypothesis("x"), "Invalid short custom hypothesis was accepted.")
	_expect(engine.set_custom_hypothesis("Memory will keep the guardian alert after retreat."), "Valid custom hypothesis was rejected.")
	engine.lock_hypothesis()
	var result := engine.complete_investigation(evidence["baseline"], evidence["target"], evidence["comparison"])
	_expect(result.get("outcome_classification") == ResearchEngine.OUTCOME_PARTIAL, "Custom hypothesis did not receive the cautious partial-evidence classification.")
	_expect(result.get("hypothesis", {}).get("id") == "custom", "Custom hypothesis was not preserved in the notebook.")


func _test_first_warning_evidence() -> void:
	var simulation := Simulation.new()
	for _tick in 360:
		var record: Dictionary = simulation.step(Vector2.RIGHT)
		if record.get("selected_action") == GuardianPolicy.ACTION_BLOCK:
			break
	var snapshot := simulation.get_experiment_snapshot()
	_expect(snapshot.get("latest_evidence", {}).get("selected_action") == GuardianPolicy.ACTION_BLOCK, "First-warning fixture did not continue into blocking.")
	_expect(snapshot.get("first_warning_evidence", {}).get("selected_action") == GuardianPolicy.ACTION_WARN, "Snapshot did not preserve first warning evidence after later blocking.")
	_expect(float(snapshot.get("first_warning_evidence", {}).get("distance_to_guarded_area", 0.0)) > float(snapshot.get("latest_evidence", {}).get("distance_to_guarded_area", 0.0)), "First warning trigger distance was not preserved independently from later evidence.")


func _test_notebook_bound(evidence: Dictionary) -> void:
	var source_engine := ResearchEngine.new()
	source_engine.lock_hypothesis()
	var source := source_engine.complete_investigation(evidence["baseline"], evidence["target"], evidence["comparison"])
	var notebook := ResearchNotebook.new()
	for index in ResearchNotebook.MAX_ENTRIES + 5:
		var entry := source.duplicate(true)
		entry["investigation_id"] = "bounded-%d" % (index + 1)
		notebook.record_investigation(entry)
	_expect(notebook.entries.size() == ResearchNotebook.MAX_ENTRIES, "Persistent notebook exceeded its 50-entry bound.")
	_expect(notebook.completed_investigation_ids.size() == ResearchNotebook.MAX_ENTRIES, "Completed-ID ledger exceeded the notebook bound.")
	var path := "res://.godot/g004-bounded-notebook-test.json"
	notebook.save_to_path(path)
	var restored := ResearchEngine.new()
	restored.load_notebook(path)
	_expect(restored._next_investigation_number == 56, "Restored notebook sequence could collide after bounded history trimming.")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _canonical_evidence() -> Dictionary:
	var manager := ExperimentManager.new()
	var simulation := Simulation.new()
	_step_until_warning(simulation)
	var baseline := manager.save("Balanced evidence", simulation.get_experiment_snapshot())
	manager.pin_baseline(int(baseline["experiment_id"]))
	simulation.apply_configuration(BrainConfiguration.preset("Overprotective Guardian"))
	_step_until_warning(simulation)
	var target := manager.save("Overprotective evidence", simulation.get_experiment_snapshot())
	var comparison := manager.compare(int(target["experiment_id"]))
	_expect(comparison.get("ok", false), "Canonical research fixture is not comparable.")
	_expect(float(target["latest_evidence"]["distance_to_guarded_area"]) > float(baseline["latest_evidence"]["distance_to_guarded_area"]), "Canonical research fixture does not warn earlier.")
	return {"baseline": baseline, "target": target, "comparison": comparison}


func _step_until_warning(simulation) -> void:
	for _tick in 360:
		var record: Dictionary = simulation.step(Vector2.RIGHT)
		if record.get("selected_action") == GuardianPolicy.ACTION_WARN:
			return
	_failures.append("Simulation never produced warning evidence.")


func _complete_with_hypothesis(evidence: Dictionary, hypothesis_index: int) -> Dictionary:
	var engine := ResearchEngine.new()
	for _index in hypothesis_index:
		engine.cycle_hypothesis()
	engine.lock_hypothesis()
	return engine.complete_investigation(evidence["baseline"], evidence["target"], evidence["comparison"])


func _count_unlocked(nodes: Array[Dictionary]) -> int:
	var count := 0
	for node in nodes:
		if bool(node["unlocked"]):
			count += 1
	return count


func _expect(condition: bool, message: String) -> void:
	_assertions += 1
	if not condition:
		_failures.append(message)
