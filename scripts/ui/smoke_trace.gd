class_name SmokeTrace
extends RefCounted
## Console breadcrumbs for tools/web_smoke.py. A web build draws everything on one canvas, so the
## smoke check cannot query the page; instead debug WEB builds print one "[smoke] ..." line per
## event (shift start, file shown, price inspected, heartbeat finished). Release builds and the
## headless tests print nothing. Keep the event words in sync with tools/web_smoke.py (tested).

const PREFIX := "[smoke] "


static func enabled() -> bool:
	return OS.has_feature("web") and OS.is_debug_build()


## Prints PREFIX + msg when enabled. Returns the line it printed, or "" when it stayed quiet.
static func say(msg: String) -> String:
	if not enabled():
		return ""
	var line := PREFIX + msg
	print(line)
	return line
