extends SceneTree
## Child process for run_tests.gd (_test_suite_watchdog): starts a 1 s watchdog, then blocks the main
## thread for 15 s. The watchdog must kill it first with "SUITE HANG ... last check: watchdog child check".
## If the watchdog is broken, it prints WATCHDOG_CHILD_NOT_KILLED and exits 0 after 15 s (parent fails).

const SuiteWatchdog := preload("res://tests/suite_watchdog.gd")


func _initialize() -> void:
	var w := SuiteWatchdog.new()
	w.note("watchdog child check")
	w.start(1.0)
	OS.delay_msec(15000)
	print("WATCHDOG_CHILD_NOT_KILLED")
	w.stop()
	quit(0)
