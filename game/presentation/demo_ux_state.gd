extends RefCounted

## Session-local G-003A onboarding and canonical-demo progress. This observes
## presentation/domain state supplied by the controller; it never mutates the
## simulation or treats a button press as evidence of completion.

const ONBOARDING_STEPS: Array[Dictionary] = [
	{
		"title": "Enter the research lab",
		"body": "Start with a research question and commit to a hypothesis before the Door Keeper reveals any experimental evidence.",
		"hint": "Being contradicted is not failure. brAIn rewards learning why the evidence differed from your prediction.",
	},
	{
		"title": "Investigate through the five-stage loop",
		"body": "BUILD a brain, SIMULATE it, EXPERIENCE its behavior, INSPECT evidence first, then IMPROVE your explanation.",
		"hint": "Press 1–5 for stages. The Research Lab records questions, hypotheses, evidence, conclusions, concepts, and XP.",
	},
	{
		"title": "Challenge the policy",
		"body": "Move with WASD or arrows. Approach the door to cross observation, warning, and blocking thresholds. Press R to reset.",
		"hint": "In Inspect, Q changes Student, Teacher, and Professional explanations.",
	},
	{
		"title": "Turn evidence into new questions",
		"body": "In Improve, E records evidence, B pins a baseline, and C compares a replay. N opens the Notebook; K opens the Knowledge Graph. Local explanations work offline.",
		"hint": "Each investigation unlocks concepts, earns learning-only Research XP, and recommends one controlled next experiment.",
	},
]

const GUIDE_STEPS: Array[Dictionary] = [
	{"id": "balanced_ready", "title": "Confirm Balanced", "instruction": "Apply the Balanced Guardian in Build."},
	{"id": "balanced_decision", "title": "Test Balanced", "instruction": "Open Simulate and approach until the policy warns or blocks."},
	{"id": "inspect_balanced", "title": "Inspect evidence", "instruction": "Open Inspect and review the recorded observation, score, action, and explanation."},
	{"id": "pin_baseline", "title": "Pin the baseline", "instruction": "Open Improve, press E to record the Balanced run, then B to pin it."},
	{"id": "overprotective_ready", "title": "Apply Overprotective", "instruction": "Open Build, load the Overprotective preset, and press ENTER to apply + reset."},
	{"id": "overprotective_decision", "title": "Replay the route", "instruction": "Approach the door again until the Overprotective policy warns or blocks."},
	{"id": "comparison_ready", "title": "Compare outcomes", "instruction": "Open Improve, press E to record the replay, then C to compare with the pinned baseline."},
]

var onboarding_visible: bool = true
var onboarding_step: int = 0
var onboarding_completed: bool = false

var guide_active: bool = false
var guide_step: int = 0
var guide_complete: bool = false
var guide_feedback: String = "Press G to start the guided experiment."


func onboarding_next() -> void:
	if not onboarding_visible:
		return
	if onboarding_step >= ONBOARDING_STEPS.size() - 1:
		onboarding_visible = false
		onboarding_completed = true
		return
	onboarding_step += 1


func onboarding_skip() -> void:
	onboarding_visible = false
	onboarding_completed = true


func onboarding_reopen() -> void:
	onboarding_step = 0
	onboarding_visible = true


func onboarding_content() -> Dictionary:
	return ONBOARDING_STEPS[onboarding_step].duplicate(true)


func start_guide() -> void:
	guide_active = true
	guide_complete = false
	guide_step = 0
	guide_feedback = "Guide started. Progress requires recorded application state."


func dismiss_guide() -> void:
	guide_active = false
	guide_feedback = "Guide dismissed. Press G to restart it."


func observe_guide(context: Dictionary) -> bool:
	if not guide_active or guide_complete:
		return false
	if not _requirement_met(GUIDE_STEPS[guide_step]["id"], context):
		return false
	var completed_title := str(GUIDE_STEPS[guide_step]["title"])
	if guide_step >= GUIDE_STEPS.size() - 1:
		guide_complete = true
		guide_feedback = "Evidence logged. Review the threshold effects."
		return true
	guide_step += 1
	guide_feedback = "%s logged. Next: %s." % [completed_title, GUIDE_STEPS[guide_step]["title"]]
	return true


func guide_content() -> Dictionary:
	if guide_complete:
		return {
			"title": "Investigation recorded",
			"instruction": "Read evidence before the outcome label, then open Notebook or Knowledge and choose the next experiment.",
		}
	return GUIDE_STEPS[guide_step].duplicate(true)


func guide_progress_text() -> String:
	if guide_complete:
		return "7/7 RECORDED"
	return "%d/7" % (guide_step + 1)


func _requirement_met(requirement_id: String, context: Dictionary) -> bool:
	var active_profile := str(context.get("active_profile", ""))
	var meaningful_decision := bool(context.get("meaningful_decision", false))
	match requirement_id:
		"balanced_ready":
			return active_profile == "Balanced Guardian"
		"balanced_decision":
			return active_profile == "Balanced Guardian" and meaningful_decision
		"inspect_balanced":
			return active_profile == "Balanced Guardian" and meaningful_decision and context.get("mode", "") == "INSPECT"
		"pin_baseline":
			return str(context.get("baseline_profile", "")) == "Balanced Guardian"
		"overprotective_ready":
			return active_profile == "Overprotective Guardian" and int(context.get("simulation_tick", -1)) == 0
		"overprotective_decision":
			return active_profile == "Overprotective Guardian" and meaningful_decision
		"comparison_ready":
			return (
				context.get("mode", "") == "IMPROVE"
				and bool(context.get("comparison_ok", false))
				and str(context.get("comparison_profile", "")) == "Overprotective Guardian"
			)
	return false
