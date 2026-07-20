extends Node2D

## Thin scene/controller integration for G-002. Keyboard state is translated
## into one domain command per fixed physics tick; simulation truth and evidence
## stay in DoorKeeperSimulation.

const Simulation := preload("res://game/simulation/door_keeper_simulation.gd")
const BrainConfiguration := preload("res://game/simulation/brain_configuration.gd")
const ConceptDetector := preload("res://game/learning/learning_concept_detector.gd")
const ExplanationService := preload("res://game/learning/explanation_service.gd")
const ExperimentManager := preload("res://game/learning/experiment_manager.gd")
const DemoUXState := preload("res://game/presentation/demo_ux_state.gd")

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
var _improve_notice := "Save a run, then pin it as the baseline."
var _ux := DemoUXState.new()
var _feedback_message := "LOCAL OFFLINE [ACTIVE] • GPT-5.6 [UNAVAILABLE]"
var _feedback_ticks := 240

const MODES: Array[String] = ["BUILD", "SIMULATE", "EXPERIENCE", "INSPECT", "IMPROVE"]
const AUDIENCES: Array[String] = ["Student", "Teacher", "Professional"]
const AUDIENCE_KEY := KEY_Q


func _ready() -> void:
	print("brAIn G-003A demo UX launched")
	_observe_guide()
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if not _ux.onboarding_visible and (_mode_index == 1 or _mode_index == 2):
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
			_set_feedback("Onboarding complete." if not _ux.onboarding_visible else "Onboarding step %d of 4." % (_ux.onboarding_step + 1))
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
	if event.keycode == KEY_G:
		_ux.start_guide()
		_set_feedback("Guided experiment started.")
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
		_handle_improve_key(event)
		var improve_feedback := _feedback_message
		_observe_guide()
		_set_feedback(improve_feedback)
		return true
	return false


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEWPORT_SIZE), COLOR_BACKGROUND)
	_draw_header()
	_draw_room()
	_draw_entities()
	_draw_mode_panel()
	_draw_controls()
	_draw_guide_panel()
	_draw_feedback()
	if _ux.onboarding_visible:
		_draw_onboarding()


func _draw_header() -> void:
	_text("brAIn", Vector2(80.0, 58.0), 34, COLOR_TEXT)
	_text("THE DOOR KEEPER  /  BRAIN BUILDER + LEARNING INSPECTOR", Vector2(80.0, 88.0), 16, COLOR_ACCENT)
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
	_panel_background("IMPROVE / COMPARE", "concepts + saved experiments")
	var concepts := ConceptDetector.detect(_simulation.active_configuration, _simulation.get_experiment_snapshot())
	var y := 183.0
	for concept in concepts:
		_text("• %s" % concept["title"], Vector2(956.0, y), 13, COLOR_ACCENT)
		y += 25.0
		_draw_wrapped_text(str(concept["student_explanation"]), Vector2(966.0, y), 266.0, 10, COLOR_MUTED, 2)
		y += 38.0
		if y > 390.0:
			break
	_text(_improve_notice, Vector2(956.0, 412.0), 10, COLOR_ACCENT)
	_text("E save run   B pin latest", Vector2(956.0, 434.0), 12, COLOR_TEXT)
	_text("C compare latest to baseline", Vector2(956.0, 456.0), 12, COLOR_TEXT)
	var baseline_text := "none" if _experiment_manager.baseline_experiment_id < 0 else "#%d PINNED" % _experiment_manager.baseline_experiment_id
	_text("Saved: %d/20   Baseline: %s" % [_experiment_manager.experiments.size(), baseline_text], Vector2(956.0, 483.0), 12, COLOR_ACCENT if _experiment_manager.baseline_experiment_id >= 0 else COLOR_MUTED)
	_text("Comparison: %s" % ("[AVAILABLE]" if _latest_comparison.get("ok", false) else "[UNAVAILABLE]"), Vector2(956.0, 501.0), 10, COLOR_TEXT)
	if bool(_latest_comparison.get("ok", false)):
		_text("Δ warnings %d  blocks %d  transitions %d" % [_latest_comparison["warning_count_delta"], _latest_comparison["block_count_delta"], _latest_comparison["transition_count_delta"]], Vector2(956.0, 519.0), 11, COLOR_ACCENT)
		_text("Changed settings: %d  outcome: %s" % [_latest_comparison["configuration_changes"].size(), "changed" if _latest_comparison["protected_area_outcome_changed"] else "same"], Vector2(956.0, 537.0), 10, COLOR_TEXT)
		var transitions: Dictionary = _latest_comparison["changed_state_transitions"]
		_text("BASE  %s" % _transition_summary(transitions["baseline"]), Vector2(956.0, 555.0), 10, COLOR_MUTED)
		_text("TEST  %s" % _transition_summary(transitions["experiment"]), Vector2(956.0, 572.0), 10, COLOR_MUTED)
		_draw_wrapped_text(str(_latest_comparison["educational_conclusion"]), Vector2(956.0, 590.0), 280.0, 10, COLOR_TEXT, 2)
	_text(_provider_status_text(), Vector2(956.0, 628.0), 9, COLOR_MUTED)


func _draw_controls() -> void:
	_text("MOVE  WASD / ARROWS", Vector2(80.0, 683.0), 15, COLOR_TEXT)
	_text("RESET  R", Vector2(310.0, 683.0), 15, COLOR_TEXT)
	_text("MODES  1–5", Vector2(440.0, 683.0), 13, COLOR_TEXT)
	_text("HELP  H", Vector2(565.0, 683.0), 13, COLOR_TEXT)
	_text("GUIDE  G", Vector2(660.0, 683.0), 13, COLOR_TEXT)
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
	if event.keycode == KEY_E:
		var experiment := _experiment_manager.save("Run %d" % (_experiment_manager.experiments.size() + 1), _simulation.get_experiment_snapshot())
		_improve_notice = "Saved run #%d. Press B to pin it." % experiment["experiment_id"]
		_set_feedback("Experiment #%d recorded." % experiment["experiment_id"])
	elif event.keycode == KEY_B and not _experiment_manager.experiments.is_empty():
		var baseline_id: int = _experiment_manager.experiments[-1]["experiment_id"]
		_experiment_manager.pin_baseline(baseline_id)
		_improve_notice = "Pinned baseline #%d." % baseline_id
		_set_feedback("Baseline #%d pinned." % baseline_id)
	elif event.keycode == KEY_B:
		_improve_notice = "Record a run with E before pinning."
		_set_feedback("Baseline unavailable • record a run first.")
	elif event.keycode == KEY_C and not _experiment_manager.experiments.is_empty():
		_latest_comparison = _experiment_manager.compare(_experiment_manager.experiments[-1]["experiment_id"])
		_improve_notice = "Comparison ready." if _latest_comparison.get("ok", false) else "Pin a baseline before comparing."
		_set_feedback("Comparison ready from recorded evidence." if _latest_comparison.get("ok", false) else "Comparison unavailable • pin a baseline first.")
	elif event.keycode == KEY_C:
		_improve_notice = "Record and pin a baseline before comparing."
		_set_feedback("Comparison unavailable • no recorded experiment.")
	queue_redraw()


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
