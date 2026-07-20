extends SceneTree

const BrainConfiguration := preload("res://game/simulation/brain_configuration.gd")
const GuardianPolicy := preload("res://game/simulation/guardian_policy.gd")
const Simulation := preload("res://game/simulation/door_keeper_simulation.gd")
const ConceptDetector := preload("res://game/learning/learning_concept_detector.gd")
const ExplanationService := preload("res://game/learning/explanation_service.gd")
const OptionalProvider := preload("res://game/learning/optional_openai_explanation_provider.gd")
const MockProvider := preload("res://game/learning/mock_openai_explanation_provider.gd")
const ExperimentManager := preload("res://game/learning/experiment_manager.gd")
const ExperimentRecord := preload("res://game/learning/experiment_record.gd")
const Presentation := preload("res://game/presentation/main.gd")

var _assertions := 0
var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_configuration_validation_and_presets()
	_test_default_brain_configuration_validity()
	_test_apply_and_reset_preserve_configuration()
	_test_restore_defaults()
	_test_configured_replay_is_deterministic()
	_test_presets_change_policy_behavior()
	_test_priority_and_confidence_change_policy()
	_test_intrusion_memory()
	_test_evidence_contains_config_and_scores()
	_test_local_explanations_for_each_audience()
	_test_identical_evidence_produces_identical_explanation()
	_test_explanations_do_not_invent_hidden_claims()
	_test_optional_provider_is_safe_and_falls_back()
	_test_mock_provider_success_and_failure()
	_test_invalid_provider_output_falls_back()
	_test_optional_provider_makes_no_automatic_calls()
	_test_concept_detection()
	_test_experiment_snapshot_baseline_and_comparison()
	_test_experiment_record_completeness_and_bound()
	_test_presentation_workflow_integration()

	if _failures.is_empty():
		print("G-002 deterministic tests passed: %d assertions." % _assertions)
		quit(0)
		return
	for failure in _failures:
		push_error(failure)
	print("G-002 deterministic tests failed: %d failure(s), %d assertions." % [_failures.size(), _assertions])
	quit(1)


func _test_configuration_validation_and_presets() -> void:
	for preset_name in BrainConfiguration.PRESET_NAMES:
		var preset := BrainConfiguration.preset(preset_name)
		_expect(BrainConfiguration.is_valid(preset), "Preset is not valid: %s" % preset_name)
	var balanced := BrainConfiguration.preset("Balanced Guardian")
	var overprotective := BrainConfiguration.preset("Overprotective Guardian")
	var distracted := BrainConfiguration.preset("Easily Distracted Guardian")
	_expect(balanced["observation_range"] == 480.0 and balanced["confidence_threshold"] == 0.35, "Balanced preset values changed unexpectedly.")
	_expect(overprotective["warning_range"] == 420.0 and overprotective["remember_intrusion"], "Overprotective preset values changed unexpectedly.")
	_expect(distracted["blocking_range"] == 80.0 and distracted["confidence_threshold"] == 0.65, "Easily Distracted preset values changed unexpectedly.")
	var invalid := BrainConfiguration.defaults()
	invalid["observation_range"] = 100.0
	invalid["warning_range"] = 50.0
	invalid["blocking_range"] = 999.0
	invalid["confidence_threshold"] = INF
	var result := BrainConfiguration.validate(invalid)
	var corrected: Dictionary = result["configuration"]
	_expect(result["was_corrected"], "Unsafe configuration was not reported as corrected.")
	_expect(corrected["observation_range"] >= corrected["warning_range"] + 20.0, "Observation range relation is unsafe.")
	_expect(corrected["warning_range"] >= corrected["blocking_range"] + 20.0, "Warning range relation is unsafe.")
	_expect(is_finite(corrected["confidence_threshold"]), "Non-finite confidence was not restored.")


func _test_default_brain_configuration_validity() -> void:
	var defaults := BrainConfiguration.defaults()
	_expect(BrainConfiguration.is_valid(defaults), "Documented default brain is invalid.")
	_expect(defaults["profile_name"] == "Balanced Guardian", "Documented defaults do not identify the balanced profile.")


func _test_apply_and_reset_preserve_configuration() -> void:
	var simulation := Simulation.new()
	var custom := BrainConfiguration.preset("Overprotective Guardian")
	var result := simulation.apply_configuration(custom)
	_expect(not result["was_corrected"], "Valid configuration was unexpectedly corrected.")
	_expect(simulation.active_configuration == custom, "Applied configuration is not authoritative.")
	simulation.step(Vector2.RIGHT)
	simulation.reset()
	_expect(simulation.active_configuration == custom, "Reset discarded the active configuration.")
	_expect(simulation.decision_records.is_empty(), "Reset did not clear prior evidence.")


func _test_restore_defaults() -> void:
	var simulation := Simulation.new(BrainConfiguration.preset("Overprotective Guardian"))
	simulation.step(Vector2.RIGHT)
	var result := simulation.restore_defaults()
	_expect(not result["was_corrected"], "Restoring documented defaults required a correction.")
	_expect(simulation.active_configuration == BrainConfiguration.defaults(), "Restore Defaults did not restore the documented brain.")
	_expect(simulation.decision_records.is_empty() and simulation.simulation_tick == 0, "Restore Defaults did not reset experiment state.")


func _test_configured_replay_is_deterministic() -> void:
	var config := BrainConfiguration.preset("Easily Distracted Guardian")
	var first := Simulation.new(config)
	var second := Simulation.new(config)
	for index in 240:
		var direction := Vector2.RIGHT if index < 160 else Vector2.LEFT
		first.step(direction)
		second.step(direction)
	_expect(JSON.stringify(first.decision_records) == JSON.stringify(second.decision_records), "Configured replay is not deterministic.")
	_expect(JSON.stringify(first.get_experiment_snapshot()) == JSON.stringify(second.get_experiment_snapshot()), "Configured snapshots differ for identical replay.")


func _test_presets_change_policy_behavior() -> void:
	var balanced := Simulation.new(BrainConfiguration.preset("Balanced Guardian"))
	var distracted := Simulation.new(BrainConfiguration.preset("Easily Distracted Guardian"))
	balanced.player_position = Simulation.GUARDED_AREA_POSITION + Vector2(-250.0, 0.0)
	distracted.player_position = balanced.player_position
	var balanced_record := balanced.step(Vector2.ZERO)
	var distracted_record := distracted.step(Vector2.ZERO)
	_expect(balanced_record["selected_action"] == GuardianPolicy.ACTION_WARN, "Balanced preset did not warn at the expected evidence point.")
	_expect(distracted_record["selected_action"] != balanced_record["selected_action"], "Meaningfully different presets produced the same action at the teaching evidence point.")


func _test_priority_and_confidence_change_policy() -> void:
	var config := BrainConfiguration.defaults()
	config["warning_priority"] = 0.2
	config["confidence_threshold"] = 0.5
	var result := GuardianPolicy.evaluate(Vector2(650.0, 360.0), Simulation.GUARDED_AREA_POSITION, true, {"observation_range": 480.0, "warning_range": 300.0, "blocking_range": 150.0}, config)
	_expect(result["selected_action"] == GuardianPolicy.ACTION_HOLD_POST, "Confidence gate did not suppress a weak warning.")
	config["warning_priority"] = 0.8
	result = GuardianPolicy.evaluate(Vector2(650.0, 360.0), Simulation.GUARDED_AREA_POSITION, true, {"observation_range": 480.0, "warning_range": 300.0, "blocking_range": 150.0}, config)
	_expect(result["selected_action"] == GuardianPolicy.ACTION_WARN, "Raised warning priority did not change the action.")


func _test_intrusion_memory() -> void:
	var config := BrainConfiguration.defaults()
	config["remember_intrusion"] = true
	var simulation := Simulation.new(config)
	simulation.player_position = Simulation.GUARDED_AREA_POSITION + Vector2(-100.0, 0.0)
	simulation.step(Vector2.ZERO)
	_expect(simulation.intrusion_memory_active, "Blocking-range intrusion was not remembered.")
	simulation.player_position = Simulation.PLAYER_INITIAL_POSITION
	for index in 40:
		simulation.step(Vector2.ZERO)
	var record := simulation.get_latest_decision()
	_expect(record["memory_flags"]["intrusion_remembered"], "Memory flag is absent from evidence.")
	_expect(record["selected_action"] == GuardianPolicy.ACTION_OBSERVE, "Remembered intrusion did not keep the guardian observing at post.")


func _test_evidence_contains_config_and_scores() -> void:
	var simulation := Simulation.new()
	var record := simulation.step(Vector2.RIGHT)
	_expect(record["active_configuration"] == simulation.active_configuration, "Evidence does not snapshot the active configuration.")
	_expect(record["candidate_scores"].has(record["selected_action"]), "Evidence lacks the selected action score.")
	_expect(is_equal_approx(record["selected_score"], record["candidate_scores"][record["selected_action"]]), "Selected score does not match candidate scores.")


func _test_local_explanations_for_each_audience() -> void:
	var simulation := Simulation.new()
	var record := simulation.step(Vector2.RIGHT)
	var concepts := ConceptDetector.detect(simulation.active_configuration, simulation.get_experiment_snapshot())
	var service := ExplanationService.new()
	var outputs := {}
	for audience in ["Student", "Teacher", "Professional"]:
		var result := service.explain(record, audience, concepts)
		_expect(result["ok"], "Local explanation failed for %s." % audience)
		_expect(result["provider"] == "local_template", "Local explanation reports the wrong provider.")
		_expect(str(result["text"]).contains(record["selected_action"]), "Explanation is not grounded in selected action.")
		outputs[audience] = result["text"]
	_expect(outputs["Student"] != outputs["Teacher"] and outputs["Teacher"] != outputs["Professional"], "Audience modes did not produce distinct explanations.")


func _test_identical_evidence_produces_identical_explanation() -> void:
	var simulation := Simulation.new()
	var record := simulation.step(Vector2.RIGHT)
	var concepts := ConceptDetector.detect(simulation.active_configuration, simulation.get_experiment_snapshot())
	var service := ExplanationService.new()
	_expect(JSON.stringify(service.explain(record, "Student", concepts)) == JSON.stringify(service.explain(record, "Student", concepts)), "Identical evidence produced different local explanations.")


func _test_explanations_do_not_invent_hidden_claims() -> void:
	var simulation := Simulation.new()
	var record := simulation.step(Vector2.RIGHT)
	var explanation := str(ExplanationService.new().explain(record, "Student", ConceptDetector.detect(simulation.active_configuration))["text"]).to_lower()
	for unsupported in ["conscious", "sentient", "feels", "secret thought", "chain-of-thought"]:
		_expect(not explanation.contains(unsupported), "Local explanation invented unsupported hidden-state claim: %s" % unsupported)
	_expect(explanation.contains(str(record["selected_action"])), "Local explanation omitted its structured selected action.")


func _test_optional_provider_is_safe_and_falls_back() -> void:
	var optional := OptionalProvider.new(false)
	_expect(not optional.is_available(), "Unimplemented optional transport reports itself available.")
	_expect(optional.activation_status() == "disabled", "Optional provider is not disabled by default.")
	var request := optional.build_request({"selected_action": "observe_player"}, "Student", [])
	_expect(request["model"] == "gpt-5.6", "Optional request boundary targets the wrong model alias.")
	for task_type in optional.supported_tasks():
		request = optional.build_request({}, "Student", [], task_type)
		_expect(request["task"] == task_type, "Optional request schema rejected bounded task: %s" % task_type)
		_expect(request["timeout_seconds"] == 15 and request["max_output_characters"] == 2000, "Optional request schema omitted cost/error bounds.")
	var result := ExplanationService.new(optional).explain({"selected_action": "observe_player"}, "Student", [], true)
	_expect(result["provider"] == "local_template" and result["fallback_used"], "Unavailable optional provider did not fall back locally.")
	var missing_credentials := OptionalProvider.new(true, 0)
	_expect(missing_credentials.activation_status() == "missing_credentials", "Missing credentials were not reported safely.")
	result = ExplanationService.new(missing_credentials).explain({"selected_action": "observe_player"}, "Student", [], true)
	_expect(result["provider"] == "local_template", "Missing credentials did not preserve local fallback.")


func _test_mock_provider_success_and_failure() -> void:
	var success := ExplanationService.new(MockProvider.new(true)).explain({"selected_action": "issue_warning"}, "Teacher", [], true)
	_expect(success["provider"] == "mock_gpt_5_6" and not success["fallback_used"], "Successful mock provider was not used.")
	var failure := ExplanationService.new(MockProvider.new(false)).explain({"selected_action": "issue_warning"}, "Teacher", [], true)
	_expect(failure["provider"] == "local_template" and failure["fallback_used"], "Failed mock provider did not fall back locally.")


func _test_invalid_provider_output_falls_back() -> void:
	var mock := MockProvider.new(true)
	mock.return_invalid_output = true
	var result := ExplanationService.new(mock).explain({"selected_action": "issue_warning"}, "Student", [], true)
	_expect(result["provider"] == "local_template" and result["fallback_used"], "Invalid optional-provider output bypassed validation.")


func _test_optional_provider_makes_no_automatic_calls() -> void:
	var optional := OptionalProvider.new(true, 1)
	var simulation := Simulation.new()
	for index in 120:
		simulation.step(Vector2.RIGHT)
	var service := ExplanationService.new(optional)
	service.explain(simulation.get_latest_decision(), "Student", [], false)
	service.explain(simulation.get_latest_decision(), "Student", [], true)
	_expect(optional.network_request_count == 0, "Optional provider made a network call during simulation or fallback tests.")
	_expect(optional.activation_status() == "transport_not_configured", "Schema-only integration did not report its exact remaining limitation.")


func _test_concept_detection() -> void:
	var over_ids := _concept_ids(ConceptDetector.detect(BrainConfiguration.preset("Overprotective Guardian")))
	var under_ids := _concept_ids(ConceptDetector.detect(BrainConfiguration.preset("Easily Distracted Guardian")))
	_expect(ConceptDetector.CONCEPT_THRESHOLD_SENSITIVITY in over_ids, "Threshold sensitivity concept is missing.")
	_expect(ConceptDetector.CONCEPT_OVERPROTECTIVE in over_ids, "Overprotective concept is missing.")
	_expect(ConceptDetector.CONCEPT_UNDER_PROTECTIVE in under_ids, "Under-protective concept is missing.")
	_expect(ConceptDetector.CONCEPT_MEMORY_EFFECT in over_ids, "Memory-effect concept is missing.")
	var conflicting := BrainConfiguration.defaults()
	conflicting["warning_priority"] = 1.2
	conflicting["blocking_priority"] = 0.7
	_expect(ConceptDetector.CONCEPT_CONFLICTING_PRIORITIES in _concept_ids(ConceptDetector.detect(conflicting)), "Conflicting-priorities concept is missing.")
	for concept in ConceptDetector.detect(BrainConfiguration.preset("Overprotective Guardian")):
		_expect(not str(concept.get("student_explanation", "")).is_empty(), "Detected concept lacks a student explanation.")
		_expect(not str(concept.get("suggested_experiment", "")).is_empty(), "Detected concept lacks a suggested experiment.")


func _test_experiment_snapshot_baseline_and_comparison() -> void:
	var manager := ExperimentManager.new()
	var balanced := Simulation.new()
	for index in 180:
		balanced.step(Vector2.RIGHT)
	var baseline := manager.save("Balanced run", balanced.get_experiment_snapshot())
	_expect(manager.pin_baseline(baseline["experiment_id"]), "Baseline could not be pinned.")
	var saved_config: Dictionary = baseline["configuration"].duplicate(true)
	balanced.active_configuration["warning_range"] = 499.0
	_expect(baseline["configuration"] == saved_config, "Saved experiment mutated with the live simulation.")

	var protective := Simulation.new(BrainConfiguration.preset("Overprotective Guardian"))
	for index in 180:
		protective.step(Vector2.RIGHT)
	var experiment := manager.save("Protective run", protective.get_experiment_snapshot())
	var comparison := manager.compare(experiment["experiment_id"])
	_expect(comparison["ok"], "Experiment comparison failed.")
	_expect(not comparison["configuration_changes"].is_empty(), "Comparison omitted configuration changes.")
	_expect(comparison.has("warning_count_delta") and comparison.has("block_count_delta"), "Comparison omitted outcome deltas.")
	_expect(comparison.has("changed_state_transitions") and comparison.has("transition_count_delta"), "Comparison omitted changed behavior transitions.")
	_expect(comparison.has("protected_area_outcome_changed"), "Comparison omitted protected-area outcome evidence.")
	_expect(not str(comparison["educational_conclusion"]).is_empty(), "Comparison omitted its evidence-based educational conclusion.")


func _test_experiment_record_completeness_and_bound() -> void:
	var simulation := Simulation.new()
	for index in 60:
		simulation.step(Vector2.RIGHT)
	var manager := ExperimentManager.new()
	var record := manager.save("Complete run", simulation.get_experiment_snapshot())
	_expect(ExperimentRecord.is_complete(record), "Saved experiment is missing a required structured field.")
	_expect(record["deterministic_seed"] == "none" and not record["randomness_used"], "Experiment lacks no-randomness declaration.")
	_expect(record["explanation_provider"] == "local_template", "Experiment lacks active explanation-provider identity.")
	_expect(not record["detected_learning_concepts"].is_empty(), "Experiment lacks detected learning concepts.")
	for index in ExperimentManager.MAX_EXPERIMENTS + 3:
		manager.save("Bounded %d" % index, simulation.get_experiment_snapshot())
	_expect(manager.experiments.size() == ExperimentManager.MAX_EXPERIMENTS, "Local experiment history exceeded its bound.")


func _test_presentation_workflow_integration() -> void:
	var presentation := Presentation.new()
	_expect(presentation._ux.onboarding_visible, "G-003A first-launch onboarding is not present in the integrated presentation.")
	presentation._ux.onboarding_skip()
	presentation._research_engine.lock_hypothesis()
	_expect(presentation.MODES == ["BUILD", "SIMULATE", "EXPERIENCE", "INSPECT", "IMPROVE"], "Presentation does not expose the complete learning loop in order.")
	_send_key(presentation, KEY_1)
	_expect(presentation._mode_index == 0, "Keyboard could not open Brain Builder.")
	var applied_before: Dictionary = presentation._simulation.active_configuration.duplicate(true)
	_send_key(presentation, KEY_RIGHT)
	_expect(presentation._builder_draft != applied_before, "Builder edit did not change its bounded draft.")
	_expect(presentation._simulation.active_configuration == applied_before, "Builder draft partially applied during a run.")
	_send_key(presentation, KEY_ENTER)
	_expect(presentation._simulation.active_configuration == presentation._builder_draft, "Apply-and-reset did not atomically apply the draft.")
	for mode_key in [KEY_2, KEY_3, KEY_4, KEY_5]:
		_send_key(presentation, mode_key)
	_expect(presentation._mode_index == 4, "Keyboard could not traverse all five workflow modes.")
	_send_key(presentation, KEY_E)
	_expect(presentation._experiment_manager.experiments.size() == 1, "Improve mode could not save an experiment.")
	_expect(presentation._experiment_manager.baseline_experiment_id == -1, "Saving a run silently pinned a baseline without the explicit B action.")
	_send_key(presentation, KEY_B)
	_expect(presentation._experiment_manager.baseline_experiment_id == 1, "B did not explicitly pin the latest experiment as baseline.")
	_expect(presentation._improve_notice == "Baseline evidence #1 pinned.", "Baseline pin did not produce visible confirmation text.")
	_send_key(presentation, KEY_E)
	_send_key(presentation, KEY_C)
	_expect(presentation._latest_comparison.get("ok", false), "Improve mode could not compare a later run with the baseline.")
	_send_key(presentation, KEY_4)
	var player_before_audience_change: Vector2 = presentation._simulation.player_position
	var audience_before: int = presentation._audience_index
	_send_key(presentation, KEY_Q)
	_expect(presentation._audience_index == (audience_before + 1) % presentation.AUDIENCES.size(), "Q did not change inspector audience.")
	_expect(presentation._simulation.player_position == player_before_audience_change, "Audience change moved the player.")
	_expect(presentation.AUDIENCE_KEY == KEY_Q, "Audience selector conflicts with the WASD movement keys.")
	var record := presentation._simulation.step(Vector2.ZERO)
	_expect(not presentation._inspector_explanation(record).strip_edges().is_empty(), "Inspector produced no visible explanation text.")
	presentation.free()


func _send_key(presentation, keycode: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	presentation._handle_key_event(event)


func _concept_ids(concepts: Array[Dictionary]) -> Array[String]:
	var ids: Array[String] = []
	for concept in concepts:
		ids.append(concept["id"])
	return ids


func _expect(condition: bool, message: String) -> void:
	_assertions += 1
	if not condition:
		_failures.append(message)
