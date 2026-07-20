extends SceneTree

const BrainConfiguration := preload("res://game/simulation/brain_configuration.gd")
const GuardianPolicy := preload("res://game/simulation/guardian_policy.gd")
const Simulation := preload("res://game/simulation/door_keeper_simulation.gd")
const ExplanationService := preload("res://game/learning/explanation_service.gd")
const MockProvider := preload("res://game/learning/mock_openai_explanation_provider.gd")
const DemoUXState := preload("res://game/presentation/demo_ux_state.gd")
const Presentation := preload("res://game/presentation/main.gd")

var _assertions := 0
var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_onboarding_first_launch_progression()
	_test_onboarding_skip_and_reopen()
	_test_onboarding_copy_matches_controls_and_loop()
	_test_guide_requires_real_state()
	_test_canonical_guide_completion()
	_test_canonical_demo_is_deterministic()
	_test_balanced_overprotective_same_evidence_difference()
	_test_edited_and_applied_state()
	_test_feedback_and_availability_states()
	_test_local_fallback_presentation()
	_test_gpt_output_cannot_modify_simulation()
	_test_keyboard_escape_routes_prevent_traps()
	_test_visible_copy_avoids_prohibited_claims()

	if _failures.is_empty():
		print("G-003A demo UX tests passed: %d assertions." % _assertions)
		quit(0)
		return
	for failure in _failures:
		push_error(failure)
	print("G-003A demo UX tests failed: %d failure(s), %d assertions." % [_failures.size(), _assertions])
	quit(1)


func _test_onboarding_first_launch_progression() -> void:
	var ux := DemoUXState.new()
	_expect(ux.onboarding_visible and ux.onboarding_step == 0, "First launch does not open onboarding at step one.")
	for expected_step in [1, 2, 3]:
		ux.onboarding_next()
		_expect(ux.onboarding_step == expected_step and ux.onboarding_visible, "Onboarding did not advance one concise step.")
	ux.onboarding_next()
	_expect(ux.onboarding_completed and not ux.onboarding_visible, "Final onboarding step did not dismiss session-locally.")


func _test_onboarding_skip_and_reopen() -> void:
	var ux := DemoUXState.new()
	ux.onboarding_skip()
	_expect(ux.onboarding_completed and not ux.onboarding_visible, "Onboarding skip did not dismiss it.")
	ux.onboarding_reopen()
	_expect(ux.onboarding_visible and ux.onboarding_step == 0, "Help could not reopen onboarding from its first step.")


func _test_onboarding_copy_matches_controls_and_loop() -> void:
	var copy := JSON.stringify(DemoUXState.ONBOARDING_STEPS)
	for required_text in ["Door Keeper", "BUILD", "SIMULATE", "EXPERIENCE", "INSPECT", "IMPROVE", "WASD", "Press R", "E records", "B pins", "C compares", "offline"]:
		_expect(copy.contains(required_text), "Onboarding omits actual product instruction: %s" % required_text)


func _test_guide_requires_real_state() -> void:
	var ux := DemoUXState.new()
	ux.start_guide()
	_expect(not ux.observe_guide({"active_profile": "Overprotective Guardian"}), "Guide advanced without Balanced being active.")
	_expect(ux.guide_step == 0, "Guide changed step after invalid state.")
	_expect(ux.observe_guide({"active_profile": "Balanced Guardian"}), "Guide did not recognize the real Balanced state.")
	_expect(ux.guide_step == 1, "Guide did not move to the Balanced decision gate.")
	_expect(not ux.observe_guide({"active_profile": "Balanced Guardian", "button_pressed": true}), "Guide advanced merely because a button-like field was present.")
	_expect(not ux.observe_guide({"active_profile": "Balanced Guardian", "meaningful_decision": false}), "Guide advanced without a recorded warn/block decision.")


func _test_canonical_guide_completion() -> void:
	var presentation := Presentation.new()
	presentation._ux.onboarding_skip()
	_unlock_research(presentation)
	_send_key(presentation, KEY_G)
	_expect(presentation._ux.guide_step == 1, "Guide did not confirm the applied Balanced profile.")

	presentation._simulation.player_position = Simulation.GUARDED_AREA_POSITION + Vector2(-250.0, 0.0)
	var balanced_decision := presentation._simulation.step(Vector2.ZERO)
	_expect(balanced_decision["selected_action"] == GuardianPolicy.ACTION_WARN, "Canonical Balanced run did not produce the expected warning.")
	presentation._observe_guide()
	_expect(presentation._ux.guide_step == 2, "Guide ignored the real Balanced decision.")
	_send_key(presentation, KEY_4)
	_expect(presentation._ux.guide_step == 3, "Guide did not require opening Inspect with evidence.")

	_send_key(presentation, KEY_5)
	_send_key(presentation, KEY_E)
	_expect(presentation._ux.guide_step == 3, "Recording alone incorrectly satisfied the baseline gate.")
	_send_key(presentation, KEY_B)
	_expect(presentation._ux.guide_step == 4, "Guide did not recognize the pinned Balanced baseline.")

	_send_key(presentation, KEY_1)
	presentation._builder_draft = BrainConfiguration.preset("Overprotective Guardian")
	_send_key(presentation, KEY_ENTER)
	_expect(presentation._simulation.simulation_tick == 0, "Applying Overprotective did not reset before replay.")
	_expect(presentation._ux.guide_step == 5, "Guide did not recognize applied Overprotective state.")

	_send_key(presentation, KEY_2)
	presentation._simulation.player_position = Simulation.GUARDED_AREA_POSITION + Vector2(-350.0, 0.0)
	var protective_decision := presentation._simulation.step(Vector2.ZERO)
	_expect(protective_decision["selected_action"] == GuardianPolicy.ACTION_WARN, "Overprotective run did not intervene at the earlier evidence point.")
	presentation._observe_guide()
	_expect(presentation._ux.guide_step == 6, "Guide ignored the real Overprotective decision.")

	_send_key(presentation, KEY_5)
	_send_key(presentation, KEY_E)
	_send_key(presentation, KEY_C)
	_expect(presentation._ux.guide_complete, "Guide did not complete after a real comparison.")
	_expect(presentation._latest_comparison.get("ok", false), "Canonical comparison is unavailable.")
	_expect(not str(presentation._latest_comparison["educational_conclusion"]).is_empty(), "Canonical comparison lacks an evidence-based lesson.")
	presentation.free()


func _test_canonical_demo_is_deterministic() -> void:
	_expect(_canonical_comparison_json() == _canonical_comparison_json(), "Canonical Balanced-to-Overprotective demo is not deterministic.")


func _test_balanced_overprotective_same_evidence_difference() -> void:
	var balanced := Simulation.new(BrainConfiguration.preset("Balanced Guardian"))
	var overprotective := Simulation.new(BrainConfiguration.preset("Overprotective Guardian"))
	var evidence_point := Simulation.GUARDED_AREA_POSITION + Vector2(-350.0, 0.0)
	balanced.player_position = evidence_point
	overprotective.player_position = evidence_point
	var balanced_record := balanced.step(Vector2.ZERO)
	var overprotective_record := overprotective.step(Vector2.ZERO)
	_expect(balanced_record["selected_action"] == GuardianPolicy.ACTION_OBSERVE, "Balanced did not merely observe at the canonical 350 px evidence point.")
	_expect(overprotective_record["selected_action"] == GuardianPolicy.ACTION_WARN, "Overprotective did not warn earlier at the same 350 px evidence point.")
	_expect(balanced_record["observed_player_position"] == overprotective_record["observed_player_position"], "Canonical difference did not use identical observation evidence.")


func _test_edited_and_applied_state() -> void:
	var presentation := Presentation.new()
	presentation._ux.onboarding_skip()
	_unlock_research(presentation)
	_send_key(presentation, KEY_1)
	_expect(not presentation._has_unapplied_edits(), "Fresh draft does not match the applied brain.")
	_send_key(presentation, KEY_RIGHT)
	_expect(presentation._has_unapplied_edits(), "Edited brain is not marked as unapplied.")
	_expect(presentation._feedback_message.contains("NOT APPLIED"), "Edit feedback does not state that the draft is unapplied.")
	_send_key(presentation, KEY_ENTER)
	_expect(not presentation._has_unapplied_edits(), "Apply did not synchronize draft and applied brain.")
	_expect(presentation._feedback_message == "Configuration applied + reset.", "Apply feedback is unclear.")
	presentation._builder_draft["blocking_range"] = 300.0
	presentation._builder_draft["warning_range"] = 120.0
	presentation._builder_draft["observation_range"] = 220.0
	_send_key(presentation, KEY_ENTER)
	_expect(presentation._feedback_message.contains("Invalid relationship corrected"), "Safe correction feedback is missing.")
	presentation.free()


func _test_feedback_and_availability_states() -> void:
	var presentation := Presentation.new()
	presentation._ux.onboarding_skip()
	_unlock_research(presentation)
	_send_key(presentation, KEY_R)
	_expect(presentation._feedback_message.contains("Applied brain preserved"), "Reset feedback omits preservation behavior.")
	_send_key(presentation, KEY_5)
	_send_key(presentation, KEY_B)
	_expect(presentation._experiment_manager.baseline_experiment_id == -1, "Baseline exists before a recorded run.")
	_expect(presentation._feedback_message.contains("unavailable"), "Absent baseline feedback is unclear.")
	_send_key(presentation, KEY_C)
	_expect(not presentation._latest_comparison.get("ok", false), "Comparison exists without experiments.")
	_expect(presentation._feedback_message.contains("unavailable"), "Unavailable comparison feedback is unclear.")
	_send_key(presentation, KEY_E)
	_expect(presentation._feedback_message.contains("recorded"), "Experiment recording lacks feedback.")
	_send_key(presentation, KEY_B)
	_expect(presentation._experiment_manager.baseline_experiment_id == 1, "Baseline pin action failed.")
	_expect(presentation._feedback_message.contains("pinned"), "Baseline pin lacks feedback.")
	_send_key(presentation, KEY_C)
	_expect(presentation._latest_comparison.get("ok", false), "Comparison did not become available.")
	_expect(presentation._feedback_message.contains("Evidence classified"), "Comparison feedback is not evidence-oriented.")
	_send_key(presentation, KEY_1)
	_send_key(presentation, KEY_BACKSPACE)
	_expect(presentation._feedback_message.contains("defaults restored"), "Restore Defaults lacks feedback.")
	_expect(presentation._preset_index == 0, "Restore Defaults did not reset deterministic preset cycling.")
	presentation.free()


func _test_local_fallback_presentation() -> void:
	var presentation := Presentation.new()
	var status := presentation._provider_status_text()
	_expect(status.contains("LOCAL OFFLINE [ACTIVE]"), "Local/offline provider is not visibly active.")
	_expect(status.contains("GPT-5.6 [UNAVAILABLE]"), "Unavailable optional provider state is not visible.")
	presentation.free()


func _test_gpt_output_cannot_modify_simulation() -> void:
	var presentation := Presentation.new()
	var before := JSON.stringify(presentation._simulation.get_experiment_snapshot())
	var record := presentation._simulation.step(Vector2.ZERO)
	var state_after_step := JSON.stringify(presentation._simulation.get_experiment_snapshot())
	var result := ExplanationService.new(MockProvider.new(true)).explain(record, "Student", [], true)
	_expect(result["provider"] == "mock_gpt_5_6", "Mock optional explanation path did not run.")
	_expect(JSON.stringify(presentation._simulation.get_experiment_snapshot()) == state_after_step, "GPT provider output changed deterministic simulation state.")
	_expect(before != state_after_step, "Simulation fixture did not establish a meaningful state boundary.")
	presentation.free()


func _test_keyboard_escape_routes_prevent_traps() -> void:
	var presentation := Presentation.new()
	_send_key(presentation, KEY_ESCAPE)
	_expect(not presentation._ux.onboarding_visible, "ESC could not skip onboarding.")
	_send_key(presentation, KEY_H)
	_expect(presentation._ux.onboarding_visible, "H could not reopen Help.")
	_send_key(presentation, KEY_ESCAPE)
	_unlock_research(presentation)
	_send_key(presentation, KEY_G)
	_expect(presentation._ux.guide_active, "G could not start the guide.")
	_send_key(presentation, KEY_ESCAPE)
	_expect(not presentation._ux.guide_active, "ESC could not dismiss the guide.")
	for keycode in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]:
		_send_key(presentation, keycode)
	_expect(presentation._mode_index == 4, "Keyboard could not reach every primary mode after dismissals.")
	presentation.free()


func _test_visible_copy_avoids_prohibited_claims() -> void:
	var visible_copy := (
		FileAccess.get_file_as_string("res://game/presentation/main.gd")
		+ FileAccess.get_file_as_string("res://game/presentation/demo_ux_state.gd")
	).to_lower()
	for phrase in ["guardian thinks", "guardian feels", "became suspicious", "decided you were dangerous"]:
		_expect(not visible_copy.contains(phrase), "Visible copy contains misleading anthropomorphism: %s" % phrase)


func _canonical_comparison_json() -> String:
	var presentation := Presentation.new()
	presentation._ux.onboarding_skip()
	_unlock_research(presentation)
	_send_key(presentation, KEY_5)
	presentation._simulation.player_position = Simulation.GUARDED_AREA_POSITION + Vector2(-250.0, 0.0)
	presentation._simulation.step(Vector2.ZERO)
	_send_key(presentation, KEY_E)
	_send_key(presentation, KEY_B)
	presentation._builder_draft = BrainConfiguration.preset("Overprotective Guardian")
	_send_key(presentation, KEY_1)
	_send_key(presentation, KEY_ENTER)
	presentation._simulation.player_position = Simulation.GUARDED_AREA_POSITION + Vector2(-350.0, 0.0)
	presentation._simulation.step(Vector2.ZERO)
	_send_key(presentation, KEY_5)
	_send_key(presentation, KEY_E)
	_send_key(presentation, KEY_C)
	var result := JSON.stringify(presentation._latest_comparison)
	presentation.free()
	return result


func _unlock_research(presentation) -> void:
	presentation._research_engine.lock_hypothesis()


func _send_key(presentation, keycode: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	presentation._handle_key_event(event)


func _expect(condition: bool, message: String) -> void:
	_assertions += 1
	if not condition:
		_failures.append(message)
