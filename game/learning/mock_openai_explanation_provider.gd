extends "res://game/learning/explanation_provider.gd"

var should_succeed: bool = true
var return_invalid_output: bool = false


func _init(succeeds: bool = true) -> void:
	should_succeed = succeeds


func provider_name() -> String:
	return "mock_gpt_5_6"


func is_available() -> bool:
	return true


func explain(record: Dictionary, audience: String, _concepts: Array[Dictionary]) -> Dictionary:
	if not should_succeed:
		return {"ok": false, "text": "", "provider": provider_name(), "error": "mock_failure"}
	if return_invalid_output:
		return {"ok": true, "text": 42, "provider": provider_name(), "error": ""}
	return {"ok": true, "text": "Mock %s explanation for %s." % [audience, record.get("selected_action", "none")], "provider": provider_name(), "error": ""}
