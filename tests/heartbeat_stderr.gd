extends SceneTree
## Child process for run_tests.gd (_test_friction_slice2): plays a heartbeat, cuts it short
## mid-beat a few times, restarts it, plays fast stamp sounds that cut each other,
## then quits. The parent asserts this prints no engine ERROR
## (stop() used to call clear_buffer() on an active playback). Prints "HEARTBEAT_STDERR_DONE".


func _initialize() -> void:
	create_timer(10.0).timeout.connect(quit.bind(2))  # never hang the parent's OS.execute
	_run()


func _run() -> void:
	var hb := Heartbeat.new()
	root.add_child(hb)
	await process_frame
	for i in 4:
		hb.play(90.0, 3)
		await process_frame
		hb._process(0.05)
		hb.stop()  # mid-beat, player active
		await process_frame
	hb.play(70.0, 1)
	hb.stop()
	hb.queue_free()
	# The stamp sound shares the same voice code: fast stamps cut each other mid-sound.
	var ss := StampSound.new()
	root.add_child(ss)
	await process_frame
	for v in ["approve", "deny", "approve", "approve"]:
		ss.play_stamp(v, 784.0)
		await process_frame
		ss._process(0.02)
	ss.queue_free()
	await process_frame
	await process_frame
	await process_frame
	# The mixer frees stopped playbacks on its own thread; quitting sooner reports them as leaked.
	await create_timer(ToneVoice.EXIT_SETTLE_S).timeout
	await ToneVoice.drain(self)  # release retired generators before teardown (shutdown hang, part 6)
	print("HEARTBEAT_STDERR_DONE")
	quit(0)
