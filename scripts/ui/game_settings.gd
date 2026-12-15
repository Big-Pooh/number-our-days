class_name GameSettings
extends RefCounted
## The player's own settings (backlog "Settings", slice 1): sound off, and reduced motion. Static, so every
## drawing class can ask. Kept in user://settings.cfg; a missing or damaged file means the defaults, and a failed
## save only means the choice lasts for this session. Never touches the sim. The desk toggles and applies them
## (desk._apply_settings). Tests point `path` at their own file, so a player's real settings never reach the suite.

const SECTION := "settings"

static var path := "user://settings.cfg"
static var muted := false
static var reduced_motion := false


static func load_saved() -> void:
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(path) and cfg.load(path) != OK:
		cfg = ConfigFile.new()  # damaged: drop what was read before the error too
	muted = _flag(cfg, "muted")
	reduced_motion = _flag(cfg, "reduced_motion")


static func save() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION, "muted", muted)
	cfg.set_value(SECTION, "reduced_motion", reduced_motion)
	return cfg.save(path)


## Mutes the master bus: voices keep playing unheard, so unmuting mid-shift picks the music straight up.
static func apply_audio() -> void:
	AudioServer.set_bus_mute(0, muted)


## Only a real true counts (a hand-edited file may hold anything).
static func _flag(cfg: ConfigFile, key: String) -> bool:
	var v: Variant = cfg.get_value(SECTION, key, false)
	return v is bool and v
