extends RefCounted
## Watchdog for the headless suite (backlog "Suite hang", 2026-12-07).
## A thread that, if the suite still runs after limit_s, prints "SUITE HANG after N s; last check: <name>"
## to stderr and kills its own process. A hang then fails tools/test.sh loudly (non-zero exit, test.sh prints
## the captured output) with a clue, instead of running silently until an outer timeout kills it.
## A thread, not a SceneTree timer: it still fires when the main thread is blocked (OS.execute, a deadlock).

var _mutex := Mutex.new()
var _thread := Thread.new()
var _last_check := ""
var _done := false
var _limit_ms := 0


func start(limit_s: float) -> void:
	_limit_ms = int(limit_s * 1000.0)
	_thread.start(_loop.bind(Time.get_ticks_msec()))


## Records the most recent check name (called from run_tests.gd check()).
func note(check_name: String) -> void:
	_mutex.lock()
	_last_check = check_name
	_mutex.unlock()


## Ends the watch and joins the thread; call before quit().
func stop() -> void:
	_mutex.lock()
	_done = true
	_mutex.unlock()
	if _thread.is_started():
		_thread.wait_to_finish()


func _loop(start_ms: int) -> void:
	while true:
		_mutex.lock()
		var done := _done
		var last := _last_check
		_mutex.unlock()
		if done:
			return
		var elapsed := Time.get_ticks_msec() - start_ms
		if elapsed > _limit_ms:
			printerr("SUITE HANG after %d s; last check: %s" % [elapsed / 1000, last])
			OS.delay_msec(200)  # let stderr reach the pipe
			OS.kill(OS.get_process_id())
			return
		OS.delay_msec(100)
