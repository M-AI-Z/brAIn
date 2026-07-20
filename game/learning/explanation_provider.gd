extends RefCounted

## Provider contract. Implementations receive evidence; they never drive policy.


func provider_name() -> String:
	return "provider"


func is_available() -> bool:
	return false


func supported_tasks() -> Array[String]:
	return ["rewrite_explanation", "suggest_experiment", "explain_concept", "compare_experiments"]


func explain(_record: Dictionary, _audience: String, _concepts: Array[Dictionary]) -> Dictionary:
	return {"ok": false, "text": "", "provider": provider_name(), "error": "provider_unavailable"}
