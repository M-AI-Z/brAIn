extends "res://game/learning/explanation_provider.gd"

## Disabled integration boundary for a future externally reviewed transport.
## It builds a bounded request schema but deliberately performs no network I/O.

const MODEL_ALIAS := "gpt-5.6"
const CREDENTIAL_ENVIRONMENT_VARIABLE := "OPENAI_API_KEY"
const REQUEST_TIMEOUT_SECONDS := 15
const MAX_OUTPUT_CHARACTERS := 2000
const INTEGRATION_STATUS := "schema_and_mock_only"

var enabled: bool = false
var network_request_count: int = 0
var _credential_present_override: int = -1


func _init(provider_enabled: bool = false, credential_present_override: int = -1) -> void:
	enabled = provider_enabled
	_credential_present_override = credential_present_override


func provider_name() -> String:
	return "optional_gpt_5_6"


func is_available() -> bool:
	return false


func credential_configured() -> bool:
	if _credential_present_override >= 0:
		return _credential_present_override == 1
	return not OS.get_environment(CREDENTIAL_ENVIRONMENT_VARIABLE).is_empty()


func activation_status() -> String:
	if not enabled:
		return "disabled"
	if not credential_configured():
		return "missing_credentials"
	return "transport_not_configured"


func build_request(
		record: Dictionary,
		audience: String,
		concepts: Array[Dictionary],
		task_type: String = "rewrite_explanation",
		extra_evidence: Dictionary = {},
) -> Dictionary:
	var safe_task := task_type if task_type in supported_tasks() else "rewrite_explanation"
	return {
		"model": MODEL_ALIAS,
		"task": safe_task,
		"audience": audience,
		"evidence": record.duplicate(true),
		"concepts": concepts.duplicate(true),
		"extra_evidence": extra_evidence.duplicate(true),
		"max_output_characters": MAX_OUTPUT_CHARACTERS,
		"timeout_seconds": REQUEST_TIMEOUT_SECONDS,
		"constraints": ["Explain only supplied evidence", "Do not select or alter guardian actions"],
	}


func explain(_record: Dictionary, _audience: String, _concepts: Array[Dictionary]) -> Dictionary:
	var error := activation_status()
	return {"ok": false, "text": "", "provider": provider_name(), "error": error}
