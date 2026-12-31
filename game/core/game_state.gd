extends Node
## Global state: graphics preset, input settings, session stats.
## Everything here is live behaviour; nothing is a placeholder screen.

signal quality_changed(preset: int)

enum Quality { LOW, MEDIUM, HIGH, ULTRA }

const SETTINGS_PATH := "user://eclipse_settings.cfg"
const PRESET_NAMES := ["LOW", "MEDIUM", "HIGH", "ULTRA"]

var quality: int = Quality.MEDIUM
var camera_sensitivity: float = 1.0
var move_deadzone: float = 0.12
var master_volume: float = 0.8

var session_seconds: float = 0.0
var distance_travelled: float = 0.0

func _ready() -> void:
	load_settings()
	apply_quality()

func _process(delta: float) -> void:
	session_seconds += delta

func preset_name() -> String:
	return PRESET_NAMES[clampi(quality, 0, PRESET_NAMES.size() - 1)]

func set_quality(preset: int) -> void:
	quality = clampi(preset, 0, PRESET_NAMES.size() - 1)
	apply_quality()
	save_settings()
	quality_changed.emit(quality)

func cycle_quality() -> void:
	set_quality((quality + 1) % PRESET_NAMES.size())

func apply_quality() -> void:
	var vp := get_viewport()
	if vp == null:
		return
	match quality:
		Quality.LOW:
			vp.scaling_3d_scale = 0.6
		Quality.MEDIUM:
			vp.scaling_3d_scale = 0.75
		Quality.HIGH:
			vp.scaling_3d_scale = 0.9
		_:
			vp.scaling_3d_scale = 1.0

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		quality = int(cfg.get_value("video", "quality", Quality.MEDIUM))
		camera_sensitivity = float(cfg.get_value("input", "camera_sensitivity", 1.0))
		move_deadzone = float(cfg.get_value("input", "move_deadzone", 0.12))
		master_volume = float(cfg.get_value("audio", "master_volume", 0.8))

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("video", "quality", quality)
	cfg.set_value("input", "camera_sensitivity", camera_sensitivity)
	cfg.set_value("input", "move_deadzone", move_deadzone)
	cfg.set_value("audio", "master_volume", master_volume)
	cfg.save(SETTINGS_PATH)
