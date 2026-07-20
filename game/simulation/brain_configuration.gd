extends RefCounted

## Bounded, serializable configuration for the one Door Keeper guardian.

const PARAMETER_ORDER: Array[String] = [
	"observation_range",
	"warning_range",
	"blocking_range",
	"warning_priority",
	"blocking_priority",
	"confidence_threshold",
	"remember_intrusion",
]

const PARAMETER_SCHEMA := {
	"observation_range": {"label": "Observation range", "minimum": 220.0, "maximum": 650.0, "step": 10.0, "description": "How early the guardian starts tracking the player."},
	"warning_range": {"label": "Warning range", "minimum": 120.0, "maximum": 500.0, "step": 10.0, "description": "How close the player gets before a warning can apply."},
	"blocking_range": {"label": "Blocking range", "minimum": 50.0, "maximum": 300.0, "step": 10.0, "description": "How close the player gets before blocking can apply."},
	"warning_priority": {"label": "Warning priority", "minimum": 0.1, "maximum": 1.5, "step": 0.05, "description": "The warning action score when its range is active."},
	"blocking_priority": {"label": "Blocking priority", "minimum": 0.1, "maximum": 1.5, "step": 0.05, "description": "The blocking action score when its range is active."},
	"confidence_threshold": {"label": "Confidence threshold", "minimum": 0.1, "maximum": 1.2, "step": 0.05, "description": "Minimum score required before the guardian acts."},
	"remember_intrusion": {"label": "Remember intrusion", "description": "Keep watch after reaching blocking range during this run."},
}

const PRESET_NAMES: Array[String] = [
	"Balanced Guardian",
	"Overprotective Guardian",
	"Easily Distracted Guardian",
]


static func defaults() -> Dictionary:
	return {
		"profile_name": "Balanced Guardian",
		"observation_range": 480.0,
		"warning_range": 300.0,
		"blocking_range": 150.0,
		"warning_priority": 0.75,
		"blocking_priority": 1.0,
		"confidence_threshold": 0.35,
		"remember_intrusion": false,
	}


static func preset(preset_name: String) -> Dictionary:
	match preset_name:
		"Overprotective Guardian":
			return {
				"profile_name": preset_name,
				"observation_range": 580.0,
				"warning_range": 420.0,
				"blocking_range": 240.0,
				"warning_priority": 1.1,
				"blocking_priority": 1.3,
				"confidence_threshold": 0.2,
				"remember_intrusion": true,
			}
		"Easily Distracted Guardian":
			return {
				"profile_name": preset_name,
				"observation_range": 360.0,
				"warning_range": 190.0,
				"blocking_range": 80.0,
				"warning_priority": 0.45,
				"blocking_priority": 0.75,
				"confidence_threshold": 0.65,
				"remember_intrusion": false,
			}
		_:
			return defaults()


static func validate(configuration: Dictionary) -> Dictionary:
	var source := defaults()
	for key in configuration:
		source[key] = configuration[key]
	var corrected := source.duplicate(true)
	var corrections: Array[String] = []

	for key in PARAMETER_ORDER:
		if key == "remember_intrusion":
			corrected[key] = bool(source.get(key, false))
			continue
		var schema: Dictionary = PARAMETER_SCHEMA[key]
		var original := float(source.get(key, defaults()[key]))
		var safe_value := clampf(original, float(schema["minimum"]), float(schema["maximum"]))
		if not is_finite(original):
			safe_value = float(defaults()[key])
		if not is_equal_approx(original, safe_value):
			corrections.append("%s was clamped to its safe range." % schema["label"])
		corrected[key] = safe_value

	var required_warning := float(corrected["blocking_range"]) + 20.0
	if float(corrected["warning_range"]) < required_warning:
		corrected["warning_range"] = required_warning
		corrections.append("Warning range was raised above blocking range.")
	var required_observation := float(corrected["warning_range"]) + 20.0
	if float(corrected["observation_range"]) < required_observation:
		corrected["observation_range"] = required_observation
		corrections.append("Observation range was raised above warning range.")

	corrected["profile_name"] = str(source.get("profile_name", "Custom Guardian"))
	return {
		"configuration": corrected,
		"was_corrected": not corrections.is_empty(),
		"corrections": corrections,
	}


static func is_valid(configuration: Dictionary) -> bool:
	var result := validate(configuration)
	return not result["was_corrected"] and _has_all_parameters(configuration)


static func schema_for(parameter_name: String) -> Dictionary:
	return Dictionary(PARAMETER_SCHEMA.get(parameter_name, {})).duplicate(true)


static func _has_all_parameters(configuration: Dictionary) -> bool:
	for key in PARAMETER_ORDER:
		if not configuration.has(key):
			return false
	return true
