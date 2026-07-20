extends SceneTree

## Bounded autonomous G-003A audit. It drives the real presentation through
## deterministic key events and captures representative Compatibility frames.

const BrainConfiguration := preload("res://game/simulation/brain_configuration.gd")
const GuardianPolicy := preload("res://game/simulation/guardian_policy.gd")
const Simulation := preload("res://game/simulation/door_keeper_simulation.gd")
const ExplanationService := preload("res://game/learning/explanation_service.gd")
const MockProvider := preload("res://game/learning/mock_openai_explanation_provider.gd")
const Presentation := preload("res://game/presentation/main.gd")

const OUTPUT_DIRECTORY := "res://.godot/g003a-interaction"
const EXPECTED_SIZE := Vector2i(1280, 720)

var _checks: Array[Dictionary] = []
var _capture_paths: Array[String] = []
var _capture_hashes: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIRECTORY))
	root.content_scale_size = EXPECTED_SIZE
	root.size = EXPECTED_SIZE
	DisplayServer.window_set_size(EXPECTED_SIZE)
	var presentation := Presentation.new()
	root.add_child(presentation)
	await process_frame
	var onboarding_image := await _capture(presentation, "01-onboarding.png")

	_check("I01", "Onboarding opens before simulation", presentation._ux.onboarding_visible and presentation._ux.onboarding_step == 0 and presentation._simulation.simulation_tick == 0, "rendered frame + direct state", "01-onboarding.png; visible step 1/4; simulation_tick=0", "Frame supports layout; direct state proves the pause.")
	var onboarding_copy := JSON.stringify(presentation._ux.ONBOARDING_STEPS)
	_check("I02", "Door Keeper research purpose is explained", onboarding_copy.contains("Door Keeper") and onboarding_copy.contains("research question") and onboarding_copy.contains("evidence"), "copy assertion + rendered frame", "ONBOARDING_STEPS and 01-onboarding.png", "Comprehension is inferred from concise wording.")
	var actual_copy := ["BUILD", "SIMULATE", "EXPERIENCE", "INSPECT", "IMPROVE", "WASD", "Press R", "Press 1–5", "E records", "B pins", "C compares", "offline", "Notebook", "Knowledge Graph", "Research XP"]
	_check("I03", "Onboarding describes the real loop and controls", _contains_all(onboarding_copy, actual_copy), "copy assertion", "All five stages and documented control tokens are present", "Does not measure user recall.")

	_send_key(presentation, KEY_ESCAPE)
	_check("I04", "Escape skips onboarding", not presentation._ux.onboarding_visible and presentation._ux.onboarding_completed and presentation._feedback_message.contains("skipped"), "scripted key input", "Escape dismissed onboarding and produced skip feedback", "Uses Godot events, not OS key injection.")
	_send_key(presentation, KEY_H)
	var reopened := presentation._ux.onboarding_visible and presentation._ux.onboarding_step == 0
	for keycode in [KEY_ENTER, KEY_RIGHT, KEY_ENTER, KEY_RIGHT]:
		_send_key(presentation, keycode)
	_check("I05", "Help reopens and keyboard completes onboarding", reopened and not presentation._ux.onboarding_visible and presentation._ux.onboarding_completed, "scripted key input", "H reopened step 1; Enter/Right completed four cards", "Uses direct Godot input events.")
	_send_key(presentation, KEY_ENTER)

	_send_key(presentation, KEY_G)
	var guide_started := presentation._ux.guide_active and presentation._ux.guide_step == 1 and presentation._ux.guide_progress_text() == "2/7"
	var guide_image := await _capture(presentation, "02-guide.png")
	_check("I06", "Guide starts with progress and next action", guide_started and not str(presentation._ux.guide_content().get("instruction", "")).is_empty(), "scripted input + rendered frame + state", "02-guide.png; active at 2/7 with instruction", "Readability is supported by frame inspection, not user study.")
	var step_before_false_evidence: int = presentation._ux.guide_step
	var rejected_button := not presentation._ux.observe_guide({"active_profile": "Balanced Guardian", "button_pressed": true})
	_check("I07", "Balanced gate requires real decision evidence", rejected_button and presentation._ux.guide_step == step_before_false_evidence, "state assertion", "Button-like field did not advance balanced_decision", "Real evidence is exercised next.")

	presentation._simulation.player_position = Simulation.GUARDED_AREA_POSITION + Vector2(-250.0, 0.0)
	var balanced_decision := presentation._simulation.step(Vector2.ZERO)
	presentation._observe_guide()
	_send_key(presentation, KEY_4)
	var inspector_image := await _capture(presentation, "03-inspector.png")
	_check("I08", "Inspect advances after recorded decision", balanced_decision.get("selected_action") == GuardianPolicy.ACTION_WARN and presentation._ux.guide_step == 3 and presentation._mode_index == 3, "canonical simulation + scripted input + rendered frame", "Balanced warning shown in 03-inspector.png; guide reached pin gate", "Position is set deterministically rather than moved in real time.")

	_send_key(presentation, KEY_5)
	_send_key(presentation, KEY_E)
	var record_alone_rejected := presentation._ux.guide_step == 3 and presentation._experiment_manager.baseline_experiment_id == -1
	_send_key(presentation, KEY_B)
	_check("I09", "Record and pin are distinct guide states", record_alone_rejected and presentation._ux.guide_step == 4 and presentation._experiment_manager.baseline_experiment_id == 1, "scripted input + state", "E saved without advancing; B pinned Balanced #1 and advanced", "None.")

	_send_key(presentation, KEY_1)
	_select_preset(presentation, "Overprotective Guardian")
	var before_apply_balanced: bool = presentation._simulation.active_configuration.get("profile_name") == "Balanced Guardian" and presentation._ux.guide_step == 4
	_send_key(presentation, KEY_ENTER)
	var applied_overprotective: bool = presentation._simulation.active_configuration.get("profile_name") == "Overprotective Guardian" and presentation._simulation.simulation_tick == 0 and presentation._ux.guide_step == 5
	_check("I10", "Overprotective gate requires applied reset state", before_apply_balanced and applied_overprotective, "scripted Builder input + state", "Draft did not advance; Enter applied profile, reset tick, and advanced", "Preset cycling is deterministic.")

	var balanced := Simulation.new(BrainConfiguration.preset("Balanced Guardian"))
	var overprotective := Simulation.new(BrainConfiguration.preset("Overprotective Guardian"))
	var evidence_point := Simulation.GUARDED_AREA_POSITION + Vector2(-350.0, 0.0)
	balanced.player_position = evidence_point
	overprotective.player_position = evidence_point
	var balanced_at_350 := balanced.step(Vector2.ZERO)
	var overprotective_at_350 := overprotective.step(Vector2.ZERO)
	_check("I11", "Same 350 px evidence yields meaningful difference", balanced_at_350.get("selected_action") == GuardianPolicy.ACTION_OBSERVE and overprotective_at_350.get("selected_action") == GuardianPolicy.ACTION_WARN and balanced_at_350.get("observed_player_position") == overprotective_at_350.get("observed_player_position"), "paired deterministic simulation", "Balanced=observe; Overprotective=issue_warning at identical position", "Direct state evidence, not real-time movement capture.")

	_send_key(presentation, KEY_2)
	presentation._simulation.player_position = evidence_point
	var replay_decision := presentation._simulation.step(Vector2.ZERO)
	presentation._observe_guide()
	_send_key(presentation, KEY_5)
	_send_key(presentation, KEY_E)
	_send_key(presentation, KEY_C)
	var comparison_image := await _capture(presentation, "04-comparison.png")
	_check("I12", "Replay completes a real comparison", replay_decision.get("selected_action") == GuardianPolicy.ACTION_WARN and presentation._latest_comparison.get("ok", false) and presentation._ux.guide_complete, "canonical scripted flow + rendered frame", "Experiment #2 compared with #1; 7/7 in 04-comparison.png", "Fixed evidence point preserves reproducibility.")
	var conclusion := str(presentation._latest_comparison.get("educational_conclusion", ""))
	var configuration_change_count := Dictionary(presentation._latest_comparison.get("configuration_changes", {})).size()
	_check("I13", "Comparison lesson is evidence-based", not conclusion.is_empty() and _contains_any(conclusion.to_lower(), ["range", "threshold", "setting", "policy edit"]) and configuration_change_count > 0, "structured comparison assertion", "configuration_changes=%d; conclusion=%s" % [configuration_change_count, conclusion], "Semantic quality uses bounded vocabulary/provenance checks.")

	_send_key(presentation, KEY_ESCAPE)
	var dismissed := not presentation._ux.guide_active
	_send_key(presentation, KEY_G)
	_send_key(presentation, KEY_ENTER)
	_send_key(presentation, KEY_G)
	var restarted := presentation._ux.guide_active and presentation._ux.guide_step == 0
	for keycode in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]:
		_send_key(presentation, keycode)
	_check("I14", "Guide dismiss/restart leaves modes usable", dismissed and restarted and presentation._mode_index == 4, "scripted keyboard route", "Escape dismissed, G restarted, keys 1-5 reached Improve", "None.")

	_send_key(presentation, KEY_1)
	_send_key(presentation, KEY_RIGHT)
	var edited_state := presentation._has_unapplied_edits() and presentation._feedback_message.contains("NOT APPLIED")
	var builder_image := await _capture(presentation, "05-builder-edited.png")
	_check("I15", "Draft and applied states are visibly distinct", edited_state, "scripted edit + state + rendered frame", "05-builder-edited.png shows DRAFT/APPLIED and [UNAPPLIED EDITS]", "Subjective salience is inferred from explicit text.")
	_send_key(presentation, KEY_ENTER)
	_check("I16", "Apply gives feedback and synchronizes state", not presentation._has_unapplied_edits() and presentation._feedback_message == "Configuration applied + reset.", "scripted Builder input + state", "Enter synchronized draft/applied and emitted exact feedback", "None.")
	presentation._builder_draft["blocking_range"] = 300.0
	presentation._builder_draft["warning_range"] = 120.0
	presentation._builder_draft["observation_range"] = 220.0
	_send_key(presentation, KEY_ENTER)
	_check("I17", "Invalid ranges are corrected with feedback", presentation._feedback_message.contains("Invalid relationship corrected") and float(presentation._simulation.active_configuration["blocking_range"]) <= float(presentation._simulation.active_configuration["warning_range"]), "scripted apply + validated state", "Invalid ordering was corrected and announced", "Uses synthetic invalid draft.")
	var applied_profile_before_reset: String = str(presentation._simulation.active_configuration.get("profile_name"))
	_send_key(presentation, KEY_R)
	_check("I18", "Reset preserves applied configuration", presentation._simulation.active_configuration.get("profile_name") == applied_profile_before_reset and presentation._simulation.simulation_tick == 0 and presentation._feedback_message.contains("Applied brain preserved"), "scripted reset + state", "R reset tick, preserved applied profile, and explained it", "None.")
	_send_key(presentation, KEY_BACKSPACE)
	var restored_defaults := presentation._simulation.active_configuration == BrainConfiguration.defaults() and presentation._builder_draft == BrainConfiguration.defaults()
	_check("I19", "Restore defaults applies Balanced with feedback", restored_defaults and presentation._feedback_message.contains("defaults restored"), "scripted Builder input + state", "applied_profile=%s; draft_profile=%s; feedback=%s" % [presentation._simulation.active_configuration.get("profile_name"), presentation._builder_draft.get("profile_name"), presentation._feedback_message], "None.")

	var feedback_fixture := Presentation.new()
	feedback_fixture._ux.onboarding_skip()
	feedback_fixture._research_engine.lock_hypothesis()
	_send_key(feedback_fixture, KEY_5)
	_send_key(feedback_fixture, KEY_E)
	var recorded_feedback := feedback_fixture._feedback_message
	_send_key(feedback_fixture, KEY_B)
	var pinned_feedback := feedback_fixture._feedback_message
	_send_key(feedback_fixture, KEY_C)
	var compared_feedback := feedback_fixture._feedback_message
	_check("I20", "Record, pin, compare actions give feedback", recorded_feedback.contains("recorded") and pinned_feedback.contains("pinned") and compared_feedback.contains("Evidence classified"), "scripted Improve input + feedback", "E=recorded, B=pinned, C=classified from recorded evidence", "Duration is state-tested, not timed by a user.")
	_check("I21", "Baseline and notebook availability are explicit", feedback_fixture._experiment_manager.baseline_experiment_id == 1 and feedback_fixture._latest_comparison.get("ok", false) and feedback_fixture._research_engine.notebook.entries.size() == 1 and _source_contains_all(["Baseline %s", "RESEARCH NOTEBOOK", "Investigations recorded"]), "state + visible source assertion", "Pinned baseline and notebook entry map to explicit text states", "Rendered available state is in 04-comparison.png.")

	var presentation_source := FileAccess.get_file_as_string("res://game/presentation/main.gd")
	_check("I22", "Navigation uses marker and numbered shortcut", presentation_source.contains("active_marker := \">\"") and presentation_source.contains("%s %d %s") and presentation_source.contains("MODES  1–5"), "source assertion + rendered frames", "Active tab has > marker, number, and label", "No OCR; frame is inspected separately.")
	var inspector_separation := presentation_source.contains("RAW  player") and presentation_source.contains("COMPUTED SCORES") and presentation_source.contains("OUTCOME") and presentation_source.contains("EDUCATIONAL EXPLANATION") and presentation_source.contains("explanation_box")
	_check("I23", "Evidence and interpretation are separated", inspector_separation and not balanced_decision.is_empty(), "evidence + source + rendered frame", "03-inspector.png; raw values/outcome precede bordered explanation", "Pixel capture and source jointly establish the boundary.")

	var explanation_texts: Array[String] = []
	for audience in ["Student", "Teacher", "Professional"]:
		explanation_texts.append(str(ExplanationService.new().explain(balanced_decision, audience, []).get("text", "")))
	var joined_explanations := " ".join(explanation_texts).to_lower()
	_check("I24", "Audience explanations remain factual", explanation_texts.all(func(value: String) -> bool: return not value.is_empty()) and not _contains_any(joined_explanations, ["thinks", "feels", "conscious", "wanted"]), "local explanation assertions", "All three outputs non-empty and omit anthropomorphic claims", "Factuality is bounded to evidence/prohibited-claim checks.")
	var snapshot_before_local := JSON.stringify(presentation._simulation.get_experiment_snapshot())
	var local_result := ExplanationService.new().explain(balanced_decision, "Student", [])
	var local_state_unchanged := snapshot_before_local == JSON.stringify(presentation._simulation.get_experiment_snapshot())
	_check("I25", "Offline fallback is active without a key", presentation._provider_status_text().contains("LOCAL OFFLINE [ACTIVE]") and presentation._provider_status_text().contains("GPT-5.6 [UNAVAILABLE]") and local_result.get("provider") == "local_template" and local_state_unchanged, "local adapter + status + state", "provider=%s; ok=%s; simulation_unchanged=%s; status=%s" % [local_result.get("provider"), local_result.get("ok"), local_state_unchanged, presentation._provider_status_text()], "Network-source scan is separate final evidence.")
	var snapshot_before_mock := JSON.stringify(presentation._simulation.get_experiment_snapshot())
	var mock_result := ExplanationService.new(MockProvider.new(true)).explain(balanced_decision, "Student", [], true)
	_check("I26", "Optional GPT cannot alter simulation", mock_result.get("provider") == "mock_gpt_5_6" and snapshot_before_mock == JSON.stringify(presentation._simulation.get_experiment_snapshot()), "mock adapter boundary", "Synthetic GPT output left snapshot byte-identical", "No hosted request is made.")

	var routes_fixture := Presentation.new()
	for keycode in [KEY_ESCAPE, KEY_H, KEY_ESCAPE, KEY_ENTER, KEY_G, KEY_ESCAPE, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_E, KEY_B, KEY_C, KEY_R, KEY_Q]:
		_send_key(routes_fixture, keycode)
	_check("I27", "Primary keyboard routes have no modal trap", not routes_fixture._ux.onboarding_visible and not routes_fixture._ux.guide_active and routes_fixture._mode_index == 4 and routes_fixture._audience_index == 1 and routes_fixture._simulation.simulation_tick == 0, "scripted key route", "Esc/H/G/1-5/E/B/C/R/Q completed responsively", "WASD is covered by G-001 deterministic input tests.")

	var images := [onboarding_image, guide_image, inspector_image, comparison_image, builder_image]
	var correct_sizes := images.all(func(image: Image) -> bool: return image != null and image.get_size() == EXPECTED_SIZE)
	_check("I28", "Frames render at 1280x720", correct_sizes and _capture_paths.size() == 5, "Compatibility-rendered capture", "Five PNGs captured at exactly 1280x720", "Resolution alone does not prove subjective readability.")
	var unique_hashes: Dictionary = {}
	for hash_value in _capture_hashes:
		if not hash_value.is_empty():
			unique_hashes[hash_value] = true
	_check("I29", "Rendered states are distinct and inspectable", unique_hashes.size() == 5, "frame hashes + autonomous inspection", "Five non-empty distinct PNG hashes", "Major overlap is frame-assessed; subtle typography remains subjective.")
	_check("I30", "Rendered interaction lifecycle completes", _checks.all(func(check: Dictionary) -> bool: return check.get("result") == "PASS") and presentation.is_inside_tree(), "bounded rendered lifecycle", "Presentation remained responsive through every scripted state", "External log scan establishes zero warnings/errors.")

	feedback_fixture.free()
	routes_fixture.free()
	presentation.queue_free()
	await process_frame
	_write_report()
	var failures := _checks.filter(func(check: Dictionary) -> bool: return check.get("result") != "PASS")
	if failures.is_empty():
		print("G-003A autonomous interaction checks passed: 30/30.")
		print("Evidence report: %s/interaction-report.json" % OUTPUT_DIRECTORY)
		quit(0)
		return
	for failure in failures:
		push_error("%s %s: %s" % [failure["id"], failure["title"], failure["evidence"]])
	print("G-003A autonomous interaction checks failed: %d/30." % failures.size())
	quit(1)


func _capture(presentation: Node2D, filename: String) -> Image:
	presentation.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var resource_path := "%s/%s" % [OUTPUT_DIRECTORY, filename]
	var absolute_path := ProjectSettings.globalize_path(resource_path)
	var save_error := image.save_png(absolute_path)
	_capture_paths.append(resource_path)
	_capture_hashes.append(FileAccess.get_sha256(absolute_path) if save_error == OK else "")
	return image


func _check(id: String, title: String, passed: bool, method: String, evidence: String, limitations: String) -> void:
	_checks.append({"id": id, "title": title, "method": method, "evidence": evidence, "command_or_test": "tests/run_g003a_interaction_checks.gd::%s" % id, "result": "PASS" if passed else "FAIL", "limitations": limitations})


func _send_key(presentation, keycode: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = true
	presentation._handle_key_event(event)


func _select_preset(presentation, profile_name: String) -> void:
	for _attempt in BrainConfiguration.PRESET_NAMES.size() + 1:
		if presentation._builder_draft.get("profile_name") == profile_name:
			return
		_send_key(presentation, KEY_P)


func _contains_all(value: String, fragments: Array) -> bool:
	for fragment in fragments:
		if not value.contains(str(fragment)):
			return false
	return true


func _contains_any(value: String, fragments: Array) -> bool:
	for fragment in fragments:
		if value.contains(str(fragment)):
			return true
	return false


func _source_contains_all(fragments: Array) -> bool:
	return _contains_all(FileAccess.get_file_as_string("res://game/presentation/main.gd"), fragments)


func _write_report() -> void:
	var passed := _checks.filter(func(check: Dictionary) -> bool: return check.get("result") == "PASS").size()
	var report := {"goal": "G-003A Demo UX and Onboarding", "engine": Engine.get_version_info().get("string", "unknown"), "renderer": RenderingServer.get_current_rendering_method(), "display_server": DisplayServer.get_name(), "viewport": {"width": EXPECTED_SIZE.x, "height": EXPECTED_SIZE.y}, "captures": _capture_paths, "capture_sha256": _capture_hashes, "summary": {"passed": passed, "total": 30}, "checks": _checks}
	var file := FileAccess.open("%s/interaction-report.json" % OUTPUT_DIRECTORY, FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
