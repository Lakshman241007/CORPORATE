class_name SettingsManager
extends Node
## Persists and broadcasts menu settings using Godot ConfigFile (user://settings.cfg).

signal settings_changed(settings: Dictionary)

const SETTINGS_PATH := "user://settings.cfg"
const SECTION := "corporate_menu"

var sfx_enabled: bool = true
var parallax_enabled: bool = true
var reduced_motion: bool = false


func _ready() -> void:
	load_settings()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	if err == OK:
		sfx_enabled = bool(cfg.get_value(SECTION, "sfx_enabled", true))
		parallax_enabled = bool(cfg.get_value(SECTION, "parallax_enabled", true))
		reduced_motion = bool(cfg.get_value(SECTION, "reduced_motion", false))
	else:
		sfx_enabled = true
		parallax_enabled = true
		reduced_motion = false


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION, "sfx_enabled", sfx_enabled)
	cfg.set_value(SECTION, "parallax_enabled", parallax_enabled)
	cfg.set_value(SECTION, "reduced_motion", reduced_motion)
	cfg.save(SETTINGS_PATH)


func update_setting(key: String, value: bool) -> void:
	match key:
		"sfx_enabled":
			sfx_enabled = value
		"parallax_enabled":
			parallax_enabled = value
		"reduced_motion":
			reduced_motion = value
		_:
			return
	save_settings()
	settings_changed.emit(get_dict())


func get_dict() -> Dictionary:
	return {
		"sfx_enabled": sfx_enabled,
		"parallax_enabled": parallax_enabled,
		"reduced_motion": reduced_motion,
	}
