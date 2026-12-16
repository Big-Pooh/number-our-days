class_name DemoMode
extends RefCounted
## The demo flag (backlog "3-shift demo mode"). Off in every normal build. On only when an export preset lists
## "demo" under its custom features (OS.has_feature), or when a test sets `forced`. All it changes: the summary of
## data/shifts.json demo.last_shift opens the demo card (desk._show_demo_end) instead of leading to the next shift.
## The sim does not know about it, so the shifts played are exactly the full game's.

static var forced := false  ## test hook


static func enabled() -> bool:
	return forced or OS.has_feature("demo")


## True when the demo is on and stops after this shift. No data entry, or one without its words = never: the full
## game plays on.
static func ends_after(shifts_data: Dictionary, day: int) -> bool:
	var demo: Dictionary = shifts_data.get("demo", {})
	var last := int(demo.get("last_shift", 0)) if demo.has_all(["title", "lines"]) else 0
	return enabled() and last > 0 and day >= last
