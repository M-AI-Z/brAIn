extends RefCounted

const LocalProvider := preload("res://game/learning/local_deterministic_explanation_provider.gd")

var _local_provider = LocalProvider.new()
var _optional_provider = null


func _init(optional_provider = null) -> void:
	_optional_provider = optional_provider


func explain(record: Dictionary, audience: String, concepts: Array[Dictionary], use_optional: bool = false) -> Dictionary:
	if use_optional and _optional_provider != null and _optional_provider.is_available():
		var optional_result: Dictionary = _optional_provider.explain(record, audience, concepts)
		if _valid_result(optional_result):
			optional_result["fallback_used"] = false
			return optional_result
	var local_result: Dictionary = _local_provider.explain(record, audience, concepts)
	local_result["fallback_used"] = use_optional
	return local_result


func suggest_experiment(concepts: Array[Dictionary], audience: String) -> Dictionary:
	return _local_provider.suggest_experiment(concepts, audience)


func explain_concept(concept: Dictionary, audience: String) -> Dictionary:
	return _local_provider.explain_concept(concept, audience)


func compare_experiments(comparison: Dictionary, audience: String) -> Dictionary:
	return _local_provider.compare_experiments(comparison, audience)


func _valid_result(result: Dictionary) -> bool:
	if not bool(result.get("ok", false)) or not result.get("text") is String:
		return false
	var output_text: String = result["text"]
	return not output_text.strip_edges().is_empty() and output_text.length() <= 2000
