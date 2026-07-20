extends Node2D

## Thin scene/controller integration for G-002. Keyboard state is translated
## into one domain command per fixed physics tick; simulation truth and evidence
## stay in DoorKeeperSimulation.

const Simulation := preload("res://game/simulation/door_keeper_simulation.gd")
const BrainConfiguration := preload("res://game/simulation/brain_configuration.gd")
const ConceptDetector := preload("res://game/learning/learning_concept_detector.gd")
const ExplanationService := preload("res://game/learning/explanation_service.gd")
const ExperimentManager := preload("res://game/learning/experiment_manager.gd")
const ResearchEngine := preload("res://game/learning/research_engine.gd")
const ScientistJourney := preload("res://game/learning/scientist_journey.gd")
const ResearchReport := preload("res://game/learning/research_report.gd")
const DemoUXState := preload("res://game/presentation/demo_ux_state.gd")
const WonderState := preload("res://game/presentation/wonder_state.gd")
const LaboratoryAudio := preload("res://game/presentation/laboratory_audio.gd")

const VIEWPORT_SIZE := Vector2(1280.0, 720.0)
const OUTER_ROOM := Rect2(80.0, 120.0, 820.0, 520.0)
const WALL_THICKNESS := 24.0
const DOOR_RECT := Rect2(876.0, 300.0, 24.0, 120.0)
const PANEL_RECT := Rect2(930.0, 90.0, 310.0, 550.0)
const PLAYER_RADIUS := 18.0
const GUARDIAN_RADIUS := 22.0

const COLOR_BACKGROUND := Color("07101f")
const COLOR_ROOM := Color("101b2f")
const COLOR_WALL := Color("33415f")
const COLOR_TEXT := Color("edf3ff")
const COLOR_MUTED := Color("8fa2c5")
const COLOR_ACCENT := Color("45e0c1")
const COLOR_PLAYER := Color("55d9ff")
const COLOR_GUARDIAN := Color("ffb454")
const COLOR_PROTECTED := Color("ff5678")

var _simulation := Simulation.new()
var _reset_notice_ticks := 0
var _mode_index := 1
var _builder_selection := 0
var _builder_draft: Dictionary = BrainConfiguration.defaults()
var _builder_notice := "Draft matches the applied brain."
var _preset_index := 0
var _audience_index := 0
var _explanation_service := ExplanationService.new()
var _experiment_manager := ExperimentManager.new()
var _latest_comparison: Dictionary = {}
var _improve_notice := "Record comparable evidence for your investigation."
var _research_engine := ResearchEngine.new()
var research_notebook_path := "user://research_notebook.json"
var research_report_path := "user://brAIn-research-report.html"
var _research_view_index := 0
var _research_text_entry := false
var _research_text_buffer := ""
var _wonder := WonderState.new()
var _journey: Dictionary = {}
var _journey_page: int = 0
var _last_report_export: Dictionary = {}
var _unlock_audio: AudioStreamPlayer
var _ambience_audio: AudioStreamPlayer
var _ux := DemoUXState.new()
var _feedback_message := "LOCAL OFFLINE [ACTIVE] • GPT-5.6 [UNAVAILABLE]"
var _feedback_ticks := 240

const MODES: Array[String] = ["BUILD", "SIMULATE", "EXPERIENCE", "INSPECT", "IMPROVE"]
const AUDIENCES: Array[String] = ["Student", "Teacher", "Professional"]
const AUDIENCE_KEY := KEY_Q


func _ready() -> void:
	_research_engine.load_notebook(research_notebook_path)
	_wonder.refresh_reflection(_research_engine.notebook.entries, _research_engine.notebook.unlocked_concept_ids)
	_refresh_journey()
	if DisplayServer.get_name() != "headless":
		_setup_laboratory_audio()
	print("brAIn G-006 Scientist's Journey launched")
	_observe_guide()
	queue_redraw()


func _physics_process(_delta: float) -> void:
	_wonder.tick()
	if not _ux.onboarding_visible and not _research_engine.requires_hypothesis() and (_mode_index == 1 or _mode_index == 2):
		_simulation.step(_read_player_input())
		_observe_guide()
	if _reset_notice_ticks > 0:
		_reset_notice_ticks -= 1
	if _feedback_ticks > 0:
		_feedback_ticks -= 1
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if _handle_key_event(event):
			get_viewport().set_input_as_handled()


func _handle_key_event(event: InputEventKey) -> bool:
	if _ux.onboarding_visible:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_RIGHT:
			_ux.onboarding_next()
			_set_feedback("Research briefing ready." if not _ux.onboarding_visible else "Research briefing %d of 4." % (_ux.onboarding_step + 1))
			return true
		if event.keycode == KEY_ESCAPE:
			_ux.onboarding_skip()
			_set_feedback("Onboarding skipped. Press H to reopen Help.")
			return true
		return true
	if event.keycode == KEY_H:
		_ux.onboarding_reopen()
		_set_feedback("Help reopened.")
		return true
	if _wonder.reflection_visible:
		if event.keycode == KEY_LEFT or event.keycode == KEY_RIGHT:
			_journey_page = wrapi(_journey_page + (-1 if event.keycode == KEY_LEFT else 1), 0, 3)
			_set_feedback("Journey page %d of 3." % (_journey_page + 1))
			return true
		if event.keycode == KEY_X:
			_export_research_report()
			return true
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_ESCAPE or event.keycode == KEY_F:
			_wonder.dismiss_reflection()
			_set_feedback("Your Scientist's Journey remains in the notebook. The next question is yours.")
		return true
	if _research_engine.requires_hypothesis():
		_handle_research_prompt_key(event)
		return true
	if event.keycode == KEY_F:
		if bool(_journey.get("ready", false)):
			_wonder.publication_ticks = 0
			_wonder.reflection_pending = false
			_wonder.reflection_visible = true
			_journey_page = 0
			_set_feedback("Scientist's Journey opened from your evidence history.")
		return true
	if _wonder.publication_ticks > 0 and event.keycode == KEY_SPACE:
		_wonder.dismiss_publication()
		_set_feedback("Publication archived in the Research Notebook.")
		return true
	if event.keycode == KEY_G:
		if _research_engine.investigation_complete:
			_research_engine.begin_canonical_question()
			_latest_comparison = {}
			_research_view_index = 0
			_set_feedback("New research question opened. State a hypothesis before testing.")
			return true
		_ux.start_guide()
		_set_feedback("Investigation route started. Gather comparable evidence.")
		_observe_guide()
		return true
	if event.keycode == KEY_ESCAPE and _ux.guide_active:
		_ux.dismiss_guide()
		_set_feedback("Guide dismissed. Press G to restart it.")
		return true
	if event.keycode >= KEY_1 and event.keycode <= KEY_5:
		_mode_index = event.keycode - KEY_1
		_observe_guide()
		_set_feedback("Opened %s." % MODES[_mode_index].capitalize())
		queue_redraw()
		return true
	if event.keycode == KEY_R or event.physical_keycode == KEY_R:
		_simulation.reset()
		_reset_notice_ticks = 120
		queue_redraw()
		_set_feedback("Simulation reset. Applied brain preserved.")
		return true
	if event.keycode == AUDIENCE_KEY:
		_audience_index = (_audience_index + 1) % AUDIENCES.size()
		queue_redraw()
		_set_feedback("%s explanation • LOCAL OFFLINE" % AUDIENCES[_audience_index])
		return true
	if _mode_index == 0:
		_handle_builder_key(event)
		var builder_feedback := _feedback_message
		_observe_guide()
		_set_feedback(builder_feedback)
		return true
	elif _mode_index == 4:
		if event.keycode == KEY_I:
			_research_view_index = 0
			_wonder.view_changed()
			_set_feedback("Investigation evidence opened.")
			return true
		if event.keycode == KEY_N:
			_research_view_index = 1
			_wonder.notebook_offset = 0
			_wonder.view_changed()
			_set_feedback("Persistent Research Notebook opened.")
			return true
		if event.keycode == KEY_K:
			_research_view_index = 2
			_wonder.view_changed()
			_set_feedback("Knowledge Graph opened.")
			return true
		if _research_view_index == 1 and event.keycode == KEY_COMMA:
			_wonder.browse_notebook(1, _research_engine.notebook.entries.size())
			_set_feedback("Earlier investigation opened.")
			return true
		if _research_view_index == 1 and event.keycode == KEY_PERIOD:
			_wonder.browse_notebook(-1, _research_engine.notebook.entries.size())
			_set_feedback("Later investigation opened.")
			return true
		if _research_view_index == 2 and (event.keycode == KEY_UP or event.keycode == KEY_DOWN):
			_wonder.select_graph(-1 if event.keycode == KEY_UP else 1, _research_engine.knowledge_nodes().size())
			_set_feedback("Concept relationship selected.")
			return true
		_handle_improve_key(event)
		var improve_feedback := _feedback_message
		_observe_guide()
		_set_feedback(improve_feedback)
		return true
	return false


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEWPORT_SIZE), COLOR_BACKGROUND)
	_draw_laboratory_atmosphere()
	_draw_header()
	_draw_room()
	_draw_entities()
	_draw_mode_panel()
	_draw_controls()
	_draw_guide_panel()
	_draw_feedback()
	if _ux.onboarding_visible:
		_draw_onboarding()
	elif _research_engine.requires_hypothesis():
		_draw_research_prompt()
	elif _wonder.reflection_visible:
		_draw_research_reflection()
	elif _wonder.publication_ticks > 0:
		_draw_publication_card()


func _draw_header() -> void:
	_text("brAIn", Vector2(80.0, 58.0), 34, COLOR_TEXT)
	_text("THE SCIENTIST'S JOURNEY  /  DOOR KEEPER RESEARCH LAB", Vector2(80.0, 88.0), 16, COLOR_ACCENT)
	for index in MODES.size():
		var tab_rect := Rect2(80.0 + index * 164.0, 96.0, 156.0, 24.0)
		draw_rect(tab_rect, Color("17304a") if index == _mode_index else Color("0b1728"))
		var active_marker := ">" if index == _mode_index else " "
		_text("%s %d %s" % [active_marker, index + 1, MODES[index]], tab_rect.position + Vector2(8.0, 17.0), 12, COLOR_ACCENT if index == _mode_index else COLOR_MUTED)


func _draw_room() -> void:
	draw_rect(OUTER_ROOM, COLOR_ROOM)
	draw_rect(Rect2(740.0, 260.0, 136.0, 200.0), Color(1.0, 0.25, 0.4, 0.08))

	# Observable policy ranges are shown as restrained arcs around the door.
	var thresholds := _simulation.get_thresholds()
	draw_arc(Simulation.GUARDED_AREA_POSITION, thresholds["observation_range"], PI - 0.47, PI + 0.47, 48, Color(0.28, 0.88, 0.76, 0.25), 2.0)
	draw_arc(Simulation.GUARDED_AREA_POSITION, thresholds["warning_range"], PI - 0.80, PI + 0.80, 48, Color(1.0, 0.70, 0.30, 0.32), 2.0)
	draw_arc(Simulation.GUARDED_AREA_POSITION, thresholds["blocking_range"], PI / 2.0, 3.0 * PI / 2.0, 48, Color(1.0, 0.30, 0.45, 0.40), 2.0)

	# Solid room walls. The right wall is split around the guarded door.
	draw_rect(Rect2(80.0, 120.0, 820.0, WALL_THICKNESS), COLOR_WALL)
	draw_rect(Rect2(80.0, 616.0, 820.0, WALL_THICKNESS), COLOR_WALL)
	draw_rect(Rect2(80.0, 120.0, WALL_THICKNESS, 520.0), COLOR_WALL)
	draw_rect(Rect2(876.0, 120.0, WALL_THICKNESS, 180.0), COLOR_WALL)
	draw_rect(Rect2(876.0, 420.0, WALL_THICKNESS, 220.0), COLOR_WALL)

	draw_rect(DOOR_RECT.grow(10.0), Color(1.0, 0.25, 0.40, 0.12))
	draw_rect(DOOR_RECT, COLOR_PROTECTED)
	for offset in [18.0, 46.0, 74.0, 102.0]:
		draw_line(Vector2(879.0, 300.0 + offset), Vector2(897.0, 300.0 + offset - 18.0), Color("7b203a"), 3.0)
	_text("PROTECTED", Vector2(770.0, 285.0), 14, COLOR_PROTECTED)
	_text("CLOSED", Vector2(808.0, 440.0), 13, COLOR_MUTED)

	# Guardian post marker.
	draw_circle(Simulation.GUARDIAN_POST_POSITION, 30.0, Color(1.0, 0.70, 0.32, 0.08))
	draw_arc(Simulation.GUARDIAN_POST_POSITION, 30.0, 0.0, TAU, 32, Color(1.0, 0.70, 0.32, 0.35), 2.0)
	_text("POST", Simulation.GUARDIAN_POST_POSITION + Vector2(-18.0, 52.0), 12, COLOR_MUTED)


func _draw_entities() -> void:
	# Player: cyan circle with a white center for strong contrast.
	draw_circle(_simulation.player_position, PLAYER_RADIUS + 5.0, Color(0.20, 0.80, 1.0, 0.12))
	draw_circle(_simulation.player_position, PLAYER_RADIUS, COLOR_PLAYER)
	draw_circle(_simulation.player_position, 6.0, COLOR_TEXT)
	_text("YOU", _simulation.player_position + Vector2(-16.0, -30.0), 12, COLOR_PLAYER)

	# Guardian: amber diamond whose outline color reflects its current state.
	var guardian := _simulation.guardian_position
	var diamond := PackedVector2Array([
		guardian + Vector2(0.0, -GUARDIAN_RADIUS),
		guardian + Vector2(GUARDIAN_RADIUS, 0.0),
		guardian + Vector2(0.0, GUARDIAN_RADIUS),
		guardian + Vector2(-GUARDIAN_RADIUS, 0.0),
	])
	draw_colored_polygon(diamond, COLOR_GUARDIAN)
	draw_polyline(PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3], diamond[0]]), _state_color(), 4.0)
	draw_circle(guardian, 5.0, COLOR_BACKGROUND)
	_text("GUARDIAN", guardian + Vector2(-36.0, -34.0), 12, COLOR_GUARDIAN)


func _draw_evidence_panel() -> void:
	draw_rect(PANEL_RECT, Color("0d1729"))
	draw_rect(PANEL_RECT, Color("405173"), false, 2.0)
	_text("DECISION EVIDENCE", Vector2(956.0, 126.0), 19, COLOR_TEXT)
	_text("observable factors only", Vector2(956.0, 149.0), 13, COLOR_MUTED)

	var record := _simulation.get_latest_decision()
	if record.is_empty():
		_text("Waiting for first fixed tick...", Vector2(956.0, 190.0), 14, COLOR_MUTED)
		return

	var y := 185.0
	_panel_row("TICK", str(record["simulation_tick"]), y)
	y += 30.0
	_panel_row("STATE", str(record["active_guardian_state"]).to_upper(), y, _state_color())
	y += 30.0
	_panel_row("ACTION", str(record["selected_action"]), y)
	y += 30.0
	_panel_row("REASON", str(record["reason_code"]), y)
	y += 44.0
	_panel_row("DOOR DIST", "%.1f px" % record["distance_to_guarded_area"], y)
	y += 30.0
	var observed: Dictionary = record["observed_player_position"]
	_panel_row("PLAYER", "(%.1f, %.1f)" % [observed["x"], observed["y"]], y)
	y += 30.0
	_panel_row("RANDOM", "none", y)
	y += 40.0
	_text("THRESHOLDS", Vector2(956.0, y), 12, COLOR_MUTED)
	y += 20.0
	var thresholds: Dictionary = record["thresholds"]
	_text("observe  %.0f" % thresholds["observation_range"], Vector2(956.0, y), 14, COLOR_TEXT)
	y += 19.0
	_text("warn      %.0f" % thresholds["warning_range"], Vector2(956.0, y), 14, COLOR_TEXT)
	y += 19.0
	_text("block     %.0f" % thresholds["blocking_range"], Vector2(956.0, y), 14, COLOR_TEXT)
	y += 32.0
	_text("CANDIDATES", Vector2(956.0, y), 12, COLOR_MUTED)
	y += 20.0
	var actions: Array = record["candidate_actions"]
	for action in actions:
		var marker := "> " if action == record["selected_action"] else "  "
		_text(marker + str(action), Vector2(956.0, y), 13, COLOR_ACCENT if marker == "> " else COLOR_MUTED)
		y += 18.0


func _draw_mode_panel() -> void:
	match _mode_index:
		0:
			_draw_builder_panel()
		1:
			_draw_evidence_panel()
		2:
			_draw_experience_panel()
		3:
			_draw_inspector_panel()
		_:
			_draw_improve_panel()


func _panel_background(title: String, subtitle: String) -> void:
	draw_rect(PANEL_RECT, Color("0d1729"))
	draw_rect(PANEL_RECT, Color("405173"), false, 2.0)
	_text(title, Vector2(956.0, 126.0), 19, COLOR_TEXT)
	_text(subtitle, Vector2(956.0, 149.0), 13, COLOR_MUTED)


func _draw_builder_panel() -> void:
	_panel_background("BRAIN BUILDER", "bounded draft → apply → reset")
	_text("DRAFT  %s" % _builder_draft["profile_name"], Vector2(956.0, 176.0), 13, COLOR_ACCENT)
	_text("APPLIED  %s" % _simulation.active_configuration["profile_name"], Vector2(956.0, 196.0), 12, COLOR_MUTED)
	_text("STATUS  %s" % ("[UNAPPLIED EDITS]" if _has_unapplied_edits() else "[DRAFT = APPLIED]"), Vector2(956.0, 216.0), 11, COLOR_TEXT)
	var y := 242.0
	for index in BrainConfiguration.PARAMETER_ORDER.size():
		var parameter_name: String = BrainConfiguration.PARAMETER_ORDER[index]
		var schema := BrainConfiguration.schema_for(parameter_name)
		var marker := ">" if index == _builder_selection else " "
		var value_text := "ON" if parameter_name == "remember_intrusion" and bool(_builder_draft[parameter_name]) else ("OFF" if parameter_name == "remember_intrusion" else "%.2f" % float(_builder_draft[parameter_name]))
		_text("%s %s" % [marker, schema["label"]], Vector2(956.0, y), 12, COLOR_ACCENT if index == _builder_selection else COLOR_MUTED)
		_text(value_text, Vector2(1162.0, y), 13, COLOR_TEXT)
		y += 28.0
	var selected_name: String = BrainConfiguration.PARAMETER_ORDER[_builder_selection]
	var selected_schema := BrainConfiguration.schema_for(selected_name)
	_draw_wrapped_text(str(selected_schema["description"]), Vector2(956.0, 443.0), 280.0, 11, COLOR_MUTED, 2)
	_text(_builder_notice, Vector2(956.0, 486.0), 11, COLOR_ACCENT)
	_text("↑↓ select   ←→ adjust", Vector2(956.0, 524.0), 12, COLOR_TEXT)
	_text("P preset   ENTER apply + reset", Vector2(956.0, 546.0), 12, COLOR_TEXT)
	_text("BACKSPACE restore defaults", Vector2(956.0, 568.0), 12, COLOR_TEXT)
	_text(_provider_status_text(), Vector2(956.0, 608.0), 10, COLOR_MUTED)


func _draw_experience_panel() -> void:
	_panel_background("EXPERIENCE", "observe the configured guardian")
	var config := _simulation.active_configuration
	_text(str(config["profile_name"]), Vector2(956.0, 183.0), 16, COLOR_ACCENT)
	_text("Move toward the protected door.", Vector2(956.0, 221.0), 13, COLOR_TEXT)
	_text("Notice when the arcs trigger", Vector2(956.0, 243.0), 13, COLOR_TEXT)
	_text("observe, warn, and block.", Vector2(956.0, 265.0), 13, COLOR_TEXT)
	var record := _simulation.get_latest_decision()
	if not record.is_empty():
		_text("CURRENT OUTCOME", Vector2(956.0, 319.0), 12, COLOR_MUTED)
		_text(str(record["active_guardian_state"]).to_upper(), Vector2(956.0, 347.0), 22, _state_color())
		_text("%.1f px from door" % record["distance_to_guarded_area"], Vector2(956.0, 378.0), 14, COLOR_TEXT)
	_text("Q changes audience", Vector2(956.0, 540.0), 13, COLOR_MUTED)
	_text("Audience: %s" % AUDIENCES[_audience_index], Vector2(956.0, 566.0), 14, COLOR_ACCENT)
	_text(_provider_status_text(), Vector2(956.0, 596.0), 10, COLOR_MUTED)


func _draw_inspector_panel() -> void:
	_panel_background("LEARNING INSPECTOR", "raw evidence → values → outcome")
	var record := _simulation.get_latest_decision()
	if record.is_empty():
		_text("Run the simulation first.", Vector2(956.0, 190.0), 14, COLOR_MUTED)
		return
	var scores: Dictionary = record["candidate_scores"]
	var y := 174.0
	_text("STATE  %s" % str(record["active_guardian_state"]).to_upper(), Vector2(956.0, y), 13, _state_color())
	y += 21.0
	var player: Dictionary = record["observed_player_position"]
	_text("RAW  player (%.0f, %.0f)  door %.1f px" % [player["x"], player["y"], record["distance_to_guarded_area"]], Vector2(956.0, y), 11, COLOR_TEXT)
	y += 19.0
	_text("MEMORY  %s   RANDOM  %s" % ["ON" if record["memory_flags"].get("intrusion_remembered", false) else "OFF", "none" if not record["randomness_used"] else "seeded"], Vector2(956.0, y), 11, COLOR_MUTED)
	y += 23.0
	_text("COMPUTED SCORES", Vector2(956.0, y), 12, COLOR_MUTED)
	y += 18.0
	for action in record["candidate_actions"]:
		_text("%s  %.2f" % [action, scores.get(action, 0.0)], Vector2(956.0, y), 12, COLOR_ACCENT if action == record["selected_action"] else COLOR_MUTED)
		y += 17.0
	var thresholds: Dictionary = record["thresholds"]
	_text("THRESHOLDS  O %.0f  W %.0f  B %.0f" % [thresholds["observation_range"], thresholds["warning_range"], thresholds["blocking_range"]], Vector2(956.0, y), 11, COLOR_MUTED)
	y += 19.0
	var config: Dictionary = record["active_configuration"]
	_text("CONFIG  warn %.2f  block %.2f  conf %.2f" % [config["warning_priority"], config["blocking_priority"], config["confidence_threshold"]], Vector2(956.0, y), 11, COLOR_MUTED)
	y += 21.0
	_text("OUTCOME  %s" % record["selected_action"], Vector2(956.0, y), 12, COLOR_TEXT)
	y += 19.0
	_text("WHY  %s" % record["reason_code"], Vector2(956.0, y), 11, COLOR_MUTED)
	y += 24.0
	var explanation_box := Rect2(946.0, 419.0, 286.0, 188.0)
	draw_rect(explanation_box, Color("111f34"))
	draw_rect(explanation_box, Color("45e0c1"), false, 1.0)
	_text("EDUCATIONAL EXPLANATION  %s (Q)" % AUDIENCES[_audience_index].to_upper(), Vector2(956.0, 440.0), 10, COLOR_ACCENT)
	_draw_wrapped_text(_inspector_explanation(record), Vector2(956.0, 461.0), 266.0, 12, COLOR_TEXT, 7)
	_text(_provider_status_text(), Vector2(956.0, 624.0), 9, COLOR_MUTED)


func _draw_improve_panel() -> void:
	_panel_background("RESEARCH LAB", "learning is the progression system")
	_text("I INVESTIGATION   N NOTEBOOK   K KNOWLEDGE", Vector2(956.0, 172.0), 10, COLOR_ACCENT)
	match _research_view_index:
		1:
			_draw_notebook_view()
		2:
			_draw_knowledge_view()
		_:
			_draw_investigation_view()
	_text(_provider_status_text(), Vector2(956.0, 628.0), 9, COLOR_MUTED)


func _draw_investigation_view() -> void:
	var result: Dictionary = _research_engine.latest_result
	if result.is_empty():
		_text("RESEARCH QUESTION", Vector2(956.0, 203.0), 11, COLOR_MUTED)
		_draw_wrapped_text(str(_research_engine.active_question["question"]), Vector2(956.0, 224.0), 270.0, 12, COLOR_TEXT, 3)
		_text("HYPOTHESIS [LOCKED]", Vector2(956.0, 286.0), 11, COLOR_ACCENT)
		_draw_wrapped_text(str(_research_engine.selected_hypothesis.get("text", "")), Vector2(956.0, 307.0), 270.0, 11, COLOR_TEXT, 3)
		_text("EVIDENCE STATUS", Vector2(956.0, 376.0), 11, COLOR_MUTED)
		_text(_improve_notice, Vector2(956.0, 397.0), 10, COLOR_ACCENT)
		_text("E record run   B pin baseline", Vector2(956.0, 433.0), 11, COLOR_TEXT)
		_text("C compare + close investigation", Vector2(956.0, 454.0), 11, COLOR_TEXT)
		var baseline_text := "none" if _experiment_manager.baseline_experiment_id < 0 else "#%d PINNED" % _experiment_manager.baseline_experiment_id
		_text("Recorded %d/20   Baseline %s" % [_experiment_manager.experiments.size(), baseline_text], Vector2(956.0, 488.0), 11, COLOR_MUTED)
		_text("Research XP is awarded only after", Vector2(956.0, 536.0), 10, COLOR_MUTED)
		_text("evidence is compared and recorded.", Vector2(956.0, 553.0), 10, COLOR_MUTED)
		return

	var evidence: Dictionary = result["evidence"]
	_text("QUESTION", Vector2(956.0, 202.0), 10, COLOR_MUTED)
	_draw_wrapped_text(str(result["research_question"]), Vector2(956.0, 220.0), 270.0, 10, COLOR_TEXT, 2)
	_text("HYPOTHESIS", Vector2(956.0, 259.0), 10, COLOR_MUTED)
	_draw_wrapped_text(str(result["hypothesis"]["text"]), Vector2(956.0, 277.0), 270.0, 10, COLOR_TEXT, 2)
	_text("EVIDENCE  [OBSERVED BEFORE EXPLANATION]", Vector2(956.0, 318.0), 9, COLOR_ACCENT)
	_text("Balanced  %s at %.1f px" % [evidence["baseline_action"], evidence["baseline_warning_distance"]], Vector2(956.0, 338.0), 10, COLOR_TEXT)
	_text("Test      %s at %.1f px" % [evidence["experiment_action"], evidence["experiment_warning_distance"]], Vector2(956.0, 356.0), 10, COLOR_TEXT)
	_text("OUTCOME  %s" % result["outcome_classification"], Vector2(956.0, 385.0), 11, _outcome_color(str(result["outcome_classification"])))
	_draw_wrapped_text(str(result["conclusion"]), Vector2(956.0, 408.0), 270.0, 9, COLOR_TEXT, 4)
	_text("NOTEBOOK  +%d XP   TOTAL %d XP" % [result["research_xp_awarded"], result["research_xp_total"]], Vector2(956.0, 481.0), 10, COLOR_ACCENT)
	_text("CONCEPTS  %d recorded" % result["concepts"].size(), Vector2(956.0, 501.0), 10, COLOR_TEXT)
	_text("NEXT EXPERIMENT", Vector2(956.0, 529.0), 10, COLOR_MUTED)
	_draw_wrapped_text(str(result["next_experiment"]), Vector2(956.0, 547.0), 270.0, 9, COLOR_TEXT, 3)


func _draw_notebook_view() -> void:
	var notebook = _research_engine.notebook
	_text("RESEARCH NOTEBOOK   %d XP" % notebook.research_xp, Vector2(956.0, 205.0), 12, COLOR_ACCENT)
	_text("Investigations: %d/50   , PREV   . NEXT" % notebook.entries.size(), Vector2(956.0, 228.0), 9, COLOR_MUTED)
	var entry := _wonder.notebook_entry(notebook.entries)
	if entry.is_empty():
		_draw_wrapped_text("No conclusion is recorded yet. Compare evidence to record an investigation; an unsupported hypothesis earns the same investigation XP.", Vector2(956.0, 270.0), 270.0, 11, COLOR_TEXT, 5)
		return
	var page: int = notebook.entries.size() - _wonder.notebook_offset
	var important: bool = str(entry["outcome_classification"]) == "Contradicted by Evidence" or entry["concepts"].size() >= 3
	if _wonder.notebook_offset == 0 and _wonder.new_entry_ticks > 0:
		var glow := 0.35 + 0.25 * sin(float(_wonder.new_entry_ticks) * 0.22)
		draw_rect(Rect2(948.0, 242.0, 280.0, 350.0), Color(0.27, 0.88, 0.76, glow), false, 2.0)
	_text("ENTRY %d/%d  %s" % [page, notebook.entries.size(), entry["outcome_classification"]], Vector2(956.0, 265.0), 11, _outcome_color(str(entry["outcome_classification"])))
	if important:
		_text("* IMPORTANT DISCOVERY", Vector2(956.0, 284.0), 9, Color("ffd166"))
	_text("QUESTION", Vector2(956.0, 293.0), 10, COLOR_MUTED)
	_draw_wrapped_text(str(entry["research_question"]), Vector2(956.0, 311.0), 270.0, 10, COLOR_TEXT, 2)
	_text("HYPOTHESIS", Vector2(956.0, 355.0), 10, COLOR_MUTED)
	_draw_wrapped_text(str(entry["hypothesis"]["text"]), Vector2(956.0, 373.0), 270.0, 10, COLOR_TEXT, 2)
	_text("EVIDENCE", Vector2(956.0, 416.0), 10, COLOR_MUTED)
	var evidence: Dictionary = entry["evidence"]
	_text("%.1f px vs %.1f px warning trigger" % [evidence["baseline_warning_distance"], evidence["experiment_warning_distance"]], Vector2(956.0, 434.0), 10, COLOR_TEXT)
	_text("CONCEPTS  %d   XP +%d" % [entry["concepts"].size(), entry["research_xp_awarded"]], Vector2(956.0, 461.0), 10, COLOR_ACCENT)
	_text("CONCLUSION", Vector2(956.0, 489.0), 10, COLOR_MUTED)
	_draw_wrapped_text(str(entry["conclusion"]), Vector2(956.0, 507.0), 270.0, 9, COLOR_TEXT, 5)


func _draw_knowledge_view() -> void:
	var nodes := _research_engine.knowledge_nodes()
	_text("KNOWLEDGE GRAPH  %d/%d UNLOCKED" % [_research_engine.notebook.unlocked_concept_ids.size(), nodes.size()], Vector2(956.0, 204.0), 11, COLOR_ACCENT)
	_text("UP / DOWN revisit concepts", Vector2(956.0, 222.0), 8, COLOR_MUTED)
	var positions: Array[Vector2] = [Vector2(1080, 255), Vector2(1010, 310), Vector2(1150, 310), Vector2(975, 370), Vector2(1045, 370), Vector2(1135, 370), Vector2(1210, 370)]
	var by_id := {}
	for index in nodes.size():
		by_id[str(nodes[index]["id"])] = index
	for index in nodes.size():
		for prerequisite in nodes[index]["prerequisites"]:
			if by_id.has(str(prerequisite)):
				var parent_index: int = by_id[str(prerequisite)]
				var connected := bool(nodes[index]["unlocked"]) and bool(nodes[parent_index]["unlocked"])
				draw_line(positions[parent_index], positions[index], COLOR_ACCENT.darkened(0.35) if connected else COLOR_WALL, 2.0)
	for index in nodes.size():
		var node: Dictionary = nodes[index]
		var unlocked := bool(node["unlocked"])
		var pulse := _wonder.node_pulse(str(node["id"]))
		var radius := 13.0 + pulse * 3.0
		draw_circle(positions[index], radius, COLOR_ACCENT if unlocked else Color("25334d"))
		if index == _wonder.selected_graph_index:
			draw_arc(positions[index], radius + 5.0, 0.0, TAU, 28, Color("ffd166"), 2.0)
		_text(str(index + 1), positions[index] + Vector2(-4.0, 4.0), 10, COLOR_BACKGROUND if unlocked else COLOR_MUTED)
	var selected: Dictionary = nodes[clampi(_wonder.selected_graph_index, 0, nodes.size() - 1)]
	_text("> %s  [%s]" % [selected["title"], "UNLOCKED" if selected["unlocked"] else "LOCKED"], Vector2(956.0, 420.0), 10, COLOR_TEXT if selected["unlocked"] else COLOR_MUTED)
	_draw_wrapped_text(str(selected["summary"]), Vector2(956.0, 442.0), 270.0, 9, COLOR_MUTED, 3)
	var unlocked_count: int = _research_engine.notebook.unlocked_concept_ids.size()
	_text("DISCOVERY PROGRESS", Vector2(956.0, 515.0), 9, COLOR_MUTED)
	draw_rect(Rect2(956.0, 528.0, 260.0, 8.0), Color("25334d"))
	draw_rect(Rect2(956.0, 528.0, 260.0 * float(unlocked_count) / float(maxi(1, nodes.size())), 8.0), COLOR_ACCENT)
	_text("%d concepts remain to discover" % (nodes.size() - unlocked_count), Vector2(956.0, 557.0), 9, COLOR_TEXT)
	_text("Each connection comes from recorded evidence.", Vector2(956.0, 580.0), 8, COLOR_MUTED)


func _draw_controls() -> void:
	_text("MOVE  WASD / ARROWS", Vector2(80.0, 683.0), 15, COLOR_TEXT)
	_text("RESET  R", Vector2(310.0, 683.0), 15, COLOR_TEXT)
	_text("MODES  1–5", Vector2(440.0, 683.0), 13, COLOR_TEXT)
	_text("HELP  H", Vector2(565.0, 683.0), 13, COLOR_TEXT)
	_text("RESEARCH  G", Vector2(660.0, 683.0), 13, COLOR_TEXT)
	_text("AUDIENCE  Q", Vector2(765.0, 683.0), 13, COLOR_TEXT)
	if _reset_notice_ticks > 0:
		_text("SIMULATION RESET", Vector2(700.0, 88.0), 15, COLOR_ACCENT)


func _panel_row(label: String, value: String, y: float, value_color: Color = COLOR_TEXT) -> void:
	_text(label, Vector2(956.0, y), 12, COLOR_MUTED)
	_text(value, Vector2(956.0, y + 20.0), 15, value_color)


func _text(value: String, world_position: Vector2, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, world_position, value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, color)


func _draw_wrapped_text(value: String, origin: Vector2, width: float, size: int, color: Color, max_lines: int) -> void:
	var words := value.split(" ")
	var line := ""
	var line_index := 0
	for word in words:
		var trial := str(word) if line.is_empty() else line + " " + str(word)
		if ThemeDB.fallback_font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width and not line.is_empty():
			_text(line, origin + Vector2(0.0, line_index * (size + 5)), size, color)
			line_index += 1
			line = str(word)
			if line_index >= max_lines:
				return
		else:
			line = trial
	if not line.is_empty() and line_index < max_lines:
		_text(line, origin + Vector2(0.0, line_index * (size + 5)), size, color)


func _transition_summary(transitions: Array) -> String:
	if transitions.is_empty():
		return "idle (no changes)"
	var states: Array[String] = [str(transitions[0].get("from_state", "idle"))]
	for transition in transitions:
		states.append(str(transition.get("to_state", "unknown")))
	var summary := " > ".join(states)
	return summary.left(38) + ("…" if summary.length() > 38 else "")


func _inspector_explanation(record: Dictionary) -> String:
	var concepts := ConceptDetector.detect(_simulation.active_configuration, _simulation.get_experiment_snapshot())
	var result := _explanation_service.explain(record, AUDIENCES[_audience_index], concepts)
	return str(result.get("text", "Explanation unavailable; inspect the recorded evidence above."))


func _has_unapplied_edits() -> bool:
	return _builder_draft != _simulation.active_configuration


func _provider_status_text() -> String:
	return "LOCAL OFFLINE [ACTIVE] • GPT-5.6 [UNAVAILABLE]"


func _set_feedback(message: String) -> void:
	_feedback_message = message
	_feedback_ticks = 240
	queue_redraw()


func _draw_feedback() -> void:
	if _feedback_ticks <= 0 or _feedback_message.is_empty() or _ux.onboarding_visible:
		return
	var feedback_rect := Rect2(500.0, 128.0, 400.0, 34.0)
	draw_rect(feedback_rect, Color("12243a"))
	draw_rect(feedback_rect, COLOR_ACCENT, false, 1.0)
	_text(_feedback_message, feedback_rect.position + Vector2(12.0, 22.0), 11, COLOR_TEXT)


func _handle_research_prompt_key(event: InputEventKey) -> void:
	if _research_text_entry:
		if event.keycode == KEY_ESCAPE:
			_research_text_entry = false
			_research_text_buffer = ""
			_set_feedback("Custom hypothesis cancelled; choose or write another prediction.")
		elif event.keycode == KEY_BACKSPACE:
			_research_text_buffer = _research_text_buffer.left(maxi(0, _research_text_buffer.length() - 1))
		elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			if _research_engine.set_custom_hypothesis(_research_text_buffer) and _research_engine.lock_hypothesis():
				_research_text_entry = false
				_improve_notice = "Hypothesis locked before evidence collection."
				_set_feedback("Custom hypothesis recorded. Begin the investigation with G.")
			else:
				_set_feedback("Write a hypothesis between 3 and 140 characters.")
		elif event.unicode >= 32 and event.unicode <= 126 and _research_text_buffer.length() < 140:
			_research_text_buffer += char(event.unicode)
		queue_redraw()
		return
	if event.keycode == KEY_Y:
		_research_engine.cycle_hypothesis()
		_set_feedback("Prediction changed; no evidence has been revealed.")
	elif event.keycode == KEY_T:
		_research_text_entry = true
		_research_text_buffer = ""
		_set_feedback("Write a custom prediction, then press Enter.")
	elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
		if _research_engine.lock_hypothesis():
			_improve_notice = "Hypothesis locked before evidence collection."
			_set_feedback("Hypothesis recorded. Begin the investigation with G.")
	queue_redraw()


func _draw_research_prompt() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEWPORT_SIZE), Color(0.02, 0.04, 0.08, 0.92))
	var modal := Rect2(160.0, 135.0, 960.0, 450.0)
	draw_rect(modal, Color("0d1729"))
	draw_rect(modal, COLOR_ACCENT, false, 2.0)
	_text("RESEARCH QUESTION  •  PREDICT BEFORE YOU TEST", Vector2(205.0, 182.0), 14, COLOR_ACCENT)
	_draw_wrapped_text(str(_research_engine.active_question["question"]), Vector2(205.0, 223.0), 870.0, 24, COLOR_TEXT, 3)
	_text("YOUR HYPOTHESIS", Vector2(205.0, 322.0), 12, COLOR_MUTED)
	var hypothesis_text := _research_text_buffer + ("_" if _research_text_entry else "") if _research_text_entry else str(_research_engine.selected_hypothesis.get("text", ""))
	draw_rect(Rect2(205.0, 340.0, 870.0, 92.0), Color("13243a"))
	_draw_wrapped_text(hypothesis_text, Vector2(228.0, 374.0), 824.0, 16, COLOR_TEXT, 3)
	if _research_text_entry:
		_text("TYPE • ENTER LOCKS • ESC CANCELS", Vector2(205.0, 476.0), 13, COLOR_ACCENT)
	else:
		_text("Y  CHOOSE ANOTHER   T  WRITE YOUR OWN   ENTER  LOCK HYPOTHESIS", Vector2(205.0, 476.0), 13, COLOR_TEXT)
	_text("Incorrect predictions are useful evidence. XP rewards completing the investigation, not being right.", Vector2(205.0, 528.0), 12, COLOR_MUTED)


func _outcome_color(classification: String) -> Color:
	match classification:
		ResearchEngine.OUTCOME_SUPPORTED:
			return COLOR_ACCENT
		ResearchEngine.OUTCOME_PARTIAL:
			return Color("ffd166")
		_:
			return Color("a78bfa")


func _draw_onboarding() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEWPORT_SIZE), Color(0.02, 0.04, 0.08, 0.90))
	var modal := Rect2(190.0, 160.0, 900.0, 400.0)
	draw_rect(modal, Color("0d1729"))
	draw_rect(modal, COLOR_ACCENT, false, 2.0)
	var content := _ux.onboarding_content()
	_text("FIRST-TIME GUIDE  •  %d/4" % (_ux.onboarding_step + 1), Vector2(230.0, 205.0), 14, COLOR_ACCENT)
	_text(str(content["title"]), Vector2(230.0, 252.0), 28, COLOR_TEXT)
	_draw_wrapped_text(str(content["body"]), Vector2(230.0, 298.0), 820.0, 18, COLOR_TEXT, 4)
	draw_rect(Rect2(230.0, 405.0, 820.0, 72.0), Color("13243a"))
	_draw_wrapped_text(str(content["hint"]), Vector2(250.0, 434.0), 780.0, 14, COLOR_MUTED, 2)
	_text("ENTER / →  NEXT", Vector2(230.0, 525.0), 14, COLOR_TEXT)
	_text("ESC  SKIP", Vector2(880.0, 525.0), 14, COLOR_TEXT)


func _draw_guide_panel() -> void:
	if _ux.onboarding_visible:
		return
	if not _ux.guide_active:
		_text("GUIDED EXPERIMENT [OFF]  •  G START", Vector2(122.0, 154.0), 11, COLOR_MUTED)
		return
	var guide_rect := Rect2(116.0, 150.0, 455.0, 102.0)
	draw_rect(guide_rect, Color(0.04, 0.09, 0.16, 0.94))
	draw_rect(guide_rect, COLOR_ACCENT, false, 2.0)
	var content := _ux.guide_content()
	_text("GUIDED EXPERIMENT  •  %s  •  ESC DISMISS" % _ux.guide_progress_text(), Vector2(132.0, 174.0), 11, COLOR_ACCENT)
	_text(str(content["title"]), Vector2(132.0, 199.0), 16, COLOR_TEXT)
	_draw_wrapped_text(str(content["instruction"]), Vector2(132.0, 220.0), 420.0, 11, COLOR_MUTED, 2)


func _observe_guide() -> void:
	if _ux.observe_guide(_guide_context()):
		_set_feedback(_ux.guide_feedback)


func _guide_context() -> Dictionary:
	var latest := _simulation.get_latest_decision()
	var selected_action := str(latest.get("selected_action", ""))
	return {
		"active_profile": str(_simulation.active_configuration.get("profile_name", "")),
		"meaningful_decision": selected_action in ["issue_warning", "move_to_block"],
		"mode": MODES[_mode_index],
		"simulation_tick": _simulation.simulation_tick,
		"baseline_profile": _experiment_profile(_experiment_manager.baseline_experiment_id),
		"comparison_ok": bool(_latest_comparison.get("ok", false)),
		"comparison_profile": _experiment_profile(int(_latest_comparison.get("experiment_id", -1))),
	}


func _experiment_profile(experiment_id: int) -> String:
	for experiment in _experiment_manager.experiments:
		if int(experiment["experiment_id"]) == experiment_id:
			return str(experiment["configuration"].get("profile_name", ""))
	return ""


func _experiment_record(experiment_id: int) -> Dictionary:
	for experiment in _experiment_manager.experiments:
		if int(experiment["experiment_id"]) == experiment_id:
			return experiment.duplicate(true)
	return {}


func _handle_builder_key(event: InputEventKey) -> void:
	if event.keycode == KEY_UP:
		_builder_selection = wrapi(_builder_selection - 1, 0, BrainConfiguration.PARAMETER_ORDER.size())
	elif event.keycode == KEY_DOWN:
		_builder_selection = wrapi(_builder_selection + 1, 0, BrainConfiguration.PARAMETER_ORDER.size())
	elif event.keycode == KEY_LEFT or event.keycode == KEY_RIGHT or event.keycode == KEY_SPACE:
		var parameter_name: String = BrainConfiguration.PARAMETER_ORDER[_builder_selection]
		if parameter_name == "remember_intrusion":
			_builder_draft[parameter_name] = not bool(_builder_draft[parameter_name])
		else:
			var schema := BrainConfiguration.schema_for(parameter_name)
			var direction := -1.0 if event.keycode == KEY_LEFT else 1.0
			_builder_draft[parameter_name] = clampf(float(_builder_draft[parameter_name]) + direction * float(schema["step"]), float(schema["minimum"]), float(schema["maximum"]))
		_builder_draft["profile_name"] = "Custom Guardian"
		_builder_notice = "Draft changed; press ENTER to apply."
		_set_feedback("Draft edited • NOT APPLIED")
	elif event.keycode == KEY_P:
		_preset_index = (_preset_index + 1) % BrainConfiguration.PRESET_NAMES.size()
		_builder_draft = BrainConfiguration.preset(BrainConfiguration.PRESET_NAMES[_preset_index])
		_builder_notice = "Preset loaded as draft."
		_set_feedback("%s selected • NOT APPLIED" % _builder_draft["profile_name"])
	elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
		var validation := _simulation.apply_configuration(_builder_draft)
		_builder_draft = validation["configuration"].duplicate(true)
		_builder_notice = "Applied safely; run reset." if not validation["was_corrected"] else "Applied with safe range corrections."
		_set_feedback("Configuration applied + reset." if not validation["was_corrected"] else "Invalid relationship corrected, then applied + reset.")
	elif event.keycode == KEY_BACKSPACE:
		_builder_draft = BrainConfiguration.defaults()
		_preset_index = 0
		_simulation.restore_defaults()
		_builder_notice = "Defaults restored and applied."
		_set_feedback("Balanced defaults restored + applied.")
	queue_redraw()


func _handle_improve_key(event: InputEventKey) -> void:
	if event.keycode == KEY_E and _research_engine.investigation_complete:
		_improve_notice = "Open a new research question with G before recording another run."
		_set_feedback("No evidence added: begin the next investigation with G.")
	elif event.keycode == KEY_E:
		var experiment := _experiment_manager.save("Run %d" % (_experiment_manager.experiments.size() + 1), _simulation.get_experiment_snapshot())
		_improve_notice = "Evidence run #%d recorded. Pin or compare it." % experiment["experiment_id"]
		_set_feedback("Evidence run #%d recorded for this investigation." % experiment["experiment_id"])
	elif event.keycode == KEY_B and not _experiment_manager.experiments.is_empty():
		var baseline_id: int = _experiment_manager.experiments[-1]["experiment_id"]
		_experiment_manager.pin_baseline(baseline_id)
		_improve_notice = "Baseline evidence #%d pinned." % baseline_id
		_set_feedback("Baseline evidence #%d pinned for controlled replay." % baseline_id)
	elif event.keycode == KEY_B:
		_improve_notice = "Record evidence with E before pinning."
		_set_feedback("Baseline unavailable: record an evidence run first.")
	elif event.keycode == KEY_C and not _experiment_manager.experiments.is_empty():
		_latest_comparison = _experiment_manager.compare(_experiment_manager.experiments[-1]["experiment_id"])
		if _latest_comparison.get("ok", false):
			var baseline := _experiment_record(int(_latest_comparison["baseline_id"]))
			var target := _experiment_record(int(_latest_comparison["experiment_id"]))
			var research_result := _research_engine.complete_investigation(baseline, target, _latest_comparison)
			if bool(research_result.get("ok", false)):
				_research_engine.save_notebook(research_notebook_path)
				_wonder.publish(research_result, _research_engine.knowledge_nodes(), _research_engine.notebook.entries, _research_engine.notebook.unlocked_concept_ids)
				_refresh_journey()
				if bool(_journey.get("ready", false)):
					_journey_page = 0
				if not research_result.get("new_concept_ids", []).is_empty():
					_play_unlock_sound()
				_research_view_index = 0
				_improve_notice = "%s • notebook +%d XP" % [research_result["outcome_classification"], research_result["research_xp_awarded"]]
				_set_feedback("Evidence classified and research published as a reusable discovery.")
			elif str(research_result.get("error", "")) == "already_completed":
				_improve_notice = "Investigation already recorded; no repeat XP awarded."
				_set_feedback("No repeat XP: begin a new question with G.")
			else:
				_improve_notice = "Comparable evidence could not close the investigation."
				_set_feedback("Investigation remains open; inspect the recorded evidence.")
		else:
			_improve_notice = "Pin baseline evidence before comparing."
			_set_feedback("Comparison needs pinned baseline evidence.")
	elif event.keycode == KEY_C:
		_improve_notice = "Record and pin baseline evidence before comparing."
		_set_feedback("Comparison unavailable: record and pin evidence first.")
	queue_redraw()


func _setup_laboratory_audio() -> void:
	_unlock_audio = AudioStreamPlayer.new()
	_unlock_audio.stream = LaboratoryAudio.create_unlock_stream()
	_unlock_audio.volume_db = -8.0
	add_child(_unlock_audio)
	_ambience_audio = AudioStreamPlayer.new()
	_ambience_audio.stream = LaboratoryAudio.create_ambience_stream()
	_ambience_audio.volume_db = -28.0
	add_child(_ambience_audio)
	_ambience_audio.play()


func _play_unlock_sound() -> void:
	if _unlock_audio != null:
		_unlock_audio.play()


func _draw_laboratory_atmosphere() -> void:
	for x in range(100, 900, 80):
		draw_line(Vector2(x, 130), Vector2(x, 630), Color(0.18, 0.31, 0.46, 0.09), 1.0)
	for y in range(150, 640, 60):
		draw_line(Vector2(90, y), Vector2(890, y), Color(0.18, 0.31, 0.46, 0.07), 1.0)
	for index in 6:
		var phase := float((_wonder.motion_tick * (index + 1) + index * 97) % 720) / 720.0
		var point := Vector2(130.0 + index * 132.0, 600.0 - phase * 430.0)
		draw_circle(point, 1.5 + float(index % 2), Color(0.27, 0.88, 0.76, 0.12))


func _draw_publication_card() -> void:
	var publication := _wonder.publication
	if publication.is_empty():
		return
	var enter_progress := clampf(float(WonderState.PUBLICATION_TICKS - _wonder.publication_ticks) / 18.0, 0.0, 1.0)
	var card := Rect2(145.0, 255.0 + (1.0 - enter_progress) * 18.0, 650.0, 245.0)
	draw_rect(card, Color("0b1728"))
	draw_rect(card, COLOR_ACCENT, false, 3.0)
	_text(str(publication["title"]), card.position + Vector2(28.0, 38.0), 20, COLOR_ACCENT)
	_text("CONCEPT UNLOCKED", card.position + Vector2(28.0, 68.0), 10, COLOR_MUTED)
	_text(str(publication["concept_title"]), card.position + Vector2(28.0, 92.0), 18, COLOR_TEXT)
	_text("EVIDENCE", card.position + Vector2(28.0, 122.0), 10, COLOR_MUTED)
	_draw_wrapped_text(str(publication["evidence"]), card.position + Vector2(28.0, 142.0), 590.0, 11, COLOR_TEXT, 2)
	_text("WHY IT MATTERS", card.position + Vector2(28.0, 177.0), 10, COLOR_MUTED)
	_draw_wrapped_text(str(publication["why_it_matters"]), card.position + Vector2(28.0, 197.0), 500.0, 10, COLOR_TEXT, 2)
	_text("+%d RESEARCH XP" % int(publication["xp_earned"]), card.position + Vector2(500.0, 91.0), 13, Color("ffd166"))
	if bool(publication["important"]):
		_text("IMPORTANT DISCOVERY", card.position + Vector2(475.0, 120.0), 9, Color("ffd166"))
	_text("SPACE  archive to notebook", card.position + Vector2(420.0, 222.0), 9, COLOR_MUTED)


func _draw_research_reflection() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEWPORT_SIZE), Color(0.02, 0.05, 0.10, 0.92))
	var card := Rect2(80.0, 55.0, 1120.0, 610.0)
	draw_rect(card, Color("101b2f"))
	draw_rect(card, Color("ffd166"), false, 3.0)
	_text("THE SCIENTIST'S JOURNEY", Vector2(120.0, 105.0), 25, Color("ffd166"))
	_text("%d / 3" % (_journey_page + 1), Vector2(1110.0, 103.0), 11, COLOR_MUTED)
	match _journey_page:
		0:
			_draw_journey_profile()
		1:
			_draw_journey_timeline()
		_:
			_draw_journey_final_reflection()
	_text("LEFT / RIGHT  explore journey     X  EXPORT REPORT     ENTER  return to lab", Vector2(555.0, 642.0), 10, COLOR_MUTED)


func _draw_journey_profile() -> void:
	_text("SCIENTIST PROFILE", Vector2(120.0, 145.0), 11, COLOR_ACCENT)
	_text(str(_journey.get("profile_title", "Door Keeper AI Researcher")), Vector2(120.0, 178.0), 23, COLOR_TEXT)
	_text("RESEARCH LEVEL %d  /  %s" % [int(_journey.get("research_level_number", 1)), str(_journey.get("research_level", "Curious Observer"))], Vector2(120.0, 212.0), 14, Color("ffd166"))
	var metrics := [
		["INVESTIGATIONS", _journey.get("investigations_completed", 0)],
		["HYPOTHESES", _journey.get("hypotheses_tested", 0)],
		["SUPPORTED", _journey.get("supported_count", 0)],
		["PARTIAL", _journey.get("partial_count", 0)],
		["CONTRADICTED", _journey.get("contradicted_count", 0)],
		["CONCEPTS", _journey.get("concepts_discovered", 0)],
		["EVIDENCE RECORDS", _journey.get("evidence_records_reviewed", 0)],
		["RESEARCH XP", _journey.get("research_xp", 0)],
	]
	for index in metrics.size():
		var column := index % 4
		var row := index / 4
		var box := Rect2(120.0 + column * 255.0, 245.0 + row * 82.0, 230.0, 64.0)
		draw_rect(box, Color("0b1728"))
		_text(str(metrics[index][0]), box.position + Vector2(14.0, 20.0), 9, COLOR_MUTED)
		_text(str(metrics[index][1]), box.position + Vector2(14.0, 49.0), 20, COLOR_ACCENT)
	_text("HOW YOUR UNDERSTANDING EVOLVED", Vector2(120.0, 445.0), 11, COLOR_ACCENT)
	_draw_wrapped_text(str(_journey.get("evolution", "")), Vector2(120.0, 478.0), 1020.0, 15, COLOR_TEXT, 4)
	_text("Your profile records evidence, not a score to grind.", Vector2(120.0, 590.0), 11, COLOR_MUTED)


func _draw_journey_timeline() -> void:
	_text("RESEARCH TIMELINE  /  YOUR OWN INVESTIGATIONS", Vector2(120.0, 142.0), 11, COLOR_ACCENT)
	var headings := ["QUESTION", "HYPOTHESIS", "EVIDENCE", "CONCLUSION", "CONCEPT UNLOCK"]
	for column in headings.size():
		var x := 120.0 + column * 210.0
		_text(str(headings[column]), Vector2(x, 174.0), 9, COLOR_MUTED)
		if column < headings.size() - 1:
			_text(">", Vector2(x + 190.0, 174.0), 12, COLOR_ACCENT)
	var timeline: Array = _journey.get("timeline", [])
	if timeline.is_empty():
		_draw_wrapped_text("Your first investigation is still ahead. Begin with a question, state a hypothesis, then compare evidence.", Vector2(120.0, 255.0), 980.0, 18, COLOR_TEXT, 4)
	var first_index := maxi(0, timeline.size() - 3)
	for visible_index in range(first_index, timeline.size()):
		var milestone: Dictionary = timeline[visible_index]
		var row := visible_index - first_index
		var y := 205.0 + row * 132.0
		_text("#%d" % int(milestone.get("sequence", 0)), Vector2(90.0, y + 18.0), 11, Color("ffd166"))
		var unlocks: Array = milestone.get("concept_unlocks", [])
		var values := [str(milestone.get("question", "")), str(milestone.get("hypothesis", "")), str(milestone.get("evidence", "")), "%s. %s" % [milestone.get("outcome", ""), milestone.get("conclusion", "")], "No new concept" if unlocks.is_empty() else ", ".join(unlocks)]
		for column in values.size():
			var cell := Rect2(115.0 + column * 210.0, y, 195.0, 112.0)
			draw_rect(cell, Color("0b1728"))
			_draw_wrapped_text(str(values[column]), cell.position + Vector2(10.0, 20.0), 175.0, 9, COLOR_TEXT if column != 4 or not unlocks.is_empty() else COLOR_MUTED, 6)
	_text("Chronology is generated directly from the bounded Research Notebook.", Vector2(120.0, 610.0), 10, COLOR_MUTED)


func _draw_journey_final_reflection() -> void:
	_text("FINAL REFLECTION", Vector2(120.0, 150.0), 12, COLOR_ACCENT)
	_draw_wrapped_text(str(_journey.get("journey_summary", "")), Vector2(120.0, 195.0), 1020.0, 17, COLOR_TEXT, 5)
	draw_line(Vector2(120.0, 320.0), Vector2(1160.0, 320.0), COLOR_WALL, 2.0)
	_draw_wrapped_text(str(_journey.get("final_reflection", "")), Vector2(145.0, 375.0), 970.0, 20, Color("ffd166"), 7)
	_text("CURIOSITY  /  EXPERIMENTATION  /  EVIDENCE  /  IMPROVED UNDERSTANDING", Vector2(250.0, 570.0), 12, COLOR_ACCENT)


func _refresh_journey() -> void:
	var notebook = _research_engine.notebook
	_journey = ScientistJourney.create(notebook.entries, notebook.unlocked_concept_ids, notebook.research_xp)


func _export_research_report() -> void:
	_last_report_export = ResearchReport.export_to_path(_journey, research_report_path)
	if bool(_last_report_export.get("ok", false)):
		_set_feedback("Local Research Report exported: %s" % ProjectSettings.globalize_path(research_report_path))
	else:
		_set_feedback("Research Report could not be exported: %s" % _last_report_export.get("error", "unknown error"))


func _state_color() -> Color:
	match _simulation.guardian_state:
		"block":
			return COLOR_PROTECTED
		"warn":
			return Color("ffd166")
		"observe":
			return COLOR_ACCENT
		"return":
			return Color("a78bfa")
		_:
			return COLOR_MUTED


func _read_player_input() -> Vector2:
	var direction := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction.y += 1.0
	return direction.normalized() if direction.length_squared() > 1.0 else direction
