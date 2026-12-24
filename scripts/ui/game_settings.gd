class_name GameSettings
extends RefCounted
## The player's own settings (backlog "Settings", slices 1 and 2): sound off, reduced motion, large text, and how long
## a file waits (Direction B1.3c). Static, so every
## drawing class can ask. Kept in user://settings.cfg; a missing or damaged file means the defaults, and a failed
## save only means the choice lasts for this session. The desk toggles and applies them, and hands timer_mode
## to the sim (desk._apply_settings). Tests point `path` at their own file, so a player's real settings never reach the suite.

const SECTION := "settings"
const TIMER_MODES: Array[String] = ["normal", "x2", "off"]  ## the keys of data/shifts.json conveyor.modes, in the switch's order

static var path := "user://settings.cfg"
static var muted := false
static var reduced_motion := false
static var large_text := false  ## TextFit does the sizing
static var timer_mode := "normal"  ## ShiftSim.timer_mode; the desk hands it to every sim


static func load_saved() -> void:
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(path) and cfg.load(path) != OK:
		cfg = ConfigFile.new()  # damaged: drop what was read before the error too
	muted = _flag(cfg, "muted")
	reduced_motion = _flag(cfg, "reduced_motion")
	large_text = _flag(cfg, "large_text")
	var mode: Variant = cfg.get_value(SECTION, "timer_mode", "")
	timer_mode = mode if mode is String and mode in TIMER_MODES else TIMER_MODES[0]


static func save() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION, "muted", muted)
	cfg.set_value(SECTION, "reduced_motion", reduced_motion)
	cfg.set_value(SECTION, "large_text", large_text)
	cfg.set_value(SECTION, "timer_mode", timer_mode)
	return cfg.save(path)


## The switch goes round: normal, x2, off, normal.
static func next_timer_mode() -> void:
	timer_mode = TIMER_MODES[(TIMER_MODES.find(timer_mode) + 1) % TIMER_MODES.size()]


## Mutes the master bus: voices keep playing unheard, so unmuting mid-shift picks the music straight up.
static func apply_audio() -> void:
	AudioServer.set_bus_mute(0, muted)


## Only a real true counts (a hand-edited file may hold anything).
static func _flag(cfg: ConfigFile, key: String) -> bool:
	var v: Variant = cfg.get_value(SECTION, key, false)
	return v is bool and v
