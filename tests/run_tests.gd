extends SceneTree
## Headless test runner. Usage:
##   godot --headless --path . -s tests/run_tests.gd
## Prints "N passed, M failed" and exits non-zero on any failure.
## PROTECTED FILE: agents may add tests but must not weaken or delete existing checks
## unless a backlog item explicitly says so (see docs/AUTOMATION.md).

const GOLDEN_PATH := "res://tests/golden/replay.json"
const SLICE_DAYS := 7
## Drawn-width budget (px, the file card's bold font) for a request label. _test_label_budget proves an
## unbreakable label this wide still fits every file at 1280x720 (incl. the long day-1 tip), and that every
## real label stays inside it. Raise only with that test green.
const REQUEST_LABEL_BUDGET_PX := 340.0
## Suite watchdog (backlog "Suite hang", 2026-12-07): a normal run, alone, takes about 130 s
## on 2 CPUs (B2.6a, 2026-12-28); web builds or browsers beside it can double that. Past this, the suite prints
## "SUITE HANG ... last check: <name>" and kills itself.
## Run tools/test.sh with an outer timeout above this (e.g. 600 s) so the watchdog can speak first.
const SUITE_WATCHDOG_S := 300.0
const SuiteWatchdog := preload("res://tests/suite_watchdog.gd")
const PlausiblePlayer := preload("res://tests/plausible_player.gd")

var passed := 0
var failed := 0
var content: Dictionary
var _watchdog := SuiteWatchdog.new()
var _suite_start_ms := 0
var settings_test_path := "user://test_settings_%d.cfg" % OS.get_process_id()  # per process: suites may overlap


func _initialize() -> void:
	_suite_start_ms = Time.get_ticks_msec()
	_watchdog.start(SUITE_WATCHDOG_S)
	_run()


# The watchdog stays on through the audio settle and quit(); joined here at shutdown.
func _finalize() -> void:
	_watchdog.stop()


func _run() -> void:
	GameSettings.path = settings_test_path  # never the real player's settings (a muted or reduced-motion dev machine)
	DirAccess.remove_absolute(settings_test_path)
	content = Content.load_all(true)
	_test_content()
	_test_rules()
	_test_sim()
	_test_citations()
	_test_endings_reachable()
	_test_endings_known_pure()
	_test_golden_replay()
	_test_balance_pass()
	_test_endings_honesty()
	_test_reachability_sweep()
	_test_plausible_players()
	_test_late_change()
	_test_honest_fallbacks()
	await _test_boot()
	await _test_desk_citation()
	_test_tutorial_data()
	await _test_desk_tutorial()
	await _test_desk_keys()
	await _test_desk_polish()
	_test_title_shapes()
	await _test_title_screen()
	_test_mira_sim()
	_test_portrait_shapes()
	await _test_desk_mira()
	_test_calibration_sim()
	await _test_desk_recalibration()
	_test_heartbeat_sim()
	await _test_desk_heartbeat()
	_test_reveal_swap()
	await _test_desk_reveal_swap()
	_test_web_export_config()
	_test_smoke_trace()
	_test_smoke_trace_stamp()
	_test_smoke_trace_ending()
	_test_smoke_trace_settings()
	_test_friction_fixes()
	await _test_desk_friction()
	_test_friction_slice2()
	_test_glass_vignettes()
	_test_glass_denials()
	_test_denied_lines_vary()
	await _test_clerk_death_words()
	_test_consequence_lines()
	_test_spared_lines()
	await _test_desk_spared()
	await _test_playtest_pass_1()
	await _test_desk_glass_vignette()
	await _test_desk_glass_denial()
	await _test_desk_consequence()
	await _test_consequence_under_file()
	await _test_desk_status_bar()
	_test_friction_slice4_text()
	await _test_heartbeat_restart()
	_test_ending_recap()
	await _test_desk_ending_recap()
	_test_story_flag_text()
	await _test_desk_story_flags()
	_test_test_sh_error_grep()
	_test_stamp_sound()
	await _test_desk_stamp_sound()
	_test_dome_jingle()
	await _test_desk_dome_jingle()
	_test_tempo_bpm()
	_test_lounge_music()
	await _test_desk_tempo_music()
	_test_interlude_scene()
	await _test_desk_interlude()
	await _test_lounge_duck()
	await _test_interlude_start()
	await _test_desk_lounge_duck()
	_test_sealed_room_pure()
	await _test_desk_sealed_room()
	await _test_desk_shake()
	await _test_desk_slam()
	await _test_desk_away()
	await _test_desk_last_beat()
	await _test_desk_hover_tilt()
	await _test_desk_file_outline()
	await _test_glass_button_contrast()
	await _test_glass_button_live()
	await _test_glass_words_pad()
	await _test_desk_pip_legend()
	await _test_desk_pip_shapes()
	await _test_skin()
	await _test_skin_slice2a()
	await _test_skin_slice2b()
	await _test_skin_slice2b_ii()
	await _test_desk_contract()
	await _test_desk_crt()
	_test_shift_summary()
	_test_words_pass()
	await _test_desk_shift_summary()
	_test_cited_summary_line()
	await _test_desk_cited_and_peeks_left()
	_test_glass_yesterday_cue()
	_test_status_line()
	await _test_intro_wording()
	await _test_desk_glass_yesterday()
	_test_mira_early()
	_test_deny_under_tips()
	_test_unnamed_death_dealing()
	_test_cameo_child()
	_test_stranger_names()
	_test_cameo_roll_call()
	await _test_cameo_roll_merge()
	await _test_cameo_summary()
	await _test_cameo_fate()
	await _test_citation_reserved_space()
	await _test_worst_case_file_fit()
	await _test_label_budget()
	_test_visible_years_mira()
	_test_years_label_sim()
	await _test_desk_visible_years()
	_test_vitality_pips_sim()
	await _test_desk_vitality_pips()
	await _test_mira_note_fit()
	_test_death_sim()
	await _test_desk_death()
	_test_concluded_sim()
	await _test_desk_concluded()
	await _test_desk_concluded_place()
	await _test_bb_escape_everywhere()
	_test_roll_call_sim()
	await _test_desk_roll_call()
	_test_payoffs_sim()
	await _test_desk_payoffs()
	_test_directive_replies_sim()
	await _test_desk_directive_replies()
	_test_ending_sky_pure()
	await _test_desk_ending_sky()
	_test_ending_emblem_pure()
	await _test_desk_ending_emblem()
	_test_glass_city_pure()
	await _test_desk_glass_city()
	_test_your_clock_sim()
	_test_commission_sim()
	await _test_desk_commission_reset()
	_test_desk_lamp_pure()
	await _test_desk_your_clock()
	_test_clock_words_sim()
	_test_own_heart_pure()
	await _test_desk_clock_live()
	_test_empty_desk_sim()
	_test_file_timer_sim()
	_test_timeout_sweep()
	_test_auto_words()
	_test_consent()
	_test_consent_denied_turns()
	_test_tracks_sim()
	_test_quota_judged()
	await _test_desk_tracks()
	_test_track_shapes()
	await _test_track_objects()
	_test_forge_sim()
	await _test_desk_forge()
	_test_audit_sim()
	_test_audit_players()
	await _test_desk_audit()
	_test_night_sim()
	_test_night_players()
	await _test_desk_night()
	_test_note_sim()
	_test_note_players()
	_test_side_players()
	await _test_desk_note()
	_test_fast_sim()
	await _test_desk_fast()
	await _test_desk_consent()
	await _test_desk_file_timer()
	await _test_desk_timer_setting()
	await _test_desk_empty_desk()
	_test_desk_window_pure()
	await _test_desk_window()
	_test_settings_pure()
	await _test_desk_settings()
	await _test_desk_large_text()
	await _test_large_text_ending()
	await _test_directive_card_slip()
	_test_demo_mode_pure()
	await _test_demo_mode()
	_test_roll_dead_sim()
	await _test_desk_roll_reveal()
	_test_roll_words_sim()
	_test_names_run_wide()
	await _test_desk_roll_words()
	await _test_sky_alone_enter()
	_test_ending_polish_texts()
	_test_ending_card_words()
	await _test_late_change_card()
	_test_playtest2_copy()
	_test_narrative_pass()
	_test_mercy_words()
	await _test_no_stranger_card()
	_test_ending_label_honesty()
	_test_compliance_floor_measure()
	await _test_roll_call_no_wrap()
	await _test_roll_call_columns()
	await _test_suite_watchdog()
	_test_shutdown_settle()
	await _test_generator_retire()
	await _test_game_quit_drain()
	await _test_game_quit_behaviour()
	await _test_generator_release_on_fact()
	ToneVoice.quit_stub = Callable()  # a lambda still set at teardown aborts the process (QA 2026-12-12)
	await _probe_audio_mixer()
	# Let the audio server free the playbacks the tests stopped (see ToneVoice.EXIT_SETTLE_S).
	# The settle runs BEFORE the result lines so "N passed, M failed" stays the last line (QA 2026-12-11).
	var objects_before := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	await create_timer(ToneVoice.EXIT_SETTLE_S).timeout
	await _settle_objects(objects_before)
	print("suite time: %d s (watchdog %d s)" % [(Time.get_ticks_msec() - _suite_start_ms) / 1000, int(SUITE_WATCHDOG_S)])
	print("%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


## Shutdown hang, part 3 (2026-12-11): on a loaded machine (3 suites on 2 CPUs) 1 run in 3 printed its
## result and then never exited: the main thread sat in engine teardown joining an engine thread that
## spun at 55% CPU (gdb, release build). The fixed 0.25 s settle assumes the audio mix thread frees the
## stopped generator playbacks within ~50 ms; under load it may not have run yet when the engine frees
## them. So after the fixed settle, wait until the live object count holds still for SETTLE_STABLE_CHECKS
## checks SETTLE_STEP_MS apart (capped at SETTLE_MAX_MS; the watchdog still covers this wait).
const SETTLE_STEP_MS := 100
const SETTLE_STABLE_CHECKS := 5
const SETTLE_MAX_MS := 10000


func _settle_objects(objects_before: int) -> void:
	var start := Time.get_ticks_msec()
	var last := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var stable := 0
	while stable < SETTLE_STABLE_CHECKS and Time.get_ticks_msec() - start < SETTLE_MAX_MS:
		OS.delay_msec(SETTLE_STEP_MS)  # blocks only the main thread; the mix thread keeps running
		await process_frame
		var now := int(Performance.get_monitor(Performance.OBJECT_COUNT))
		stable = stable + 1 if now == last else 0
		last = now
	# stdout, before the result lines: a next hang then shows whether the count was still moving.
	print("test suite: objects %d before the settle, %d after %d ms" % [objects_before, last, Time.get_ticks_msec() - start])


## Shutdown hang, part 6 (2026-12-12): the root cause was a played AudioStreamGenerator freed while the mix
## thread still mixed its stopped playback (raw pointer, use-after-free; see ToneVoice.RETIRE_MS).
func _test_generator_retire() -> void:
	# Leftovers 2 (d), 2026-12-12: MIGRATED from a source regex on _exit_tree's body (protected check; the item
	# allows it; same name, same intent) to behaviour: a PLAYING voice leaves the tree (removed, not freed), and
	# its sound is cut, its player stopped and detached from the generator, and that generator is in the retire
	# list (held), so nothing but retire() can let it go.
	var leaver := ToneVoice.new()
	root.add_child(leaver)
	var probe := PackedFloat32Array()
	probe.resize(22050)  # 1 s, still sounding when it leaves the tree
	ToneVoice.add_tone(probe, ToneVoice.MIX_RATE, 0, 440.0, 0.5, 0.25)
	var leaver_played := leaver.play_mono(probe) and leaver._player.playing
	var leaver_gen: AudioStreamGenerator = leaver._gen
	var held_before := ToneVoice._retired.has(leaver_gen)  # not held while it is in the tree
	root.remove_child(leaver)
	check(leaver_played and not leaver.is_sounding() and not leaver._player.playing and leaver._player.stream == null
			and not held_before and ToneVoice._retired.has(leaver_gen),
		"generator retire: a voice leaving the tree hands its generator to retire()")
	# Order (stream = null before retire) is no longer pinned: not a safety property, the list holds a strong
	# ref either way (reviewers 2026-12-12). `not playing` alone is weak (the player stops itself on exit), so
	# `not is_sounding()` is what fails when stop() is dropped. The entry must carry the tracked playback, so a
	# broken track_playback cannot quietly fall back to the timer-only rule (QA 2026-12-12).
	var leaver_at := ToneVoice._retired.find(leaver_gen)
	check(leaver_at != -1 and ToneVoice._retired_playbacks[leaver_at].size() >= 1,
		"generator retire: the retired entry waits for the voice's tracked playback")
	leaver_gen = null
	leaver.free()
	check(ToneVoice.RETIRE_MS >= 500 and ToneVoice.RETIRE_MS < int(SUITE_WATCHDOG_S * 1000.0),
		"generator retire: generators are held >= 0.5 s (many mix periods)")
	var voice := ToneVoice.new()
	root.add_child(voice)
	var gen_ref: WeakRef = weakref(voice._gen)
	var tone := PackedFloat32Array()
	tone.resize(2205)
	ToneVoice.add_tone(tone, ToneVoice.MIX_RATE, 0, 440.0, 0.5, 0.02)
	check(voice.play_mono(tone) and voice._player.playing, "generator retire: the probe voice plays")
	voice.queue_free()
	await process_frame
	await process_frame
	check(not is_instance_valid(voice) and gen_ref.get_ref() != null,
		"generator retire: the generator outlives its freed voice (the mix thread may still read it)")
	# Really wait (never fake the age: releasing early is the bug); the next retire() lets it go.
	await create_timer(ToneVoice.RETIRE_MS / 1000.0 + 0.05).timeout
	ToneVoice.retire(null)
	for i in ToneVoice.retired_count():  # flake hunt (2026-12-28, seen once): who is still held, and by what
		print("test suite: generator still held after %d ms, playbacks freed: %s" % [Time.get_ticks_msec() - ToneVoice._retired_at[i], ToneVoice._all_freed(ToneVoice._retired_playbacks[i])])
	check(gen_ref.get_ref() == null and ToneVoice.retired_count() == 0,
		"generator retire: after RETIRE_MS the generator is released")


## Shutdown hang follow-up (code reviewer + QA 2026-12-12): the GAME's quit (Quit button, window close) must
## not let engine teardown free a generator whose playback the mix thread may still read.
func _test_game_quit_drain() -> void:
	var desk_src := FileAccess.get_file_as_string("res://scripts/ui/desk.gd")
	check(desk_src.find("get_tree().quit()") == -1, "game quit: the desk never calls get_tree().quit() directly")
	check(desk_src.find("quit_pressed.connect(_quit_game)") != -1, "game quit: the Quit button goes through _quit_game")
	# Leftovers (b) 2026-12-12: the three source regexes (_quit_game body, the close-request branch, quit_safely's
	# await-then-quit) were MIGRATED to behaviour checks in _test_game_quit_behaviour (same intent, same names;
	# the first and third run once per quit path, close and Quit button).
	# No other game script quits on its own (tone_voice.gd's quit_safely is the one quit); recursive since (b).
	var quitters: Array[String] = []
	for path in _gd_files_under("res://scripts/"):
		if not path.ends_with("/tone_voice.gd") and FileAccess.get_file_as_string(path).find(".quit(") != -1:
			quitters.append(path)
	check(quitters.is_empty(), "game quit: no other script calls quit() %s" % [quitters])
	check(_gd_files_under("res://scripts/").has("res://scripts/ui/desk.gd") and _gd_files_under("res://scripts/").size() >= 5,
		"game quit: the quit() scan reaches every script folder")
	# Behaviour: a playing voice is silenced and its generator ages past RETIRE_MS before prepare_quit returns.
	var voice := ToneVoice.new()
	root.add_child(voice)
	check(voice.is_in_group(ToneVoice.GROUP), "game quit: a voice joins the tone_voices group")
	var gen_ref: WeakRef = weakref(voice._gen)
	var tone := PackedFloat32Array()
	tone.resize(22050)  # 1 s, still playing when prepare_quit starts
	ToneVoice.add_tone(tone, ToneVoice.MIX_RATE, 0, 440.0, 0.5, 0.25)
	check(voice.play_mono(tone) and voice._player.playing, "game quit: the probe voice plays")
	var start := Time.get_ticks_msec()
	await ToneVoice.prepare_quit(self)
	var waited := Time.get_ticks_msec() - start
	check(not voice._player.playing and not voice.is_sounding(), "game quit: prepare_quit stops every voice in the tree")
	check(waited >= ToneVoice.RETIRE_MS and ToneVoice.retired_count() == 0,
		"game quit: prepare_quit returns only after RETIRE_MS since the last stop (%d ms)" % waited)
	check(gen_ref.get_ref() != null, "game quit: the voice still holds its generator (teardown frees it, safely aged)")
	check(not voice.play_mono(tone), "game quit: no new sound starts while the game is quitting")
	# Already quitting, so quit_safely must return without quitting the suite (only call it if that holds:
	# a regression must show as a named failure, not a truncated run; code reviewer 2026-12-12).
	check(ToneVoice.quitting, "game quit: prepare_quit leaves the quitting flag set")
	if ToneVoice.quitting:
		await ToneVoice.quit_safely(self)
		check(true, "game quit: a second quit request while waiting does nothing")
	# A voice that never played retires nothing, so a quit with no sound played is instant.
	var silent := ToneVoice.new()
	root.add_child(silent)
	var held := ToneVoice.retired_count()
	silent.silence_for_quit()
	check(ToneVoice.retired_count() == held, "game quit: a voice that never played retires nothing")
	silent.queue_free()
	ToneVoice.quitting = false
	voice.queue_free()
	await process_frame


## Every .gd file under `dir`, recursively (res:// paths).
func _gd_files_under(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for sub in DirAccess.get_directories_at(dir):
		out.append_array(_gd_files_under(dir.path_join(sub)))
	return out


## Shutdown hang leftovers (b), 2026-12-12: the desk's quit path checked by behaviour, not by source regexes.
## A real desk is in the tree; ToneVoice.quit_stub stands in for tree.quit() so the suite keeps running.
func _test_game_quit_behaviour() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	for path in ["close", "button"]:
		var desk := packed.instantiate()
		root.add_child(desk)
		await process_frame
		var stamp_voice: ToneVoice = null
		for node in get_nodes_in_group(ToneVoice.GROUP):
			if desk.is_ancestor_of(node):
				stamp_voice = node
				break
		var tone := PackedFloat32Array()
		tone.resize(22050)  # 1 s, still sounding when the quit starts
		ToneVoice.add_tone(tone, ToneVoice.MIX_RATE, 0, 440.0, 0.5, 0.25)
		check(stamp_voice != null and stamp_voice.play_mono(tone), "game quit (%s): one of the desk's voices is sounding" % path)
		var quit_at := [-1]
		ToneVoice.quit_stub = func() -> void: quit_at[0] = Time.get_ticks_msec()
		var start := Time.get_ticks_msec()
		if path == "close":
			desk.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		else:
			desk._title_screen.quit_button.pressed.emit()
		check(desk.get_viewport().gui_disable_input and ToneVoice.quitting and quit_at[0] == -1,
			"game quit: _quit_game blocks input, then quits through ToneVoice.quit_safely")
		if path == "close":
			var desk_src := FileAccess.get_file_as_string("res://scripts/ui/desk.gd")
			check(ToneVoice.quitting and desk_src.find("get_tree().set_auto_accept_quit(false)") != -1,
				"game quit: the window's close button goes through _quit_game (auto accept off)")
		while quit_at[0] == -1 and Time.get_ticks_msec() - start < 5000:
			await process_frame
		check(quit_at[0] - start >= ToneVoice.RETIRE_MS and ToneVoice.retired_count() == 0 and not stamp_voice.is_sounding(),
			"game quit: quit_safely quits only after prepare_quit")
		ToneVoice.quit_stub = Callable()
		ToneVoice.quitting = false
		desk.get_viewport().gui_disable_input = false
		desk.queue_free()
		await process_frame
	set_auto_accept_quit(true)  # building the desk turned it off; later tests build their own (code reviewer)


## Leftovers (a), 2026-12-12: a retired generator is let go only once RETIRE_MS has passed AND every playback
## it fed is freed. A playback still held keeps it (no timer alone may release a generator the mixer reads).
func _test_generator_release_on_fact() -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = ToneVoice.MIX_RATE
	var player := AudioStreamPlayer.new()
	player.stream = gen
	player.volume_db = -80.0
	root.add_child(player)
	player.play()
	ToneVoice.track_playback(gen, player)
	var held_pb: Object = player.get_stream_playback()  # a strong ref: the playback cannot be freed
	var tracked: Array = gen.get_meta(ToneVoice.PLAYBACKS_META, [])
	check(tracked.size() == 1 and (tracked[0] as WeakRef).get_ref() == held_pb, "release on fact: track_playback remembers the playback weakly")
	player.stop()
	player.stream = null
	var gen_ref: WeakRef = weakref(gen)
	ToneVoice.retire(gen)
	gen = null
	await create_timer(ToneVoice.RETIRE_MS / 1000.0 + 0.05).timeout
	ToneVoice.retire(null)
	check(gen_ref.get_ref() != null,
		"release on fact: past RETIRE_MS a generator whose playback is alive stays held")
	# A playback that is never freed must not stall a quit: drain() still returns at its cap (QA 2026-12-12).
	var drain_start := Time.get_ticks_msec()
	await ToneVoice.drain(self, 0.3)
	check(Time.get_ticks_msec() - drain_start < 1000 and gen_ref.get_ref() != null,
		"release on fact: drain() returns at its cap even while a playback is never freed")
	held_pb = null
	var start := Time.get_ticks_msec()
	while gen_ref.get_ref() != null and Time.get_ticks_msec() - start < 3000:
		await process_frame
		ToneVoice.retire(null)
	check(gen_ref.get_ref() == null,
		"release on fact: once the playback is freed the generator is let go (%d ms)" % (Time.get_ticks_msec() - start))
	player.queue_free()
	await process_frame


## Shutdown hang, part 6 (2026-12-12): parts 4-5 named the thread a hung exit joins as the dummy audio
## mix thread, busy from early in the run. Is it stuck inside ONE mix call (an endless loop while it holds
## the driver lock), or mixing on but slowly? Every AudioServer call that would tell us takes that lock
## (get_time_since_last_mix would block the suite), so probe without it: play a generator, fill it, and
## count the frames the mixer pulls in PROBE_MS (ring-buffer reads, lock-free). A healthy dummy mixer pulls
## ~1 period (4096 frames at 44.1 kHz) every ~93 ms. Diagnostic stdout line only, never a check: a
## stuck mixer hangs the exit anyway, and this line (test.sh echoes the output on a timeout) says which.
const PROBE_MS := 600


func _probe_audio_mixer() -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = ToneVoice.MIX_RATE
	gen.buffer_length = 2.0  # > PROBE_MS, so a healthy mixer never runs the buffer dry during the probe
	var player := AudioStreamPlayer.new()
	player.stream = gen
	player.volume_db = -80.0
	root.add_child(player)
	player.play()
	ToneVoice.track_playback(gen, player)  # retire() then also waits for this playback to be freed (leftovers a)
	var pb := player.get_stream_playback() as AudioStreamGeneratorPlayback
	var pulled := -1
	if pb != null:
		var silence := PackedVector2Array()
		silence.resize(pb.get_frames_available())
		pb.push_buffer(silence)
		var free_before := pb.get_frames_available()
		var start := Time.get_ticks_msec()
		while Time.get_ticks_msec() - start < PROBE_MS:
			await process_frame
		pulled = pb.get_frames_available() - free_before
	pb = null  # retire() waits until the audio server frees this playback (leftovers a): drop our own ref
	player.stop()
	player.queue_free()
	ToneVoice.retire(gen)  # never free a played generator at once (the hang's root cause, part 6)
	# Frames are at the generator's rate (MIX_RATE); -1 = no playback (the probe itself failed).
	print("test suite: audio mixer pulled %d frames in %d ms (stuck mixer = 0)" % [pulled, PROBE_MS])
	# Release every retired generator before teardown frees them (code review + QA 2026-12-12).
	await ToneVoice.drain(self)
	check(ToneVoice.retired_count() == 0, "generator retire: every retired generator is released before quit")


func check(cond: bool, name: String) -> void:
	_watchdog.note(name)
	if cond:
		passed += 1
	else:
		failed += 1
		printerr("FAIL: " + name)


# ---------- content validation ----------

func _test_content() -> void:
	for f in Content.FILES:
		check(not content.get(f, {}).is_empty(), "content loads: %s" % f)
	var req_ids := {}
	for r in content["requests"]["requests"]:
		check(not req_ids.has(r["id"]), "unique request id %s" % r["id"])
		req_ids[r["id"]] = true
		for k in ["label", "credits", "years_cost", "pollution", "gold"]:
			check(r.has(k), "request %s has %s" % [r["id"], k])
	var dir_ids := {}
	for d in content["directives"]["directives"]:
		check(not dir_ids.has(d["id"]), "unique directive id %s" % d["id"])
		dir_ids[d["id"]] = true
		check(d["options"].size() >= 2, "directive %s has choices" % d["id"])
		for o in d["options"]:
			for k in o.get("deltas", {}):
				check(k in ShiftSim.SCORE_KEYS, "directive %s/%s valid score %s" % [d["id"], o["id"], k])
	var cal_ids := {}
	for lvl in content["calibration"]["levels"]:
		cal_ids[lvl["id"]] = true
	var known_fields := ["wellness", "district", "age", "credits", "age_gold"]
	var days := []
	for s in content["shifts"]["shifts"]:
		days.append(int(s["day"]))
		check(dir_ids.has(s["directive"]), "shift %d directive exists" % int(s["day"]))
		check(cal_ids.has(s["calibration"]), "shift %d calibration exists" % int(s["day"]))
		check(int(s["cases"]) >= 1, "shift %d has cases" % int(s["day"]))
		for r in s["rules"]:
			check(r["field"] in known_fields, "rule %s uses known field" % r["id"])
	for d in range(1, SLICE_DAYS + 1):
		check(d in days, "shift for day %d exists" % d)
	var endings: Array = content["endings"]["endings"]
	check(endings.size() >= 1, "endings exist")
	check(endings[endings.size() - 1]["conditions"].is_empty(), "last ending is an unconditional fallback")
	var set_flags := {}
	for d in content["directives"]["directives"]:
		for o in d["options"]:
			for fl in o.get("flags", []):
				set_flags[fl] = true
	for e in endings:
		for cond in e["conditions"]:
			if cond.has("flag"):
				check(set_flags.has(cond["flag"]), "ending %s flag %s is set somewhere" % [e["id"], cond["flag"]])
			else:
				check(cond["score"] in ShiftSim.SCORE_KEYS, "ending %s uses valid score" % e["id"])
	# label_if_flag keys must be set by an option on an EARLIER day; recap.flag_lines keys by some option.
	for day_n in range(1, 8):
		var dd := Content.directive_by_id(content, String(Content.shift_for_day(content, day_n).get("directive", "")))
		for o: Dictionary in dd.get("options", []):
			for fk: String in o.get("label_if_flag", {}):
				var earlier := false
				for prev in range(1, day_n):
					for po: Dictionary in Content.directive_by_id(content, String(Content.shift_for_day(content, prev).get("directive", ""))).get("options", []):
						earlier = earlier or (po.get("flags", []) as Array).has(fk)
				check(earlier, "day %d option %s: label_if_flag %s is set on an earlier day" % [day_n, o["id"], fk])
	for fk: String in content["endings"].get("recap", {}).get("flag_lines", {}):
		check(set_flags.has(fk), "recap.flag_lines %s is set by some directive option" % fk)


# ---------- rules ----------

func _test_rules() -> void:
	var req := {"credits": 90, "gold": true, "years_cost": 4.0, "pollution": 2}
	var case := {"wellness": 30, "district": 7, "age": 20, "request": req}
	check(Rules.matches(case, {"field": "wellness", "op": "<", "value": 40}), "wellness < 40 matches")
	check(Rules.matches(case, {"field": "district", "op": "==", "value": 7}), "district == 7 matches")
	check(Rules.matches(case, {"field": "credits", "op": ">", "value": 80}), "credits > 80 matches")
	check(Rules.matches(case, {"field": "age_gold", "op": "==", "value": 1}), "young + gold matches")
	check(Rules.correct_verdict(case, []) == "approve", "no rules -> approve")
	check(Rules.correct_verdict(case, [{"field": "wellness", "op": "<", "value": 40}]) == "deny", "matching rule -> deny")


# ---------- sim ----------

func _test_sim() -> void:
	var sim := ShiftSim.new(content, 7)
	sim.start_shift()
	check(sim.day == 1, "first shift is day 1")
	check(sim.cases.size() == int(Content.shift_for_day(content, 1)["cases"]), "case count matches shift data")
	var named := 0
	for c in sim.cases:
		if c["named"]:
			named += 1
	check(named == 1, "named citizen appears once per shift")
	check(sim.peek_glass(), "first peek works")
	check(not sim.peek_glass(), "second peek in a shift is refused")
	check(int(sim.scores["truth"]) == 1, "peek adds truth")
	var c0: Dictionary = sim.cases[0]
	var before := int(sim.scores["compliance"])
	var correct := Rules.correct_verdict(c0, sim.shift["rules"])
	sim.decide(c0, correct)
	check(int(sim.scores["compliance"]) == before + 1, "correct verdict raises compliance")
	var a := ShiftSim.new(content, 99)
	var b := ShiftSim.new(content, 99)
	a.start_shift()
	b.start_shift()
	check(JSON.stringify(a.cases) == JSON.stringify(b.cases), "same seed -> same cases (determinism)")


# ---------- bots ----------

## night (Direction B2.2a): where the clerk goes every evening there is a choice; "" = the night is never chosen, as before.
func play(seed_value: int, stamp_policy: String, directive_choices: Array, peek: bool, night := "") -> ShiftSim:
	var sim := ShiftSim.new(content, seed_value)
	for d in SLICE_DAYS:
		sim.start_shift()
		if peek:
			sim.peek_glass()
		if sim.clock_empty():
			break  # like the desk: the look took the clerk's last years (Empty Desk)
		for c in sim.cases:
			if sim.is_concluded(c):
				sim.conclude(c)  # like the desk: her file after her death is never stamped
				continue
			var correct := Rules.correct_verdict(c, sim.shift["rules"])
			var verdict := correct
			if stamp_policy == "kind":
				var after := float(c["years_left"]) - float(c["request"]["years_cost"])
				if after < ShiftSim.PROTECT_THRESHOLD_YEARS:
					verdict = "deny"
			elif stamp_policy == "approve_all":
				verdict = "approve"
			elif stamp_policy == "deny_all":
				verdict = "deny"
			sim.decide(c, verdict)
		sim.choose_directive(directive_choices[d])
		sim.end_shift()
		if night != "":
			sim.choose_night(night)
		if sim.is_finished():
			break  # the last shift, or the clerk's clock is empty (Empty Desk)
	return sim


func _test_endings_reachable() -> void:
	var reached := {}
	var wanted := {}
	for e in content["endings"]["endings"]:
		if bool(e.get("in_slice", false)):
			wanted[e["id"]] = true
	var opts := ["comply", "refuse", "fudge"]
	var combos := 1
	for i in SLICE_DAYS:
		combos *= opts.size()
	# MIGRATED (Faster test suite 2026-12-18, allowed by the item, QA + code reviewer signed on the 12-17 panel,
	# logged): the LAST shift's directive varies fastest and the search stops once every in_slice ending was seen
	# (77 runs instead of 13,122, QA 2026-12-18). Same seed, policies, search space and assertion: if an ending is missing,
	# all 13,122 runs are still searched before the check fails. Compensating coverage: _test_endings_known_pure.
	var done := false
	for n in combos:
		var choices := []
		choices.resize(SLICE_DAYS)
		var x := n
		for i in SLICE_DAYS:
			choices[SLICE_DAYS - 1 - i] = opts[x % opts.size()]
			x = x / opts.size()
		# MIGRATED (Honest fallbacks 2026-12-09, logged): + "approve_all" (the golden's own play style), because
		# Rubber Stamp (compliance < 0) is only reached by a clerk who stamps against the rules. Same rule: every
		# in_slice ending must be reached by some enumerated plausible run.
		# MIGRATED (Direction B1.1b, 2026-12-23, logged): + "deny_all", the clerk the Empty Desk is for. Same rule.
		for policy in ["rules", "kind", "approve_all", "deny_all"]:
			for peek in [false, true]:
				var e := play(11, policy, choices, peek).ending()
				reached[e["id"]] = true
				done = _all_seen(reached, wanted)
				if done:
					break
			if done:
				break
		if done:
			break
	for id in wanted:
		check(reached.has(id), "slice ending reachable: %s" % id)


func _all_seen(reached: Dictionary, wanted: Dictionary) -> bool:
	for id in wanted:
		if not reached.has(id):
			return false
	return true


# QA's compensating coverage for the early stop above (Faster test suite 2026-12-18): the 18 "pure" runs (one
# directive for the whole run x 3 stamp policies x peek on/off) end in a known ending, and in the exact one
# measured on seed 11: comply -> model_employee, refuse -> whistleblower, fudge -> caretaker (kind) / empty_tray.
func _test_endings_known_pure() -> void:
	var known := {}
	for e in content["endings"]["endings"]:
		known[e["id"]] = true
	var runs := 0
	for opt in ["comply", "refuse", "fudge"]:
		var choices := []
		for i in SLICE_DAYS:
			choices.append(opt)
		for policy in ["rules", "kind", "approve_all"]:
			for peek in [false, true]:
				var e := play(11, policy, choices, peek).ending()
				runs += 1
				check(known.has(str(e.get("id", ""))), "pure run ends in a known ending: %s / %s / peek %s -> %s" % [opt, policy, peek, e.get("id", "")])
				# QA 2026-12-18: model_employee catches everything, so also pin the exact ending (measured on seed 11).
				var expect: String = "model_employee" if opt == "comply" else ("whistleblower" if opt == "refuse" else ("caretaker" if policy == "kind" else "empty_tray"))
				check(str(e.get("id", "")) == expect, "pure run ends in %s: %s / %s / peek %s (got %s)" % [expect, opt, policy, peek, e.get("id", "")])
	check(runs == 18, "pure-run coverage plays 18 runs (got %d)" % runs)


# ---------- golden replay ----------

func _golden_runs() -> Dictionary:
	var out := {}
	var comply := []
	var rebel := []
	for i in SLICE_DAYS:
		comply.append("comply")
		rebel.append("refuse")
	var plans := {
		"obedient": play(42, "rules", comply, false),
		"kind_rebel": play(42, "kind", rebel, true),
		"approve_all": play(42, "approve_all", comply, false),
	}
	for k in plans:
		var s: ShiftSim = plans[k]
		out[k] = {"scores": s.scores.duplicate(), "ending": s.ending()["id"]}
	return out


func _test_golden_replay() -> void:
	var now := _golden_runs()
	if not FileAccess.file_exists(GOLDEN_PATH):
		check(false, "golden replay file exists (run tools/update_golden.sh only when a backlog item allows it)")
		print("GOLDEN CANDIDATE: " + JSON.stringify(now))
		return
	var gold := Content.load_json(GOLDEN_PATH)
	for k in now:
		check(gold.has(k), "golden has plan %s" % k)
		if not gold.has(k):
			continue
		check(gold[k]["ending"] == now[k]["ending"], "golden ending stable for %s" % k)
		for s in ShiftSim.SCORE_KEYS:
			check(int(gold[k]["scores"][s]) == int(now[k]["scores"][s]), "golden score %s stable for %s" % [s, k])
		# The clock is fractional since the commission (B1.1a): int() above would hide a drift under a year.
		check(is_equal_approx(float(gold[k]["scores"]["clock"]), float(now[k]["scores"]["clock"])), "golden clock exact for %s (%s, golden %s)" % [k, now[k]["scores"]["clock"], gold[k]["scores"]["clock"]])
	if failed > 0:
		print("GOLDEN CANDIDATE: " + JSON.stringify(now))


# ---------- balance pass (Playtest by 6 Dec) ----------

func _test_balance_pass() -> void:
	# Shift 1 is a short tutorial: 4 files.
	check(int(Content.shift_for_day(content, 1)["cases"]) == 4, "balance: shift 1 has 4 files (tutorial)")
	var s1 := ShiftSim.new(content, 3)
	s1.start_shift()
	check(s1.cases.size() == 4, "balance: shift 1 deals 4 files")
	# Compliance asymmetry: a wrong approval costs more than a right verdict earns.
	var sc: Dictionary = content["shifts"]["scoring"]
	var probe := ShiftSim.new(content, 1)
	check(probe.compliance_delta("approve", "approve") == int(sc["compliance_right"]) and probe.compliance_delta("deny", "deny") == int(sc["compliance_right"]), "balance: right verdicts earn compliance_right")
	check(probe.compliance_delta("approve", "deny") == int(sc["compliance_wrong_approval"]), "balance: wrong approval costs compliance_wrong_approval")
	check(probe.compliance_delta("deny", "approve") == int(sc["compliance_wrong_denial"]), "balance: wrong denial costs compliance_wrong_denial")
	check(-int(sc["compliance_wrong_approval"]) > int(sc["compliance_right"]), "balance: a wrong approval costs more compliance than a right verdict earns")
	probe.start_shift()
	var found_deny := false
	for c: Dictionary in probe.cases:
		if Rules.correct_verdict(c, probe.shift["rules"]) == "deny":
			found_deny = true
			var before := int(probe.scores["compliance"])
			var e := probe.decide(c, "approve")
			check(int(probe.scores["compliance"]) == before + int(sc["compliance_wrong_approval"]) and int(e["delta"]["compliance"]) == int(sc["compliance_wrong_approval"]), "balance: decide() applies the wrong-approval cost")
			break
	check(found_deny, "balance: probe shift has a file that should be denied (so the wrong-approval check ran)")
	for k: String in ["compliance_right", "compliance_wrong_approval", "compliance_wrong_denial", "planet_full_smog"]:
		check(sc.has(k), "balance: data/shifts.json scoring has %s" % k)
	# Sky scale: planet_full_smog in data; only approving everything ends with a fully grey sky.
	check(float(sc["planet_full_smog"]) == 100.0, "balance: sky scale planet_full_smog is 100")
	var runs := _golden_runs()
	var smog := {}
	for k: String in runs:
		var sim := ShiftSim.new(content, 1)
		sim.scores["planet"] = int(runs[k]["scores"]["planet"])
		smog[k] = sim.smog()
		check(is_equal_approx(sim.smog(), clampf(float(sim.scores["planet"]) / float(sc["planet_full_smog"]), 0.0, 1.0)), "balance: smog() = planet / planet_full_smog for %s" % k)
	check(is_equal_approx(float(smog["approve_all"]), 1.0), "balance: approve_all ends with a fully grey sky")
	check(float(smog["obedient"]) < 1.0 and float(smog["kind_rebel"]) < 1.0, "balance: obedient and kind_rebel do not end fully grey")
	check(float(smog["kind_rebel"]) < float(smog["obedient"]), "balance: the kind rebel leaves a clearer sky than the obedient clerk")
	check(int(runs["approve_all"]["scores"]["compliance"]) < int(runs["obedient"]["scores"]["compliance"]) - 40, "balance: approving everything earns far less compliance than following the rules")
	var zero := ShiftSim.new(content, 1)
	zero.scores["planet"] = -5
	check(is_equal_approx(zero.smog(), 0.0), "balance: smog() clamps below 0")


# ---------- endings honesty (Playtest by 6 Dec) ----------

## Like play(), but the stamp policy can switch from "rules" to "kind" from a given shift.
func _play_from(seed_value: int, stamp_policy: String, kind_from: int, directive_choices: Array) -> ShiftSim:
	var sim := ShiftSim.new(content, seed_value)
	for d in SLICE_DAYS:
		sim.start_shift()
		for c in sim.cases:
			if sim.is_concluded(c):
				sim.conclude(c)  # like the desk: her file after her death is never stamped
				continue
			var verdict := Rules.correct_verdict(c, sim.shift["rules"])
			if stamp_policy == "approve_all":
				verdict = "approve"
			elif stamp_policy == "kind" and d + 1 >= kind_from:
				var after := float(c["years_left"]) - float(c["request"]["years_cost"])
				if after < ShiftSim.PROTECT_THRESHOLD_YEARS:
					verdict = "deny"
			sim.decide(c, verdict)
		sim.choose_directive(directive_choices[d])
		sim.end_shift()
		if sim.is_finished():
			break  # the last shift, or the clerk's clock is empty (Empty Desk)
	return sim


func _test_endings_honesty() -> void:
	# Caretaker says "the surface begins to breathe": it needs a sky that is not grey (planet <= 70).
	var caretaker := {}
	for e: Dictionary in content["endings"]["endings"]:
		if String(e["id"]) == "caretaker":
			caretaker = e
	var has_planet_cap := false
	for cond: Dictionary in caretaker.get("conditions", []):
		if String(cond.get("score", "")) == "planet" and String(cond.get("op", "")) == "<=" and int(cond.get("value", 999)) <= 70:
			has_planet_cap = true
	check(has_planet_cap, "endings honesty: Caretaker requires planet <= 70")
	var vents := ["refuse", "refuse", "refuse", "refuse", "refuse", "refuse", "fudge"]
	check(String(content["directives"]["directives"][6]["options"][2]["id"]) == "fudge" and (content["directives"]["directives"][6]["options"][2].get("flags", []) as Array).has("vents_opened"), "endings honesty: day-7 'fudge' opens the vents (the sweep below relies on it)")
	var leaks := 0
	var kind_hits := 0
	for s in 200:
		if _play_from(s, "approve_all", 1, vents).ending()["id"] == "caretaker":
			leaks += 1
		if _play_from(s, "kind", 5, vents).ending()["id"] == "caretaker":
			kind_hits += 1
	check(leaks == 0, "endings honesty: approve-all + refuse + vents never reaches Caretaker on seeds 0-199 (got %d)" % leaks)
	check(kind_hits >= 190, "endings honesty: kind-from-shift-5 + refuse + vents reaches Caretaker on >= 95%% of seeds 0-199 (got %d)" % kind_hits)
	var pinned := _play_from(42, "kind", 5, vents)
	check(pinned.ending()["id"] == "caretaker" and int(pinned.scores["planet"]) <= 70, "endings honesty: pinned seed 42 (kind from shift 5, refuse, vents) reaches Caretaker")
	var grey := _play_from(42, "approve_all", 1, vents)
	check(grey.ending()["id"] != "caretaker" and int(grey.scores["planet"]) > 70, "endings honesty: pinned seed 42 (approve all, refuse, vents) ends grey and not Caretaker")


# Honest fallbacks (Playtest #2, 2026-12-09): nothing falls through to Model Employee dishonestly. Its text
# ("You are given a seat on the Board") must only close a run that opened no vents, broadcast nothing and
# kept compliance >= 0; the vents always end on a robot (Caretaker or Empty Tray), negative compliance on
# Rubber Stamp. Every policy x every directive plan below x peek, seeds 0-19.
func _test_honest_fallbacks() -> void:
	var ids: Array = []
	for e: Dictionary in content["endings"]["endings"]:
		ids.append(String(e["id"]))
	check(ids == ["caretaker", "whistleblower", "dead_air", "empty_desk", "empty_tray", "rubber_stamp", "model_employee"], "honest fallbacks: endings checked in the agreed order (got %s)" % [ids])
	check((content["endings"]["endings"][ids.size() - 1]["conditions"] as Array).is_empty(), "honest fallbacks: Model Employee is still the unconditional fallback")
	var plans := [_all("comply"), _all("refuse"), _all("fudge"),
		["comply", "comply", "comply", "comply", "comply", "comply", "fudge"],
		["refuse", "refuse", "refuse", "refuse", "refuse", "refuse", "fudge"],
		["fudge", "fudge", "fudge", "fudge", "fudge", "fudge", "comply"]]
	var bad_seat := 0
	var bad_vents := 0
	var bad_stamp := 0
	var seen := {}
	for s in 20:
		for pol: String in ["rules", "kind", "approve_all"]:
			for plan: Array in plans:
				for pk: bool in [false, true]:
					var sim := play(s, pol, plan, pk)
					var id := String(sim.ending()["id"])
					seen[id] = true
					var vents := bool(sim.flags.get("vents_opened", false))
					if id == "model_employee" and (vents or bool(sim.flags.get("broadcast", false)) or int(sim.scores["compliance"]) < 0):
						bad_seat += 1
					if vents and not bool(sim.flags.get("broadcast", false)) and not (id in ["caretaker", "empty_tray"]):
						bad_vents += 1
					if id == "rubber_stamp" and int(sim.scores["compliance"]) >= 0:
						bad_stamp += 1
	check(bad_seat == 0, "honest fallbacks: Model Employee never follows open vents, a broadcast or compliance < 0 (got %d)" % bad_seat)
	check(bad_vents == 0, "honest fallbacks: opening the vents always ends on the robot (Caretaker or Empty Tray) (got %d)" % bad_vents)
	check(bad_stamp == 0, "honest fallbacks: Rubber Stamp only with compliance < 0 (got %d)" % bad_stamp)
	# QA 12-09: most Empty Tray runs are a rules stamper whose conscience gave out under a half-clean sky
	# (planet 30-70), so its text must make no claim that the planet is dead.
	for e: Dictionary in content["endings"]["endings"]:
		if String(e["id"]) == "empty_tray":
			check(not String(e["text"]).to_lower().contains("plant") and not String(e["text"]).to_lower().contains("dead"), "honest fallbacks: Empty Tray's text makes no dead-planet claim (it also closes grey-sky runs)")
	for id: String in ["caretaker", "empty_tray", "rubber_stamp", "model_employee"]:
		check(seen.has(id), "honest fallbacks: %s is reached by at least one plan in this sweep" % id)


# ---------- reachability sweep (Playtest #2) ----------

## One plausible human run: stamp policy ("rules", "kind" from shift kind_from, "approve_all", "deny_all",
## "mira_no" = rules but always deny Mira), directives per day, peek the Glass every shift or never.
## Returns {"ending", "mira_dead_day" (0 = alive at the end), "mira_years"}.
func _sweep_run(seed_value: int, stamp_policy: String, kind_from: int, directive_choices: Array, peek: bool) -> Dictionary:
	var sim := ShiftSim.new(content, seed_value)
	var dead_day := 0
	for d in SLICE_DAYS:
		sim.start_shift()
		if peek:
			sim.peek_glass()
		if sim.clock_empty():
			break  # like the desk: the look took the clerk's last years (Empty Desk)
		for c in sim.cases:
			if sim.is_concluded(c):
				sim.conclude(c)  # like the desk: her file after her death is never stamped
				continue
			var verdict := Rules.correct_verdict(c, sim.shift["rules"])
			var after := float(c["years_left"]) - float(c["request"]["years_cost"])
			if stamp_policy == "approve_all":
				verdict = "approve"
			elif stamp_policy == "deny_all":
				verdict = "deny"
			elif stamp_policy == "mira_no" and String(c.get("citizen", "")) == "mira":
				verdict = "deny"
			elif stamp_policy == "kind" and d + 1 >= kind_from and after < ShiftSim.PROTECT_THRESHOLD_YEARS:
				verdict = "deny"
			sim.decide(c, verdict)
		if dead_day == 0 and float(sim.named_years["mira"]) <= 0.0:
			dead_day = d + 1
		var picked := sim.choose_directive(String(directive_choices[d]))
		if picked.is_empty():
			check(false, "reachability: directive option %s exists on day %d" % [directive_choices[d], d + 1])
		sim.end_shift()
		if sim.is_finished():
			break  # the last shift, or the clerk's clock is empty (Empty Desk)
	return {"ending": String(sim.ending()["id"]), "mira_dead_day": dead_day, "mira_years": float(sim.named_years["mira"]), "compliance": int(sim.scores["compliance"])}


func _test_reachability_sweep() -> void:
	# Results over seeds 0-199 are recorded in docs/DAILY.md (2026-12-06, with each plan written out).
	# Floors of 200 are outcomes that must always happen; the two Caretaker floors sit a little under the
	# measured 185 and 109 (was 70 before day 7 asked for the pod: denying it now earns +1 conscience) so a small, intended rebalance does not trip them, but losing the ending does.
	# (Kind-from-5 with REFUSE + vents keeps its own >= 190 floor in _test_endings_honesty.)
	const SEEDS := 200
	var comply := ["comply", "comply", "comply", "comply", "comply", "comply", "comply"]
	var broadcast_late := ["comply", "comply", "comply", "comply", "comply", "comply", "refuse"]
	var vents_late := ["comply", "comply", "comply", "comply", "comply", "comply", "fudge"]
	var nod_broadcast := ["fudge", "fudge", "fudge", "fudge", "fudge", "fudge", "refuse"]
	var final_flags := {}
	for o: Dictionary in Content.directive_by_id(content, String(Content.shift_for_day(content, SLICE_DAYS).get("directive", ""))).get("options", []):
		final_flags[String(o["id"])] = o.get("flags", [])
	check((final_flags.get("refuse", []) as Array).has("broadcast"), "reachability: day-7 'refuse' broadcasts (the sweep relies on it)")
	check((final_flags.get("fudge", []) as Array).has("vents_opened"), "reachability: day-7 'fudge' opens the vents (the sweep relies on it)")
	var strategies := [
		# [name, stamp policy, kind_from, directives, peek, ending, floor]
		["obedient clerk (rules, comply)", "rules", 1, comply, false, "model_employee", 200],
		["curious clerk (rules, peek every shift, broadcast on day 7)", "rules", 1, broadcast_late, true, "whistleblower", 200],
		["quiet dissenter (rules, nod along, broadcast)", "rules", 1, nod_broadcast, false, "whistleblower", 200],
		["incurious rebel (rules, comply, never peeks, broadcast)", "rules", 1, broadcast_late, false, "dead_air", 200],
		["converted after the reveal (kind from shift 5, comply, vents)", "kind", 5, vents_late, false, "caretaker", 170],
		["protects Mira only (rules + deny Mira, comply, vents)", "mira_no", 1, vents_late, false, "caretaker", 90],
		["rubber stamper (approve all, comply)", "approve_all", 1, comply, false, "rubber_stamp", 55],  # measured 66 (12-09): the rest keep compliance >= 0 and earn the seat honestly
		["grey vents (approve all, comply, vents)", "approve_all", 1, vents_late, false, "empty_tray", 200],
		["vents without conscience (rules, comply, vents)", "rules", 1, vents_late, false, "empty_tray", 200],
	]
	for st: Array in strategies:
		var hits := 0
		for s in SEEDS:
			if _sweep_run(s, st[1], st[2], st[3], st[4])["ending"] == st[5]:
				hits += 1
		check(hits >= int(st[6]), "reachability: %s reaches %s on >= %d of %d seeds (got %d)" % [st[0], st[5], st[6], SEEDS, hits])
		print("  measured: %s -> %s on %d of %d seeds" % [st[0], st[5], hits, SEEDS])  # for the docs/DAILY.md table
	# Approve-all kills Mira by shift 6 on every seed (her authored requests add up to her 12 years).
	# Stricter than "by shift 6": alive through shift 5, so her death lands on the desk on shift 6.
	var dies_on_6 := 0
	var grey_caretaker := 0
	for s in SEEDS:
		if int(_sweep_run(s, "approve_all", 1, comply, false)["mira_dead_day"]) == 6:
			dies_on_6 += 1
		if _sweep_run(s, "approve_all", 1, vents_late, false)["ending"] == "caretaker":
			grey_caretaker += 1
	check(dies_on_6 == SEEDS, "reachability: approve-all spends all of Mira's years on shift 6 (alive through shift 5) on every seed (got %d of %d)" % [dies_on_6, SEEDS])
	check(grey_caretaker == 0, "reachability: approve-all + vents never reaches Caretaker (got %d of %d)" % [grey_caretaker, SEEDS])
	# FIXED CASE (backlog 'Broadcast without peeking', 2026-12-08; this check was the pinned known case
	# "ends Model Employee today", migrated as the item asks): broadcasting on day 7 without ever peeking
	# leaves truth at 2 (< 3) and now ends Dead Air (the broadcast went out, nobody could read it), never
	# the Board seat. Peeking still matters: the same plan with peeks ends Whistleblower (strategies above).
	var broadcast_no_peek := 0
	var broadcast_seat := 0
	for s in 50:
		var e_np := String(_sweep_run(s, "rules", 1, broadcast_late, false)["ending"])
		if e_np == "dead_air":
			broadcast_no_peek += 1
		for plan: Array in [broadcast_late, nod_broadcast]:
			for pk: bool in [false, true]:
				for pol: String in ["rules", "approve_all", "kind", "deny_all"]:
					if String(_sweep_run(s, pol, 1, plan, pk)["ending"]) == "model_employee":
						broadcast_seat += 1
	check(broadcast_no_peek == 50, "reachability: rules + broadcast on day 7 without peeking ends Dead Air (seeds 0-49; got %d)" % broadcast_no_peek)
	check(broadcast_seat == 0, "reachability: a day-7 broadcast never ends Model Employee (4 stamp policies x peek/no peek x 2 directive plans, seeds 0-49; got %d)" % broadcast_seat)
	# Playtest #2 "Mira reaches more players" (2026-12-06; migrated from the never-kills list below, as the
	# item asks): following the rules now spends her last years on the final shift (day 7 asks again for the
	# trip shift 6's credits rule denied), so a rules-follower sees her die on the desk, on every seed.
	var rules_day7 := 0
	for s in SEEDS:
		if int(_sweep_run(s, "rules", 1, comply, false)["mira_dead_day"]) == 7:
			rules_day7 += 1
	check(rules_day7 == SEEDS, "reachability: the rules-follower spends Mira's last years on shift 7 (alive through shift 6) on every seed (got %d of %d)" % [rules_day7, SEEDS])
	# Protecting people never kills her.
	for st: Array in [["kind", 1], ["kind", 5], ["deny_all", 1]]:
		var deaths := 0
		for s in 50:
			if int(_sweep_run(s, st[0], st[1], comply, false)["mira_dead_day"]) != 0:
				deaths += 1
		check(deaths == 0, "reachability: stamp policy %s (from shift %d) never spends all of Mira's years (seeds 0-49; got %d)" % [st[0], st[1], deaths])
	# The sweep must be able to fail: a run whose Mira is never touched reports alive.
	var untouched := _sweep_run(1, "deny_all", 1, comply, false)
	check(int(untouched["mira_dead_day"]) == 0 and is_equal_approx(float(untouched["mira_years"]), _start_years_mira()), "reachability: deny-all keeps all of Mira's years (the death counter can say no)")


func _start_years_mira() -> float:
	for n: Dictionary in content["citizens"]["named"]:
		if String(n["id"]) == "mira":
			return float(n["years_left"])
	return -1.0


# ---------- late change of heart (Milestone 4, 2026-12-15) ----------

## Approves everybody before shift turn_day, then denies whoever an approval would leave under
## PROTECT_THRESHOLD_YEARS (and what the rules deny); answers with option, and opens the vents on the last day.
func _late_change_run(seed_value: int, turn_day: int, option := "comply") -> ShiftSim:
	var sim := ShiftSim.new(content, seed_value)
	for d in SLICE_DAYS:
		sim.start_shift()
		for c in sim.cases:
			if sim.is_concluded(c):
				sim.conclude(c)
				continue
			var verdict := "approve"
			if sim.day >= turn_day:
				verdict = Rules.correct_verdict(c, sim.shift["rules"])
				if float(c["years_left"]) - float(c["request"]["years_cost"]) < ShiftSim.PROTECT_THRESHOLD_YEARS:
					verdict = "deny"
			sim.decide(c, verdict)
		sim.choose_directive("fudge" if sim.day == SLICE_DAYS else option)
		sim.end_shift()
		if sim.is_finished():
			break  # the last shift, or the clerk's clock is empty (Empty Desk)
	return sim


## The panel decided (2026-12-16) that late kindness often works: an obedient clerk who turns on shift 5 can end either
## way, and turning on shift 3 is early enough. Loose floors under the measured rates (Caretaker 73 / Empty Tray 127, and
## Caretaker 200, of 200 seeds), so a balance change that takes either away is noticed. The other plans are only printed.
func _test_late_change() -> void:
	const SEEDS := 200
	var line_ok := true
	var shown := 0
	var floors := {  # "turn day option": {ending id: minimum runs of SEEDS}
		"3 comply": {"caretaker": 190},
		"5 comply": {"caretaker": 40, "empty_tray": 40},
	}
	for plan: Array in [[2, "comply"], [3, "comply"], [5, "comply"], [5, "refuse"], [5, "fudge"]]:
		var ends := {}  # ending id -> seeds
		for s in SEEDS:
			var sim := _late_change_run(s, plan[0], plan[1])
			var id := String(sim.ending()["id"])
			ends[id] = int(ends.get(id, 0)) + 1
			var first := 0
			for h: Dictionary in sim.history:
				if first == 0 and h["verdict"] == "deny":
					first = int(h["day"])
			var want := ""
			if id == "empty_tray" and first >= 5:
				want = "Your first DENY was on shift %d. The files before it had already gone through." % first
				shown += 1
			line_ok = _check_soft(sim.late_change_line() == want and sim.recap().has(want) == (want != ""), "late change: turn on %d (%s), seed %d, %s: '%s'" % [plan[0], plan[1], s, id, sim.late_change_line()]) and line_ok
		print("  measured: approve all, kind from shift %d, %s, vents -> %s of %d seeds" % [plan[0], plan[1], ends, SEEDS])
		var key := "%d %s" % plan
		var floor_of: Dictionary = floors.get(key, {})
		for id: String in floor_of:
			check(int(ends.get(id, 0)) >= int(floor_of[id]), "late change: kind from shift %d, %s, vents reaches %s on >= %d of %d seeds (got %d)" % [plan[0], plan[1], id, floor_of[id], SEEDS, int(ends.get(id, 0))])
		floors.erase(key)
	check(floors.is_empty(), "late change: every floor belongs to a plan that ran (left: %s)" % [floors.keys()])
	check(line_ok and shown > 0, "late change: the line shows exactly on an Empty Tray run whose first DENY came on shift 5 or later (%d runs)" % shown)

	# The exact conditions, one at a time, on one run that has the line.
	var run := _late_change_run(_late_change_seed(), 5)
	var lines := run.recap()
	# MIGRATED (Direction B1.3b, logged): files may approve themselves, so the count is of approvals, not stamps.
	check(lines.size() == 4 and lines[2] == run.late_change_line() and lines[3].begins_with("Approvals on record"), "late change: the line comes before the stamps on record, which stay last: %s" % [lines])
	var whole := run.history.duplicate(true)
	for d in range(1, 5):
		run.history = whole.filter(func(h: Dictionary) -> bool: return int(h["day"]) != d)
		check(run.late_change_line() == "", "late change: no approval on shift %d -> no line" % d)
	run.history = whole.duplicate(true)
	for i in range(run.history.size() - 1, -1, -1):
		if int(run.history[i]["day"]) == 4:
			run.history[i]["verdict"] = "deny"  # the last file of shift 4
			break
	check(run.late_change_line() == "", "late change: a DENY on shift 4 -> no line")
	run.history = whole.filter(func(h: Dictionary) -> bool: return h["verdict"] != "deny")
	check(run.late_change_line() == "", "late change: never denied -> no line")
	run.history = whole
	run.flags["broadcast"] = true
	run.flags.erase("vents_opened")
	check(String(run.ending()["id"]) != "empty_tray" and run.late_change_line() == "", "late change: another ending -> no line")
	var bare := content.duplicate(true)
	(bare["endings"]["recap"] as Dictionary).erase("late_change")
	var b := ShiftSim.new(bare, 1)
	b.history = whole
	b.flags = {"vents_opened": true}
	b.scores["conscience"] = -20
	check(String(b.ending()["id"]) == "empty_tray" and b.late_change_line() == "" and b.recap().size() == 3, "late change: no late_change in data -> no line")


## The first seed whose shift-5 turn ends Empty Tray with the line.
func _late_change_seed() -> int:
	for s in 50:
		if _late_change_run(s, 5).late_change_line() != "":
			return s
	check(false, "late change: one of seeds 0-49 shows the line")
	return 0


## The line on the ending card, with everything else the recap can hold (the day-6 choice's flag line, Nell
## Lark's fate), for each set of payoffs: the card fits at both text sizes. One flag line at most: both flags
## are set by options of the same directive, so no run has both.
func _test_late_change_card() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	var cam: Dictionary = content["citizens"]["cameos"][0]
	var fits := true
	for option: String in ["comply", "refuse", "fudge"]:
		var sim := _late_change_run(_late_change_seed(), 5)
		for e: Dictionary in sim.directive_log:
			e["option"] = option  # the card's payoffs only; the ending was already earned
		var flag: String = {"comply": "", "refuse": "robot_has_code", "fudge": "code_copied"}[option]
		if flag != "":
			sim.flags[flag] = true
		if sim.cameo_fate_lines().is_empty():
			for h: Dictionary in sim.history:
				if h["verdict"] == "deny" and not bool(h["named"]):
					h["cameo"] = String(cam["id"])
					break
		check(sim.late_change_line() != "" and sim.recap().size() == 4 and sim.flag_recap().size() == (0 if flag == "" else 1) and sim.cameo_fate_lines().size() == 1, "late change (desk, %s): the recap holds all it can" % option)
		desk.sim = sim
		for large: bool in [false, true]:
			GameSettings.large_text = large
			desk._show_ending()
			for i in 3:
				await process_frame
			var t: RichTextLabel = desk._overlay_text
			var words := t.get_parsed_text()
			fits = _check_soft(desk._overlay.size.y <= 720.0 - 2.0 * desk.MARGIN + 0.5 and desk._overlay.get_global_rect().encloses(desk._ending_button.get_global_rect()) and desk._ending_button.get_global_rect().end.y <= 720.0 - desk.MARGIN + 0.5 and t.get_content_height() <= t.size.y + 0.5 and words.contains(sim.late_change_line()), "late change (desk, %s, large %s): card %.0f px, text %.0f of %.0f, sizes %s" % [option, large, desk._overlay.size.y, t.get_content_height(), t.size.y, _ending_sizes(desk)]) and fits
			if not large:
				check(desk._roll_text.size.y >= 100.0, "late change (desk, %s): the roll call keeps its room (%.0f px)" % [option, desk._roll_text.size.y])
	# Back to normal size on an open card, then a shorter ending: the list gets its full room again.
	GameSettings.large_text = false
	desk._apply_settings()
	for i in 3:
		await process_frame
	check(desk._overlay.size.y <= 720.0 - 2.0 * desk.MARGIN + 0.5, "late change (desk): the card still fits after large text is turned off")
	desk.sim = play(9, "approve_all", _all("comply"), true)
	desk._show_ending()
	for i in 3:
		await process_frame
	check(desk._roll_text.custom_minimum_size.y == desk.ROLL_MIN_H, "late change (desk): a shorter ending gives the roll call its room back")
	check(fits, "late change (desk): the fullest Empty Tray card fits at both text sizes, the line on it")
	GameSettings.large_text = false
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	await process_frame
	frame.queue_free()
	await process_frame


# ---------- plausible players (Milestone 4, Endings tuning) ----------

## The sweeps above use perfect, single-minded bots. These six play like people (tests/plausible_player.gd:
## misread files, uneven curiosity, mixed directives, their own line for "too few years") and each must still
## reach the ending that fits them on a solid share of runs. Floors sit under the rates measured 2026-12-15 over 1000 seeds.
func _test_plausible_players() -> void:
	const SEEDS := 200
	const PLAYER_SEED := 5000  # offset, so a player's dice never mirror the sim's
	var floors := {  # ending id: minimum runs of SEEDS (measured share of 1000 runs)
		"whistleblower": 175,  # 94%: the rest looked into the Glass fewer than twice (Dead Air)
		"caretaker": 175,  # 96%
		"dead_air": 195,  # 100%
		"empty_tray": 130,  # 75%: the rest kept enough conscience to end Caretaker
		"rubber_stamp": 95,  # 58%: the rest keep compliance >= 0 and earn the seat
		"model_employee": 195,  # 100%
		"empty_desk": 165,  # B1.1b (2026-12-23): 90% (179 of 200): the rest slipped often enough to live to shift 7
	}
	for e: Dictionary in content["endings"]["endings"]:
		var id := String(e["id"])
		if not bool(e.get("in_slice", false)):
			continue
		var key := "plausible_" + id
		check(PlausiblePlayer.PERSONAS.has(key) and floors.has(id), "plausible players: in-slice ending %s has a persona and a floor" % id)
		if not PlausiblePlayer.PERSONAS.has(key) or not floors.has(id):
			continue
		var persona: Dictionary = PlausiblePlayer.PERSONAS[key]
		check((persona["directives"] as Array).size() == SLICE_DAYS, "plausible players: %s answers every shift's directive" % key)
		var hits := 0
		var slips := 0
		var unknown := 0
		var plans := {}
		for s in SEEDS:
			var r: Dictionary = PlausiblePlayer.run(content, s, persona, PLAYER_SEED + s)
			hits += 1 if String(r["ending"]) == id else 0
			slips += int(r["slips"])
			unknown += int(r["unknown"])
			plans[str(r["directives"])] = true
		check(hits >= int(floors[id]), "plausible players: %s reaches %s on >= %d of %d seeds (got %d)" % [key, id, floors[id], SEEDS, hits])
		check(unknown == 0, "plausible players: every directive option %s picks exists (%d do not)" % [key, unknown])
		check(slips >= SEEDS, "plausible players: %s misreads at least one file a run on average (got %d in %d runs)" % [key, slips, SEEDS])
		check(plans.size() > 1, "plausible players: %s does not answer every run alike (%d plans)" % [key, plans.size()])
		print("  measured: %s -> %s on %d of %d seeds" % [key, id, hits, SEEDS])  # for docs/DAILY.md
	# Caring is what earns Caretaker: the same clerk who never weighs years gets there far less often.
	var careless: Dictionary = (PlausiblePlayer.PERSONAS["plausible_caretaker"] as Dictionary).duplicate(true)
	careless["cares_from"] = 0
	var kind_hits := 0
	var careless_hits := 0
	var spared := 0
	for s in SEEDS:
		var kind: Dictionary = PlausiblePlayer.run(content, s, PlausiblePlayer.PERSONAS["plausible_caretaker"], PLAYER_SEED + s)
		spared += int(kind["spared"])
		kind_hits += 1 if String(kind["ending"]) == "caretaker" else 0
		careless_hits += 1 if String(PlausiblePlayer.run(content, s, careless, PLAYER_SEED + s)["ending"]) == "caretaker" else 0
	check(spared > 0, "plausible players: the caretaker spares files the rules allow (got %d)" % spared)
	check(careless_hits * 2 < kind_hits, "plausible players: without caring, the same clerk reaches Caretaker less than half as often (%d vs %d of %d)" % [careless_hits, kind_hits, SEEDS])
	print("  measured: plausible_caretaker without caring -> caretaker on %d of %d seeds" % [careless_hits, SEEDS])
	# Looking is what earns Whistleblower: the same clerk who never peeks broadcasts something nobody can read.
	var blind: Dictionary = (PlausiblePlayer.PERSONAS["plausible_whistleblower"] as Dictionary).duplicate(true)
	blind["peek"] = 0.0
	var blind_air := 0
	for s in SEEDS:
		blind_air += 1 if String(PlausiblePlayer.run(content, s, blind, PLAYER_SEED + s)["ending"]) == "dead_air" else 0
	check(blind_air == SEEDS, "plausible players: without looking into the Glass, the same clerk always ends Dead Air (%d of %d)" % [blind_air, SEEDS])
	# Same seeds, same run (a failure above can be replayed).
	var again: Dictionary = PlausiblePlayer.PERSONAS["plausible_caretaker"]
	check(PlausiblePlayer.run(content, 3, again, 9) == PlausiblePlayer.run(content, 3, again, 9), "plausible players: a run repeats exactly for the same seeds")


# ---------- boot smoke ----------

func _test_boot() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	check(packed != null, "main scene loads")
	if packed == null:
		return
	var desk := packed.instantiate()
	root.add_child(desk)
	for i in 30:
		await process_frame
	check(desk.get("sim") != null, "desk starts a run")
	check(int(desk.sim.day) == 1, "desk opens on shift 1")
	desk.queue_free()
	await process_frame


# ---------- citations ----------

func _first_case_with(sim: ShiftSim, verdict: String) -> Dictionary:
	for c in sim.cases:
		if Rules.correct_verdict(c, sim.shift["rules"]) == verdict:
			return c
	return {}


func _test_citations() -> void:
	var slip: Dictionary = content["shifts"].get("citation_slip", {})
	for k in ["title", "rule_prefix", "wrongful_denial", "footer", "file_label", "summary_label"]:
		check(String(slip.get(k, "")) != "", "citation_slip has %s" % k)
	# Search seeds for a day-1 shift that has both a deny case and an approve case.
	var sim: ShiftSim = null
	for sd in range(1, 200):
		var s := ShiftSim.new(content, sd)
		s.start_shift()
		if not _first_case_with(s, "deny").is_empty() and not _first_case_with(s, "approve").is_empty():
			sim = s
			break
	check(sim != null, "a seed gives a shift with both deny and approve cases")
	if sim == null:
		return
	var deny_case := _first_case_with(sim, "deny")
	var ok_case := _first_case_with(sim, "approve")
	var right := sim.decide(ok_case, "approve")
	check(not bool(right["cited"]), "correct verdict is not cited")
	check(sim.citation(right).is_empty(), "correct verdict has no citation slip")
	var wrong_ok := sim.decide(deny_case, "approve")
	check(bool(wrong_ok["cited"]), "wrong approval is cited")
	check(wrong_ok["broken"] == Rules.broken_rules(deny_case, sim.shift["rules"]), "wrong approval records broken rules")
	var slip_a := sim.citation(wrong_ok)
	check(slip_a.get("title", "") == slip["title"], "citation slip has its title")
	check(slip_a.get("name", "") == deny_case["name"], "citation slip names the citizen")
	var rule_text := ""
	for r in sim.shift["rules"]:
		if r["id"] == wrong_ok["broken"][0]:
			rule_text = r["text"]
	check(slip_a["lines"].size() == wrong_ok["broken"].size(), "one citation line per broken rule")
	check(String(slip_a["lines"][0]).contains(rule_text), "citation names the broken rule's text")
	var wrong_deny := sim.decide(ok_case, "deny")
	check(bool(wrong_deny["cited"]) and wrong_deny["broken"].is_empty(), "wrong denial is cited with no broken rule")
	check(sim.citation(wrong_deny)["lines"] == [slip["wrongful_denial"]], "wrong denial cites the wrongful-denial line")
	check(sim.citations_on_day(1) == 2, "citations counted per day")
	check(sim.citations_on_day(2) == 0, "no citations on a day not played")


func _test_desk_citation() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	check(packed != null, "main scene loads for the citation test")
	if packed == null:
		return
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk._begin_cases()
	check(not desk._citation.visible, "citation slip hidden before any stamp")
	var c: Dictionary = desk.sim.cases[0]
	var correct := Rules.correct_verdict(c, desk.sim.shift["rules"])
	desk._stamp("deny" if correct == "approve" else "approve")
	check(desk._citation.visible, "citation slip shows after a wrong stamp")
	check(String(desk._citation_text.text).contains(String(c["name"])), "citation slip says which file it is about")
	check(String(desk._citation_text.text).contains(String(content["shifts"]["citation_slip"]["title"])), "citation slip shows its title")
	var c2: Dictionary = desk.sim.cases[1]
	desk._stamp(Rules.correct_verdict(c2, desk.sim.shift["rules"]))
	check(not desk._citation.visible, "citation slip clears after a correct stamp")
	while desk.case_index < desk.sim.cases.size() - 1:
		desk._stamp(Rules.correct_verdict(desk.sim.cases[desk.case_index], desk.sim.shift["rules"]))
	var last: Dictionary = desk.sim.cases[desk.case_index]
	desk._stamp("deny" if Rules.correct_verdict(last, desk.sim.shift["rules"]) == "approve" else "approve")
	_last_beat(desk)  # MIGRATED (Direction B1.5c)
	var title := String(content["shifts"]["citation_slip"]["title"])
	# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card() (the displayed card text: BBCode stripped, escapes undone; the needle holds no BBCode, so "shows" now means the player can read it); same comparison.
	check(desk.shown_card().contains(title), "last file's citation is repeated on the directive card")
	var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
	desk._directive_chosen(d["options"][0]["id"])
	# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card() (the displayed card text: BBCode stripped, escapes undone; the needle holds no BBCode, so "shows" now means the player can read it); same comparison.
	check(desk.shown_card().contains("%s: 2" % content["shifts"]["citation_slip"]["summary_label"]), "shift summary counts citations")
	check(not desk._citation.visible, "citation slip hidden on the summary")
	desk._show_intro()
	check(not desk._citation.visible, "citation slip hidden on the next shift's intro")
	desk.queue_free()
	await process_frame


# ---------- shift 1 tutorial ----------

func _test_tutorial_data() -> void:
	check(String(content["shifts"].get("intro_line", "")) != "", "shifts.json has a shared intro_line")
	var s1 := Content.shift_for_day(content, 1)
	check(s1.get("rules", []).size() == 1, "shift 1 teaches exactly one rule")
	check(String(s1.get("welcome", "")) != "", "shift 1 has a Board welcome")
	var hints: Array = s1.get("hints", [])
	check(hints.size() == 2, "shift 1 hints the first two files")
	var field := String(s1["rules"][0]["field"]) if s1.get("rules", []).size() > 0 else ""
	# hints.size() == 2 mirrors the backlog item ("a hint on the first two files").
	var rule_value := str(int(s1["rules"][0]["value"])) if s1.get("rules", []).size() > 0 else ""
	for h in hints:
		check(String(h).to_lower().contains(field), "shift 1 hint names the rule's field (%s)" % field)
		var has_digit := false
		for ch in String(h):
			if ch >= "0" and ch <= "9":
				has_digit = true
		check(not has_digit or String(h).contains(rule_value), "a shift 1 hint that quotes a number quotes the rule's value (%s)" % rule_value)
	# Stricter than "only shift 1 has hints" (friction fix 4): hints on exactly shift 1 and the first
	# heartbeat shift, a welcome only on shift 1; any other shift with either fails.
	var hb_day := _first_heartbeat_day()
	check(hb_day > 1, "a later shift starts the heartbeat (day %d)" % hb_day)
	for s in content["shifts"]["shifts"]:
		var d := int(s["day"])
		var has_hints: bool = not s.get("hints", []).is_empty()
		check(has_hints == (d == 1 or d == hb_day), "hints only on shift 1 and the first heartbeat shift (day %d)" % d)
		if d > 1:
			check(String(s.get("welcome", "")) == "", "only shift 1 has a welcome (day %d)" % d)
	var sim := ShiftSim.new(content, 7)
	sim.start_shift()
	check(sim.intro_line() == String(s1["welcome"]), "shift 1 intro uses the welcome")
	check(sim.hint_for(0) == String(hints[0]) and sim.hint_for(1) == String(hints[1]), "hint_for returns hints by file")
	check(sim.hint_for(2) == "" and sim.hint_for(-1) == "", "no hint past the tutorial files")
	sim.start_shift()
	check(sim.intro_line() == String(content["shifts"]["intro_line"]), "shift 2 intro uses the shared line")
	check(sim.hint_for(0) == "", "shift 2 has no hints")


func _test_desk_tutorial() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	var s1 := Content.shift_for_day(content, 1)
	var welcome_first := String(s1["welcome"]).split("\n")[0]
	# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card() (the displayed card text: BBCode stripped, escapes undone; the needle holds no BBCode, so "shows" now means the player can read it); same comparison.
	check(desk.shown_card().contains(welcome_first), "shift 1 intro card shows the Board welcome")
	await process_frame
	check(desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "shift 1 intro card fits without scrolling")
	desk._begin_cases()
	var hints: Array = s1["hints"]
	# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_file() (the displayed file text: BBCode stripped; the needle has no BBCode, so 'shows' now means the player can read it).
	check(desk.shown_file().contains(String(hints[0])), "file 1 shows its tutorial hint")
	desk._stamp(Rules.correct_verdict(desk.sim.cases[0], desk.sim.shift["rules"]))
	# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_file() (the displayed file text: BBCode stripped; the needle has no BBCode, so 'shows' now means the player can read it).
	check(desk.shown_file().contains(String(hints[1])), "file 2 shows its tutorial hint")
	desk._stamp(Rules.correct_verdict(desk.sim.cases[1], desk.sim.shift["rules"]))
	var label := String(content["shifts"]["hint_label"])
	# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_file() (the displayed file text: BBCode stripped; the needle has no BBCode, so 'shows' now means the player can read it).
	check(not desk.shown_file().contains(label + ":"), "file 3 has no hint")
	desk.queue_free()
	await process_frame


# ---------- keyboard shortcuts (Playtest by 6 Dec) ----------

## Plays a whole seeded run with keys only (A/D/G, Enter, 1 on directives) and checks it lands on
## exactly the same sim state as the pure-sim bot doing the same decisions.
func _test_desk_keys() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 4242)
	desk._show_intro()
	check(not desk.handle_key(KEY_A), "A does nothing while the intro card is up")
	check(desk.sim.history.is_empty(), "no stamp from A behind the intro card")
	check(not desk.handle_key(KEY_1), "number keys do nothing on a one-button card")
	check(desk.handle_key(KEY_ENTER) and not desk._overlay.visible, "Enter begins the shift")
	check(not desk.handle_key(KEY_ENTER), "Enter does nothing at the desk")
	check(not desk.handle_key(KEY_X), "unmapped keys do nothing")
	var keys_ok := true
	var days := 0
	var nights := 0
	while days < SLICE_DAYS:
		keys_ok = keys_ok and desk.handle_key(KEY_G)
		keys_ok = keys_ok and desk.sim.peeked_this_shift
		keys_ok = keys_ok and not desk.handle_key(KEY_G)
		while desk.case_index < desk.sim.cases.size():
			var c: Dictionary = desk.sim.cases[desk.case_index]
			var correct := Rules.correct_verdict(c, desk.sim.shift["rules"])
			var before: int = desk.sim.history.size()
			keys_ok = keys_ok and desk.handle_key(KEY_A if correct == "approve" else KEY_D)
			keys_ok = keys_ok and desk.sim.history.size() == before + 1
			keys_ok = keys_ok and String(desk.sim.history.back()["verdict"]) == correct
		keys_ok = keys_ok and not desk._overlay.visible and not desk.handle_key(KEY_1) and not desk.handle_key(KEY_ENTER)
		_last_beat(desk)  # MIGRATED (Direction B1.5c)
		keys_ok = keys_ok and desk._overlay.visible
		keys_ok = keys_ok and not desk.handle_key(KEY_A)
		keys_ok = keys_ok and not desk.handle_key(KEY_ENTER)
		keys_ok = keys_ok and not desk.handle_key(KEY_4)
		await process_frame
		var card_w: float = desk._overlay.size.x - 48.0
		keys_ok = keys_ok and _check_soft(desk._overlay_buttons.get_combined_minimum_size().x <= card_w, "day %d directive buttons fit the card width" % (days + 1))
		keys_ok = keys_ok and _check_soft(desk._overlay.get_combined_minimum_size().y <= desk._overlay.offset_bottom - desk._overlay.offset_top, "day %d directive card keeps its size (no growth off-centre)" % (days + 1))
		var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
		keys_ok = keys_ok and _check_soft(String(d["options"][0]["id"]) == "comply", "day %d: key 1 is 'comply' (the bot below assumes it)" % (days + 1))
		keys_ok = keys_ok and desk.handle_key(KEY_1 if days % 2 == 0 else KEY_KP_1)
		days += 1
		if days < SLICE_DAYS:
			keys_ok = keys_ok and desk.handle_key(KEY_KP_ENTER)
			if not desk.sim.night_options().is_empty():  # MIGRATED (Direction B2.2a): the night card, home by key 2
				nights += 1
				keys_ok = keys_ok and not desk.handle_key(KEY_ENTER) and int(desk.sim.day) == days
				keys_ok = keys_ok and desk.handle_key(KEY_2 if days % 2 == 0 else KEY_KP_2)
				desk._answered_at = -9999.0  # the double-click guard, _test_desk_night
				keys_ok = keys_ok and desk.handle_key(KEY_KP_ENTER)
			keys_ok = keys_ok and int(desk.sim.day) == days + 1
			keys_ok = keys_ok and desk.handle_key(KEY_ENTER) and not desk._overlay.visible
	check(keys_ok, "keys alone play all 7 shifts (G once per shift, A/D stamp, 1 / numpad 1 picks, Enter continues)")
	check(nights == 4, "keys: a night to choose after shifts 2, 3, 5 and 6 (4 is worked through; got %d)" % nights)
	var bot := play(4242, "correct", ["comply", "comply", "comply", "comply", "comply", "comply", "comply"], true, "home")
	check(desk.sim.scores == bot.scores, "keyboard run ends with the same scores as the same choices made via sim calls")
	check(desk.sim.history.size() == bot.history.size(), "keyboard run logs the same number of decisions")
	check(desk.sim.is_finished(), "keyboard run reaches the end of the slice")
	_test_key_events(desk)
	check(desk.handle_key(KEY_ENTER), "Enter clocks out")
	# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card() (the displayed card text: BBCode stripped, escapes undone; the needle holds no BBCode, so "shows" now means the player can read it); same comparison.
	check(desk.shown_card().contains(String(desk.sim.ending()["title"])), "Enter shows the ending")
	_skip_reveal(desk)  # Ending polish (a): the first Enter on the ending card skips its reveal
	check(desk.handle_key(KEY_ENTER) and int(desk.sim.day) == 1 and desk.sim.history.is_empty(), "Enter starts over on the ending card")
	desk.queue_free()
	await process_frame


## Prints why a soft check failed, returns the condition (the caller folds it into one check).
func _check_soft(cond: bool, name: String) -> bool:
	if not cond:
		printerr("  detail: " + name)
	return cond


func _key_event(keycode: Key, echo := false, ctrl := false) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = keycode
	e.physical_keycode = keycode
	e.pressed = true
	e.echo = echo
	e.ctrl_pressed = ctrl
	return e


## The real input path (_unhandled_key_input): echo and Ctrl combos are ignored. Runs on the
## final summary card (one button: Clock out), so a press would change the card text.
func _test_key_events(desk: Node) -> void:
	var before := String(desk._overlay_text.text)
	desk._unhandled_key_input(_key_event(KEY_ENTER, true))
	check(String(desk._overlay_text.text) == before, "a held (echo) Enter does not press")
	desk._unhandled_key_input(_key_event(KEY_ENTER, false, true))
	check(String(desk._overlay_text.text) == before, "Ctrl+Enter does not press")
	var desk_sim: ShiftSim = desk.sim
	var probe := ShiftSim.new(Content.load_all(), 7)
	desk.sim = probe
	desk._show_intro()
	desk._begin_cases()
	desk._unhandled_key_input(_key_event(KEY_D, false, true))
	check(probe.history.is_empty(), "Ctrl+D does not stamp")
	desk._unhandled_key_input(_key_event(KEY_D))
	check(probe.history.size() == 1 and String(probe.history[0]["verdict"]) == "deny", "a real D key event stamps deny")
	desk.sim = desk_sim
	desk._show_summary()
	desk._overlay.visible = true


# ---------- UI polish: stamps, slide-in, margins (Playtest by 6 Dec) ----------

## Waits until every feel animation (slam + hold + slide away, delayed slide in) is over.
func _settle() -> void:
	await create_timer(0.9).timeout


## B2.6a (suite time): the stamped file's count-down and its leaving, `secs` later. real = wait that long on the clock;
## else both tweens are stepped by exactly `secs`, so a count that needs longer still fails.
func _tick_by(desk: Control, secs: float, real: bool) -> void:
	if real:
		await create_timer(secs).timeout
		await process_frame  # timers fire before tweens: after one slow frame (building a music phrase takes ~70 ms) the tick is still a step behind
		return
	for t: Tween in [desk._tick_tween, desk._ghost_tween]:
		if t and t.is_valid():
			t.custom_step(secs)
	await process_frame  # let deferred work and a self-leaving concluded file go on, as the wait did


## Direction B1.5c: a shift's last stamped file gets its beat before the directive card. Runs that beat out at once, on
## the desk's own tween, so the card is up as it was before; does nothing when no beat is on.
func _last_beat(desk: Control) -> void:
	if desk.case_index >= desk.sim.cases.size() and not desk._overlay.visible and desk._ghost_tween and desk._ghost_tween.is_valid():
		desk._ghost_tween.custom_step(10.0)


func _test_desk_polish() -> void:
	var probe := ShiftSim.new(Content.load_all().duplicate(true), 1)
	check(probe.stamp_mark("approve") != "" and probe.stamp_mark("deny") != "", "sim: both stamp marks are set")
	probe.content["shifts"].erase("stamp_marks")
	check(probe.stamp_mark("deny") == "DENY", "sim: stamp mark falls back to the verdict when data is missing")
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	# Fixture: shift 1 has only 4 files since the balance pass; the rapid-stamp check below needs
	# 1 + 3 stamps with a file still left, so this desk's copy of the data keeps 6 files on shift 1.
	var polish_content: Dictionary = Content.load_all().duplicate(true)
	for s: Dictionary in polish_content["shifts"]["shifts"]:
		if int(s["day"]) == 1:
			s["cases"] = maxi(int(s["cases"]), 6)
	desk.sim = ShiftSim.new(polish_content, 4242)
	desk._show_intro()
	check(String(desk.sim.stamp_mark("approve")) == String(content["shifts"]["stamp_marks"]["approve"]) and String(desk.sim.stamp_mark("deny")) == String(content["shifts"]["stamp_marks"]["deny"]), "stamp marks come from data/shifts.json")
	for b: Button in [desk._approve, desk._deny]:
		check(b.get_combined_minimum_size().x >= 220.0 and b.get_combined_minimum_size().y >= 64.0, "%s stamp button is large (>= 220x64)" % b.text)
		check(b.get_theme_font_size("font_size") >= 24, "%s stamp button has large text" % b.text)
	check(desk._overlay.get_theme_stylebox("panel").content_margin_left == float(desk.MARGIN), "overlay card padding uses the shared margin")
	desk._begin_cases()
	check(desk._file_card.position.x > 0.0 and desk._file_card.modulate.a < 1.0, "first file slides in on Begin")
	await _settle()
	check(desk._file_card.position == Vector2.ZERO and is_equal_approx(desk._file_card.modulate.a, 1.0), "file card comes to rest in place, fully visible")
	var fits := true
	var c0: Dictionary = desk.sim.cases[0]
	var verdict := Rules.correct_verdict(c0, desk.sim.shift["rules"])
	desk._stamp(verdict)
	check(desk._file_ghost.visible and String(desk._ghost_text.text).contains(String(c0["name"])), "stamped file stays on screen as a ghost")
	check(String(desk._stamp_mark.text) == desk.sim.stamp_mark(verdict), "ghost carries the verdict's stamp mark")
	await process_frame
	await process_frame
	check(not is_zero_approx(desk._stamp_mark.rotation), "stamp mark keeps its tilt after layout")
	var mark_centre: Vector2 = desk._stamp_mark.get_global_rect().get_center()
	check(desk._file_ghost.get_global_rect().has_point(mark_centre), "stamp mark sits on the stamped file")
	# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_file() (displayed file text; the name holds no "[" so raw and displayed agree, a name hidden in a tag no longer passes); same comparison.
	check(not String(desk.sim.cases[1]["name"]).contains("["), "test data: case name holds no '[' (so the displayed-text match below is never looser than the raw one)")
	check(desk.shown_file().contains(String(desk.sim.cases[1]["name"])), "next file is ready at once (sim is not delayed)")
	check(desk._file_card.position.x > 0.0, "next file slides in after a stamp")
	if desk._ageing:  # MIGRATED (Direction B1.5, 2026-12-25): a named citizen's file rests while her face ages
		await create_timer(desk.AGE_TIME).timeout
	await _settle()
	check(not desk._file_ghost.visible, "ghost is gone after the stamp animation")
	check(desk._file_card.position == Vector2.ZERO and is_equal_approx(desk._file_card.modulate.a, 1.0), "next file rests in place after the stamp animation")
	check(is_equal_approx(desk._approve.scale.x, 1.0) and is_equal_approx(desk._deny.scale.x, 1.0), "stamp buttons spring back to full size")
	fits = fits and _check_soft(desk._file_text.get_content_height() <= desk._file_text.size.y, "file 2 text fits its card")
	# Fast stamping: three stamps in one frame must not leave the card stranded mid-slide.
	var before: int = desk.sim.history.size()
	for i in 3:
		desk._stamp(Rules.correct_verdict(desk.sim.cases[desk.case_index], desk.sim.shift["rules"]))
	check(desk.sim.history.size() == before + 3, "rapid stamps all reach the sim")
	await _settle()
	check(desk._file_card.position == Vector2.ZERO and is_equal_approx(desk._file_card.modulate.a, 1.0) and not desk._file_ghost.visible, "rapid stamps settle cleanly")
	# Every file of every shift fits its card at the default window size, hint included.
	for day in SLICE_DAYS:
		while desk.case_index < desk.sim.cases.size():
			await process_frame
			fits = fits and _check_soft(desk._file_text.get_content_height() <= desk._file_text.size.y, "day %d file %d text fits its card" % [desk.sim.day, desk.case_index + 1])
			# Stamp wrongly so the citation slip shows and squeezes the next card (worst case).
			var right := Rules.correct_verdict(desk.sim.cases[desk.case_index], desk.sim.shift["rules"])
			desk._stamp("deny" if right == "approve" else "approve")
		_last_beat(desk)  # MIGRATED (Direction B1.5c)
		if day == 0:
			check(is_equal_approx(desk._file_card.modulate.a, 0.0), "desk is empty behind the directive card")
		var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
		desk._directive_chosen(d["options"][0]["id"])
		if not desk.sim.is_finished():
			desk._show_intro()
			desk._begin_cases()
	check(fits, "every file's text fits its card without scrolling, citation slip showing (1280x720)")
	await _settle()
	check(is_equal_approx(desk._file_card.modulate.a, 0.0) and not desk._file_ghost.visible, "desk is empty and still at the end of the run")
	desk._show_ending()
	_skip_reveal(desk)  # Ending polish (a): the first press skips the reveal
	desk._overlay_buttons.get_child(0).pressed.emit()
	desk._begin_cases()
	await _settle()
	check(desk._file_card.position == Vector2.ZERO and is_equal_approx(desk._file_card.modulate.a, 1.0) and not desk._file_ghost.visible, "after Start over the first file rests in place, no ghost")
	desk.queue_free()
	await process_frame


# ---------- start screen ----------

func _test_title_shapes() -> void:
	for sz: Vector2 in [Vector2(1280, 720), Vector2(1920, 1080), Vector2(1280, 1000)]:
		var shapes := TitleScreen.dome_shapes(sz)
		var names := {}
		var inside := true
		var pastel := true
		for s: Dictionary in shapes:
			names[s["name"]] = true
			check(s["points"].size() >= 3, "start screen shape %s is a polygon" % s["name"])
			for p: Vector2 in s["points"]:
				inside = inside and p.x >= -0.01 and p.y >= -0.01 and p.x <= sz.x + 0.01 and p.y <= sz.y + 0.01
			var col: Color = s["color"]
			pastel = pastel and col.get_luminance() > 0.6
		check(inside, "start screen shapes stay on a %dx%d screen" % [sz.x, sz.y])
		check(pastel, "start screen shapes are pastel (light) at %dx%d" % [sz.x, sz.y])
		for n in ["sky", "ground", "tower", "dome", "rim"]:
			check(names.has(n), "start screen draws the %s at %dx%d" % [n, sz.x, sz.y])
	var a := TitleScreen.dome_shapes(Vector2(1280, 720))
	var b := TitleScreen.dome_shapes(Vector2(1280, 720))
	check(a.size() == b.size() and a[3]["points"] == b[3]["points"], "start screen art is deterministic")


func _test_title_screen() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	var ts: TitleScreen = desk._title_screen
	var txt: Dictionary = content["shifts"]["title_screen"]
	check(ts != null and ts.is_open and ts.visible, "game opens on the start screen")
	check(is_equal_approx(ts.modulate.a, 1.0), "start screen covers the desk from the first frame (no intro card showing through)")
	for k in ["name", "begin", "quit"]:
		check(String(txt.get(k, "")) != "", "data/shifts.json title_screen has %s" % k)
	# A standalone screen: the desk's own would really quit the test run.
	var lone := TitleScreen.new()
	lone.setup(txt, true)
	var quits := [0]
	lone.quit_pressed.connect(func(): quits[0] += 1)
	lone.quit_button.pressed.emit()
	check(quits[0] == 1, "Quit button emits quit_pressed")
	lone.free()
	check(ts.get_index() == desk.get_child_count() - 1, "start screen sits over the desk and its cards")
	check(ts.title_label.text == String(txt["name"]), "start screen shows the title from data")
	check(String(ts.begin_button.text).begins_with(String(txt["begin"])) and ts.quit_button.text == String(txt["quit"]), "Begin and Quit labels come from data")
	check(ts.quit_button.visible == not OS.has_feature("web"), "Quit shows on desktop, hidden on the web")
	check(ts.mouse_filter == Control.MOUSE_FILTER_STOP, "start screen blocks clicks to the desk")
	check(ts.art.get_child_count() == TitleScreen.dome_shapes(Vector2.ONE).size(), "one Polygon2D per dome shape")
	check(ts.title_label.get_combined_minimum_size().x <= ts.size.x, "title fits the screen width")
	# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card(); non-empty displayed text implies non-empty raw text (stricter).
	check(not desk.shown_card().is_empty() and desk._overlay.visible and int(desk.sim.day) == 1, "shift 1 intro card waits under the start screen")
	check(not desk.handle_key(KEY_A) and not desk.handle_key(KEY_D) and not desk.handle_key(KEY_G) and not desk.handle_key(KEY_1), "desk keys do nothing on the start screen")
	check(desk.sim.history.is_empty() and not desk.sim.peeked_this_shift, "no stamp or peek behind the start screen")
	check(desk.handle_key(KEY_ENTER) and not ts.is_open, "Enter presses Begin")
	var all_ignore := true
	var stack: Array[Node] = [ts]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Control:
			all_ignore = all_ignore and (n as Control).mouse_filter == Control.MOUSE_FILTER_IGNORE
		stack.append_array(n.get_children())
	check(all_ignore, "closed start screen lets clicks through at once (every control ignores the mouse)")
	check(desk._overlay.visible and not desk.sim.history.size(), "Begin reveals the shift 1 intro card (no shift skipped)")
	check(desk.handle_key(KEY_ENTER) and not desk._overlay.visible, "next Enter begins the shift")
	check(desk.handle_key(KEY_ENTER) == false, "Enter on the desk does not reopen anything")
	await _settle()
	check(not ts.visible, "start screen is gone after its fade")
	desk.queue_free()
	await process_frame
	# Mouse path: the Begin button closes it too.
	var desk2 := packed.instantiate()
	root.add_child(desk2)
	await process_frame
	desk2._title_screen.begin_button.pressed.emit()
	check(not desk2._title_screen.is_open and desk2._overlay.visible, "Begin button closes the start screen onto the intro card")
	desk2._show_ending()
	desk2._overlay_buttons.get_child(0).pressed.emit()
	check(not desk2._title_screen.is_open and desk2._overlay.visible and int(desk2.sim.day) == 1, "Start over goes to shift 1's intro, not back to the start screen")
	desk2.queue_free()
	await process_frame


# ---------- Mira's portrait ----------

func _test_mira_sim() -> void:
	var sim := ShiftSim.new(content, 7)
	check(is_zero_approx(sim.named_wear("mira")), "Mira starts unworn")
	check(is_zero_approx(sim.named_wear("nobody")) and sim.named_glass_line("nobody") == "", "unknown citizen: no wear, no Glass line")
	var named: Dictionary = content["citizens"]["named"][0]
	var lines: Array = (named.get("glass_after_approval", []) as Array) + [named.get("glass_death", "")]  # 2c-ii migration: the death line moved to its own key; the list keeps it last
	check(lines.size() >= 3, "Mira has at least 3 Glass lines (fresh to worn)")
	var digit := RegEx.create_from_string("[0-9]")
	for l: String in lines:
		check(l.contains("{name}") and digit.search(l) == null, "Glass line names her and shows no number: %s" % l.left(30))
	check(sim.named_glass_line("mira").begins_with(String(named["name"])), "Glass line fills in her name")
	# The Glass is only called "the Glass" once calibration says so: lines use the current label.
	var glass_labels := {}
	for lvl: Dictionary in content["calibration"]["levels"]:
		glass_labels[String(lvl["labels"]["glass"])] = true
	var probe := ShiftSim.new(content, 7)
	var label_ok := true
	for d in SLICE_DAYS:
		probe.start_shift()
		var own := String(probe.labels()["glass"])
		for w_years: float in [22.0, 15.0, 8.0, 0.0]:
			probe.named_years["mira"] = w_years
			var l := probe.named_glass_line("mira")
			label_ok = label_ok and not l.contains("{") and not l.contains("the The")
			for other: String in glass_labels:
				if other != own and not own.contains(other):
					label_ok = label_ok and not l.contains(other)
	check(label_ok, "Mira's Glass lines use the current Glass label on every day (never 'the Glass' too early)")
	var first := sim.named_glass_line("mira")
	var last_wear := 0.0
	var monotonic := true
	for d in SLICE_DAYS:
		sim.start_shift()
		for c in sim.cases:
			var before := sim.named_wear("mira")
			sim.decide(c, "deny" if c["named"] and d == 0 else "approve")
			if c["named"]:
				if d == 0:
					check(is_equal_approx(sim.named_wear("mira"), before), "denying Mira does not age her")
				monotonic = monotonic and sim.named_wear("mira") >= last_wear
				last_wear = sim.named_wear("mira")
		sim.end_shift()
	check(monotonic and last_wear > 0.0 and last_wear <= 1.0, "approving Mira wears her down, within 0..1")
	check(sim.named_glass_line("mira") != first, "the Glass line changes as she wears")
	var heavy := play(7, "approve_all", ["comply", "comply", "comply", "comply", "comply", "comply", "comply"], false)
	check(heavy.named_glass_line("mira") == String(lines.back()).replace("{name}", String(named["name"])).replace("{glass}", heavy.glass_noun()), "approving everything can reach her last, most worn line by day 7")
	sim.named_years["mira"] = 0.0
	check(is_equal_approx(sim.named_wear("mira"), 1.0) and sim.named_glass_line("mira") == String(lines.back()).replace("{name}", String(named["name"])).replace("{glass}", sim.glass_noun()), "all years spent: fully worn, last line")


func _test_portrait_shapes() -> void:
	var sz := Vector2(110, 132)
	var n := CitizenPortrait.portrait_shapes(0.0, sz).size()
	var inside := true
	var polys := true
	for w: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var shapes := CitizenPortrait.portrait_shapes(w, sz)
		check(shapes.size() == n, "portrait has the same shapes at wear %.2f" % w)
		for s: Dictionary in shapes:
			polys = polys and s["points"].size() >= 3 and not Geometry2D.triangulate_polygon(s["points"]).is_empty()
			for p: Vector2 in s["points"]:
				inside = inside and p.x >= -0.01 and p.y >= -0.01 and p.x <= sz.x + 0.01 and p.y <= sz.y + 0.01
	check(polys, "every portrait shape is a drawable polygon")
	check(inside, "portrait shapes stay inside the portrait")
	var lum := -1.0
	var whitening := true
	for w: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var l := CitizenPortrait.hair_colour(w).get_luminance()
		whitening = whitening and l > lum
		lum = l
	check(whitening, "her hair lightens steadily as she wears (dark, grey, white)")
	var young := CitizenPortrait.portrait_shapes(0.0, sz)
	var old := CitizenPortrait.portrait_shapes(1.0, sz)
	var blush_young := 0.0
	var blush_old := 1.0
	var lines_young := 0.0
	var lines_old := 0.0
	for i in n:
		if young[i]["name"] == "blush":
			blush_young = young[i]["color"].a
			blush_old = old[i]["color"].a
		if young[i]["name"] == "line":
			lines_young += young[i]["color"].a
			lines_old += old[i]["color"].a
	check(blush_young > 0.3 and is_zero_approx(blush_old), "blush fades as she wears")
	check(is_zero_approx(lines_young) and lines_old > 3.0, "no lines at first, lines when worn")
	var a := CitizenPortrait.portrait_shapes(0.4, sz)
	var b := CitizenPortrait.portrait_shapes(0.4, sz)
	var same := a.size() == b.size()
	for i in mini(a.size(), b.size()):
		same = same and a[i]["name"] == b[i]["name"] and a[i]["points"] == b[i]["points"] and a[i]["color"] == b[i]["color"]
	check(same, "portrait is deterministic (every shape, points and colour)")


func _test_desk_mira() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 4242)
	desk._show_intro()
	desk._begin_cases()
	check(not desk._glass_portrait.visible, "no portrait in the Glass at shift start")
	var ok_files := true
	var seen := false
	while desk.case_index < desk.sim.cases.size():
		var c: Dictionary = desk.sim.cases[desk.case_index]
		ok_files = ok_files and desk._file_portrait.visible == bool(c["named"])
		if c["named"]:
			seen = true
			check(is_equal_approx(desk._file_portrait.wear, desk.sim.named_wear("mira")), "Mira's file portrait shows her current wear")
			await process_frame
			var pr: Rect2 = desk._file_portrait.get_global_rect()
			check(desk._file_card.get_global_rect().encloses(pr) and pr.size.x >= 100.0, "her portrait sits inside the file card")
			check(not pr.intersects(desk._file_text.get_global_rect()), "her portrait does not cover the file text")
			var before: float = desk._file_portrait.wear
			desk._stamp("approve")
			# MIGRATED (Direction B1.5, 2026-12-25): the face on the file is the pre-stamp one as the stamp comes down, then ages (was: never).
			check(desk._ghost_portrait.visible and is_equal_approx(desk._ghost_portrait.shown, before), "stamped Mira file shows her pre-stamp face as the stamp comes down")
			check(desk._glass_portrait.visible and is_equal_approx(desk._glass_portrait.wear, desk.sim.named_wear("mira")) and desk.sim.named_wear("mira") > before, "after approval the Glass shows her, more worn")
			# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_glass(); same comparison.
			check(desk.shown_glass() == desk.sim.named_glass_line("mira"), "Glass text after approving her comes from data")
			await process_frame
			check(not desk._glass_portrait.get_global_rect().intersects(desk._glass_text.get_global_rect()), "Glass words sit clear of her portrait")
		else:
			desk._stamp(Rules.correct_verdict(c, desk.sim.shift["rules"]))
			check(not desk._ghost_portrait.visible, "a stranger's stamped file shows no portrait")
	check(seen and ok_files, "only Mira's file shows a portrait")
	_last_beat(desk)
	desk._directive_chosen(Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))["options"][0]["id"])
	desk._show_intro()
	# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_glass(); same comparison.
	check(not desk._glass_portrait.visible and not desk.shown_glass().contains("Mira"), "next shift: the Glass is quiet again")
	desk._glass_btn.pressed.emit()
	check(not desk._glass_portrait.visible, "peeking shows the city, not her portrait")
	desk.queue_free()
	await process_frame


# ---------- calibration UI (Playtest by 6 Dec) ----------

func _test_calibration_sim() -> void:
	check(String(content["shifts"].get("calibration_notice", "")) != "", "calibration_notice text is in data")
	var sim := ShiftSim.new(Content.load_all(), 7)
	var ok := true
	var any_change_days := 0
	var prev_id := "none"
	for d in SLICE_DAYS:
		sim.start_shift()
		var changes := sim.calibration_changes()
		var old_l := Content.labels_for(content, prev_id)
		var new_l := sim.labels()
		var expected := 0
		for k: String in new_l:
			if String(old_l.get(k, new_l[k])) != String(new_l[k]):
				expected += 1
		if sim.day == 1:
			expected = 0
		ok = ok and _check_soft(changes.size() == expected, "day %d: one change per differing label" % sim.day)
		ok = ok and _check_soft(changes.is_empty() == (sim.day == 1 or sim.calibration_id() == prev_id), "day %d: changes only when the level changes" % sim.day)
		for ch: Dictionary in changes:
			ok = ok and _check_soft(String(old_l[ch["key"]]) == ch["old"] and String(new_l[ch["key"]]) == ch["new"] and ch["old"] != ch["new"], "day %d %s: old/new match calibration.json" % [sim.day, ch["key"]])
		if not changes.is_empty():
			any_change_days += 1
		prev_id = sim.calibration_id()
	check(ok, "calibration_changes matches calibration.json on every day")
	check(any_change_days == _calibration_change_days() and any_change_days > 0, "calibration_changes is non-empty exactly on the shift starts whose level changes in data")
	var s2 := ShiftSim.new(Content.load_all(), 7)
	for d in 5:
		s2.start_shift()
	var has_credits := false
	for ch: Dictionary in s2.calibration_changes():
		has_credits = has_credits or (ch["key"] == "currency" and ch["old"] == "Comfort Credits" and ch["new"] == "Years")
	check(has_credits, "day 5 crosses out Comfort Credits for Years")


## Days 2..7 whose calibration level differs from the day before, counted from data/shifts.json.
func _calibration_change_days() -> int:
	var n := 0
	for d in range(2, SLICE_DAYS + 1):
		if String(Content.shift_for_day(content, d).get("calibration", "none")) != String(Content.shift_for_day(content, d - 1).get("calibration", "none")):
			n += 1
	return n


func _test_desk_recalibration() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 99)
	var ok := true
	var shown := 0
	for d in SLICE_DAYS:
		desk._show_intro()
		await process_frame
		var changes: Array[Dictionary] = desk.sim.calibration_changes()
		var box: VBoxContainer = desk._recal_box
		ok = ok and _check_soft(box.visible == not changes.is_empty(), "day %d: recalibration block shows only on a level change" % desk.sim.day)
		ok = ok and _check_soft(desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "day %d: intro text fits without scrolling" % desk.sim.day)
		ok = ok and _check_soft(desk._overlay.get_combined_minimum_size().y <= desk.OVERLAY_SIZE.y, "day %d: intro card keeps its size" % desk.sim.day)
		# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_glass(); same comparison.
		ok = ok and _check_soft(not String(desk._glass_btn.text).contains("the The") and not desk.shown_glass().contains("the The"), "day %d: Glass button and quiet text read naturally" % desk.sim.day)
		if not changes.is_empty():
			shown += 1
			ok = ok and _check_soft(box.get_child_count() == changes.size() + 1, "day %d: notice + one row per change" % desk.sim.day)
			var row0: HBoxContainer = box.get_child(1)
			var new0: Label = row0.get_child(2)
			ok = ok and _check_soft(new0.visible_ratio == 0.0, "day %d: new word starts untyped" % desk.sim.day)
			desk._recal_tween.custom_step(30.0)
			for i in changes.size():
				var row: HBoxContainer = box.get_child(i + 1)
				var old_l: Label = row.get_child(0)
				var strike: ColorRect = old_l.get_child(0)
				var new_l: Label = row.get_child(2)
				ok = ok and _check_soft(old_l.text == changes[i]["old"] and new_l.text == changes[i]["new"], "day %d row %d: old and new labels" % [desk.sim.day, i])
				ok = ok and _check_soft(new_l.visible_ratio == 1.0 and strike.size.x >= old_l.size.x, "day %d row %d: struck through and fully typed after the animation" % [desk.sim.day, i])
				ok = ok and _check_soft(row.get_combined_minimum_size().x <= desk.OVERLAY_SIZE.x - 2.0 * desk.MARGIN, "day %d row %d: fits the card width" % [desk.sim.day, i])
		# Enter mid-animation still begins the shift; the block goes with the card.
		ok = ok and _check_soft(desk.handle_key(KEY_ENTER) and not desk._overlay.visible and not desk._recal_box.visible, "day %d: Enter begins the shift and hides the block" % desk.sim.day)
		while desk.case_index < desk.sim.cases.size():
			desk._stamp(Rules.correct_verdict(desk.sim.cases[desk.case_index], desk.sim.shift["rules"]))
		_last_beat(desk)  # MIGRATED (Direction B1.5c)
		ok = ok and _check_soft(not desk._recal_box.visible, "day %d: no recalibration block on the directive card" % desk.sim.day)
		desk._directive_chosen(Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))["options"][0]["id"])
		ok = ok and _check_soft(not desk._recal_box.visible, "day %d: no recalibration block on the summary" % desk.sim.day)
	check(ok, "intro card recalibration: shows, animates, fits and hides on every shift")
	check(shown == _calibration_change_days(), "recalibration block played on every shift start whose level changes")
	desk.queue_free()
	await process_frame


# ---------- heartbeat on the price (Playtest by 6 Dec) ----------

func _level_index(id: String) -> int:
	var levels: Array = content["calibration"]["levels"]
	for i in levels.size():
		if levels[i]["id"] == id:
			return i
	return -1


func _test_heartbeat_sim() -> void:
	var hb: Dictionary = content["calibration"].get("heartbeat", {})
	var from_i := _level_index(String(hb.get("from_level", "")))
	check(from_i >= 0, "heartbeat.from_level names a calibration level")
	check(float(hb.get("bpm_base", 0)) > 0.0 and float(hb.get("bpm_max", 0)) >= float(hb.get("bpm_base", 0)) and int(hb.get("beats", 0)) > 0, "heartbeat numbers are sane")
	var sim := ShiftSim.new(Content.load_all(), 11)
	var ok := true
	var active_days := 0
	for d in SLICE_DAYS:
		sim.start_shift()
		var want := _level_index(sim.calibration_id()) >= from_i
		ok = ok and _check_soft(sim.heartbeat_active() == want, "day %d: heartbeat active only from %s" % [sim.day, hb.get("from_level")])
		if want:
			active_days += 1
			var prev := 0.0
			var costs: Array[float] = []
			for r: Dictionary in content["requests"]["requests"]:
				costs.append(float(r["years_cost"]))
			costs.sort()
			for c in costs:
				var bpm := sim.heartbeat_bpm(c)
				ok = ok and _check_soft(bpm >= float(hb["bpm_base"]) and bpm <= float(hb["bpm_max"]) and bpm >= prev, "day %d: bpm in range and never slower for a dearer request" % sim.day)
				prev = bpm
			ok = ok and _check_soft(sim.heartbeat_bpm(costs.back()) > sim.heartbeat_bpm(costs.front()), "day %d: the dearest request beats faster than the cheapest" % sim.day)
		else:
			ok = ok and _check_soft(sim.heartbeat_bpm(5.0) == 0.0, "day %d: no heartbeat before calibration" % sim.day)
	check(ok, "heartbeat_active / heartbeat_bpm follow data/calibration.json on every day")
	check(active_days > 0 and active_days < SLICE_DAYS, "the heartbeat arrives mid-week, not from shift 1")
	var smp := Heartbeat.beat_samples(Heartbeat.MIX_RATE, 60.0, 3)
	check(smp.size() == int(3.0 * Heartbeat.MIX_RATE), "beat_samples length = beats * period")
	var peak := 0.0
	var tail := 0.0
	for i in smp.size():
		peak = maxf(peak, absf(smp[i]))
		if fmod(float(i) / Heartbeat.MIX_RATE, 1.0) > 0.85:
			tail = maxf(tail, absf(smp[i]))
	check(peak > 0.5 and peak <= 1.0, "heartbeat is audible and never clips")
	check(tail < 0.01, "each beat ends in silence before the next lub")
	check(smp == Heartbeat.beat_samples(Heartbeat.MIX_RATE, 60.0, 3), "beat_samples is deterministic")
	check(Heartbeat.beat_samples(Heartbeat.MIX_RATE, 0.0, 3).is_empty() and Heartbeat.beat_samples(Heartbeat.MIX_RATE, 80.0, 0).is_empty(), "no samples for 0 bpm or 0 beats")


func _test_desk_heartbeat() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 31)
	var hbeat: Heartbeat = desk._heartbeat
	var ok := true
	var heard_days := 0
	for d in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		var active: bool = desk.sim.heartbeat_active()
		var c: Dictionary = desk.sim.cases[desk.case_index]
		var has_link := String(desk._file_text.text).contains("[url=price]")
		ok = ok and _check_soft(has_link == active, "day %d: price is a link only once the heartbeat is active" % desk.sim.day)
		var before := hbeat.plays
		hbeat._process(60.0)  # let any earlier heartbeat finish
		desk._file_text.meta_hover_started.emit("price")
		if active:
			heard_days += 1
			ok = ok and _check_soft(hbeat.plays == before + 1 and is_equal_approx(hbeat.last_bpm, desk.sim.heartbeat_bpm(float(c["request"]["years_cost"]))), "day %d: hovering the price beats at the request's bpm" % desk.sim.day)
			ok = ok and _check_soft(not desk._inspect_price("price") and hbeat.plays == before + 1, "day %d: a second hover while beating does not stack" % desk.sim.day)
			hbeat._process(60.0)
			ok = ok and _check_soft(not hbeat.is_beating(), "day %d: the heartbeat stops by itself" % desk.sim.day)
			desk._file_text.meta_clicked.emit("price")
			ok = ok and _check_soft(hbeat.plays == before + 2, "day %d: clicking the price plays it again" % desk.sim.day)
			ok = ok and _check_soft(not desk._inspect_price("other"), "day %d: other links do not beat" % desk.sim.day)
			# Stamping cuts the old file's heartbeat; the next price beats at its own pace.
			# Since "Mira reaches more players" (2026-12-06) the rules-follower's day-7 approval of Mira kills
			# her: then the flatline replaces the heartbeat (by design not cut by the next file), so that
			# stamp asserts the flatline instead and the next-price check waits for the next shift.
			var kills: bool = Rules.correct_verdict(c, desk.sim.shift["rules"]) == "approve" and desk.sim.approval_kills(c)
			desk._stamp(Rules.correct_verdict(c, desk.sim.shift["rules"]))
			if kills:
				ok = ok and _check_soft(hbeat.is_flatlining() and hbeat.flatlines >= 1, "day %d: a killing stamp swaps the heartbeat for the flatline" % desk.sim.day)
				if desk.case_index < desk.sim.cases.size():
					desk._file_text.meta_hover_started.emit("price")
					ok = ok and _check_soft(hbeat.is_flatlining(), "day %d: hovering the next price does not cut the flatline" % desk.sim.day)
			else:
				ok = ok and _check_soft(not hbeat.is_beating(), "day %d: stamping stops the old file's heartbeat" % desk.sim.day)
			if not kills and desk.case_index < desk.sim.cases.size():
				var c2: Dictionary = desk.sim.cases[desk.case_index]
				desk._file_text.meta_hover_started.emit("price")
				ok = ok and _check_soft(hbeat.plays == before + 3 and is_equal_approx(hbeat.last_bpm, desk.sim.heartbeat_bpm(float(c2["request"]["years_cost"]))), "day %d: the next price beats at its own bpm right away" % desk.sim.day)
		else:
			ok = ok and _check_soft(hbeat.plays == before and not desk._inspect_price("price"), "day %d: no heartbeat before calibration" % desk.sim.day)
		while desk.case_index < desk.sim.cases.size():
			desk._stamp(Rules.correct_verdict(desk.sim.cases[desk.case_index], desk.sim.shift["rules"]))
		if hbeat.is_flatlining():
			hbeat._process(60.0)  # MIGRATED (Direction B1.5c): the card lets a last death's flatline end by itself
		_last_beat(desk)  # MIGRATED (Direction B1.5c)
		ok = ok and _check_soft(not desk._inspect_price("price"), "day %d: no heartbeat once the files are done" % desk.sim.day)
		ok = ok and _check_soft(not hbeat.is_beating(), "day %d: the directive card silences the heartbeat" % desk.sim.day)
		desk._directive_chosen(Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))["options"][0]["id"])
	check(ok, "desk heartbeat: price link, hover and click, no stacking, silent before calibration")
	check(heard_days > 0, "the heartbeat was heard on at least one shift")
	desk.queue_free()
	await process_frame


## Reveal swap in place, slice 1 (2026-12-11, pillar 5; sim only): ShiftSim.reveal_from_level() names the
## level file 1 would wait at on a day whose labels change from heartbeat.from_level on (day 5 years, day 7
## truth), and the display functions take an explicit level without changing today's words. The desk swap
## itself is BLOCKED on 3 protected checks (see docs/BACKLOG.md).
func _test_reveal_swap() -> void:
	var content := Content.load_all()
	var sim := ShiftSim.new(content, 7)
	var froms := {}
	for d in SLICE_DAYS:
		sim.start_shift()
		froms[sim.day] = sim.reveal_from_level()
		for c: Dictionary in sim.cases:
			sim.decide(c, Rules.correct_verdict(c, sim.shift["rules"]))
		sim.choose_directive(Content.directive_by_id(content, String(sim.shift["directive"]))["options"][0]["id"])
		sim.end_shift()
	check(froms.get(5, "?") == "retired" and froms.get(7, "?") == "years", "reveal: day 5 waits at 'retired', day 7 at 'years' (got %s)" % str(froms))
	var others_empty := true
	for d: int in froms:
		if d != 5 and d != 7:
			others_empty = others_empty and String(froms[d]) == ""
	check(others_empty, "reveal: no other day waits at an old level")
	# Pure: an explicit level changes only the words, never today's.
	var level_ids: Array = []
	for lvl: Dictionary in content["calibration"]["levels"]:
		level_ids.append(String(lvl["id"]))
	var froms_known := true
	for d: int in froms:
		froms_known = froms_known and (String(froms[d]) == "" or level_ids.has(String(froms[d])))
	check(froms_known, "reveal: reveal_from_level() is '' or a real calibration level id")
	var s2 := ShiftSim.new(content, 7)
	for i in 5:
		s2.start_shift()
		if s2.day >= 5:
			break
		s2.end_shift()
	check(s2.day == 5, "reveal: reached day 5 (got %d)" % s2.day)
	var c5: Dictionary = s2.cases[0]
	check(s2.years_line(c5, -1.0, "retired").begins_with("Vitality ") and not s2.years_as_number("retired"), "reveal: years_line at 'retired' is pips under Vitality")
	check(s2.price_text(c5["request"], "retired") == "%d Comfort Credits" % int(c5["request"]["credits"]), "reveal: price_text at 'retired' is credits only")
	check(s2.years_line(c5).begins_with("Years left ") and s2.price_text(c5["request"]).contains(" Years ("), "reveal: today's words unchanged by the level argument")
	# Review 2026-12-12: pips_red honours the level (red rule before the number, never red at 'years').
	var red_rule_hit := false
	for c: Dictionary in s2.cases:
		var rule_red := float(c.get("years_left", 0.0)) - float(c["request"].get("years_cost", 0.0)) < ShiftSim.PROTECT_THRESHOLD_YEARS
		check(s2.pips_red(c, "retired") == rule_red and not s2.pips_red(c), "reveal: pips_red(case, 'retired') follows the red rule, today's (years) never red")
		red_rule_hit = red_rule_hit or rule_red
	check(red_rule_hit, "reveal: day 5 of seed 7 has at least one red-rule file (pips_red check not vacuous)")
	# Non-vacuous the other way: on a day whose own level is not 'years', the argument must switch to numbers.
	var s3 := ShiftSim.new(content, 7)
	s3.start_shift()
	var c1: Dictionary = s3.cases[0]
	check(not s3.years_as_number() and s3.years_as_number("years") and s3.years_line(c1, -1.0, "years").begins_with("Years left "), "reveal: on day 1 an explicit 'years' level shows the number")


## Winds the clerk's clock back to its start. For layout and wording tests that deny (or mis-stamp) their way
## through the week: since Direction B1.1b such a clerk dies before shift 7 and the desk stops stamping.
func _keep_clerk_alive(sim: ShiftSim) -> void:
	sim.scores["clock"] = float(ShiftSim.START_CLOCK)


## Reveal swap in place, desk half (2026-12-12): on the reveal days file 1 shows yesterday's words until the
## clerk touches it (card hover, price hover, or a stamp), then swaps in place; a stamp never lands under
## yesterday's words; later files and other days show today's; the touched flag resets every shift start.
func _desk_to_day(desk: Control, seed: int, target: int) -> void:
	desk.sim = ShiftSim.new(content, seed)
	desk._show_intro()
	while desk.sim.day < target:
		desk._begin_cases()
		_keep_clerk_alive(desk.sim)
		while desk.case_index < desk.sim.cases.size():
			if desk.sim.is_concluded(desk.sim.cases[desk.case_index]):
				desk._conclude_current()
			else:
				desk._stamp("deny")
		var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
		_last_beat(desk)
		desk._directive_chosen(d["options"][0]["id"])
		if desk.sim.day < target:
			desk._show_intro()


func _test_desk_reveal_swap() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	for target: int in [5, 7]:
		# 1) Untouched file 1 shows yesterday's words; a card hover swaps them in place to today's.
		_desk_to_day(desk, 7, target)
		check(desk.sim.day == target and desk.sim.reveal_from_level() != "", "reveal desk: reached reveal day %d (day %d)" % [target, desk.sim.day])
		desk._begin_cases()
		var c: Dictionary = desk.sim.cases[0]
		var lvl: String = desk.sim.reveal_from_level()
		var old_line: String = desk.sim.years_line(c, -1.0, lvl)
		var new_line: String = desk.sim.years_line(c)
		check(old_line != new_line, "reveal desk: day %d yesterday's and today's years lines differ" % target)
		check(desk.shown_years()["line"] == old_line and not desk.shown_file().contains(desk.sim.price_text(c["request"])) and desk.shown_file().contains("Price: " + desk.sim.price_text(c["request"], lvl)), "reveal desk: day %d untouched file 1 shows yesterday's years and price" % target)
		var portrait_before: bool = desk._file_portrait.visible
		var before_txt: String = desk.shown_file()
		check(not desk.is_swap_typing() and desk._file_text.visible_characters == -1, "reveal type-in: day %d the untouched file is fully shown, nothing typing" % target)
		desk._file_card.mouse_entered.emit()
		# Panel polish 12-13 run 1: only the swapped words type in; the file's head stays on the page.
		var after_txt: String = desk.shown_file()
		var sf: int = desk._swap_from
		check(desk.is_swap_typing(), "reveal type-in: day %d the swap types in" % target)
		check(sf > after_txt.find("Wellness") and sf < desk._file_text.get_total_character_count() and before_txt.substr(0, sf) == after_txt.substr(0, sf) and before_txt.substr(sf, 1) != after_txt.substr(sf, 1), "reveal type-in: day %d typing starts at the first swapped character (%d), name/age/wellness stay shown" % [target, sf])
		check(desk._file_text.visible_characters == sf and desk._file_text.get_total_character_count() == after_txt.length(), "reveal type-in: day %d the swapped words start hidden (%d shown); parsed text and visible characters count alike" % [target, desk._file_text.visible_characters])
		check(desk._file_text.visible_characters_behavior == TextServer.VC_CHARS_AFTER_SHAPING, "reveal type-in: the file text types in without re-wrapping lines")
		desk._file_text.meta_hover_started.emit("price")
		check(desk.is_swap_typing() and desk._swap_from == sf, "reveal type-in: day %d a price hover mid-type does not restart it" % target)
		desk._heartbeat.stop()
		check(desk.shown_years()["line"] == new_line and desk.shown_file().contains("Price: " + desk.sim.price_text(c["request"])), "reveal desk: day %d a card hover swaps file 1 to today's years and price in place" % target)
		check(desk.case_index == 0 and desk._file_portrait.visible == portrait_before, "reveal desk: the swap keeps the same file (no new card)")
		desk._file_card.mouse_entered.emit()
		check(desk.shown_years()["line"] == new_line, "reveal desk: a second hover keeps today's words")
		check(desk.is_swap_typing() and desk._swap_from == sf, "reveal type-in: day %d a second hover does not restart the typing" % target)
		desk._swap_tween.custom_step(GameSkin.RECAL_TYPE_PER_CHAR * 3.5)
		check(desk.is_swap_typing() and desk._file_text.visible_characters > sf, "reveal type-in: day %d mid-type when stamped (%d shown)" % [target, desk._file_text.visible_characters])
		desk._stamp("deny")
		check(not desk.is_swap_typing() and desk._file_text.visible_characters == -1 and desk.ghost_years()["line"] == new_line and desk._ghost_text.visible_characters == -1, "reveal type-in: day %d a stamp mid-type stops it; the departing file shows all today's words" % target)
		var c2: Dictionary = desk.sim.cases[1]
		check(desk.shown_years()["line"] == desk.sim.years_line(c2), "reveal desk: day %d file 2 shows today's words untouched" % target)
		# 2) Stamp hotkey with no hover: the stamp lands under today's words (the departing file reads today's).
		_desk_to_day(desk, 7, target)
		desk._begin_cases()
		c = desk.sim.cases[0]
		check(desk.shown_years()["line"] == old_line, "reveal desk: day %d Start over shows yesterday's words again (flag reset)" % target)
		var ev := InputEventKey.new()
		ev.keycode = desk.KEY_DENY
		ev.pressed = true
		desk._unhandled_key_input(ev)
		check(desk.case_index == 1 and desk.ghost_years()["line"] == new_line, "reveal desk: day %d a stamp hotkey with no hover lands under today's words (ghost '%s')" % [target, desk.ghost_years()["line"]])
		# 3) Price hover alone also swaps.
		_desk_to_day(desk, 7, target)
		desk._begin_cases()
		check(desk.shown_years()["line"] == old_line, "reveal desk: day %d untouched again before the price hover" % target)
		desk._file_text.meta_hover_started.emit("price")
		check(desk.shown_years()["line"] == new_line, "reveal desk: day %d hovering the price swaps the words" % target)
		check(desk.is_swap_typing(), "reveal type-in: day %d a price hover types the swap in too" % target)
		var swap_secs := minf(GameSkin.RECAL_TYPE_PER_CHAR * (desk._file_text.get_total_character_count() - desk._swap_from), desk.SWAP_TYPE_MAX)
		check(swap_secs > 0.0 and swap_secs <= desk.SWAP_TYPE_MAX and desk.SWAP_TYPE_MAX <= GameSkin.SEALED_TYPE_MAX, "reveal type-in: day %d the swap takes at most %.1f s" % [target, desk.SWAP_TYPE_MAX])
		desk._swap_tween.custom_step(swap_secs - 0.03)
		check(desk.is_swap_typing(), "reveal type-in: day %d still typing just before %.2f s" % [target, swap_secs])
		desk._swap_tween.custom_step(0.06)
		check(not desk.is_swap_typing() and desk._file_text.visible_characters == -1, "reveal type-in: day %d the swap ends fully shown by %.2f s" % [target, swap_secs])
		desk._heartbeat.stop()
		desk._file_touched = false  # re-arm (file 1 back at yesterday's words) for a Start over mid-type
		desk._show_case()
		desk._file_card.mouse_entered.emit()
		check(desk.is_swap_typing(), "reveal type-in: day %d typing again before Start over" % target)
		_desk_to_day(desk, 7, target)
		check(not desk.is_swap_typing() and desk._file_text.visible_characters == -1 and desk._swap_from == -1, "reveal type-in: day %d Start over stops the typing" % target)
		desk._begin_cases()
		desk._heartbeat.stop()
		# 4) The next shift starts untouched (flag reset at every shift start); no hover under the intro card.
		desk._file_touched = true
		desk._show_intro()
		check(not desk._file_touched, "reveal desk: every shift start resets the touched flag")
	# A hover while a card covers the desk is not a touch.
	_desk_to_day(desk, 7, 5)
	desk._file_card.mouse_entered.emit()
	check(not desk._file_touched, "reveal desk: a hover under the intro card is not a touch")
	desk._begin_cases()
	check(desk.shown_years()["line"] == desk.sim.years_line(desk.sim.cases[0], -1.0, desk.sim.reveal_from_level()), "reveal desk: after the intro the file still waits at yesterday's words")
	# Review 12-12 (code reviewer + QA): a pre-stamped (concluded) file 1 on a reveal day shows today's words,
	# so its mark never lands under yesterday's. Forced: Mira's file moved to slot 0 with her years spent.
	_desk_to_day(desk, 7, 5)
	var mi := -1
	for i in desk.sim.cases.size():
		if bool(desk.sim.cases[i]["named"]):
			mi = i
	check(mi >= 0, "reveal desk: day 5 has a named file to force pre-stamped")
	if mi >= 0:
		var mc: Dictionary = desk.sim.cases[mi]
		desk.sim.cases[mi] = desk.sim.cases[0]
		desk.sim.cases[0] = mc
		desk.sim.named_years[String(mc["citizen"])] = 0.0
		desk._begin_cases()
		check(desk.sim.is_concluded(mc) and desk.shown_years()["line"] == desk.sim.years_line(mc), "reveal desk: a pre-stamped file 1 shows today's words")
		desk._conclude_current()
		check(desk.case_index == 1 and desk.ghost_years()["line"] == desk.sim.years_line(mc), "reveal desk: a pre-stamped file 1 leaves under today's words")
	# Non-reveal day: file 1 shows today's words untouched.
	_desk_to_day(desk, 7, 6)
	desk._begin_cases()
	check(desk.sim.reveal_from_level() == "" and desk.shown_years()["line"] == desk.sim.years_line(desk.sim.cases[0]), "reveal desk: day 6 file 1 shows today's words untouched")
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame

## Web export check (2026-12-03): the preset the daily export uses, and the export staying out of
## the per-run suite. The export itself runs in tools/export_web.sh (daily only, may SKIP).
func _test_web_export_config() -> void:
	var cfg := ConfigFile.new()
	check(cfg.load("res://export_presets.cfg") == OK, "web: export_presets.cfg loads")
	var web_section := ""
	for section in cfg.get_sections():
		if not section.ends_with(".options") and String(cfg.get_value(section, "platform", "")) == "Web":
			web_section = section
	check(web_section != "", "web: a preset with platform Web exists")
	if web_section == "":
		return
	check(String(cfg.get_value(web_section, "name", "")) == "Web", "web: preset is named Web (export_web.sh exports by that name)")
	check(cfg.get_value(web_section + ".options", "variant/thread_support", true) == false,
		"web: no-threads variant (no cross-origin isolation needed; heartbeat uses stream playback)")
	var excl := String(cfg.get_value(web_section, "exclude_filter", ""))
	for d in ["build/*", "tools/*", "tests/*", "docs/*"]:
		check(excl.contains(d), "web: %s excluded from the pack" % d)
	check(String(cfg.get_value(web_section, "export_path", "")).begins_with("build/"), "web: exports into git-ignored build/")
	for f in ["res://tools/export_web.sh", "res://tools/web_smoke.py", "res://tools/fetch_web_templates.py"]:
		check(FileAccess.file_exists(f), "web: %s exists" % f)
	var test_sh := FileAccess.get_file_as_string("res://tools/test.sh")
	check(test_sh != "" and not test_sh.contains("export_web"), "web: the export is not part of tools/test.sh (daily only)")
	var script := FileAccess.get_file_as_string("res://tools/export_web.sh")
	check(script.contains("exit 77") and script.contains("SKIP:"), "web: missing templates SKIP loudly (exit 77)")
	check(script.contains("timeout 300 \"$GODOT\" --headless --path . --import"), "web: the import step runs under a timeout")
	check(script.contains("--export-release") and script.contains("timeout 300 \"$GODOT\" --headless --path . --export-release"),
		"web: the release export runs under a timeout (never hangs)")
	check(script.contains("--export-debug"), "web: the smoke check uses a debug export (release hides GDScript errors)")
	check(script.contains("did not give a Godot version"), "web: a broken GODOT binary FAILS instead of skipping")
	var ignore := FileAccess.get_file_as_string("res://.gitignore")
	check(ignore.contains("build/"), "web: build/ is git-ignored")


## Debug web builds print "[smoke] ..." lines that tools/web_smoke.py parses; the two must agree,
## and everywhere else (these headless tests, release builds) the trace stays silent.
func _test_smoke_trace() -> void:
	check(not SmokeTrace.enabled(), "smoke trace: off outside debug web builds")
	check(SmokeTrace.say("shift 1 calibration none heartbeat false") == "", "smoke trace: say() prints nothing here")
	var py := FileAccess.get_file_as_string("res://tools/web_smoke.py")
	check(py.contains('SMOKE = "%s"' % SmokeTrace.PREFIX), "smoke trace: web_smoke.py uses SmokeTrace.PREFIX")
	var desk_src := FileAccess.get_file_as_string("res://scripts/ui/desk.gd")
	var hb_src := FileAccess.get_file_as_string("res://scripts/ui/heartbeat.gd")
	# Each event: the GDScript format string, and the words the Python regex expects.
	var events: Array[PackedStringArray] = [
		PackedStringArray([desk_src, "shift %d calibration %s heartbeat %s", "shift (\\d+) calibration (\\w+) heartbeat (true|false)"]),
		PackedStringArray([desk_src, "file %d/%d slot %d %d %d %d viewport %d %d", "file (\\d+)/(\\d+) slot (-?\\d+) (-?\\d+) (\\d+) (\\d+) viewport (\\d+) (\\d+)"]),
		PackedStringArray([desk_src, "price bpm %d beats %d via %s", "price bpm (\\d+) beats (\\d+) via (hover|click)"]),
		PackedStringArray([hb_src, "heartbeat done pushed %d of %d frames", "heartbeat done pushed (\\d+) of (\\d+) frames"]),
	]
	for e in events:
		check(e[0].contains(e[1]), "smoke trace: game prints '%s'" % e[1])
		check(py.contains(e[2]), "smoke trace: web_smoke.py parses '%s'" % e[2])
	check(desk_src.contains('meta_clicked.connect(_inspect_price.bind("click"))'), "smoke trace: a click is traced as a click")


## The stamp sound's smoke line (2026-12-05): StampSound prints it when a stamp plays out, and
## tools/web_smoke.py parses it and fails unless one stamp pushed every frame.
func _test_smoke_trace_stamp() -> void:
	var py := FileAccess.get_file_as_string("res://tools/web_smoke.py")
	var ss_src := FileAccess.get_file_as_string("res://scripts/ui/stamp_sound.gd")
	check(ss_src.contains('SmokeTrace.say("stamp done pushed %d of %d frames"'), "smoke trace: StampSound prints 'stamp done pushed %d of %d frames'")
	check(py.contains("stamp done pushed (\\d+) of (\\d+) frames"), "smoke trace: web_smoke.py parses the stamp line")
	check(py.contains("d[0] == d[1]") and py.contains("_stamp_check(logs[stamp_at:], problems)") and py.contains("_wait_for(page, logs, RE_STAMP, stamp_at, 5)"), "smoke trace: web_smoke.py fails unless a stamp pushed every frame")
	check(ss_src.contains("func _finished("), "smoke trace: StampSound prints from its own _finished")


## The ending's smoke lines (Playtest #2 build, 2026-12-08): debug web builds print "ending <id> dead <n>
## reveal <s>" when the ending card opens and "ending revealed" when its reveal is over; tools/web_smoke.py
## key-plays to the card, waits for the reveal and presses Enter to start over.
func _test_smoke_trace_ending() -> void:
	var py := FileAccess.get_file_as_string("res://tools/web_smoke.py")
	var desk_src := FileAccess.get_file_as_string("res://scripts/ui/desk.gd")
	var ending_fn := desk_src.get_slice("func _show_ending(", 1).get_slice("\nfunc ", 0)
	check(ending_fn.contains('SmokeTrace.say("ending %s dead %d reveal %.1f"'), "smoke trace: the ending card prints 'ending <id> dead <n> reveal <s>'")
	var reveal_fn := desk_src.get_slice("func _add_reveal(", 1).get_slice("\nfunc ", 0)
	var last_line := reveal_fn.strip_edges().get_slice("\n", reveal_fn.strip_edges().get_slice_count("\n") - 1)
	check(last_line.contains("SmokeTrace.say") and last_line.contains('"ending revealed"'), "smoke trace: 'ending revealed' is the reveal's last step")
	check(py.contains("ending (\\w+) dead (\\d+) reveal ([\\d.]+)") and py.contains("ending revealed"), "smoke trace: web_smoke.py parses both ending lines")
	check(py.contains("_ending_check(page, logs, problems, out_dir)") and py.contains('again.group(1) != "1"'), "smoke trace: web_smoke.py plays to the ending and checks Start over")
	var ending_ids: Array[String] = []
	for e in content["endings"]["endings"]:
		ending_ids.append(String(e["id"]))
		check(RegEx.create_from_string("^\\w+$").search(String(e["id"])) != null, "smoke trace: ending id '%s' matches web_smoke.py's (\\w+)" % e["id"])
	check(ending_ids.size() >= 4, "smoke trace: every ending id checked")


## The settings and drawn-art part of the web smoke (2026-12-16): the desk prints its settings whenever it applies
## them and, once, where the switches and the drawn art are; tools/web_smoke.py clicks, reloads and compares.
func _test_smoke_trace_settings() -> void:
	var py := FileAccess.get_file_as_string("res://tools/web_smoke.py")
	var desk_src := FileAccess.get_file_as_string("res://scripts/ui/desk.gd")
	var apply_fn := desk_src.get_slice("func _apply_settings(", 1).get_slice("\nfunc ", 0)
	check(apply_fn.contains('SmokeTrace.say("settings muted %s still %s large %s" % [GameSettings.muted, still, GameSettings.large_text])'),
		"smoke trace: applying the settings prints them")
	check(py.contains("settings muted (true|false) still (true|false) large (true|false)"), "smoke trace: web_smoke.py parses the settings line")
	var places_fn := desk_src.get_slice("func _trace_places(", 1).get_slice("\nfunc ", 0)
	check(places_fn.contains('SmokeTrace.say("place %s %d %d %d %d viewport %d %d"'), "smoke trace: the desk prints its places")
	check(py.contains("place (\\w+) (-?\\d+) (-?\\d+) (\\d+) (\\d+) viewport (\\d+) (\\d+)"), "smoke trace: web_smoke.py parses a place line")
	check(desk_src.contains("if SmokeTrace.enabled():\n\t\t_trace_places()"), "smoke trace: places are traced in debug web builds only")
	for place in ["sound", "motion", "text", "city", "window", "lamp"]:
		check(places_fn.contains('"%s": ' % place), "smoke trace: the desk traces the place '%s'" % place)
		check(py.get_slice("\nPLACES = (", 1).get_slice(")", 0).contains('"%s"' % place), "smoke trace: web_smoke.py needs the place '%s'" % place)
	var keys := (load("res://scripts/ui/desk.gd") as GDScript).get_script_constant_map()
	check(py.contains('SWITCHES = (("sound", "%s"), ("motion", "%s"), ("text", "%s"))' % [OS.get_keycode_string(keys["KEY_SOUND"]).to_lower(),
		OS.get_keycode_string(keys["KEY_MOTION"]).to_lower(), OS.get_keycode_string(keys["KEY_TEXT"]).to_lower()]), "smoke trace: web_smoke.py presses the settings keys")
	check(py.contains("_settings_check(page, logs, problems, out_dir)") and py.contains("page.reload()"), "smoke trace: web_smoke.py checks the settings after a reload")
	check(py.contains("_art_check(page, places, art_before, problems, out_dir)"), "smoke trace: web_smoke.py checks the drawn art")
	# The file timer (Direction B1.3c): off while the smoke plays by keys, then one file left alone on a real browser's clock.
	check(apply_fn.contains('SmokeTrace.say("timer %s" % GameSettings.timer_mode)') and py.contains("timer (normal|x2|off)"), "smoke trace: the timer setting is printed and parsed")
	check(desk_src.contains('SmokeTrace.say("file %d approved itself" % (case_index + 1))') and py.contains("file (\\d+) approved itself"), "smoke trace: a file that approves itself is printed and parsed")
	check(py.contains('TIMER_KEY = "%s"' % OS.get_keycode_string(keys["KEY_TIMER"]).to_lower()) and py.contains("_timer_check(page, logs, problems, out_dir)"), "smoke trace: web_smoke.py presses the timer key and waits a file out")


# ---------- first-tester friction fixes, slice 1 (Playtest by 6 Dec) ----------

## The first day whose calibration level makes the price beat (data-driven), or -1.
func _first_heartbeat_day() -> int:
	var sim := ShiftSim.new(content, 1)
	for d in SLICE_DAYS:
		sim.start_shift()
		if sim.heartbeat_active():
			return sim.day
	return -1


func _test_friction_fixes() -> void:
	var sim := ShiftSim.new(content, 5)
	var friendly := String(content["calibration"]["levels"][0]["labels"]["currency"])
	var req := {"credits": 90, "years_cost": 3.0}
	var credit_rule_days := 0
	for d in SLICE_DAYS:
		sim.start_shift()
		var p := sim.price_text(req)
		var cur := String(sim.labels()["currency"])
		check(p.contains("90 " + friendly), "day %d: the price always shows its %s" % [sim.day, friendly])
		if cur != friendly:
			check(p.begins_with("3.0 " + cur), "day %d: the renamed currency comes first (%s)" % [sim.day, p])
		else:
			check(p == "90 " + friendly, "day %d: before calibration the price is credits only" % sim.day)
		# (1) any rule on credits must be checkable from what the price shows.
		for r: Dictionary in sim.shift["rules"]:
			if String(r["field"]) == "credits":
				credit_rule_days += 1
				check(String(r["text"]).contains(friendly) and p.contains("90 " + friendly), "day %d: a credits rule names the unit the price still shows" % sim.day)
	check(credit_rule_days >= 2, "credit rules are tested on at least two shifts")
	# (2) one currency name everywhere in directives.
	for dv: Dictionary in content["directives"]["directives"]:
		check(not String(dv["text"]).contains("Comfort Units"), "directive %s says Comfort Credits, not Units" % dv["id"])
	# (3) every level has a Glass peek line; the 'retired' one hints, it does not state the twist.
	for lv: Dictionary in content["calibration"]["levels"]:
		check(String(lv.get("glass_peek", "")) != "", "calibration level %s has a glass_peek line" % lv["id"])
	var retired := ShiftSim.new(content, 5)
	for d in SLICE_DAYS:
		retired.start_shift()
		if retired.calibration_id() == "retired":
			break
	check(retired.calibration_id() == "retired", "some shift reaches the 'retired' level")
	var line := retired.glass_peek_line().to_lower()
	var twist := RegEx.create_from_string("\\b(dead|die[sd]?|comes? back|never return)\\b")
	check(line != "" and twist.search(line) == null, "the 'retired' Glass peek does not state the twist")
	# (4) the first heartbeat shift points at the price on its first file only.
	var hb := ShiftSim.new(content, 5)
	var hb_day := _first_heartbeat_day()
	for d in hb_day:
		hb.start_shift()
	check(hb.hint_for(0).to_lower().contains("price"), "first heartbeat shift: file 1 hint points at the price")
	check(hb.hint_for(1) == "", "first heartbeat shift: only file 1 has a hint")


func _test_desk_friction() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 17)
	var hb_day := _first_heartbeat_day()
	var label := String(content["shifts"]["hint_label"])
	var friendly := String(content["calibration"]["levels"][0]["labels"]["currency"])
	var ok := true
	for d in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		var day: int = desk.sim.day
		var req: Dictionary = desk.sim.cases[0]["request"]
		# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_file() (the displayed file text: BBCode stripped; the needle has no BBCode, so 'shows' now means the player can read it).
		var shown: String = desk.shown_file()
		ok = ok and _check_soft(shown.contains("%d %s" % [int(req["credits"]), friendly]), "day %d: the file shows the price in %s" % [day, friendly])
		if day == hb_day:
			ok = ok and _check_soft(shown.contains(label + ": " + desk.sim.hint_for(0)), "day %d: file 1 shows the price tip" % day)
			desk._stamp(Rules.correct_verdict(desk.sim.cases[0], desk.sim.shift["rules"]))
			# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_file() (the displayed file text: BBCode stripped; the needle has no BBCode, so 'shows' now means the player can read it).
			ok = ok and _check_soft(not desk.shown_file().contains(label + ":"), "day %d: file 2 has no tip" % day)
		desk._peek()
		# The line from data, exactly; on a carried-over line with its "Yesterday: " cue in front (Glass carry-over clarity, 2026-12-04).
		# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_glass(); same comparison.
		ok = ok and _check_soft(desk.shown_glass() == desk.sim.glass_yesterday_cue("approved") + desk.sim.glass_peek_line(), "day %d: peeking shows the level's Glass line" % day)
		while desk.case_index < desk.sim.cases.size():
			desk._stamp(Rules.correct_verdict(desk.sim.cases[desk.case_index], desk.sim.shift["rules"]))
		_last_beat(desk)
		desk._directive_chosen(Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))["options"][0]["id"])
	check(ok, "desk friction fixes: credits always readable, price tip on the first heartbeat file, Glass peek from data")
	desk.queue_free()
	await process_frame


## Friction fixes slice 2 (2026-12-03): shift 1 always deals a file to deny (data min_deny), and
## cutting a heartbeat short prints no engine ERROR.
func _test_friction_slice2() -> void:
	var s1 := Content.shift_for_day(content, 1)
	check(int(s1.get("min_deny", 0)) >= 1, "shift 1 has min_deny >= 1 in data")
	var seeds := 400
	var short := 0
	var mira_ok := true
	var size_ok := true
	for sd in range(1, seeds + 1):
		var sim := ShiftSim.new(content, sd)
		sim.start_shift()
		size_ok = size_ok and sim.cases.size() == int(s1["cases"])
		var denies := 0
		var named := 0
		for c: Dictionary in sim.cases:
			if Rules.correct_verdict(c, sim.shift["rules"]) == "deny":
				denies += 1
			if bool(c["named"]):
				named += 1
		if denies < int(s1["min_deny"]):
			short += 1
		mira_ok = mira_ok and named == 1
	check(short == 0, "shift 1 deals at least min_deny files to deny on all %d seeds (%d short)" % [seeds, short])
	check(mira_ok and size_ok, "shift 1 still deals 4 files with Mira exactly once on every seed")
	# Deterministic: same seed, same files.
	var a := ShiftSim.new(content, 77)
	var b := ShiftSim.new(content, 77)
	a.start_shift()
	b.start_shift()
	check(JSON.stringify(a.cases) == JSON.stringify(b.cases), "min_deny dealing is deterministic per seed")
	# Without min_deny the dealing is untouched; with it, a shift that already has a deny is unchanged.
	var plain := content.duplicate(true)
	for sh: Dictionary in plain["shifts"]["shifts"]:
		sh.erase("min_deny")
	var same_when_has_deny := true
	var changed := 0
	for sd in range(1, 101):
		var p := ShiftSim.new(plain, sd)
		var m := ShiftSim.new(content, sd)
		p.start_shift()
		m.start_shift()
		var had := false
		for c: Dictionary in p.cases:
			had = had or Rules.correct_verdict(c, p.shift["rules"]) == "deny"
		if had:
			same_when_has_deny = same_when_has_deny and JSON.stringify(p.cases) == JSON.stringify(m.cases)
		else:
			changed += 1
	check(same_when_has_deny, "min_deny never re-deals a shift that already has a file to deny")
	check(changed > 0, "some seeds needed a re-deal (the check above is not vacuous)")
	# An impossible ask terminates: more denials than unnamed files.
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var many := CaseGen.make_cases(content, 1, 3, rng, {}, s1["rules"], 99)
	check(many.size() == 3, "min_deny larger than the files available still terminates")
	# Every shift that sets min_deny gets at least that many files to deny (seeded sweep).
	var under := 0
	for sd in range(1, 101):
		var sw := ShiftSim.new(content, sd)
		for d in SLICE_DAYS:
			sw.start_shift()
			var need := int(sw.shift.get("min_deny", 0))
			var got := 0
			for c: Dictionary in sw.cases:
				if Rules.correct_verdict(c, sw.shift["rules"]) == "deny":
					got += 1
			if got < need:
				under += 1
	check(under == 0, "every shift with min_deny deals at least that many denials over 100 seeds x 7 shifts")


func _test_heartbeat_restart() -> void:
	var hb := Heartbeat.new()
	root.add_child(hb)
	await process_frame
	check(hb.play(90.0, 3) and hb._player.playing, "heartbeat: play starts the player")
	hb.stop()
	check(not hb._player.playing and not hb.is_beating(), "heartbeat: stop() mid-beat stops the player (never clears an active buffer)")
	check(hb.play(80.0, 2) and hb._player.playing and hb.plays == 2, "heartbeat: plays again right after a stop")
	hb.queue_free()
	await process_frame
	# A child Godot runs play/stop mid-beat and must print no engine ERROR.
	var out := []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "res://tests/heartbeat_stderr.gd"], out, true)
	var text := "\n".join(out)
	check(code == 0 and text.contains("HEARTBEAT_STDERR_DONE"), "heartbeat child process ran (exit %d)" % code)
	var errs := RegEx.create_from_string("(?m)^(ERROR|SCRIPT ERROR)")
	check(errs.search(text) == null, "heartbeat: cutting a beat short prints no engine ERROR")
	# Sounds cut short are freed by the mixer once the child waits EXIT_SETTLE_S before quitting.
	check(not text.contains("leaked"), "sound: stopped playbacks are freed before exit (no ObjectDB leak)")


# ---------- ending recap (friction fixes slice 3, 2026-12-03) ----------

func _all(choice: String) -> Array:
	var a := []
	for i in SLICE_DAYS:
		a.append(choice)
	return a


func _test_ending_recap() -> void:
	var rc: Dictionary = content["endings"].get("recap", {})
	check(not rc.is_empty() and String(rc.get("files", "")) != "" and String(rc.get("directives", "")) != "", "data/endings.json has a recap block with files and directives lines")
	var fate: Dictionary = rc.get("named_fate", {})
	check((fate.get("by_wear", []) as Array).size() >= 2 and String(fate.get("gone", "")) != "", "recap.named_fate has >= 2 wear lines and a gone line")
	# Counts: files over the whole run, directives refused of answered.
	var s := play(5, "rules", _all("refuse"), false)
	var lines := s.recap()
	# 2c-ii migration (logged): the named fate moved from the recap to under her roll-call line, said once.
	check(lines.size() == 2 and s.roll_call()["fates"] == [s.named_fate_line("mira")] and s.named_fate_line("mira") != "", "recap: files line, directives line; each named citizen's fate is in the roll call instead")
	var approved := 0
	for h: Dictionary in s.history:
		if h["verdict"] == "approve":
			approved += 1
	check(lines[0] == String(rc["files"]).replace("{approved}", str(approved)).replace("{denied}", str(s.history.size() - approved)), "recap files line counts approvals and denials over all 7 shifts")
	check(s.directive_log.size() == SLICE_DAYS, "every answered directive is logged (7)")
	check(lines[1] == String(rc["directives"]).replace("{refused}", str(SLICE_DAYS)).replace("{total}", str(SLICE_DAYS)), "refusing every directive reads %d of %d answers that displeased the Board" % [SLICE_DAYS, SLICE_DAYS])
	check(not lines[1].contains("defied"), "recap: going home from voluntary overtime counts, so the line never says 'defied' (B1.2d)")
	var c := play(5, "rules", _all("comply"), false)
	check(c.recap()[1] == String(rc["directives"]).replace("{refused}", "0").replace("{total}", str(SLICE_DAYS)), "complying with every directive reads 0 refused")
	var f := play(5, "rules", _all("fudge"), false)
	var vents := _all("comply")
	vents[SLICE_DAYS - 1] = "fudge"  # d_final's fudge opens the vents: the biggest defiance of all
	check(play(5, "rules", vents, false).recap()[1] == String(rc["directives"]).replace("{refused}", "1").replace("{total}", str(SLICE_DAYS)), "opening the vents on the last day counts as defying the Board")
	var fudged := 0
	for i in SLICE_DAYS:
		var d: Dictionary = Content.directive_by_id(content, String(Content.shift_for_day(content, i + 1)["directive"]))
		for o: Dictionary in d["options"]:
			if o["id"] == "fudge" and int(o.get("deltas", {}).get("compliance", 0)) < 0:
				fudged += 1
	check(f.recap()[1] == String(rc["directives"]).replace("{refused}", str(fudged)).replace("{total}", str(SLICE_DAYS)), "only fudges that cost compliance count as defying (%d)" % fudged)
	var plural_ok := true
	for sim: ShiftSim in [s, c, f]:
		for line: String in sim.recap():
			plural_ok = plural_ok and not line.contains(" 1 times") and not line.contains(" 1 files")
	check(plural_ok, "recap never reads '1 times' or '1 files'")
	check((content["citizens"]["named"] as Array).size() == 1, "recap.named_fate lines are written for one named citizen (Mira); a second needs its own lines")
	# Mira's fate: untouched -> first line; all years spent -> gone; bands never go back as wear grows.
	var fresh := ShiftSim.new(content, 3)
	fresh.start_shift()
	var mira := "mira"
	var by_wear: Array = fate["by_wear"]
	check(fresh.named_fate_line(mira) == String(by_wear[0]).replace("{name}", "Mira Calder").replace("{glass}", fresh.glass_noun()), "an untouched Mira gets the first fate line")
	var start := float(fresh.named_years[mira])
	var last_i := -1
	var monotonic := true
	for k in 21:
		fresh.named_years[mira] = start * (1.0 - k / 20.0)
		var line := fresh.named_fate_line(mira)
		var i := by_wear.size() if k == 20 else -1
		for j in by_wear.size():
			if line == String(by_wear[j]).replace("{name}", "Mira Calder").replace("{glass}", fresh.glass_noun()):
				i = j
		monotonic = monotonic and i >= last_i and i >= 0
		last_i = i
	check(monotonic, "Mira's fate line only gets darker as her years are spent")
	fresh.named_years[mira] = start - 0.5
	check(fresh.named_fate_line(mira) != String(by_wear[0]).replace("{name}", "Mira Calder").replace("{glass}", fresh.glass_noun()), "half a year spent: Mira no longer 'kept her years'")
	fresh.named_years[mira] = 0.0
	check(fresh.named_fate_line(mira) == String(fate["gone"]).replace("{name}", "Mira Calder").replace("{glass}", fresh.glass_noun()), "Mira with no years left gets the gone line")
	var aa := play(5, "approve_all", _all("comply"), false)
	var untouched := String(by_wear[0]).replace("{name}", "Mira Calder").replace("{glass}", aa.glass_noun())
	check(float(aa.named_years[mira]) < start and aa.named_fate_line(mira) != untouched, "approving every Mira file moves her off the untouched fate line")
	var no_braces := true
	for sim: ShiftSim in [s, c, f, aa, fresh]:
		for line: String in sim.recap():
			no_braces = no_braces and line != "" and not line.contains("{") and not line.contains("}")
	check(no_braces, "recap lines are non-empty with every {placeholder} filled")
	check(play(5, "kind", _all("fudge"), true).recap() == play(5, "kind", _all("fudge"), true).recap(), "recap is deterministic for a seed")
	# Missing recap block: no lines, no crash.
	var bare := content.duplicate(true)
	bare["endings"].erase("recap")
	var b := ShiftSim.new(bare, 5)
	b.start_shift()
	check(b.recap().is_empty() and b.named_fate_line(mira) == "", "no recap block in data -> no recap lines")


func _test_desk_ending_recap() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()  # close the start screen so keys reach the card
	var rc: Dictionary = content["endings"]["recap"]
	var fits := true
	var shows := true
	# Every ending, with the longest fate line (gone) and big counts: the card must not scroll.
	for e: Dictionary in content["endings"]["endings"]:
		for gone in [false, true]:
			var sim := play(9, "approve_all", _all("refuse"), true)
			sim.flags = {}
			for cond: Dictionary in e["conditions"]:
				if cond.has("flag"):
					sim.flags[cond["flag"]] = true
				else:
					sim.scores[cond["score"]] = int(cond["value"]) + (1 if String(cond["op"]).begins_with(">") else -1)
			if (e["conditions"] as Array).is_empty():  # MIGRATED setup (Honest fallbacks 12-09, logged): the fallback now needs compliance >= 0 (Rubber Stamp takes < 0); assertion unchanged
				sim.scores["compliance"] = 0
			if gone:
				sim.named_years["mira"] = 0.0
			desk.sim = sim
			desk._show_ending()
			await process_frame
			# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card() (the displayed card text: BBCode stripped, escapes undone; the needle holds no BBCode, so "shows" now means the player can read it); same comparison.
			var txt: String = desk.shown_card()
			shows = shows and _check_soft(sim.ending()["id"] == e["id"] and txt.contains(String(e["title"])) and txt.contains(String(rc["title"])), "ending %s shows its title and the recap title" % e["id"])
			for line: String in sim.recap():
				shows = shows and _check_soft(txt.contains(line), "ending %s shows recap line: %s" % [e["id"], line])
			fits = fits and _check_soft(desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "ending %s (gone=%s) fits without scrolling" % [e["id"], gone])
	check(shows, "every ending card shows its text and the 'your choices' recap")
	check(fits, "every ending card with its recap fits the overlay without scrolling (1280x720)")
	_skip_reveal(desk)  # Ending polish (a)
	check(desk.handle_key(KEY_ENTER) and int(desk.sim.day) == 1 and desk.sim.directive_log.is_empty(), "Start over clears the directive log")
	check(desk.sim.flags.is_empty() and desk.sim.flag_recap().is_empty(), "Start over clears story flags (no code label or flag recap line carries over)")
	desk.queue_free()
	await process_frame


# ---------- endings honesty (b): code_copied / robot_has_code are read (text only) ----------

func _day6(choice: String) -> Array:
	var ch: Array = _all("refuse")
	ch[5] = choice
	ch[6] = "fudge"  # open the vents on day 7
	return ch


func _test_story_flag_text() -> void:
	var fl: Dictionary = content["endings"]["recap"].get("flag_lines", {})
	check(fl.has("robot_has_code") and fl.has("code_copied"), "recap.flag_lines has robot_has_code and code_copied")
	var short_ok := true
	var digit := RegEx.create_from_string("[0-9]")
	for f: String in fl:
		var line := String(fl[f])
		short_ok = short_ok and line.split(" ", false).size() < 20 and digit.search(line) == null and not line.contains("{name}")
	check(short_ok, "flag recap lines are under 20 words and never print a code (no digits)")
	# Text only: no ending condition reads these flags.
	var reads_flag := false
	for e: Dictionary in content["endings"]["endings"]:
		for cond: Dictionary in e["conditions"]:
			if String(cond.get("flag", "")) in ["robot_has_code", "code_copied"]:
				reads_flag = true
	check(not reads_flag, "robot_has_code / code_copied are never ending conditions")
	var d7: Dictionary = Content.directive_by_id(content, String(Content.shift_for_day(content, SLICE_DAYS)["directive"]))
	var vents_opt: Dictionary = {}
	for o: Dictionary in d7["options"]:
		if (o.get("flags", []) as Array).has("vents_opened"):
			vents_opt = o
	var alt := String(vents_opt.get("label_if_flag", {}).get("code_copied", ""))
	check(alt != "" and alt != String(vents_opt.get("label", "")), "day-7 vents option has a different label once the code was copied")
	# Branch: copied on day 6 -> the day-7 label changes, recap shows the copied line only.
	var copied := _play_from(42, "kind", 5, _day6("fudge"))
	check(bool(copied.flags.get("code_copied", false)) and copied.option_label(vents_opt) == alt, "after copying the code, day 7 shows the vents option as: %s" % alt)
	check(copied.flag_recap() == [String(fl["code_copied"])], "copying the code adds exactly its recap line")
	# Branch: sent on day 6 -> default label, recap shows the robot line only.
	var sent := _play_from(42, "kind", 5, _day6("refuse"))
	check(sent.option_label(vents_opt) == String(vents_opt["label"]), "after sending the code, the vents option keeps its default label")
	check(sent.flag_recap() == [String(fl["robot_has_code"])], "sending the code adds exactly the robot recap line")
	# Branch: left denied -> nothing.
	var kept := _play_from(42, "kind", 5, _day6("comply"))
	check(kept.flag_recap().is_empty() and kept.option_label(vents_opt) == String(vents_opt["label"]), "leaving the request denied adds no flag line and keeps the default label")
	# Text only: setting or clearing the flags never changes the ending.
	var same := true
	for sim: ShiftSim in [copied, sent, kept, _play_from(7, "approve_all", 1, _day6("fudge")), _play_from(9, "rules", 1, _day6("refuse"))]:
		for combo in [{}, {"code_copied": true}, {"robot_has_code": true}, {"code_copied": true, "robot_has_code": true}]:
			var f2 := sim.flags.duplicate()
			f2.erase("code_copied")
			f2.erase("robot_has_code")
			f2.merge(combo, true)
			var base := sim.flags.duplicate()
			base.erase("code_copied")
			base.erase("robot_has_code")
			same = same and String(Endings.pick(content["endings"]["endings"], sim.scores, f2)["id"]) == String(Endings.pick(content["endings"]["endings"], sim.scores, base)["id"])
	check(same, "code_copied / robot_has_code never change which ending is picked")
	var bare := content.duplicate(true)
	bare["endings"]["recap"].erase("flag_lines")
	var b := ShiftSim.new(bare, 5)
	b.flags = {"code_copied": true, "robot_has_code": true}
	check(b.flag_recap().is_empty(), "no flag_lines in data -> no flag recap lines")


func _test_desk_story_flags() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	# Day 7 directive card after copying the code: the button reads the payoff label.
	var sim := ShiftSim.new(content, 42)
	var ch := _day6("fudge")
	for d in SLICE_DAYS - 1:
		sim.start_shift()
		for c in sim.cases:
			sim.decide(c, Rules.correct_verdict(c, sim.shift["rules"]))
		sim.choose_directive(ch[d])
		sim.end_shift()
	sim.start_shift()
	for c in sim.cases:
		sim.decide(c, Rules.correct_verdict(c, sim.shift["rules"]))
	desk.sim = sim
	desk._show_directive()
	await process_frame
	var labels: Array[String] = []
	for b: Button in desk._overlay_buttons.get_children():
		labels.append(b.text)
	var alt := ""
	for o: Dictionary in Content.directive_by_id(content, String(sim.shift["directive"]))["options"]:
		alt = String(o.get("label_if_flag", {}).get("code_copied", alt))
	check(alt != "", "day 7's directive has a code_copied label")
	var shown := false
	for l: String in labels:
		shown = shown or l.ends_with(alt)
	check(shown, "day-7 directive card shows the copied-code vents label (%s)" % ", ".join(labels))
	check(desk._overlay_buttons.get_combined_minimum_size().x <= desk._overlay.size.x - 48.0, "day-7 directive buttons with the copied-code label fit the card width")
	check(desk._overlay.get_combined_minimum_size().y <= desk._overlay.offset_bottom - desk._overlay.offset_top, "day-7 directive card with the copied-code label keeps its size")
	# Ending card: the flag line shows, and the longest case still fits (every ending, Mira gone, the longer flag line).
	var fl: Dictionary = content["endings"]["recap"]["flag_lines"]
	var fits := true
	var shows := true
	for e: Dictionary in content["endings"]["endings"]:
		for f: String in fl:
			var s2 := play(9, "approve_all", _all("refuse"), true)
			s2.flags = {f: true}
			for cond: Dictionary in e["conditions"]:
				if cond.has("flag"):
					s2.flags[cond["flag"]] = true
				else:
					s2.scores[cond["score"]] = int(cond["value"]) + (1 if String(cond["op"]).begins_with(">") else -1)
			if (e["conditions"] as Array).is_empty():  # MIGRATED setup (Honest fallbacks 12-09, logged): the fallback now needs compliance >= 0 (Rubber Stamp takes < 0); assertion unchanged
				s2.scores["compliance"] = 0
			s2.named_years["mira"] = 0.0
			desk.sim = s2
			desk._show_ending()
			await process_frame
			# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card() (the displayed card text: BBCode stripped, escapes undone; the needle holds no BBCode, so "shows" now means the player can read it); same comparison.
			var txt: String = desk.shown_card()
			shows = shows and _check_soft(s2.ending()["id"] == e["id"] and txt.contains(String(fl[f])), "ending %s shows the %s line" % [e["id"], f])
			fits = fits and _check_soft(desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "ending %s with Mira gone and %s fits without scrolling" % [e["id"], f])
	check(shows, "every ending card shows the story-flag recap line")
	check(fits, "every ending card with the recap and a story-flag line fits (1280x720)")
	desk.queue_free()
	await process_frame


# ---------- tools/test.sh fails on engine ERROR lines (tooling item, 2026-12-03) ----------

const FAKE_MARKER := "FAKE_GODOT_RAN"

# Runs tools/test.sh against a fake GODOT that prints `body` (printf %b escapes; must not contain a
# single quote) and exits 0. Returns {code, out}; code -1 if the fake could not be written.
# No `timeout` wrapper: stock macOS lacks it, and the fake only prints and exits.
func _run_test_sh_with_fake(dir: String, name: String, body: String) -> Dictionary:
	assert(not body.contains("'"), "fake body must not contain a single quote")
	var fake := dir.path_join(name)
	var f := FileAccess.open(fake, FileAccess.WRITE)
	if f == null:
		return {"code": -1, "out": ""}
	f.store_string("#!/bin/sh\nprintf '%b' '" + FAKE_MARKER + "\\n" + body + "'\nexit 0\n")
	f.close()
	OS.execute("chmod", ["+x", fake])
	var test_sh := ProjectSettings.globalize_path("res://tools/test.sh")
	var out := []
	var code := OS.execute("env", ["GODOT=" + fake, "bash", test_sh], out, true)
	DirAccess.remove_absolute(fake)
	return {"code": code, "out": "\n".join(out)}


func _test_test_sh_error_grep() -> void:
	var text := FileAccess.get_file_as_string("res://tools/test.sh")
	check(text.contains("^ERROR:"), "test.sh: failure grep includes engine ^ERROR: lines")
	check(text.contains("SCRIPT ERROR") and text.contains("Parse Error"), "test.sh: still fails on SCRIPT ERROR and Parse Error")
	# Per-process dir: two suites running at once (reviewer agents) removed each other's fakes (2026-12-07).
	var dir := OS.get_user_data_dir().path_join("test_sh_fakes_%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(dir)
	# Exact exit codes plus the marker, so a missing tool (127) can never pass as "failed on purpose".
	var r := _run_test_sh_with_fake(dir, "clean.sh", "1 passed, 0 failed\\n")
	check(r.code == 0 and String(r.out).contains("1 passed, 0 failed"), "test.sh: a clean suite passes (exit %d)" % r.code)
	r = _run_test_sh_with_fake(dir, "engine_error.sh", "Godot Engine v4.7.2\\nERROR: injected engine error\\n   at: somewhere\\n1 passed, 0 failed\\n")
	check(r.code == 1 and String(r.out).contains(FAKE_MARKER) and String(r.out).contains("injected engine error"),
		"test.sh: an engine ERROR: line fails the run even when every check passed (exit %d)" % r.code)
	r = _run_test_sh_with_fake(dir, "script_error.sh", "SCRIPT ERROR: injected\\n1 passed, 0 failed\\n")
	check(r.code == 1 and String(r.out).contains(FAKE_MARKER), "test.sh: SCRIPT ERROR still fails the run (exit %d)" % r.code)
	r = _run_test_sh_with_fake(dir, "mid_word.sh", "Godot Engine v4.7.2\\nFAIL: not an ERROR: at line start\\n1 passed, 0 failed\\n")
	check(r.code == 0, "test.sh: ERROR: only counts at the start of a line (exit %d)" % r.code)
	check(String(r.out).contains("test.sh: import") and String(r.out).contains("test.sh: suite"),
		"test.sh: announces each step (import, suite) so a hang names its step")
	_test_test_sh_timeouts(dir)
	DirAccess.remove_absolute(dir)
	check(not DirAccess.dir_exists_absolute(dir), "test.sh self-test leaves no fake files behind")


# Suite hang, part 2 (2026-12-07): both Godot calls read no stdin and run under timeout/gtimeout when
# present; a hang in either step FAILS the run and names the step. The fakes hang for 30 s under a 1 s
# TEST_SH_TIMEOUT; on a machine with neither tool (stock macOS) only the text checks run.
func _test_test_sh_timeouts(dir: String) -> void:
	var text := FileAccess.get_file_as_string("res://tools/test.sh")
	check(text.contains("--import </dev/null") and text.contains("tests/run_tests.gd </dev/null"), "test.sh: both Godot calls read stdin from /dev/null")
	check(text.contains("TIMED OUT") and text.contains("command -v timeout"), "test.sh: Godot steps run under timeout when available")
	var probe := []
	if OS.execute("sh", ["-c", "command -v timeout || command -v gtimeout"], probe) != 0:
		print("  (no timeout/gtimeout on this machine: test.sh timeout fakes skipped)")
		return
	var cases := [
		["hang_import.sh", "#!/bin/sh\necho %s\nsleep 30\nexit 0\n" % FAKE_MARKER, "test.sh: import TIMED OUT"],
		["hang_suite.sh", "#!/bin/sh\necho %s\ncase \"$*\" in *--import*) exit 0;; esac\nsleep 30\nexit 0\n" % FAKE_MARKER, "test.sh: suite TIMED OUT"],
	]
	for c in cases:
		var fake := dir.path_join(c[0])
		var f := FileAccess.open(fake, FileAccess.WRITE)
		if f == null:
			check(false, "test.sh: could not write fake " + c[0])
			continue
		f.store_string(String(c[1]))
		f.close()
		OS.execute("chmod", ["+x", fake])
		var out := []
		var t0 := Time.get_ticks_msec()
		var code := OS.execute("env", ["GODOT=" + fake, "TEST_SH_TIMEOUT=1", "bash", ProjectSettings.globalize_path("res://tools/test.sh")], out, true)
		var secs := (Time.get_ticks_msec() - t0) / 1000.0
		DirAccess.remove_absolute(fake)
		var o := "\n".join(out)
		check(code == 1 and o.contains(c[2]) and secs < 20.0,
			"test.sh: a hung fake (%s) fails the run with '%s' (exit %d, %.1f s)" % [c[0], c[2], code, secs])


## Glass vignettes (data/glass.json, 2026-12-03): >= 3 idle lines and an outcome for every request at every
## level; peeking after approving an unnamed file shows that file's outcome; no rng; fallback without data.
func _test_glass_vignettes() -> void:
	var levels: Dictionary = content["glass"].get("levels", {})
	var twist := RegEx.create_from_string("\\b(dead|die[sd]?|comes? back|never return|returns?|empty)\\b")
	for lv: Dictionary in content["calibration"]["levels"]:
		var id := String(lv["id"])
		var vg: Dictionary = levels.get(id, {})
		check(not vg.is_empty(), "glass.json has level %s" % id)
		var idle: Array = vg.get("idle", [])
		check(idle.size() + (1 if String(lv.get("glass_peek", "")) != "" else 0) >= 3, "level %s has at least 3 idle Glass lines" % id)
		var lines: Array = idle.duplicate()
		for r: Dictionary in content["requests"]["requests"]:
			var line := String(vg.get("approved", {}).get(r["id"], ""))
			check(line.contains("{name}"), "level %s has an outcome naming the citizen for %s" % [id, r["id"]])
			lines.append(line)
		for line: Variant in lines:
			check(String(line).strip_edges() != "", "level %s: no empty Glass line" % id)
			if id == "none" or id == "retired":
				check(twist.search(String(line).to_lower()) == null, "level %s line does not state the twist: %s" % [id, line])
	for id: String in levels:
		var known := false
		for lv: Dictionary in content["calibration"]["levels"]:
			known = known or lv["id"] == id
		check(known, "glass.json level %s is a calibration level" % id)
	# Behaviour, every shift: the first peek shows yesterday's latest unnamed approval (at TODAY's level),
	# else idle; after each stamp the latest unnamed approval's outcome that is not the sentence under the file
	# (MIGRATED, Direction B2.2c, 2026-12-27, logged; still exact, counted here). The ghost denies everything: idle.
	var sim := ShiftSim.new(content, 42)
	var ghost := ShiftSim.new(content, 42)
	var seen_idle := {}
	var last_unnamed := {}
	var prev_level := ""
	var crossed_level := false
	var approved: Array[Dictionary] = []  # yesterday's and today's unnamed approvals, oldest first
	var repeats := 0  # stamps whose own line would have been repeated
	for d in SLICE_DAYS:
		sim.start_shift()
		ghost.start_shift()
		approved = approved.filter(func(a: Dictionary) -> bool: return a["day"] == sim.day - 1)
		var vg: Dictionary = levels.get(sim.calibration_id(), {})
		var idle := ghost.glass_peek_line()
		check(idle != "" and not idle.contains("{"), "day %d: idle Glass line is filled" % sim.day)
		seen_idle[idle] = true
		var expect := idle
		if not last_unnamed.is_empty():
			# INTENT CHANGE (2026-12-10 unnamed-death dealing): yesterday's last unnamed approval may have killed;
			# the first peek then shows today's died line (ShiftSim.glass_peek_line, unchanged). Same exact comparison.
			var yline := String(vg.get("died", "")) if bool(last_unnamed.get("_killed", false)) and String(vg.get("died", "")) != "" else String(vg["approved"][last_unnamed["request"]["id"]])
			expect = yline.replace("{name}", String(last_unnamed["name"])).replace("{glass}", sim.glass_noun())
		check(sim.glass_peek_line() == expect, "day %d: first peek shows yesterday's latest unnamed approval at today's level" % sim.day)
		crossed_level = crossed_level or (not last_unnamed.is_empty() and sim.calibration_id() != prev_level)
		prev_level = sim.calibration_id()
		last_unnamed = {}
		var named_only := true
		for c: Dictionary in sim.cases:
			var killed := sim.approval_kills(c)
			var entry := sim.decide(c, "approve")
			ghost.decide(c, "deny")
			var under_file := ""
			if not c["named"]:
				named_only = false
				last_unnamed = c.duplicate()
				last_unnamed["_killed"] = killed
				approved.append({"day": sim.day, "name": String(c["name"]), "request": c["request"]["id"], "killed": killed})
				under_file = "" if c.has("consent") else _glass_want(vg, approved.back())
				repeats += int(under_file != "")
			expect = idle
			for a: Dictionary in approved:
				if _glass_want(vg, a) != under_file:
					expect = _glass_want(vg, a).replace("{name}", a["name"]).replace("{glass}", sim.glass_noun())
			check(sim.glass_peek_line() == expect, "day %d: Glass shows the latest unnamed approval not already under the file (or idle)" % sim.day)
			check(sim.glass_peek_line() != sim.consequence_line(entry), "day %d: a look never repeats the line under the file" % sim.day)
		check(named_only or sim.glass_peek_line() != idle, "day %d: approving changes what the Glass shows" % sim.day)
		check(ghost.glass_peek_line() == idle, "day %d: denying everything keeps the idle line" % sim.day)
		var before := sim.rng.state
		sim.peek_glass()
		sim.glass_peek_line()
		check(sim.rng.state == before, "day %d: peeking uses no rng" % sim.day)
		sim.choose_directive(String(Content.directive_by_id(content, String(sim.shift["directive"]))["options"][0]["id"]))
		ghost.choose_directive(String(Content.directive_by_id(content, String(ghost.shift["directive"]))["options"][0]["id"]))
		sim.end_shift()
		ghost.end_shift()
	check(repeats >= 20, "most stamps of an approve-all run would have repeated their own line (%d)" % repeats)
	check(seen_idle.size() >= 5, "idle Glass lines vary across the week (%d different)" % seen_idle.size())
	check(crossed_level, "a carried-over approval was shown across a calibration change (in the new level's words)")
	# Carry-over is exactly one shift: yesterday's latest unnamed approval shows on today's first peek
	# (worded at today's level, Mira skipped), idle on day 1 and after a shift with no approvals.
	var first := ShiftSim.new(content, 7)
	first.start_shift()
	check(_glass_idle_lines(content, first).has(first.glass_peek_line()), "carry: day 1 starts idle")
	var y_unnamed := {}
	for c: Dictionary in first.cases:
		first.decide(c, "deny" if c["named"] else "approve")
		if not c["named"]:
			y_unnamed = c
	check(not y_unnamed.is_empty(), "carry: seed 7 shift 1 has an unnamed file")
	_finish_shift(first)
	first.start_shift()
	var want := String(content["glass"]["levels"][first.calibration_id()]["approved"][y_unnamed["request"]["id"]]).replace("{name}", String(y_unnamed["name"])).replace("{glass}", first.glass_noun())
	check(first.glass_peek_line() == want, "carry: yesterday's latest unnamed approval shows on the first peek")
	# Mira as the very last approval of a shift: the latest UNNAMED one still shows.
	var mira := {"day": first.day - 1, "verdict": "approve", "named": true, "request": String(y_unnamed["request"]["id"]), "name": "Mira"}
	first.history.append(mira)
	check(first.glass_peek_line() == want, "carry: Mira as yesterday's last approval still shows the latest unnamed one")
	first.history.pop_back()
	# A shift with no approvals ends the carry-over (no reaching back two shifts).
	for c: Dictionary in first.cases:
		first.decide(c, "deny")
	_finish_shift(first)
	first.start_shift()
	check(_glass_idle_lines(content, first).has(first.glass_peek_line()), "carry: after a shift with no approvals the first peek is idle")
	# Without glass.json the Glass falls back to calibration.json glass_peek.
	var bare := content.duplicate()
	bare.erase("glass")
	var fb := ShiftSim.new(bare, 3)
	check(fb.glass_peek_line() != "", "a look before the first shift is idle, not an error")
	fb.start_shift()
	fb.decide(fb.cases[0], "approve")
	check(fb.glass_peek_line() == String(content["calibration"]["levels"][0]["glass_peek"]), "no glass.json: the level's glass_peek still shows")


## The raw Glass line for one unnamed approval ({request, killed}) from a level's glass.json block.
func _glass_want(vg: Dictionary, a: Dictionary) -> String:
	return String(vg["died"]) if a["killed"] and String(vg.get("died", "")) != "" else String(vg["approved"][a["request"]])


## A death on the desk, slice 2a (2026-12-07): ShiftSim.consequence_line(entry) says what each stamp did;
## unnamed deaths get data/glass.json levels.*.died; Mira's last Glass/summary line is her death line,
## never shown while she lives; history entries carry "killed"; narrative's extra wear lines + day-6 note.
func _test_consequence_lines() -> void:
	var levels: Dictionary = content["glass"]["levels"]
	var twist := RegEx.create_from_string("\\b(dead|die[sd]?|comes? back|never return|returns?|empty)\\b")
	var digit := RegEx.create_from_string("[0-9]")
	for lv: Dictionary in content["calibration"]["levels"]:
		var id := String(lv["id"])
		var line := String(levels.get(id, {}).get("died", ""))
		check(line.contains("{name}") and not line.replace("{name}", "").replace("{glass}", "").contains("{") and digit.search(line) == null, "level %s has a died line naming the citizen, known placeholders, no number" % id)
		if id == "none" or id == "retired":
			check(twist.search(line.to_lower()) == null, "level %s died line does not state the twist: %s" % [id, line])
	var mira: Dictionary = content["citizens"]["named"][0]
	var g_lines: Array = (mira["glass_after_approval"] as Array) + [mira["glass_death"]]  # 2c-ii migration: the death line moved to its own key; the list keeps it last
	var s_lines: Array = (mira["summary_approved"] as Array) + [mira["summary_death"]]  # 2c-ii migration: the death line moved to its own key; the list keeps it last
	check(g_lines.size() >= 6 and s_lines.size() >= 6, "Mira has >= 6 Glass and summary lines (narrative 12-06 extra wear lines)")
	check(String(mira["requests_by_day"][5]["note"]) == "One trip outside the dome. I want to see Mother's river.", "day-6 note is the narrative's shorter one")
	# Her last (death) line never shows while she has any years left; it shows once they are all spent.
	var probe := ShiftSim.new(content, 3)
	probe.start_shift()
	var last_g := String(g_lines.back()).replace("{name}", String(mira["name"])).replace("{glass}", probe.glass_noun())
	var alive_ok := true
	var seen := {}
	for k in 120:
		probe.named_years["mira"] = 12.0 - k * 0.1
		if float(probe.named_years["mira"]) <= 0.0:
			continue
		var l := probe.named_glass_line("mira")
		alive_ok = alive_ok and l != last_g
		seen[l] = true
	check(alive_ok, "a living Mira never gets her last (death) Glass line")
	check(seen.size() == g_lines.size() - 1, "while she lives every other Glass line is reachable (%d of %d)" % [seen.size(), g_lines.size() - 1])
	probe.named_years["mira"] = 0.0
	check(probe.named_glass_line("mira") == last_g, "years all spent: her death Glass line")
	# Every stamp of a correct-verdict run (seed 42) has a consequence line; it is the right one.
	var sim := ShiftSim.new(content, 42)
	var all_ok := true
	var unnamed_seen := 0
	var mira_denials := 0
	var strangers_denied := 0
	var consent_denied := 0
	var consent_approved := 0
	for d in SLICE_DAYS:
		sim.start_shift()
		var vg: Dictionary = levels[sim.calibration_id()]
		for c: Dictionary in sim.cases:
			if sim.is_concluded(c):
				all_ok = _check_soft(sim.consequence_line(sim.conclude(c)) == "", "day %d: a concluded file has no consequence line" % sim.day) and all_ok
				continue
			var v := Rules.correct_verdict(c, sim.shift["rules"])
			var would_kill := sim.years_left(c) > 0.0 and sim.years_after(c, "approve") <= 0.0  # before the stamp
			var e := sim.decide(c, v)
			var got := sim.consequence_line(e)
			var want := ""
			if c["named"]:
				# INTENT CHANGE (2026-12-16, backlog "Mercy gets an answer, words"; QA and code reviewer signed): the
				# expected denial line is the one for her n-th denial of the run, counted here; still an exact match.
				if v == "deny":
					mira_denials += 1
				var denied_lines: Array = [mira["summary_denied"]] + (mira["summary_denied_again"] as Array)
				want = sim.named_glass_line("mira") if v == "approve" else String(denied_lines[mini(mira_denials, denied_lines.size()) - 1]).replace("{name}", String(mira["name"]))
			else:
				unnamed_seen += 1
				var raw := String(vg["died"]) if bool(e["killed"]) else (String(vg["approved"][e["request"]]) if v == "approve" else _denied_want(vg, strangers_denied, c))
				# INTENT CHANGE (2026-12-17, backlog "A line for a stranger saved by a DENY"; QA and code reviewer signed):
				# a DENY that saved a stranger's life reads that shift's spared line, if any; still an exact match.
				if v == "deny" and would_kill and String(c.get("cameo", "")) == "":
					raw = String(vg.get("spared", {}).get(str(sim.day), raw))
				# MIGRATED (Direction B1.4, 2026-12-25, logged): a consent file has its own line per verdict; still an exact match.
				if c.has("consent"):
					# MIGRATED (Direction B1.6, 2026-12-26, logged): two consent denial lines take turns; still an exact match, counted here.
					raw = _consent_want(v, consent_denied, consent_approved)
					consent_denied += 1 if v == "deny" else 0
					consent_approved += 1 if v == "approve" else 0
				# MIGRATED (Direction B1.2b, 2026-12-25, logged): denied lines take turns; still an exact match, counted here.
				elif v == "deny":
					strangers_denied += 1
				want = raw.replace("{name}", String(c["name"])).replace("{glass}", sim.glass_noun())
				all_ok = _check_soft(got.contains(String(c["name"])), "day %d: unnamed consequence names %s" % [sim.day, c["name"]]) and all_ok
			all_ok = _check_soft(got != "" and got == want and not got.contains("{"), "day %d %s %s: consequence line '%s'" % [sim.day, c["id"], v, got.left(40)]) and all_ok
		sim.choose_directive("comply")
		sim.end_shift()
	check(all_ok and unnamed_seen >= 20, "every stamp of a 7-shift run has its own filled consequence line (%d unnamed files)" % unnamed_seen)
	# Approve-all: "killed" marks exactly the approvals that spent the last years; unnamed deaths read died.
	var unnamed_deaths := 0
	var mira_deaths := 0
	var kill_ok := true
	for seed_value in 20:
		var a := ShiftSim.new(content, seed_value)
		for d in SLICE_DAYS:
			a.start_shift()
			var vg: Dictionary = levels[a.calibration_id()]
			for c: Dictionary in a.cases:
				if a.is_concluded(c):
					a.conclude(c)
					continue
				var expect_kill := a.years_left(c) > 0.0 and a.years_after(c, "approve") <= 0.0
				var e := a.decide(c, "approve")
				kill_ok = kill_ok and bool(e["killed"]) == expect_kill
				if bool(e["killed"]):
					if c["named"]:
						mira_deaths += 1
						kill_ok = _check_soft(a.calibration_id() != "none" and a.calibration_id() != "retired", "seed %d: Mira dies at level years or later (her death lines may say 'empty')" % seed_value) and kill_ok
						kill_ok = _check_soft(a.consequence_line(e) == String(g_lines.back()).replace("{name}", String(mira["name"])).replace("{glass}", a.glass_noun()), "seed %d: Mira's killing approval shows her death line" % seed_value) and kill_ok
					else:
						unnamed_deaths += 1
						var died_line := String(vg["died"]).replace("{name}", String(c["name"])).replace("{glass}", a.glass_noun())
						kill_ok = _check_soft(a.consequence_line(e) == died_line, "seed %d day %d: unnamed death shows the died line" % [seed_value, a.day]) and kill_ok
						# MIGRATED (Direction B2.2c, 2026-12-27, logged): the look no longer repeats the line under the file. The
						# death shows again in the Glass once another file has taken that line's place.
						kill_ok = _check_soft(a.glass_peek_line() != died_line, "seed %d day %d: a look right after an unnamed death shows something else" % [seed_value, a.day]) and kill_ok
						a.history.append({"day": a.day, "verdict": "deny", "named": true, "request": ""})
						kill_ok = _check_soft(a.glass_peek_line() == died_line, "seed %d day %d: a later peek shows the died line" % [seed_value, a.day]) and kill_ok
						a.history.pop_back()
			a.choose_directive("comply")
			a.end_shift()
	check(kill_ok and mira_deaths == 20 and unnamed_deaths > 0, "approve-all, 20 seeds: 'killed' = the approval spent the last years; Mira dies once per run (%d), %d unnamed deaths show the died line" % [mira_deaths, unnamed_deaths])
	# Rules-follower (deferred a, 12-06): she dies on shift 7; that shift's summary line is her death line,
	# never "said thank you twice" about a woman who just died; earlier shifts never use it.
	var r := ShiftSim.new(content, 42)
	var last_s := String(s_lines.back()).replace("{name}", String(mira["name"]))
	var early_ok := true
	for d in SLICE_DAYS:
		r.start_shift()
		_play_shift(r, "", false, "comply")
		if r.day < SLICE_DAYS:
			early_ok = early_ok and not r.named_gone("mira") and r.named_summary_line("mira") != last_s
	check(r.named_gone("mira") and early_ok, "rules-follower: Mira alive through shift 6, gone after shift 7")
	check(r.named_summary_line("mira") == last_s, "rules-follower: shift 7's summary line is her death line")


## 2026-12-16 daily panel: a DENY that saved a stranger's life (approving would have spent their last years)
## has its own line under the stamp on shifts 5-7; everyone else keeps the everyday denied line; the Glass
## never shows it; words only.
func _test_spared_lines() -> void:
	var levels: Dictionary = content["glass"]["levels"]
	var texts := {
		5: "The price was every year {name} had left. They go home with all of them.",
		6: "Approved, {name}'s number would read zero. It is still counting.",
		7: "{name} would be dead by now. They are at home, complaining about you.",
	}
	check(levels["years"]["spared"] == {"5": texts[5], "6": texts[6]} and levels["truth"]["spared"] == {"7": texts[7]}, "spared: narrative's three lines verbatim")
	check(not levels["none"].has("spared") and not levels["retired"].has("spared"), "spared: no line before the years are known")
	var bare := content.duplicate(true)
	for id: String in bare["glass"]["levels"]:
		bare["glass"]["levels"][id].erase("spared")
	var hits := {}
	var early := 0  # lethal files denied before shift 5: the everyday line
	var carried := 0  # last stranger of shift 4 was saved: shift 5's Glass keeps the everyday line
	var ok := true
	var glass_ok := true
	var same_ok := true
	for sd in 40:
		var sim := ShiftSim.new(content, sd)
		var twin := ShiftSim.new(bare, sd)  # without the lines: same verdicts, scores, slips and deal
		var last_spared := false
		var last_name := ""
		var last_case := {}
		var strangers_denied := 0
		var consent_denied := 0
		for d in SLICE_DAYS:
			sim.start_shift()
			twin.start_shift()
			var vg: Dictionary = levels[sim.calibration_id()]
			if sim.day == 5 and last_spared:
				carried += 1
				glass_ok = _check_soft(sim.glass_denied_line() == _denied_want(vg, strangers_denied - 1, last_case).replace("{name}", last_name), "spared: seed %d, shift 5's first Glass keeps the everyday line" % sd) and glass_ok
			for i in sim.cases.size():
				var c: Dictionary = sim.cases[i]
				var lethal := sim.years_left(c) > 0.0 and sim.years_after(c, "approve") <= 0.0
				var stranger := not bool(c["named"]) and String(c.get("cameo", "")) == ""
				var state := sim.rng.state
				var e := sim.decide(c, "deny")
				var got := sim.consequence_line(e)
				ok = ok and sim.rng.state == state and bool(e["spared"]) == (lethal and stranger)
				var te := twin.decide(twin.cases[i], "deny")
				same_ok = same_ok and e == te and sim.citation(e) == twin.citation(te)
				if bool(c["named"]):
					continue
				# MIGRATED (Direction B1.2b, 2026-12-25, logged): denied lines take turns; still an exact match, counted here.
				var everyday := _denied_want(vg, strangers_denied, c).replace("{name}", String(c["name"])).replace("{glass}", sim.glass_noun())
				strangers_denied += 0 if c.has("consent") else 1
				# MIGRATED (Direction B1.4, 2026-12-25, logged): the line under a consent file's stamp is its own; the Glass line is unchanged.
				var plain := _consent_want("deny", consent_denied).replace("{name}", String(c["name"])) if c.has("consent") else everyday
				# MIGRATED (Direction B1.6, 2026-12-26, logged): two consent denial lines take turns; still an exact match, counted here.
				consent_denied += 1 if c.has("consent") else 0
				ok = _check_soft(twin.consequence_line(te) == plain, "spared: without the data the everyday line shows") and ok
				glass_ok = _check_soft(sim.glass_denied_line() == everyday, "spared: the Glass keeps the everyday line (seed %d day %d)" % [sd, sim.day]) and glass_ok
				last_spared = lethal and stranger
				last_name = String(c["name"])
				last_case = c
				var want := plain
				if lethal and stranger and texts.has(sim.day):
					want = String(texts[sim.day]).replace("{name}", String(c["name"]))
					hits[sim.day] = int(hits.get(sim.day, 0)) + 1
				elif lethal and stranger:
					early += 1
				ok = _check_soft(got == want, "spared: seed %d day %d %s reads '%s'" % [sd, sim.day, c["name"], got]) and ok
			sim.choose_directive("comply")
			twin.choose_directive("comply")
			sim.end_shift()
			twin.end_shift()
		same_ok = same_ok and sim.scores == twin.scores and sim.flags == twin.flags
	check(ok and int(hits.get(5, 0)) > 0 and int(hits.get(6, 0)) > 0 and int(hits.get(7, 0)) > 0, "spared: exactly the strangers saved on shifts 5, 6, 7 read that shift's line (%s)" % hits)
	check(early > 0, "spared: strangers saved before shift 5 keep the everyday line (%d)" % early)
	check(glass_ok and carried > 0, "spared: the Glass never shows it, also not on shift 5 for a file denied on shift 4 (%d)" % carried)
	check(same_ok, "spared: words only, same verdicts, slips and scores without the lines")
	# The same lethal file: an approval is a death, not a rescue; a cameo and a named citizen keep their own lines.
	for day_n: int in texts:
		var s := ShiftSim.new(content, 3)
		for d in day_n:
			s.start_shift()
			if d < day_n - 1:
				s.end_shift()
		var base := {}
		for c: Dictionary in s.cases:
			if not bool(c["named"]):
				base = c.duplicate(true)
		base["cameo"] = ""
		base["years_left"] = float(base["request"]["years_cost"])
		var nell := base.duplicate(true)
		nell["cameo"] = "nell"
		nell["name"] = "Nell Lark"
		var alive := base.duplicate(true)
		alive["years_left"] = float(base["request"]["years_cost"]) + 0.5
		check(s.consequence_line(s.decide(base, "deny")) == String(texts[day_n]).replace("{name}", String(base["name"])), "spared: day %d, a file at exactly its price is saved" % day_n)
		var denied := String(levels[s.calibration_id()]["denied"])
		check(s.consequence_line(s.decide(nell, "deny")) == denied.replace("{name}", "Nell Lark"), "spared: day %d, Nell keeps the everyday line" % day_n)
		check(s.consequence_line(s.decide(alive, "deny")) == denied.replace("{name}", String(alive["name"])), "spared: day %d, half a year to spare keeps the everyday line" % day_n)
		var mira := base.duplicate(true)
		mira["named"] = true
		mira["citizen"] = "mira"
		s.named_years["mira"] = float(base["request"]["years_cost"])
		var me := s.decide(mira, "deny")
		check(s.approval_kills(mira) and not bool(me["spared"]) and s.consequence_line(me) == s.named_summary_line("mira"), "spared: day %d, Mira saved by a DENY keeps her own line" % day_n)
		var dead := s.decide(base, "approve")
		check(bool(dead["killed"]) and not bool(dead["spared"]), "spared: day %d, an approval is never a rescue" % day_n)


## The spared line on the real desk, shifts 5-7, longest name, both text sizes: shown after the stamp on one
## line inside the screen, the slip unchanged, the Glass on its everyday line, gone on Start over.
func _test_desk_spared() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	var was_large: bool = GameSettings.large_text
	for large: bool in [false, true]:
		if GameSettings.large_text != large:
			desk.handle_key(KEY_T)
		for day_n: int in [5, 6, 7]:
			desk.sim = ShiftSim.new(content, 3)
			for d in day_n - 1:
				desk.sim.start_shift()
				desk.sim.end_shift()
			_keep_clerk_alive(desk.sim)
			desk._show_intro()
			for c: Dictionary in desk.sim.cases:
				if not bool(c["named"]):
					c["cameo"] = ""
					c["years_left"] = float(c["request"]["years_cost"])
					c["name"] = _longest_stranger_name()
			desk._begin_cases()
			while bool(desk.sim.cases[desk.case_index]["named"]):
				desk._stamp("deny")
			desk._stamp("deny")
			await process_frame
			await process_frame
			var e: Dictionary = desk.sim.history.back()
			var lbl: Label = desk._consequence
			var want := String(content["glass"]["levels"][desk.sim.calibration_id()]["spared"][str(day_n)]).replace("{name}", String(e["name"]))
			var r := lbl.get_global_rect()
			var w := lbl.get_theme_font("font").get_string_size(want, HORIZONTAL_ALIGNMENT_LEFT, -1, lbl.get_theme_font_size("font_size")).x
			check(desk.shown_consequence() == want and lbl.get_line_count() == 1 and w <= r.size.x and r.end.x <= 1280.5 and r.end.y <= 720.5, "desk spared: shift %d, large text %s: the line shows whole (%.0f of %.0f px)" % [day_n, large, w, r.size.x])
			check(desk._citation.visible == bool(e["cited"]), "desk spared: shift %d: the slip still follows the rules alone" % day_n)
			desk._peek()
			check(desk.shown_glass_denied() == desk.sim.glass_denied_line() and desk.shown_glass_denied().contains("goes home without"), "desk spared: shift %d: the Glass keeps its everyday line" % day_n)
	desk.sim = ShiftSim.new(content, 5)
	desk._show_intro()
	check(desk.shown_consequence() == "", "desk spared: Start over clears the line")
	if GameSettings.large_text != was_large:
		desk.handle_key(KEY_T)
	frame.queue_free()
	await process_frame


func _longest_stranger_name() -> String:
	var font := ThemeDB.fallback_font
	var best := ["", ""]
	var keys := ["first_names", "last_names"]
	for k in 2:
		for n: String in content["citizens"][keys[k]]:
			if font.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x > font.get_string_size(best[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x:
				best[k] = n
	return "%s %s" % best


## Death slice 2b (2026-12-07): right after each stamp the status bar's right side shows what it did
## (ShiftSim.consequence_line); cleared on a new shift; every possible line fits on one line at 1280x720.
func _test_desk_consequence() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	check(desk.size == Vector2(1280, 720), "consequence test runs at a true 1280x720 desk")
	desk._begin_cases()
	await process_frame
	# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_consequence() (the consequence line's displayed text; same string, same comparison).
	check(desk.shown_consequence() == "", "no consequence line before the first stamp")
	var status_y: float = desk._status.get_global_rect().position.y
	var ok := true
	var stamped := 0
	while desk.case_index < desk.sim.cases.size() and stamped < 4:
		var c: Dictionary = desk.sim.cases[desk.case_index]
		var v := "approve" if stamped % 2 == 0 else "deny"
		desk._stamp(v)
		stamped += 1
		var want: String = desk.sim.consequence_line(desk.sim.history.back())
		if v == "approve" and c["named"]:
			# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_consequence() (the consequence line's displayed text; same string, same comparison).
			# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_glass() (Glass half; the consequence half moved in slice 2); same comparison.
			ok = _check_soft(desk.shown_consequence() == "" and desk.shown_glass() == want, "Mira approved: her line in the Glass, not repeated in the status bar") and ok
			continue
		# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_consequence() (the consequence line's displayed text; same string, same comparison).
		ok = _check_soft(want != "" and desk.shown_consequence() == want, "stamp %d (%s %s): consequence shown '%s'" % [stamped, v, c["name"], desk.shown_consequence().left(40)]) and ok
	check(ok and stamped == 4, "each stamp puts its own consequence line on the desk")
	await process_frame
	check(is_equal_approx(desk._status.get_global_rect().position.y, status_y), "the consequence line does not move the status bar")
	# Fit: the widest status text plus every possible line with the longest name, on one line.
	var avail: float = desk._consequence.size.x
	var font: Font = desk._consequence.get_theme_font("font")
	var fsize: int = desk.CONSEQUENCE_FONT
	var status_font: Font = desk._status.get_theme_font("font")
	var widest_status := 0.0
	var probe := ShiftSim.new(content, 42)
	for d in SLICE_DAYS:
		probe.start_shift()
		widest_status = maxf(widest_status, status_font.get_string_size(probe.status_line(), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x)
		probe.end_shift()
	var row_w: float = (desk._status.get_parent() as Control).size.x
	var sep: int = (desk._status.get_parent() as HBoxContainer).get_theme_constant("separation")
	avail = minf(avail, row_w - widest_status - sep)
	var long_name := ""
	for f: String in content["citizens"]["first_names"]:
		for l: String in content["citizens"]["last_names"]:
			if font.get_string_size(f + " " + l, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > font.get_string_size(long_name, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x:
				long_name = f + " " + l
	var lines: Array[String] = []
	for lv: String in content["glass"]["levels"]:
		var vg: Dictionary = content["glass"]["levels"][lv]
		for r: String in vg["approved"]:
			lines.append(String(vg["approved"][r]).replace("{name}", long_name))
		for dn: String in _denied_lines(vg):
			lines.append(dn.replace("{name}", long_name))
		for sp: Variant in (vg.get("spared", {}) as Dictionary).values():
			lines.append(String(sp).replace("{name}", long_name))
		lines.append(String(vg["died"]).replace("{name}", long_name))
	for l: String in _consent_after_lines():  # MIGRATED (Direction B2.1, 2026-12-26, logged): approve_again is a list
		lines.append(l.replace("{name}", long_name))
	var mira: Dictionary = content["citizens"]["named"][0]
	for l: Variant in (mira["glass_after_approval"] as Array) + [mira["summary_denied"], mira["glass_death"], content["tracks"]["forge"]["named"]]:
		lines.append(String(l).replace("{name}", String(mira["name"])))
	var forge: Dictionary = content["tracks"]["forge"]
	for l: String in forge["after"]["credits"] + forge["after"]["years"] + [forge["consent"], forge["found"], forge["lost"]]:
		lines.append(l.replace("{name}", long_name))
	var worst := 0.0
	var worst_line := ""
	for l: String in lines:
		for g: Dictionary in content["calibration"]["levels"]:
			var t := l.replace("{glass}", String(g["labels"]["glass"]).trim_prefix("The "))
			var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
			if w > worst:
				worst = w
				worst_line = t
	check(avail > 0.0 and worst <= avail, "every consequence line fits one line beside the widest status at 1280x720 (%d of %d px: %s)" % [worst, avail, worst_line.left(40)])
	# A new shift clears it.
	desk._show_intro()
	# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_consequence() (the consequence line's displayed text; same string, same comparison).
	check(desk.shown_consequence() == "", "a new shift clears the consequence line")
	frame.queue_free()
	await process_frame


## Backlog "Vitality pips + bigger consequence line" (consequence half, 2026-12-08): the line sits under
## the bottom row, left-aligned under the file column (below the stamps and the citation slip space), larger
## than the old status-bar line, and showing it moves nothing.
func _test_consequence_under_file() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._begin_cases()
	await process_frame
	check(desk.CONSEQUENCE_FONT > 15 and desk.CONSEQUENCE_FONT > desk._status.get_theme_font_size("font_size"), "the consequence line is larger than the old 15 px line and than the status text")
	var stamps_y: float = desk._stamps_row.get_global_rect().position.y
	var slot_h: float = desk._file_slot.get_global_rect().size.y
	desk._stamp("deny")
	await process_frame
	var line_r: Rect2 = desk._consequence.get_global_rect()
	var file_r: Rect2 = desk._file_box.get_global_rect()
	# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_consequence() (the consequence line's displayed text; same string, same comparison).
	check(desk.shown_consequence() != "", "a stamp shows its consequence line")
	check(line_r.position.y >= file_r.end.y - 0.5 and absf(line_r.position.x - file_r.position.x) <= 0.5, "the consequence line starts right under the file column (x %.0f vs %.0f, y %.0f under %.0f)" % [line_r.position.x, file_r.position.x, line_r.position.y, file_r.end.y])
	var holder_end: float = desk._citation_holder.get_global_rect().end.y
	check(line_r.position.y >= holder_end - 0.5 and line_r.position.y - holder_end <= desk.GAP + 0.5, "the consequence line follows the citation slip space within one gap (%.0f px)" % (line_r.position.y - holder_end))
	check(desk._consequence.get_theme_color("font_color") == desk.C_INK, "the consequence line is in full ink, not muted")
	check(desk._status.get_global_rect().position.x > line_r.position.x, "the shift status sits after the consequence line")
	check(is_equal_approx(desk._stamps_row.get_global_rect().position.y, stamps_y) and is_equal_approx(desk._file_slot.get_global_rect().size.y, slot_h), "showing the line moves neither the stamps nor the file")
	frame.queue_free()
	await process_frame


## Glass outcomes for denials: a second line under the peek line when the latest unnamed decision
## (this shift, else the previous one) was a denial; never replaces the peek line; no rng.
func _test_glass_denials() -> void:
	var levels: Dictionary = content["glass"]["levels"]
	var twist := RegEx.create_from_string("\\b(dead|die[sd]?|comes? back|never return|returns?|empty)\\b")
	var early_words := RegEx.create_from_string("\\b(dead|die[sd]?|death|years?|life|lives|numbers?|comes? back|never return|returns?|empty)\\b")
	for lv: Dictionary in content["calibration"]["levels"]:
		var id := String(lv["id"])
		var line := String(levels.get(id, {}).get("denied", ""))
		check(line.contains("{name}"), "level %s has a denied line naming the citizen" % id)
		check(not line.replace("{name}", "").replace("{glass}", "").contains("{"), "level %s denied line has only known placeholders" % id)
		if id == "none" or id == "retired":
			check(twist.search(line.to_lower()) == null, "level %s denied line does not state the twist: %s" % [id, line])
			check((levels[id].get("denied_more", []) as Array).size() >= 4, "level %s has at least 4 more denied lines (shifts 1-4)" % id)
		check(String(levels[id].get("denied_consent", "")) != "", "level %s has its own Glass line for a denied consent file" % id)
		for more: String in _denied_lines(levels[id]):
			check(more.contains("{name}") and not more.replace("{name}", "").contains("{"), "level %s denied line names the citizen: %s" % [id, more])
			if id == "none" or id == "retired":
				check(early_words.search(more.to_lower()) == null, "level %s denied line has no years, life or death: %s" % [id, more])
	# Every shift, seed 42: deny-then-approve per file. After each unnamed deny the denied line names that
	# citizen; after an unnamed approve it is gone; Mira's verdict never changes it; the peek line is untouched.
	var sim := ShiftSim.new(content, 42)
	var twin := ShiftSim.new(content, 42)
	var shown := 0
	var strangers_denied := 0
	for d in SLICE_DAYS:
		sim.start_shift()
		twin.start_shift()
		for i in sim.cases.size():
			var c: Dictionary = sim.cases[i]
			var before := sim.glass_denied_line()
			var verdict := "deny" if i % 2 == 0 else "approve"
			sim.decide(c, verdict)
			twin.decide(twin.cases[i], verdict)
			check(twin.glass_denied_line() == sim.glass_denied_line(), "day %d: the denied line is deterministic" % sim.day)
			if c["named"]:
				check(sim.glass_denied_line() == before, "day %d: Mira's verdict leaves the denied line as it was" % sim.day)
			elif verdict == "deny":
				# MIGRATED (Direction B1.2b, 2026-12-25, logged): denied lines take turns; still an exact match, counted here.
				var w := _denied_want(levels[sim.calibration_id()], strangers_denied, c).replace("{name}", String(c["name"])).replace("{glass}", sim.glass_noun())
				check(sim.glass_denied_line() == w, "day %d: denying %s shows their denied line" % [sim.day, c["name"]])
				strangers_denied += 0 if c.has("consent") else 1
				shown += 1
			else:
				check(sim.glass_denied_line() == "", "day %d: approving %s clears the denied line" % [sim.day, c["name"]])
		var rng_before := sim.rng.state
		sim.glass_denied_line()
		check(sim.rng.state == rng_before, "day %d: the denied line uses no rng" % sim.day)
		_finish_shift(sim)
		_finish_shift(twin)
	check(shown >= 7, "denied lines shown across the week (%d)" % shown)
	# Carry-over is exactly one shift, like the approvals.
	var c1 := ShiftSim.new(content, 7)
	c1.start_shift()
	check(c1.glass_denied_line() == "", "denied carry: day 1 starts with no denied line")
	var last := {}
	var nth := -1
	for c: Dictionary in c1.cases:
		c1.decide(c, "deny")
		if not c["named"]:
			last = c
			nth += 1
	_finish_shift(c1)
	c1.start_shift()
	# MIGRATED (Direction B1.2b, 2026-12-25, logged): denied lines take turns; still an exact match, counted here.
	var carry := _denied_want(levels[c1.calibration_id()], nth, last).replace("{name}", String(last["name"])).replace("{glass}", c1.glass_noun())
	check(c1.glass_denied_line() == carry, "denied carry: yesterday's last unnamed denial shows on the first peek")
	var c2 := ShiftSim.new(content, 7)
	c2.start_shift()
	for c: Dictionary in c2.cases:
		c2.decide(c, "deny")
	_finish_shift(c2)
	c2.start_shift()
	_finish_shift(c2)  # a shift with no decisions at all
	c2.start_shift()
	check(c2.glass_denied_line() == "", "denied carry: never reaches back two shifts")
	for c: Dictionary in c1.cases:
		c1.decide(c, "approve")
	check(c1.glass_denied_line() == "", "denied carry: an approval today clears it")
	# Missing data: no denied line, no crash.
	var bare := content.duplicate(true)
	for id: String in bare["glass"]["levels"]:
		bare["glass"]["levels"][id].erase("denied")
	var b := ShiftSim.new(bare, 3)
	b.start_shift()
	b.decide(b.cases[0], "deny")
	check(b.glass_denied_line() == "", "no denied line in data: nothing extra shows")


## The raw denied line expected after n earlier ordinary stranger denials in the run (data/glass.json denied, then
## denied_more in turn; a consent file has denied_consent, a cameo denied_cameo where there is one).
func _denied_want(vg: Dictionary, n: int, c: Dictionary) -> String:
	if c.has("consent"):
		return String(vg["denied_consent"])
	if String(c.get("cameo", "")) != "" and vg.has("denied_cameo"):
		return String(vg["denied_cameo"])
	var pool: Array = [vg["denied"]] + (vg.get("denied_more", []) as Array)
	return String(pool[n % pool.size()])


## Every denied line of a level (data/glass.json).
func _denied_lines(vg: Dictionary) -> Array[String]:
	var out: Array[String] = [String(vg["denied"]), String(vg["denied_consent"])]
	for l: String in (vg.get("denied_more", []) as Array) + ([vg["denied_cameo"]] if vg.has("denied_cameo") else []):
		out.append(l)
	return out


func _longest_denied(vg: Dictionary) -> String:
	var out := ""
	for l: String in _denied_lines(vg):
		if l.length() > out.length():
			out = l
	return out


## Deny every stranger on shifts 1-4: no line comes twice within any four ordinary denials in a row, and a
## denied consent file never reads as an ordinary one ("humming anyway", QA 2026-12-25).
func _test_denied_lines_vary() -> void:
	var fresh := true
	var consent_ok := true
	var consents := 0
	var nell_ok := true
	var nells := 0
	for sd in 40:
		var sim := ShiftSim.new(content, sd)
		for d in 4:
			sim.start_shift()
			var recent: Array[String] = []
			for c: Dictionary in sim.cases:
				if bool(c["named"]) or sim.is_concluded(c):
					continue
				sim.decide(c, "deny")
				var raw := sim.glass_denied_line().replace(String(c["name"]), "{name}")
				if String(c.get("cameo", "")) != "":
					nells += 1
					nell_ok = nell_ok and not raw.contains("Garden")
				if c.has("consent"):
					consents += 1
					consent_ok = consent_ok and raw == String(content["glass"]["levels"][sim.calibration_id()]["denied_consent"])
					continue
				fresh = _check_soft(not recent.has(raw), "denied lines: seed %d day %d repeats '%s'" % [sd, sim.day, raw]) and fresh
				recent.append(raw)
				if recent.size() > 3:
					recent.pop_front()
			_finish_shift(sim)
	check(fresh, "denied lines: shifts 1-4 never repeat one within four denials")
	check(consent_ok and consents > 0, "denied lines: a denied consent file has its own Glass line (%d)" % consents)
	check(nell_ok and nells > 0, "denied lines: Nell is nine, no Garden line for her (%d)" % nells)


## B1.2b: the Empty Desk card tells the clerk's own death first, on the right shift; every other ending keeps the
## shared title; the vents line shows only for a clerk who opened them and died at the desk.
func _test_clerk_death_words() -> void:
	var rcd: Dictionary = content["endings"]["roll_call"]
	var own: Dictionary = rcd["by_ending"]["empty_desk"]
	check(String(own["opening"]) == "You died at your desk, on shift {day}." and String(own["title_none"]) == "No stranger did.", "clerk death: narrative's words verbatim")
	var vents := String(content["endings"]["recap"]["ending_flag_lines"]["empty_desk"]["vents_opened"])
	var sim := ShiftSim.new(content, 5)
	sim.start_shift()
	sim.decide(sim.cases[0], "deny")
	var alive := sim.roll_call()
	check(String(alive["opening"]) == "" and String(alive["title"]) == String(rcd["title_none"]), "clerk death: a living clerk's card keeps the shared title")
	sim.flags["vents_opened"] = true
	check(not sim.recap().has(vents), "clerk death: a living clerk who opened the vents has no empty chair")
	sim.scores["conscience"] = -20  # past the Caretaker's floor
	sim.scores["clock"] = 0.0
	var rc := sim.roll_call()
	check(String(sim.ending()["id"]) == "empty_desk" and String(rc["opening"]) == "You died at your desk, on shift 1." and String(rc["title"]) == "No stranger did.", "clerk death: the clerk first, then the strangers: %s / %s" % [rc["opening"], rc["title"]])
	sim.flags["code_copied"] = true
	check(sim.recap()[-1] == vents and sim.flag_recap().is_empty(), "clerk death: opened vents close the record, in place of the code's line")
	sim.flags.erase("vents_opened")
	check(not sim.recap().has(vents) and sim.flag_recap().size() == 1, "clerk death: no vents, no vents line, the code keeps its own")
	var stranger: Dictionary = sim.history[0]
	stranger["verdict"] = "approve"
	stranger["named"] = false
	stranger["cameo"] = ""
	stranger["years_before"] = 1.0
	stranger["years_after"] = 0.0
	check(String(sim.roll_call()["title"]) == String(rcd["title"]), "clerk death: with a dead stranger the names keep their title")
	# The real card: the clerk's line is the first text on it, in view from the first beat of the reveal.
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = sim
	desk._show_ending()
	await process_frame
	var parsed: String = desk.shown_roll_call()
	var first := parsed.strip_edges().get_slice("\n", 0)
	check(first == String(rc["opening"]), "clerk death: the card opens with the clerk: '%s'" % first)
	check(desk._roll_text.visible_characters >= parsed.find(String(rcd["title"])) + String(rcd["title"]).length(), "clerk death: opening and title show before the first name")
	check(desk._roll_text.text.contains("[font_size=%d]%s" % [desk.OPENING_FONT, rc["opening"]]) and desk.OPENING_FONT > GameSkin.CARD_FONT, "clerk death: the biggest words on the card")
	check(desk._reveal_marks.size() == 1, "clerk death: the dead stranger still has a beat")
	desk._finish_reveal()
	desk._start_over()
	check(String(desk.sim.roll_call()["opening"]) == "", "clerk death: Start over clears it")
	desk.queue_free()
	await process_frame


## The desk: deny an unnamed file, press G: the peek line stays as it was and the denied line shows under it;
## approving the next unnamed file and peeking next shift hides it again. The longest peek line plus the
## denied line, at every level, with a long name, fit the Glass panel without overlapping.
func _test_desk_glass_denial() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 11)
	desk._show_intro()
	desk._begin_cases()
	check(not desk._glass_denied.visible, "desk glass denial: hidden at the start")
	var idx := -1
	for i in desk.sim.cases.size():
		if not desk.sim.cases[i]["named"]:
			idx = i
			break
	check(idx >= 0, "desk glass denial: shift 1 has an unnamed file")
	while desk.case_index <= idx:
		desk._stamp("deny")
	var c: Dictionary = desk.sim.cases[idx]
	desk.handle_key(KEY_G)
	await process_frame
	var denied := String(content["glass"]["levels"][desk.sim.calibration_id()]["denied"]).replace("{name}", String(c["name"])).replace("{glass}", desk.sim.glass_noun())
	check(denied == desk.sim.glass_denied_line(), "desk glass denial: the desk and the sim agree")
	# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_glass(); same comparison.
	check(desk.shown_glass() == desk.sim.glass_peek_line(), "desk glass denial: the peek line is unchanged")
	# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_glass_denied() ("" when hidden, so also stricter; the visible check stays); same comparison.
	check(desk._glass_denied.visible and desk.shown_glass_denied() == denied, "desk glass denial: G after denying %s shows their denied line" % c["name"])
	var t_rect: Rect2 = desk._glass_text.get_rect()
	var d_rect: Rect2 = desk._glass_denied.get_rect()
	check(t_rect.end.y <= d_rect.position.y + 0.5, "desk glass denial: peek text area ends above the denied line")
	desk._show_intro()
	check(not desk._glass_denied.visible and desk._glass_text.offset_bottom == 0.0, "desk glass denial: the next intro card hides it and gives the text its room back")
	desk.sim = ShiftSim.new(Content.load_all(), 11)
	desk._show_intro()
	desk._begin_cases()
	while desk.case_index <= idx:  # same seed, same deal: idx is the first unnamed file
		desk._stamp("deny")
	desk._peek()
	check(desk._glass_denied.visible, "desk glass denial: shows after denying the first file and peeking")
	desk.sim = ShiftSim.new(Content.load_all(), 5)  # what the ending card's Start over does (a fresh sim, then the intro)
	desk._show_intro()
	check(not desk._glass_denied.visible, "desk glass denial: Start over hides it")
	# Longest generated name over many deals (like the vignette fit test), plus a margin of 3 letters.
	var long_name := ""
	for sd in 30:
		var g := ShiftSim.new(content, 100 + sd)
		for d in SLICE_DAYS:
			g.start_shift()
			for cc: Dictionary in g.cases:
				if String(cc["name"]).length() > long_name.length():
					long_name = String(cc["name"])
	long_name += "abc"
	var fits := true
	for id: String in content["glass"]["levels"]:
		var lv: Dictionary = content["glass"]["levels"][id]
		var longest := ""
		for line: Variant in lv["approved"].values() + lv["idle"]:
			if String(line).length() > longest.length():
				longest = String(line)
		desk._refresh_glass(longest.replace("{name}", long_name), -1.0, _longest_denied(lv).replace("{name}", long_name))
		await process_frame
		var lbl: Label = desk._glass_text
		var dl: Label = desk._glass_denied
		var h: float = lbl.get_line_count() * lbl.get_line_height()
		var dh: float = dl.get_line_count() * dl.get_line_height()
		var room: float = desk._glass_view.size.y - desk.GLASS_DENIED_H
		fits = fits and _check_soft(h <= room and dh <= desk.GLASS_DENIED_H and dl.get_rect().end.y <= desk._glass_view.size.y + 0.5 and dl.get_rect().position.y >= room - 0.5, "glass %s: longest line (%.0f <= %.0f) and denied line (%.0f <= %.0f) fit" % [id, h, room, dh, desk.GLASS_DENIED_H])
	check(fits, "every level's longest Glass line plus its denied line fits the Glass panel")
	desk.queue_free()
	await process_frame


## The desk shows the vignette: approve an unnamed file, stamp the next, press G, see the first citizen's outcome
## (G at once shows an idle line: their outcome is already under the file); the longest
## outcome at every level, with the longest generated name, fits the Glass panel.
func _test_desk_glass_vignette() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 11)
	desk._show_intro()
	desk._begin_cases()
	var idx := -1
	for i in desk.sim.cases.size():
		if not desk.sim.cases[i]["named"]:
			idx = i
			break
	check(idx >= 0, "desk glass: shift 1 has an unnamed file")
	while desk.case_index < idx:
		desk._stamp("deny")
	var c: Dictionary = desk.sim.cases[idx]
	desk._stamp("approve")
	desk.handle_key(KEY_G)
	await process_frame
	var want := String(content["glass"]["levels"][desk.sim.calibration_id()]["approved"][c["request"]["id"]]).replace("{name}", String(c["name"]))
	check(desk.shown_consequence() == want and _glass_idle_lines(desk.sim.content, desk.sim).has(desk.shown_glass()), "desk glass: G right after approving %s does not repeat the line under the file" % c["name"])
	# MIGRATED (Direction B2.2c, 2026-12-27, logged): the outcome is looked at after the next stamp; same comparison.
	desk.sim = ShiftSim.new(Content.load_all(), 11)
	desk._show_intro()
	desk._begin_cases()
	while desk.case_index < idx:
		desk._stamp("deny")
	desk._stamp("approve")
	desk._stamp("deny")
	desk.handle_key(KEY_G)
	await process_frame
	# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_glass(); same comparison.
	check(desk.shown_glass() == want, "desk glass: G after approving %s shows their outcome" % c["name"])
	# Fit: longest line per level, longest name seen over many deals.
	var longest_name := ""
	for s in 30:
		var g := ShiftSim.new(content, 100 + s)
		for d in SLICE_DAYS:
			g.start_shift()
			for cc: Dictionary in g.cases:
				if String(cc["name"]).length() > longest_name.length():
					longest_name = String(cc["name"])
	await process_frame
	var fits := true
	for id: String in content["glass"]["levels"]:
		var longest := ""
		for line: Variant in content["glass"]["levels"][id]["approved"].values() + content["glass"]["levels"][id]["idle"]:
			var filled := String(line).replace("{name}", longest_name)
			if filled.length() > longest.length():
				longest = filled
		desk._refresh_glass(longest)
		await process_frame
		var lbl: Label = desk._glass_text
		var h: float = lbl.get_line_count() * lbl.get_line_height()
		fits = fits and _check_soft(h <= desk._glass_view.size.y, "glass %s: longest line fits (%.0f <= %.0f)" % [id, h, desk._glass_view.size.y])
	check(fits, "every level's longest Glass line fits the Glass panel")
	desk.queue_free()
	await process_frame


## Idle Glass lines for a sim's current calibration level (calibration glass_peek + glass.json idle), filled.
func _glass_idle_lines(content: Dictionary, sim: ShiftSim) -> Array:
	var out: Array = []
	for lv: Dictionary in content["calibration"]["levels"]:
		if lv["id"] == sim.calibration_id() and String(lv.get("glass_peek", "")) != "":
			out.append(String(lv["glass_peek"]).replace("{glass}", sim.glass_noun()))
	for line: Variant in content["glass"]["levels"].get(sim.calibration_id(), {}).get("idle", []):
		out.append(String(line).replace("{glass}", sim.glass_noun()))
	return out


## Choose the first directive option and end the shift.
func _finish_shift(sim: ShiftSim) -> void:
	sim.choose_directive(String(Content.directive_by_id(sim.content, String(sim.shift["directive"]))["options"][0]["id"]))
	sim.end_shift()


## Friction slice 4 (b): the status bar shows only the shift (no '%', no bare Heartbeat/Ambience word), on
## every shift; the sky in the Glass panel still reads clearly grey by planet 70 and clear at 0.
func _test_desk_status_bar() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 5)
	# The old bare pulse words; the label is gone from data, so no recalibration row crosses out a word
	# the desk never shows.
	var pulse_words := {"Heartbeat": true, "Ambience": true}
	for lv: Dictionary in content["calibration"]["levels"]:
		check(not lv["labels"].has("pulse"), "calibration level %s has no unused 'pulse' label" % lv["id"])
	for d in SLICE_DAYS:
		desk.sim.start_shift()
		desk._update_status()
		var st := String(desk._status.text)
		check(not st.contains("%"), "status bar day %d has no '%%': %s" % [desk.sim.day, st])
		check(st.contains(str(desk.sim.day)), "status bar day %d still shows the shift" % desk.sim.day)
		for w: String in pulse_words:
			check(not st.contains(w), "status bar day %d has no bare '%s'" % [desk.sim.day, w])
		_finish_shift(desk.sim)
	var clear: Color = Color("#bfe3f0")
	var smog_c: Color = desk.C_SMOG
	desk.sim.scores["planet"] = 0
	desk._refresh_glass("")
	check(desk._glass_view.color.is_equal_approx(clear), "sky is clear at planet 0")
	desk.sim.scores["planet"] = 70
	desk._refresh_glass("")
	var c: Color = desk._glass_view.color
	var d_smog := Vector3(c.r - smog_c.r, c.g - smog_c.g, c.b - smog_c.b).length()
	var d_clear := Vector3(c.r - clear.r, c.g - clear.g, c.b - clear.b).length()
	check(d_smog * 2.0 < d_clear, "sky at planet 70 reads clearly grey (%.2f to smog vs %.2f to clear)" % [d_smog, d_clear])
	check(c.get_luminance() < clear.get_luminance() - 0.25, "sky at planet 70 is clearly darker than a clear sky")
	desk.queue_free()
	await process_frame


## Friction slice 4 (c)+(d): the narrative rewrites and the renamed generated citizen are in the data.
func _test_friction_slice4_text() -> void:
	var truth := {}
	for lv: Dictionary in content["calibration"]["levels"]:
		if lv["id"] == "truth":
			truth = lv
	check(String(truth.get("glass_peek", "")) == "Beyond the dome: grey sky, grey rivers. Something small is still moving.", "truth glass_peek rewritten")
	check(String(content["endings"]["recap"]["named_fate"]["gone"]) == "{name} spent every year she had at your desk. The {glass} still shows her bench.", "named_fate.gone rewritten")
	check(String(content["glass"]["levels"]["retired"]["approved"]["youth_cream"]) == "{name} looks younger. {name}'s hands do not.", "retired youth_cream rewritten")
	check(String(content["glass"]["levels"]["truth"]["approved"].get("youth_cream", "")) == "{name}'s face is brand new. The Garden has already sent for them.", "truth youth_cream rewritten (2026-12-17 panel): 'looks twenty' could be said of a 19-year-old")
	check(not FileAccess.get_file_as_string("res://data/glass.json").contains("looks twenty"), "the old 'looks twenty' line is gone from data/glass.json")
	var names: Array = content["citizens"]["first_names"]
	check(not names.has("Eva") and names.find("Elin") == 8, "first name 'Eva' renamed 'Elin' at the same index")


## Playtest pass 2026-12-04: the intro card names rule changes; no generated citizen shares a named citizen's surname.
func _test_playtest_pass_1() -> void:
	var labels: Dictionary = content["shifts"]["rule_change"]
	check(String(labels.get("added", "")) != "" and String(labels.get("lifted", "")) != "", "rule_change labels in data")
	var sim := ShiftSim.new(content, 7)
	var ok := true
	var any_lifted := false
	for d in SLICE_DAYS:
		sim.start_shift()
		var lines := sim.rule_change_lines()
		var prev := Content.shift_for_day(content, sim.day - 1)
		var expect: Array[String] = []
		if not prev.is_empty():
			var prev_ids: Array = prev["rules"].map(func(r: Dictionary) -> String: return String(r["id"]))
			var now_ids: Array = sim.shift["rules"].map(func(r: Dictionary) -> String: return String(r["id"]))
			for r: Dictionary in sim.shift["rules"]:
				if not prev_ids.has(String(r["id"])):
					expect.append("%s: %s" % [labels["added"], r["text"]])
			for r: Dictionary in prev["rules"]:
				if not now_ids.has(String(r["id"])):
					# MIGRATED (Direction B1.2d, 2026-12-24, logged): a lifted rule has its own words; its rule text is an order.
					expect.append("%s: %s" % [labels["lifted"], labels["lifted_text"][r["id"]]])
					ok = ok and _check_soft(not lines.has("%s: %s" % [labels["lifted"], r["text"]]) and not String(labels["lifted_text"][r["id"]]).contains("Deny"), "day %d: lifted %s does not read as an order" % [sim.day, r["id"]])
					any_lifted = true
		ok = ok and _check_soft(lines == expect, "day %d: rule change lines match the data diff" % sim.day)
		if sim.day == 1:
			ok = ok and _check_soft(lines.is_empty(), "day 1: no rule change lines")
		if sim.day == 5:  # hard-coded from today's data: one new rule, then two lifted, in that order
			ok = ok and _check_soft(lines.size() == 3 and lines[0].begins_with(String(labels["added"]) + ": Citizens under 25")
				and lines[1].begins_with(String(labels["lifted"]) + ": District 7") and lines[2] == String(labels["lifted"]) + ": 80 Comfort Credits is no longer the limit.",
				"day 5: new under-25 rule, then District 7 and >80 lifted (got %s)" % [lines])
	check(ok, "rule change lines on every shift")
	check(any_lifted, "at least one shift lifts a rule (lifted label exercised)")
	# Desk: the card shows them and still fits (the per-day fit check is in _test_calibration_ui too).
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 99)
	var shown := true
	for d in SLICE_DAYS:
		desk._show_intro()
		await process_frame
		# B1.2d: the card opens over an empty desk (from day 2 a file was stamped and the next one lay there).
		shown = shown and _check_soft(desk.shown_file() == "" and not desk._file_ghost.visible, "day %d: no old file behind the intro card" % desk.sim.day)
		for line: String in desk.sim.rule_change_lines():
			# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card() (the displayed card text: BBCode stripped, escapes undone; the needle holds no BBCode, so "shows" now means the player can read it); same comparison.
			shown = shown and _check_soft(desk.shown_card().contains(line), "day %d card shows '%s'" % [desk.sim.day, line])
		shown = shown and _check_soft(desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "day %d: intro text with rule changes fits" % desk.sim.day)
		var shared := String(content["shifts"]["intro_line"])
		var recal_day: bool = not desk.sim.calibration_changes().is_empty() and not desk.sim.rule_change_lines().is_empty()
		# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card() (the displayed card text: BBCode stripped, escapes undone; the needle holds no BBCode, so "shows" now means the player can read it); same comparison.
		shown = shown and _check_soft(desk.shown_card().contains(shared) != recal_day or desk.sim.day == 1,
			"day %d: shared intro line shown unless it is a recalibration day with rule changes" % desk.sim.day)
		shown = shown and _check_soft(desk._overlay.get_combined_minimum_size().y <= desk.OVERLAY_SIZE.y, "day %d: intro card keeps its size with rule changes" % desk.sim.day)
		desk._begin_cases()
		desk._stamp("deny")
		shown = shown and _check_soft(desk.shown_file() != "" and desk._file_ghost.visible, "day %d: a file on the desk and one leaving before the next card" % desk.sim.day)
	check(shown, "desk intro cards show rule changes and fit")
	desk.queue_free()
	await process_frame
	# Surnames: a generated citizen never shares a named citizen's surname (testers read "Mara Calder" as Mira).
	var lasts: Array = content["citizens"]["last_names"]
	var clash := false
	for n: Dictionary in content["citizens"]["named"]:
		var parts := String(n["name"]).split(" ")
		clash = clash or lasts.has(parts[parts.size() - 1])
	check(not clash, "no generated surname matches a named citizen's surname")
	check(lasts.size() == 10 and String(lasts[6]) == "Wren", "Calder replaced at the same index (seeded surnames keep their slots)")
	var gen_ok := true
	for seed in 50:
		var s2 := ShiftSim.new(content, seed)
		for d in SLICE_DAYS:
			s2.start_shift()
			for c: Dictionary in s2.cases:
				if not bool(c.get("named", false)) and String(c.get("name", "")).ends_with(" Calder"):
					gen_ok = false
	check(gen_ok, "50 seeds x 7 shifts: no generated citizen named Calder")


# ---------- the dome jingle, slice 1: stamp thunk + first chime note (2026-12-04) ----------

## Zero crossings of `smp` between `from_s` and `to_s` seconds (a pitch check without an FFT).
func _crossings(smp: PackedFloat32Array, rate: float, from_s: float, to_s: float) -> int:
	var n := 0
	for i in range(int(from_s * rate) + 1, mini(int(to_s * rate), smp.size())):
		if (smp[i - 1] < 0.0) != (smp[i] < 0.0):
			n += 1
	return n


func _peak(smp: PackedFloat32Array, rate: float, from_s: float, to_s: float) -> float:
	var p := 0.0
	for i in range(int(from_s * rate), mini(int(to_s * rate), smp.size())):
		p = maxf(p, absf(smp[i]))
	return p


func _test_stamp_sound() -> void:
	var ss: Dictionary = content["shifts"].get("stamp_sound", {})
	var hz := float(ss.get("chime_hz", 0.0))
	check(hz >= 200.0 and hz <= 2000.0, "stamp sound: data chime_hz is a bell-range note (got %s)" % hz)
	check(float(ss.get("volume_db", 1.0)) <= 0.0, "stamp sound: data volume_db is not above 0 dB")
	var rate := StampSound.MIX_RATE
	var deny := StampSound.stamp_samples(rate, "deny", hz)
	var appr := StampSound.stamp_samples(rate, "approve", hz)
	check(deny.size() == int(StampSound.THUNK_DECAY * 4.0 * rate), "stamp sound: a denial is just the short thunk")
	check(appr.size() == int((StampSound.CHIME_DELAY + StampSound.CHIME_DECAY * 4.0) * rate), "stamp sound: an approval rings on for the chime")
	check(appr.size() < int(1.5 * rate), "stamp sound: an approval is over in under 1.5 s (fast stamping)")
	check(_peak(deny, rate, 0.0, 0.03) > 0.3, "stamp sound: the thunk hits at once")
	var bounded := true
	for v in appr + deny:
		bounded = bounded and absf(v) <= 1.0
	check(bounded, "stamp sound: samples stay within [-1, 1]")
	# Same thunk either way: the approval's first frames before the chime match the denial's.
	var cut := int(StampSound.CHIME_DELAY * rate)
	check(appr.slice(0, cut) == deny.slice(0, cut), "stamp sound: approve and deny share the same thunk")
	# After the thunk has died away, the approval still rings at the chime's pitch.
	var from_s := StampSound.THUNK_DECAY * 4.0 + 0.05
	var to_s := from_s + 0.3
	check(_peak(appr, rate, from_s, to_s) > 0.05, "stamp sound: the chime is audible after the thunk")
	var want := 2.0 * hz * (to_s - from_s)
	var got := _crossings(appr, rate, from_s, to_s)
	check(absf(got - want) <= want * 0.05, "stamp sound: the chime rings at chime_hz (%d crossings, want ~%d)" % [got, roundi(want)])
	check(StampSound.stamp_samples(rate, "approve", 0.0) == deny, "stamp sound: chime_hz 0 = just the thunk")
	check(StampSound.stamp_samples(rate, "maybe", hz).is_empty(), "stamp sound: an unknown verdict is silent")
	check(appr == StampSound.stamp_samples(rate, "approve", hz), "stamp sound: samples are deterministic")
	# One helper, no copy: both sounds sit on ToneVoice and build tones with its add_tone.
	for path in ["res://scripts/ui/heartbeat.gd", "res://scripts/ui/stamp_sound.gd"]:
		var src := FileAccess.get_file_as_string(path)
		check(src.contains("extends ToneVoice") and src.contains("add_tone("), "sound helper: %s extends ToneVoice and uses add_tone" % path.get_file())
		check(not src.contains("AudioStreamGenerator.new") and not src.contains("exp(-t"), "sound helper: %s copies no generator or envelope code" % path.get_file())
	check(Heartbeat.MIX_RATE == ToneVoice.MIX_RATE and StampSound.MIX_RATE == ToneVoice.MIX_RATE, "sound helper: one mix rate")


func _diff(a: PackedFloat32Array, b: PackedFloat32Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(mini(a.size(), b.size()))
	for i in out.size():
		out[i] = a[i] - b[i]
	return out


## The dome jingle, rest (2026-12-13): on an approval the chime is followed by the rest of the jingle
## (data/shifts.json stamp_sound.jingle_hz), and its low end turns from a bell into a heartbeat by
## heart_full_day (7). Every approval stays the one-note approval's length (fast stamping, one sound).
func _test_dome_jingle() -> void:
	var ss: Dictionary = content["shifts"]["stamp_sound"]
	var hz := float(ss["chime_hz"])
	var jingle := PackedFloat32Array(ss.get("jingle_hz", []))
	var bells := jingle.size() >= 1 and jingle.size() <= 4
	for n in jingle:
		bells = bells and n >= 200.0 and n <= 2000.0
	check(bells, "dome jingle: data jingle_hz is 1-4 bell-range notes (got %s)" % [jingle])
	check(jingle.size() == 3 and jingle[jingle.size() - 1] < jingle[0] and jingle[0] < hz, "dome jingle: four notes in all with the chime, falling to a low end")
	check(int(ss.get("heart_full_day", 0)) == 7, "dome jingle: the low end is a heartbeat by shift 7 (data heart_full_day)")
	check(StampSound.heart_blend(1, 7) == 0.0 and StampSound.heart_blend(7, 7) == 1.0 and StampSound.heart_blend(9, 7) == 1.0, "dome jingle: heart 0 on shift 1, 1 from shift 7 on")
	check(is_equal_approx(StampSound.heart_blend(4, 7), 0.5) and StampSound.heart_blend(3, 7) < StampSound.heart_blend(4, 7), "dome jingle: the heartbeat grows shift by shift (shift 4 = half)")
	check(StampSound.heart_blend(5, 1) == 0.0 and StampSound.heart_blend(5, 0) == 0.0 and StampSound.heart_blend(0, 7) == 0.0, "dome jingle: heart_full_day <= 1 never turns, and day 0 is a bell")
	var rate := StampSound.MIX_RATE
	var one := StampSound.stamp_samples(rate, "approve", hz)
	var deny := StampSound.stamp_samples(rate, "deny", hz)
	var same_len := true
	var bounded := true
	for h in [0.0, 0.5, 1.0]:
		var smp := StampSound.jingle_samples(rate, "approve", hz, jingle, h)
		same_len = same_len and smp.size() == one.size()
		for v in smp:
			bounded = bounded and absf(v) <= 1.0
	check(same_len, "dome jingle: an approval is the one-note approval's length whatever the heart (one sound at a time)")
	check(bounded, "dome jingle: samples stay within [-1, 1]")
	var headroom := true
	for h in [0.0, 0.5, 1.0]:
		headroom = headroom and _peak(StampSound.jingle_samples(rate, "approve", hz, jingle, h), rate, 0.0, 2.0) < 0.95
	check(headroom, "dome jingle: never pressed into the clamp (peak < 0.95 at every heart)")
	check(StampSound.jingle_samples(rate, "deny", hz, jingle, 1.0) == deny, "dome jingle: a denial is just the thunk")
	check(StampSound.jingle_samples(rate, "approve", 0.0, jingle, 1.0) == deny, "dome jingle: chime_hz 0 (a death) = no jingle, just the thunk")
	check(StampSound.jingle_samples(rate, "maybe", hz, jingle, 0.0).is_empty(), "dome jingle: an unknown verdict is silent")
	check(StampSound.jingle_samples(rate, "approve", hz, PackedFloat32Array(), 1.0) == one, "dome jingle: no notes = the one-note approval")
	var full := StampSound.jingle_samples(rate, "approve", hz, jingle, 0.0)
	check(full == StampSound.jingle_samples(rate, "approve", hz, jingle, 0.0), "dome jingle: samples are deterministic")
	var second := int((StampSound.CHIME_DELAY + StampSound.JINGLE_STEP) * rate)
	check(full.slice(0, second) == one.slice(0, second), "dome jingle: thunk and chime first, unchanged")
	# Each note on its own (the jingle with it minus the jingle without it) rings at its pitch, in order.
	var notes_ok := true
	for k in jingle.size():
		var with_k := StampSound.jingle_samples(rate, "approve", hz, jingle.slice(0, k + 1), 0.0)
		var without := StampSound.jingle_samples(rate, "approve", hz, jingle.slice(0, k), 0.0)
		var note := _diff(with_k, without)
		var at := StampSound.CHIME_DELAY + StampSound.JINGLE_STEP * (k + 1)
		var want := 2.0 * jingle[k] * 0.2
		var got := _crossings(note, rate, at + 0.002, at + 0.202)
		notes_ok = notes_ok and _check_soft(absf(got - want) <= want * 0.06 and _peak(note, rate, 0.0, at - 0.001) == 0.0 and _peak(note, rate, at, at + 0.05) > 0.1, "jingle note %d: %d crossings, want ~%d, starts at %.2f s" % [k + 1, got, roundi(want), at])
	check(notes_ok, "dome jingle: each note rings at its pitch, one after another")
	check(_peak(full, rate, one.size() / rate - 0.02, one.size() / rate) < 0.01, "dome jingle: every note has died away by the end (no click)")
	# The low end: heart 0 = a bell at the last note's pitch, heart 1 = a heartbeat lub-dub at the
	# heartbeat's own pitch with no bell left, heart 0.5 = both, each half as loud.
	var rest := jingle.slice(0, jingle.size() - 1)
	var at_low := StampSound.CHIME_DELAY + StampSound.JINGLE_STEP * jingle.size()
	var base := StampSound.jingle_samples(rate, "approve", hz, rest, 0.0)
	var bell := _diff(StampSound.jingle_samples(rate, "approve", hz, jingle, 0.0), base)
	var heart := _diff(StampSound.jingle_samples(rate, "approve", hz, jingle, 1.0), base)
	var half := _diff(StampSound.jingle_samples(rate, "approve", hz, jingle, 0.5), base)
	var bell_x := _crossings(bell, rate, at_low + 0.002, at_low + 0.102)
	var heart_x := _crossings(heart, rate, at_low + 0.002, at_low + 0.102)
	var lub_want := 2.0 * Heartbeat.LUB_HZ * 0.1
	check(absf(bell_x - 2.0 * jingle[jingle.size() - 1] * 0.1) <= 4.0, "dome jingle: on shift 1 the low end is a bell (%d crossings)" % bell_x)
	check(absf(heart_x - lub_want) <= 3.0, "dome jingle: on shift 7 the low end is a heartbeat's lub at Heartbeat.LUB_HZ (%d crossings, want ~%d)" % [heart_x, roundi(lub_want)])
	check(_peak(heart, rate, at_low, at_low + 0.05) > _peak(bell, rate, at_low, at_low + 0.05), "dome jingle: the heartbeat thumps louder than the bell it replaces")
	var dub_at := at_low + StampSound.HEART_DUB_S
	check(_peak(heart, rate, dub_at, dub_at + 0.03) > 0.3 and _peak(heart, rate, dub_at - 0.02, dub_at - 0.001) < _peak(heart, rate, dub_at, dub_at + 0.03), "dome jingle: the heartbeat has its dub")
	var half_ok := true
	for i in range(int(at_low * rate), int((at_low + 0.3) * rate)):
		half_ok = half_ok and absf(half[i] - 0.5 * (bell[i] + heart[i])) < 0.002
	check(half_ok, "dome jingle: halfway (shift 4) the low end is half bell, half heartbeat")


func _test_desk_dome_jingle() -> void:
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	var ss: Dictionary = content["shifts"]["stamp_sound"]
	var jingle := PackedFloat32Array(ss["jingle_hz"])
	var snd: StampSound = desk._stamp_sound
	check(desk._jingle_hz == jingle and desk._heart_full_day == int(ss["heart_full_day"]), "desk dome jingle: notes and heart_full_day come from data")
	var one_len := StampSound.stamp_samples(StampSound.MIX_RATE, "approve", float(ss["chime_hz"])).size()
	var denials := 0
	for target: int in [1, 4, 7]:
		_desk_to_day(desk, 7, target)
		desk._begin_cases()
		while desk.case_index < desk.sim.cases.size() and (desk.sim.approval_kills(desk.sim.cases[desk.case_index]) or desk.sim.is_concluded(desk.sim.cases[desk.case_index])):
			if desk.sim.is_concluded(desk.sim.cases[desk.case_index]):
				desk._conclude_current()
			else:
				desk._stamp("deny")
		check(desk.case_index < desk.sim.cases.size(), "desk dome jingle: day %d has a file whose approval kills nobody" % target)
		desk._stamp("approve")
		await process_frame
		var want_h := StampSound.heart_blend(target, 7)
		check(snd.last_verdict == "approve" and snd.last_jingle == jingle and is_equal_approx(snd.last_heart, want_h), "desk dome jingle: day %d an approval rings the jingle, low end %.2f heartbeat (got %.2f)" % [target, want_h, snd.last_heart])
		check(snd._frames.size() == one_len, "desk dome jingle: day %d one sound's length, never longer" % target)
		desk._stamp_sound.stop()
		while desk.case_index < desk.sim.cases.size() and desk.sim.is_concluded(desk.sim.cases[desk.case_index]):
			desk._conclude_current()
		if desk.case_index >= desk.sim.cases.size():
			continue
		desk._stamp("deny")
		await process_frame
		denials += 1
		check(snd.last_verdict == "deny" and snd.last_jingle.is_empty() and snd.last_heart == 0.0, "desk dome jingle: day %d a denial rings no jingle" % target)
		desk._stamp_sound.stop()
	desk.queue_free()
	await process_frame

func _test_desk_stamp_sound() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 7)
	var snd: StampSound = desk._stamp_sound
	var hz := float(desk.sim.content["shifts"]["stamp_sound"]["chime_hz"])
	check(is_equal_approx(desk._chime_hz, hz), "desk stamp sound: chime_hz comes from data")
	desk._show_intro()
	desk._begin_cases()
	var ok := true
	var n := 0
	for verdict in ["approve", "deny", "approve"]:
		if desk.case_index >= desk.sim.cases.size():
			break
		desk._stamp(verdict)
		await process_frame  # like real key presses: one stamp per frame (no leaked playbacks)
		n += 1
		var want := StampSound.stamp_samples(StampSound.MIX_RATE, verdict, hz).size()
		ok = ok and _check_soft(snd.plays == n and snd.last_verdict == verdict, "stamp %d: the desk plays the %s sound" % [n, verdict])
		# A new stamp cuts the last sound: one sound's worth of frames, never stacked.
		ok = ok and _check_soft(snd.is_sounding() and snd._frames.size() == want, "stamp %d: one sound at a time" % n)
	check(n == 3 and ok, "desk stamp sound: every stamp thunks, approvals chime, fast stamps cut rather than stack")
	snd._process(60.0)
	check(not snd.is_sounding(), "desk stamp sound: the sound ends by itself")
	if desk.case_index < desk.sim.cases.size():
		desk._stamp("approve")
		await process_frame
		desk._show_intro()
		check(not snd.is_sounding(), "desk stamp sound: the intro card (and Start over) stops a ringing chime")
	# The heartbeat is a separate voice: a stamp sound never blocks the next price's heartbeat.
	check(desk._heartbeat != null and desk._heartbeat != snd, "desk stamp sound: its own voice, apart from the heartbeat")
	desk.queue_free()
	await process_frame


## Direction B1.5: the stamp lands. Hit-pause and shake grow with the years moved; a named face ages on the approved
## file while the next one waits; a stamp input in that time only brings the next file.
func _test_desk_slam() -> void:
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 7)
	desk._show_intro()
	desk._begin_cases()
	desk._card_tween.custom_step(5.0)
	var far := {}
	var rest := {}
	for years: float in [0.0, 1.0, 5.0, 9.0]:
		desk._play_stamp("approve", "x", -1.0, false, false, years)
		rest[years] = desk._ghost_extra
		desk._shake_tween.custom_step(desk.SLAM_TIME + desk.SHAKE_STEP)
		far[years] = desk._shake.position.length()
	desk._play_stamp("approve", "x", -1.0, true, false, 0.5)
	desk._shake_tween.custom_step(desk.SLAM_TIME + desk.SHAKE_STEP)
	check(rest[0.0] == 0.0 and rest[1.0] > 0.0 and rest[5.0] > rest[1.0] and is_equal_approx(rest[9.0], desk.PAUSE_MAX) and is_equal_approx(desk._ghost_extra, desk.PAUSE_MAX), "slam: the hit-pause grows with the years moved, up to a cap; a death takes it all (%s)" % rest)
	check(far[0.0] > 0.0 and far[1.0] > far[0.0] and far[5.0] > far[1.0] and is_equal_approx(far[9.0], far[5.0]) and desk._shake.position.length() > far[9.0], "slam: so does the shake, always short of a death's (%s)" % far)
	desk._play_stamp("approve", "x", -1.0, false, false, 5.0)
	desk._ghost_tween.custom_step(desk.SLAM_TIME + 0.001)
	desk._ghost_tween.custom_step(desk.PAUSE_MAX * 0.5)
	check(desk._stamp_mark.scale.is_equal_approx(desk._squash_to) and desk._squash_to != Vector2.ONE and desk._file_ghost.position == Vector2.ZERO, "slam: in the pause the mark holds still where it landed")
	GameSettings.reduced_motion = true
	desk._play_stamp("approve", "x", -1.0, true, false, 5.0)
	check(desk._ghost_extra == 0.0, "slam: no hit-pause with reduced motion")
	GameSettings.reduced_motion = false
	desk._clear_file()
	# The real stamp hands over the years it moved, and the next file waits for the pause.
	desk._show_case()
	desk._card_tween.custom_step(5.0)
	while bool(desk.sim.cases[desk.case_index]["named"]):
		desk._stamp("deny")
	var c: Dictionary = desk.sim.cases[desk.case_index]
	var moved: float = desk.sim.years_left(c) - desk.sim.years_after(c, "approve")
	desk._stamp("approve")
	check(moved > 0.0 and is_equal_approx(desk._ghost_extra, minf(moved * GameSkin.PAUSE_PER_YEAR, desk.PAUSE_MAX)) and not desk._ageing, "slam: a stranger's approval pauses for its own years (%s)" % moved)
	for dies: bool in [false, true]:
		await _slam_ageing(desk, dies)
	desk.queue_free()
	await process_frame


func _slam_ageing(desk: Control, dies: bool) -> void:
	var at := "slam, she %s" % ("dies" if dies else "lives")
	var press := InputEventKey.new()
	press.keycode = KEY_A
	press.pressed = true
	for hurry: bool in [false, true]:
		desk.sim = ShiftSim.new(Content.load_all(), 4242)
		desk._show_intro()
		desk._begin_cases()
		while not bool(desk.sim.cases[desk.case_index]["named"]):
			desk._stamp("deny")
		var hers: Dictionary = desk.sim.cases[desk.case_index]
		if dies:
			desk.sim.named_years["mira"] = 0.1
			hers["years_left"] = 0.1
		desk._show_case()
		desk._card_tween.custom_step(5.0)
		var before: float = desk._file_portrait.shown
		var ghost: CitizenPortrait = desk._ghost_portrait
		var glass: CitizenPortrait = desk._glass_portrait
		desk._stamp("approve")
		var n: int = desk.sim.history.size()
		var left: String = desk.sim.years_line(hers, desk.sim.years_after(hers, "approve"))
		check(ghost.dead == dies and desk._ageing and ghost.is_ageing() and glass.is_ageing() and is_equal_approx(glass.shown, before) and is_equal_approx(ghost.wear, desk.sim.named_wear("mira")), "%s: her face starts to age on the file and in the Glass" % at)
		desk._card_tween.custom_step(desk.SLAM_TIME + desk.AGE_TIME * 0.9)
		check(desk._file_card.modulate.a == 0.0, "%s: the next file waits for her" % at)
		if hurry:
			desk._late_stamp = 0.1  # as after her file approved itself
			var other := press.duplicate()
			other.ctrl_pressed = true
			for e: InputEvent in [press.duplicate(), other]:
				desk._input(e)
				check(desk._ageing and desk.sim.history.size() == n, "%s: neither a late press nor Ctrl+A cuts the ageing short" % at)
				desk._late_stamp = 0.0
			Input.parse_input_event(press.duplicate())
			Input.flush_buffered_events()
			check(desk.ghost_years()["line"] == left, "%s: and her years are down to what is left" % at)
			check(desk.sim.history.size() == n and not desk._ageing and not ghost.is_ageing(), "%s: a stamp key ends the ageing and stamps nothing" % at)
			desk._card_tween.custom_step(desk.SLIDE_TIME + 0.01)
			check(desk._file_card.modulate.a == 1.0, "%s: and the next file is there at once" % at)
			Input.parse_input_event(press.duplicate())
			Input.flush_buffered_events()
			check(desk.sim.history.size() == n + 1, "%s: the next press stamps it" % at)
		else:
			ghost._age_tween.custom_step(desk.SLAM_TIME)
			ghost._age_tween.custom_step(desk.AGE_TIME * 0.4)
			check(ghost.shown > before and ghost.shown < ghost.wear and (not dies or ghost.grey < 0.1), "%s: half way she is between the two, still in colour (%.2f)" % [at, ghost.shown])
			ghost._age_tween.custom_step(desk.AGE_TIME)
			check(is_equal_approx(ghost.shown, ghost.wear) and is_equal_approx(ghost.grey, 1.0), "%s: at the end she is as old as the sim says" % at)
			desk._ghost_tween.custom_step(5.0)
			check(not desk._ageing and not desk._file_ghost.visible, "%s: then the file leaves" % at)
			var colour: Color = ghost._polys[4].color
			check(dies == (is_equal_approx(colour.r, colour.g) and is_equal_approx(colour.g, colour.b)), "%s: her face has its colours only if she lives" % at)
	desk._start_over()
	check(not desk._ageing and not desk._glass_portrait.is_ageing(), "%s: Start over stops it" % at)
	await process_frame


## Direction B1.5: the fuse waits while the desktop window has no focus, and any key or click ends that wait too.
func _test_desk_away() -> void:
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	desk.set_process(false)
	desk.sim = ShiftSim.new(Content.load_all(), 7)
	desk._show_intro()
	desk._begin_cases()
	desk._card_tween.custom_step(5.0)
	desk._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	check(not desk._away, "desk away: never on a headless run (nor on the web), which has no window to leave")
	var key := InputEventKey.new()
	key.keycode = KEY_X
	key.pressed = true
	for back: String in ["focus", "key"]:
		var left: float = desk.sim.fuse_left()
		desk._away = true
		desk._burn_fuse(9999.0)
		check(desk.sim.history.is_empty() and desk.sim.fuse_left() == left and desk._fuse.visible, "desk away: the fuse waits (%s)" % back)
		if back == "focus":
			desk._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_IN)
		else:
			desk._input(key)
		desk._burn_fuse(1.0)
		check(desk.sim.fuse_left() < left, "desk away: it burns on after the %s" % back)
	desk.queue_free()
	await process_frame


## Direction B1.5c: a shift's last stamp is seen. No card and nothing to press until the stamped file has left and the
## clock has counted; then the directive comes by itself, whoever or whatever took the last file away.
func _test_desk_last_beat() -> void:
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	desk.set_process(false)
	desk.sim = ShiftSim.new(Content.load_all(), 7)
	desk._show_intro()
	desk._begin_cases()
	desk._stamp("approve")
	desk._ghost_tween.custom_step(10.0)
	check(not desk._overlay.visible and desk.case_index == 1, "last beat: no card after a file that is not the last")
	while desk.case_index < desk.sim.cases.size():
		desk._stamp("approve")
	check(not desk._overlay.visible and not desk._dim.visible and desk._file_ghost.visible and desk.shown_clock_tick() != "", "last beat: the last stamped file and its pay are in the open, no card over them")
	check(desk._approve.disabled and desk._deny.disabled and desk._glass_btn.disabled and is_zero_approx(desk._file_card.modulate.a), "last beat: nothing to press, no other file")
	var stamped: int = desk.sim.history.size()
	var looks: bool = desk.sim.peeked_this_shift
	var pressed := false
	for k: Key in [KEY_A, KEY_D, KEY_G, KEY_1, KEY_KP_1, KEY_2, KEY_ENTER]:
		pressed = desk.handle_key(k) or pressed
	check(not pressed and desk.sim.history.size() == stamped and desk.sim.peeked_this_shift == looks and desk.sim.directive_log.is_empty(), "last beat: no key stamps, looks or answers the Board")
	var leaves: float = desk.SLIDE_DELAY + desk._ghost_extra + desk.GHOST_TIME
	check(leaves + desk.LAST_BEAT >= desk.CLOCK_ROLL and desk.LAST_BEAT < 1.0, "last beat: long enough for the clock to count, and short")
	desk._ghost_tween.custom_step(leaves + desk.LAST_BEAT * 0.5)
	check(not desk._file_ghost.visible and not desk._overlay.visible, "last beat: the file is gone, the card still waits")
	desk._ghost_tween.custom_step(desk.LAST_BEAT)
	check(desk._overlay.visible and desk._sealed_room.visible and desk._overlay_buttons.get_child_count() > 1, "last beat: then the directive comes")
	desk.finish_typing()
	check(desk.handle_key(KEY_1) and desk.sim.directive_log.size() == 1, "last beat: and can be answered")
	# Start over during the beat: the dead run's directive never lands on the new run.
	desk._show_intro()
	desk._begin_cases()
	while desk.case_index < desk.sim.cases.size():
		desk._stamp("approve")
	desk._start_over()
	desk._begin_cases()
	await create_timer(leaves + desk.LAST_BEAT + 0.2).timeout
	check(desk.sim.day == 1 and desk.case_index == 0 and not desk._overlay.visible, "last beat: Start over during it brings no card")
	# A last file that kills: the flatline plays on over the card.
	desk._heartbeat.flatline(440.0, 1.6, 0.35)
	desk._show_directive()
	check(desk._heartbeat.is_flatlining() and desk._overlay.visible, "last beat: the card does not cut a flatline")
	desk._start_over()
	desk._begin_cases()
	check(not desk._heartbeat.is_flatlining(), "last beat: Start over does")
	# Real time, no hand on the tween: the card comes by itself, with motion reduced too.
	GameSettings.reduced_motion = true
	while desk.case_index < desk.sim.cases.size():
		desk._stamp("deny")
	check(not desk._overlay.visible, "last beat: reduced motion waits as well")
	await create_timer(desk.SLIDE_DELAY + desk._ghost_extra + desk.GHOST_TIME + desk.LAST_BEAT + 0.3).timeout
	check(desk._overlay.visible, "last beat: the card comes by itself")
	GameSettings.reduced_motion = false
	# A named citizen last: a stamp key skips her ageing and the card still comes; so it does after her pre-stamped file.
	for gone: bool in [false, true]:
		desk.sim = ShiftSim.new(Content.load_all(), 7)
		desk._show_intro()
		var at: int = desk.sim.cases.find_custom(func(c: Dictionary) -> bool: return bool(c["named"]))
		check(at >= 0, "last beat: test data: a named citizen on shift 1")
		desk.sim.cases.append(desk.sim.cases.pop_at(at))
		desk._begin_cases()
		while desk.case_index < desk.sim.cases.size() - 1:
			desk._stamp("deny")
		if gone:
			desk.sim.named_years[desk.sim.cases[-1]["citizen"]] = 0.0
			desk._show_case()
			desk._conclude_current()
		else:
			desk._stamp("approve")
			check(desk._ageing, "last beat: her face ages on the last file")
			desk._input(_key_event(KEY_A))
			check(not desk._ageing and not desk._overlay.visible and desk.sim.history.size() == desk.sim.cases.size(), "last beat: a stamp key ends the ageing, not the beat")
		check(not desk._overlay.visible, "last beat: no card yet (gone %s)" % gone)
		desk._ghost_tween.custom_step(10.0)
		check(desk._overlay.visible and desk._sealed_room.visible, "last beat: the card comes after her file (gone %s)" % gone)
	desk.queue_free()
	await process_frame


## 2D art pass slice 1: the stamp mark lands squashed and the file area shakes, on FIXED offsets, without ever
## moving or disabling the stamp buttons; Start over (_show_intro, the button's last step) stops it at rest.
func _test_desk_shake() -> void:
	var rand_free := true
	for f in DirAccess.get_files_at("res://scripts/ui"):
		if f.ends_with(".gd"):
			var src := FileAccess.get_file_as_string("res://scripts/ui/" + f)
			rand_free = rand_free and _check_soft(not src.contains("randf") and not src.contains("randi"), "scripts/ui/%s calls no randf/randi" % f)
	check(rand_free, "desk shake: no randf/randi anywhere in scripts/ui (fixed offsets only)")
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 7)
	desk._show_intro()
	desk._begin_cases()
	await _settle()
	check(desk._file_card.get_parent() == desk._shake and desk._file_ghost.get_parent() == desk._shake and not desk._stamps_row.is_ancestor_of(desk._shake) and not desk._shake.is_ancestor_of(desk._stamps_row), "desk shake: only the file area (card + ghost) is in the shaking holder, not the stamps")
	var offs: Array = desk.SHAKE_OFFSETS
	check(offs.size() >= 2 and offs[offs.size() - 1] == Vector2.ZERO and desk.SHAKE_DEAD > 1.0, "desk shake: fixed offsets end at rest; a death lands harder")
	# The pressed button's own squash (_bump) scales it about its centre (get_rect includes scale);
	# its layout position and size, and the stamps row, must never move.
	var row_rect: Rect2 = desk._stamps_row.get_global_rect()
	var a_rect := Rect2(desk._approve.position, desk._approve.size)
	var d_rect := Rect2(desk._deny.position, desk._deny.size)
	desk._stamp("approve")
	check(desk._shake.position == Vector2.ZERO and desk._shake_tween != null and desk._shake_tween.is_running(), "desk shake: a stamp starts the shake from rest")
	check(desk._squash_to.y < 1.0 and desk._squash_to.x >= 1.0 and desk._stamp_mark.size.x * desk._squash_to.x <= desk._file_ghost.size.x + 0.5, "desk shake: the mark lands squashed (flatter, never wider than the file)")
	var moved := false
	var buttons_still := true
	# Stepped by hand (not wall-clock), so a slow or fast runner sees the same shake.
	for i in 20:
		desk._shake_tween.custom_step(0.02)
		await process_frame
		moved = moved or desk._shake.position != Vector2.ZERO
		buttons_still = buttons_still and desk._stamps_row.get_global_rect() == row_rect and Rect2(desk._approve.position, desk._approve.size) == a_rect and Rect2(desk._deny.position, desk._deny.size) == d_rect and not desk._approve.disabled and not desk._deny.disabled
	check(moved, "desk shake: the file area moves while the stamp lands")
	check(buttons_still, "desk shake: the stamp buttons never move and are never disabled during the shake")
	await _settle()
	check(desk._shake.position == Vector2.ZERO and desk._stamp_mark.scale == Vector2.ONE, "desk shake: the file area returns to rest and the mark to its shape")
	# Stamp twice fast, then Start over mid-shake: the shake tween is stopped and the desk is at its origin.
	desk._stamp("deny")
	desk._stamp("approve")
	desk._shake_tween.custom_step(desk.SLAM_TIME + desk.SHAKE_STEP * 1.5)
	check(desk._shake.position != Vector2.ZERO and desk._shake_tween.is_running(), "desk shake: mid-shake before Start over (the next check is not vacuous)")
	desk._show_intro()
	check((desk._shake_tween == null or not desk._shake_tween.is_valid()) and desk._shake.position == Vector2.ZERO, "desk shake: Start over stops the shake with the desk at its origin")
	await process_frame
	check(desk._shake.position == Vector2.ZERO, "desk shake: stays at rest after Start over")
	# A death lands harder: the shake at SHAKE_DEAD strength goes further than a normal stamp's largest offset.
	var normal_max := 0.0
	for o: Vector2 in offs:
		normal_max = maxf(normal_max, absf(o.x))
	desk._shake_desk(0.0, desk.SHAKE_DEAD)
	var dead_max := 0.0
	for i in 12:
		desk._shake_tween.custom_step(desk.SHAKE_STEP * 0.5)
		dead_max = maxf(dead_max, absf(desk._shake.position.x))
	check(dead_max > normal_max + 0.5, "desk shake: a death shakes further (%s px) than a normal stamp's largest offset (%s px)" % [dead_max, normal_max])
	var ps_src := FileAccess.get_file_as_string("res://scripts/ui/desk.gd")
	# MIGRATED (Direction B1.5, 2026-12-25): a living stamp shakes by the years it moved, always less than a death.
	check(ps_src.contains("_shake_desk(SLAM_TIME, SHAKE_DEAD if dead else minf(1.0 + moved * GameSkin.SHAKE_PER_YEAR, SHAKE_LIVING))") and GameSkin.SHAKE_LIVING < GameSkin.SHAKE_DEAD, "desk shake: _play_stamp passes the death flag and the years to the shake")
	desk._stop_shake()
	desk.queue_free()
	await process_frame


# ---------- shift summary (Playtest by 6 Dec) ----------

## Plays the current shift of `sim`: Mira (the named file) gets `mira_verdict` ("" = by the rules),
## every other file gets the right verdict unless `all_wrong`; then directive option `choice`.
func _play_shift(sim: ShiftSim, mira_verdict: String, all_wrong: bool, choice: String) -> void:
	for c: Dictionary in sim.cases:
		var correct := Rules.correct_verdict(c, sim.shift["rules"])
		var v := correct
		if all_wrong:
			v = "deny" if correct == "approve" else "approve"
		if bool(c["named"]) and mira_verdict != "":
			v = mira_verdict
		sim.decide(c, v)
	sim.choose_directive(choice)
	sim.end_shift()


func _test_shift_summary() -> void:
	var sm: Dictionary = content["shifts"].get("summary", {})
	var bands: Array = sm.get("board_mood", [])
	check(String(sm.get("title", "")).contains("{day}") and String(sm.get("files", "")).contains("{approved}") and String(sm.get("files", "")).contains("{denied}"), "data/shifts.json summary has a title with {day} and a files line with approved and denied")
	check(bands.size() >= 3 and not (bands.back() as Dictionary).has("at_least"), "summary.board_mood has >= 3 bands and ends with a floor band (no at_least)")
	var desc := true
	for i in range(1, bands.size() - 1):
		desc = desc and int(bands[i]["at_least"]) < int(bands[i - 1]["at_least"])
	check(desc, "board_mood bands go from the highest at_least down")
	var mira: Dictionary = content["citizens"]["named"][0]
	check((mira.get("summary_approved", []) as Array).size() >= 2 and String(mira.get("summary_denied", "")) != "", "Mira has >= 2 summary_approved lines and a summary_denied line")
	var typed := mira.get("summary_approved") is Array and mira.get("summary_denied") is String and sm.get("title") is String and sm.get("files") is String
	for l: Variant in mira.get("summary_approved", []):
		typed = typed and l is String
	for b: Variant in bands:
		typed = typed and b is Dictionary and (b as Dictionary).get("text") is String
	check(typed, "summary data types: summary_approved is an array of strings, summary_denied/title/files strings, mood bands {text}")
	var timeless := true
	for l: Variant in (mira.get("summary_approved", []) as Array) + [mira.get("summary_denied", ""), mira.get("summary_death", "")]:
		timeless = timeless and _check_soft(not String(l).to_lower().contains("tomorrow"), "Mira summary line shown on the last shift too: no 'tomorrow': %s" % l)
	check(timeless, "Mira's summary lines read true on the last shift (no 'tomorrow')")
	var probe := ShiftSim.new(content, 1)
	var top := int(bands[0]["at_least"])
	check(probe.board_mood_line(top) == String(bands[0]["text"]) and probe.board_mood_line(top - 1) == String(bands[1]["text"]), "board mood: the top band starts exactly at its at_least")
	check(probe.board_mood_line(-99) == String(bands.back()["text"]), "board mood: a big loss reads as the floor band")
	check(bands[0].has("max_citations") and probe.board_mood_line(99, int(bands[0]["max_citations"]) + 1) != String(bands[0]["text"]), "board mood: a cited shift is never 'pleased', however much compliance it earned")
	# Day 4 (8 files): two wrong denials and comply still nets >= the top at_least, but must not please.
	var cited := ShiftSim.new(content, 31)
	for d in 3:
		cited.start_shift()
		_play_shift(cited, "", false, "comply")
	cited.start_shift()
	var wrong := 0
	for c: Dictionary in cited.cases:
		var cv := Rules.correct_verdict(c, cited.shift["rules"])
		if cv == "approve" and wrong < 2:
			cv = "deny"
			wrong += 1
		cited.decide(c, cv)
	cited.choose_directive("comply")
	cited.end_shift()
	check(wrong == 2 and cited.shift_summary()[2] != String(bands[0]["text"]), "day 4 with two citations and comply: the Board is not pleased (%s)" % cited.shift_summary()[2])
	# A clean shift: counts match the history, no citations, the Board pleased; judged on this shift only.
	var sim := ShiftSim.new(content, 31)
	sim.start_shift()
	_play_shift(sim, "", false, "comply")
	var lines := sim.shift_summary()
	var approved := 0
	for h: Dictionary in sim.history:
		if h["verdict"] == "approve":
			approved += 1
	var want := String(sm["files"]).replace("{approved}", str(approved)).replace("{total}", str(sim.cases.size())).replace("{denied}", str(sim.cases.size() - approved))
	check(lines.size() == 3 and lines[0] == want, "summary line 1: files approved of total and denied (%s)" % lines[0])
	check(lines[1] == "%s: 0" % content["shifts"]["citation_slip"]["summary_label"], "summary line 2: no citations on a clean shift")
	check(lines[2] == String(bands[0]["text"]), "summary line 3: a clean shift that complies pleases the Board")
	check(sim.summary_title() == String(sm["title"]).replace("{day}", "1"), "summary title names the shift")
	# Day 2, everything wrong: the mood follows this shift alone, not the run so far.
	sim.start_shift()
	_play_shift(sim, "", true, "refuse")
	lines = sim.shift_summary()
	# MIGRATED (Direction B1.4, 2026-12-25, logged): no stamp is wrong on a consent file: every OTHER file is cited, exactly.
	var ruled := sim.cases.filter(func(c: Dictionary) -> bool: return not c.has("consent")).size()
	check(ruled >= sim.cases.size() - 1 and lines[1] == "%s: %d" % [content["shifts"]["citation_slip"]["summary_label"], ruled], "every file wrong: every file the rules cover is cited")
	check(lines[2] == String(bands.back()["text"]), "a shift of wrong stamps and a refusal disappoints the Board")
	sim.start_shift()
	_play_shift(sim, "", false, "comply")
	check(sim.shift_summary()[2] == String(bands[0]["text"]), "the next clean shift pleases it again (mood is per shift, not cumulative)")
	# Mira: approved -> a summary_approved line, denied -> summary_denied, her name filled in.
	var a := ShiftSim.new(content, 31)
	a.start_shift()
	_play_shift(a, "approve", false, "comply")
	var named := a.named_summary_lines()
	check(named.size() == 1 and named[0] == String(mira["summary_approved"][0]).replace("{name}", String(mira["name"])), "approving Mira on shift 1 gives the first summary_approved line")
	var dn := ShiftSim.new(content, 31)
	dn.start_shift()
	_play_shift(dn, "deny", false, "comply")
	check(dn.named_summary_lines() == [String(mira["summary_denied"]).replace("{name}", String(mira["name"]))], "denying Mira gives the summary_denied line")
	check(not String(dn.named_summary_lines()[0]).contains("{"), "no unfilled placeholder in Mira's line")
	# Approving her every shift: the line never goes back to a younger band and reaches a later one.
	var w := ShiftSim.new(content, 31)
	var src: Array = (mira["summary_approved"] as Array) + [mira["summary_death"]]  # 2c-ii migration: the death line moved to its own key; the list keeps it last
	var last_i := 0
	var mono := true
	for d in SLICE_DAYS:
		w.start_shift()
		_play_shift(w, "approve", false, "comply")
		var i := -1
		for k in src.size():
			if w.named_summary_line("mira") == String(src[k]).replace("{name}", String(mira["name"])):
				i = k
		mono = mono and _check_soft(i >= last_i, "day %d: Mira's summary band %d not younger than %d" % [w.day, i, last_i])
		last_i = maxi(i, last_i)
	check(mono and last_i > 0, "approving Mira every shift: her summary line ages and never goes back (last band %d)" % last_i)
	# Her file did not come today: no line. Missing data: defaults, no crash.
	var none := ShiftSim.new(content, 31)
	none.start_shift()
	check(none.named_summary_lines().is_empty() and none.named_summary_line("nobody") == "", "no Mira line before her file is stamped, none for an unknown citizen")
	var bare_c: Dictionary = content.duplicate(true)
	bare_c["shifts"].erase("summary")
	var bare := ShiftSim.new(bare_c, 31)
	bare.start_shift()
	_play_shift(bare, "", false, "comply")
	check(bare.shift_summary().size() == 2 and bare.summary_title() == "End of shift 1" and bare.board_mood_line(5) == "", "summary data missing: default files line and title, no mood line")
	# Pure: asking for the summary never touches the rng (the deal stays the same).
	var st := sim.rng.state
	sim.shift_summary()
	sim.named_summary_lines()
	check(sim.rng.state == st, "shift summary draws no random numbers")


# Words pass (2026-12-04 panel, streamliner P1): exact strings from the narrative-writer, and the
# Board is pleased only at the shift's file count (a perfect shift with a refused directive is not).
func _test_words_pass() -> void:
	var truth_denied := String(content["glass"]["levels"]["truth"].get("denied", ""))
	check(truth_denied == "{name} goes home without, grumbling. The sky is grey. They are still breathing.", "words pass (a): truth denied Glass line (%s)" % truth_denied)
	var code_line := String(content["endings"]["recap"]["flag_lines"].get("robot_has_code", ""))
	check(code_line == "You sent the robot its code. For one night, the dome had a door that opened.", "words pass (b): robot_has_code recap line (%s)" % code_line)
	var hb_day := _first_heartbeat_day()
	var tip := ""
	for s: Dictionary in content["shifts"]["shifts"]:
		if int(s["day"]) == hb_day:
			tip = String((s.get("hints", [""]) as Array)[0])
	var tip_shown := "%s: %s" % [String(content["shifts"]["hint_label"]), tip]
	check(tip_shown == "Tip: Hold your cursor over the price. Listen to its heartbeat.", "words pass (c): first heartbeat shift tip (%s)" % tip_shown)
	# (d) at count-1 / count / count+1 for every shift's file count, no citations.
	var bands: Array = content["shifts"]["summary"]["board_mood"]
	var top := String(bands[0]["text"])
	var probe := ShiftSim.new(content, 1)
	for s: Dictionary in content["shifts"]["shifts"]:
		var n := int(s["cases"])
		var ok := probe.board_mood_line(n, 0, n) == top and probe.board_mood_line(n + 1, 0, n) == top and probe.board_mood_line(n - 1, 0, n) != top
		check(ok, "words pass (d): day %d (%d files): pleased at %d and %d, not at %d" % [int(s["day"]), n, n, n + 1, n - 1])
	# Played: a perfect shift pleases with comply, reads the next band down with refuse, on every shift.
	var obey := ShiftSim.new(content, 42)
	var defy := ShiftSim.new(content, 42)
	var seen := 0
	for d in SLICE_DAYS:
		obey.start_shift()
		defy.start_shift()
		_play_shift(obey, "", false, "comply")
		_play_shift(defy, "", false, "refuse")
		var o := obey.shift_summary()
		var r := defy.shift_summary()
		check(o.size() == 3 and o[2] == top, "words pass (d): day %d perfect + comply: the Board is pleased (%s)" % [obey.day, o[2] if o.size() > 2 else ""])
		check(r.size() == 3 and r[2] == String(bands[1]["text"]), "words pass (d): day %d perfect + refuse: the Board is watching (%s)" % [defy.day, r[2] if r.size() > 2 else ""])
		seen += 1
	check(seen == SLICE_DAYS, "words pass (d): checked all %d shifts" % SLICE_DAYS)
	# Guards for the checks above: every shift has at least the top band's fixed at_least files (else
	# count-1 is vacuous), and every shift's directive has a refuse that costs compliance.
	var refuse_costs := true
	var dirs := {}
	for dd: Dictionary in content["directives"]["directives"]:
		dirs[String(dd["id"])] = dd
	for s: Dictionary in content["shifts"]["shifts"]:
		check(int(s["cases"]) >= int(bands[0]["at_least"]), "words pass (d): day %d has >= %d files" % [int(s["day"]), int(bands[0]["at_least"])])
		var cost := 0
		for op: Dictionary in (dirs.get(String(s.get("directive", "")), {}) as Dictionary).get("options", []):
			if String(op["id"]) == "refuse":
				cost = int((op.get("deltas", {}) as Dictionary).get("compliance", 0))
		refuse_costs = refuse_costs and cost < 0
	check(refuse_costs, "words pass (d): every shift's directive has a refuse that costs compliance")
	# A fudge that costs no compliance still pleases after a perfect shift (not refused = pleased).
	var fudge := ShiftSim.new(content, 42)
	var fudged := 0
	for d in SLICE_DAYS:
		fudge.start_shift()
		var delta := -1
		for op: Dictionary in (dirs.get(String(fudge.shift.get("directive", "")), {}) as Dictionary).get("options", []):
			if String(op["id"]) == "fudge":
				delta = int((op.get("deltas", {}) as Dictionary).get("compliance", 0))
		_play_shift(fudge, "", false, "fudge" if delta >= 0 else "comply")
		if delta >= 0:
			fudged += 1
			check(fudge.shift_summary()[2] == top, "words pass (d): day %d perfect + fudge (no compliance cost): the Board is pleased" % fudge.day)
	check(fudged >= 3, "words pass (d): fudge checked on %d shifts" % fudged)

func _test_desk_shift_summary() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	var shows := true
	var fits := true
	# Every shift, Mira approved (her line ages) and once more with her most worn line and the floor mood.
	for worn in [false, true]:
		var sim := ShiftSim.new(Content.load_all(), 77)
		desk.sim = sim
		for d in SLICE_DAYS:
			sim.start_shift()
			if worn:
				sim.named_years["mira"] = 0.01
			_play_shift(sim, "approve", worn, "refuse" if worn else "comply")
			desk._show_summary()
			await process_frame
			# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card() (the displayed card text: BBCode stripped, escapes undone; the needle holds no BBCode, so "shows" now means the player can read it); same comparison.
			var txt: String = desk.shown_card()
			shows = shows and _check_soft(txt.contains(sim.summary_title()), "day %d: summary title shows" % sim.day)
			for line: String in sim.shift_summary():
				shows = shows and _check_soft(txt.contains(line), "day %d: summary shows '%s'" % [sim.day, line])
			var named := sim.named_summary_lines()
			# Stays RAW on purpose (Test contract slice 4): this half checks the italics markup itself.
			shows = shows and _check_soft(named.size() == 1 and String(desk._overlay_text.text).contains("[i]%s[/i]" % named[0]), "day %d: Mira's line shows, in italics" % sim.day)
			fits = fits and _check_soft(desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "day %d (worn=%s): summary fits without scrolling" % [sim.day, worn])
	check(shows, "every shift summary shows its title, counts, citations, the Board's mood and Mira's line")
	check(fits, "every shift summary, including Mira's most worn line, fits the card (1280x720)")
	check(desk._overlay_buttons.get_child_count() == 1, "summary has one button (Clock out on the last shift)")
	# Start over after a full run: shift 1's summary counts and judges shift 1 alone.
	desk._show_ending()
	_skip_reveal(desk)  # Ending polish (a)
	desk.handle_key(KEY_ENTER)
	var fresh: ShiftSim = desk.sim
	check(fresh != null and fresh.day == 1 and fresh.shift_start_compliance == 0, "Start over: a fresh run, compliance baseline 0")
	_play_shift(fresh, "", false, "comply")
	desk._show_summary()
	# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card() (the displayed card text: BBCode stripped, escapes undone; the needle holds no BBCode, so "shows" now means the player can read it); same comparison.
	var ft: String = desk.shown_card()
	check(ft.contains(fresh.summary_title()) and ft.contains(fresh.shift_summary()[0]) and fresh.shift_summary()[0].contains(" of %d " % fresh.cases.size()) and fresh.shift_summary()[2] == String(content["shifts"]["summary"]["board_mood"][0]["text"]), "after Start over, shift 1's summary shows day-1 counts and a pleased Board")
	desk.queue_free()
	await process_frame


## Playtest pass day 3, candidates (2) and (4): the shift summary names the latest cited stranger
## (summary.cited_file), and the Glass button says how many looks are left (glass.json peeks_left).
func _test_cited_summary_line() -> void:
	var tpl := String(content["shifts"].get("summary", {}).get("cited_file", ""))
	# INTENT CHANGE 2026-12-13 (Glass button and citation copy, daily panel 12-12): was "On your record: {name}." and
	# "({n} left)"; still exact pins, now with the district (duplicate names) and the invitation wording.
	check(tpl == "Cited: {name}, District {district}.", "summary.cited_file is the exact line with {name} and {district} (%s)" % tpl)
	check(String(content["glass"].get("peeks_left", "")) == "{n} look today", "glass.json peeks_left is the exact '{n} look today'")
	# INTENT CHANGE 2026-12-14 (Panel polish 12-13 run 2 (d), migration allowed by the item; narrative): "looked today"
	# -> "seen today"; the 4 pins on this word stay exact.
	check(String(content["glass"].get("peeks_spent", "")) == "seen today", "glass.json peeks_spent is the exact 'seen today'")
	check(String(content["glass"].get("button", "")) == "Look into the {glass}: {left}  (G)", "glass.json button is the exact 'Look into the {glass}: {left}  (G)'")
	# A clean shift names nobody; before any decision too.
	var clean := ShiftSim.new(Content.load_all(), 77)
	clean.start_shift()
	check(clean.cited_summary_line() == "", "no decisions yet: no cited line")
	for c: Dictionary in clean.cases:
		clean.decide(c, Rules.correct_verdict(c, clean.shift["rules"]))
	check(clean.citations_on_day(1) == 0 and clean.cited_summary_line() == "", "a clean shift: no cited line")
	# Every shift: wrong verdicts on unnamed files name the LATEST one; Mira alone names nobody.
	var latest_ok := true
	var mira_ok := true
	var fresh_ok := true
	var seen := 0
	var sim := ShiftSim.new(Content.load_all(), 77)
	for d in SLICE_DAYS:
		sim.start_shift()
		fresh_ok = fresh_ok and _check_soft(sim.cited_summary_line() == "", "day %d: a new shift starts with no cited line" % sim.day)
		var last_wrong := ""
		var last_district := 0
		var mira_wrong := false
		for c: Dictionary in sim.cases:
			var correct := Rules.correct_verdict(c, sim.shift["rules"])
			var wrong := "deny" if correct == "approve" else "approve"
			if bool(c["named"]):
				sim.decide(c, wrong)  # Mira's wrong stamp is cited but never named here
				mira_wrong = true
			elif d % 2 == 0:
				sim.decide(c, wrong)
				last_wrong = String(c["name"])
				last_district = int(c["district"])
			else:
				sim.decide(c, correct)
		if last_wrong != "":
			seen += 1
			latest_ok = latest_ok and _check_soft(sim.cited_summary_line() == tpl.replace("{name}", last_wrong).replace("{district}", str(last_district)) and last_district >= 1 and not sim.cited_summary_line().contains("{"), "day %d: names the latest cited stranger (%s)" % [sim.day, sim.cited_summary_line()])
		elif mira_wrong:
			mira_ok = mira_ok and _check_soft(sim.cited_summary_line() == "", "day %d: only Mira cited -> no cited line" % sim.day)
		sim.choose_directive("comply")
		sim.end_shift()
	check(fresh_ok, "the cited line is per shift (empty at every shift start)")
	check(latest_ok and seen >= 3, "shifts with wrong stranger stamps name the latest one (%d shifts)" % seen)
	check(mira_ok, "a shift where only Mira's file was cited has no cited line (she has her own)")
	# Pure: calling it changes nothing, twice gives the same line.
	var a := ShiftSim.new(Content.load_all(), 5)
	a.start_shift()
	var c0: Dictionary = a.cases[a.cases.size() - 1]
	a.decide(c0, "deny" if Rules.correct_verdict(c0, a.shift["rules"]) == "approve" else "approve")
	var before := JSON.stringify(a.scores) + str(a.history.size())
	var l1 := a.cited_summary_line()
	check(l1 == a.cited_summary_line() and before == JSON.stringify(a.scores) + str(a.history.size()), "cited_summary_line is pure")
	# Missing data: no line, no count.
	var bare_content: Dictionary = Content.load_all().duplicate(true)  # load_all may share its dict: never mutate it
	(bare_content["shifts"]["summary"] as Dictionary).erase("cited_file")
	(bare_content["glass"] as Dictionary).erase("peeks_left")
	var bare := ShiftSim.new(bare_content, 77)
	bare.start_shift()
	for c: Dictionary in bare.cases:
		bare.decide(c, "deny" if Rules.correct_verdict(c, bare.shift["rules"]) == "approve" else "approve")
	check(bare.cited_summary_line() == "" and bare.glass_peeks_left_label() == "", "missing cited_file / peeks_left: no line, no count")
	check(bare.glass_button_label() == "Look into the %s  (G)" % bare.glass_noun(), "missing peeks_left: the bare button words, no count (%s)" % bare.glass_button_label())
	# Missing peeks_spent: the spent count falls back to peeks_left with {n} = 0; missing button: the bare words.
	var nospent_content: Dictionary = Content.load_all().duplicate(true)
	(nospent_content["glass"] as Dictionary).erase("peeks_spent")
	(nospent_content["glass"] as Dictionary).erase("button")
	var ns := ShiftSim.new(nospent_content, 77)
	ns.start_shift()
	ns.peek_glass()
	check(ns.glass_peeks_left_label() == "0 look today" and ns.glass_button_label() == "Look into the %s  (G)" % ns.glass_noun(), "missing peeks_spent / button: '0 look today', bare button words")
	# Peeks left: 1, then 0 after the one peek, back to 1 next shift.
	var p := ShiftSim.new(Content.load_all(), 77)
	p.start_shift()
	var one := p.glass_peeks_left_label()
	p.peek_glass()
	var zero := p.glass_peeks_left_label()
	for c: Dictionary in p.cases:
		p.decide(c, Rules.correct_verdict(c, p.shift["rules"]))
	p.choose_directive("comply")
	p.end_shift()
	p.start_shift()
	check(one == "1 look today" and zero == "seen today" and p.glass_peeks_left_label() == "1 look today", "peeks left: 1 look today -> seen today after the peek -> 1 look today next shift")  # INTENT CHANGE 2026-12-14 (d)
	# Two generated citizens with the same name in one shift: the cited line tells them apart by district.
	var dup := ShiftSim.new(Content.load_all(), 77)
	dup.start_shift()
	var strangers: Array = dup.cases.filter(func(k: Dictionary) -> bool: return not bool(k["named"]))
	var twin_a: Dictionary = strangers[0]
	var twin_b: Dictionary = strangers[1]
	twin_b["name"] = String(twin_a["name"])
	twin_a["district"] = 2
	twin_b["district"] = 6
	dup.decide(twin_a, "deny" if Rules.correct_verdict(twin_a, dup.shift["rules"]) == "approve" else "approve")
	var line_a := dup.cited_summary_line()
	dup.decide(twin_b, "deny" if Rules.correct_verdict(twin_b, dup.shift["rules"]) == "approve" else "approve")
	var line_b := dup.cited_summary_line()
	check(line_a == "Cited: %s, District 2." % twin_a["name"] and line_b == "Cited: %s, District 6." % twin_a["name"] and line_a != line_b, "same-named strangers: the cited line tells them apart by district (%s / %s)" % [line_a, line_b])


func _test_desk_cited_and_peeks_left() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	# QA: the placeholder label set at build time is replaced before the desk shows.
	check(String(desk._glass_btn.text).ends_with(": 1 look today, -20 CC  (G)"), "after Begin the Glass button already shows the count (%s)" % desk._glass_btn.text)
	var btn_ok := true
	var fits := true
	var card_ok := true
	var sim := ShiftSim.new(Content.load_all(), 77)
	desk.sim = sim
	for d in SLICE_DAYS:
		desk._show_intro()
		await process_frame
		var col: Control = desk._glass_btn.get_parent()
		btn_ok = btn_ok and _check_soft(String(desk._glass_btn.text) == "Look into the %s: 1 look today, -%s  (G)" % [sim.glass_noun(), "20 CC" if sim.day <= 5 else "1 year"] and String(desk._glass_btn.text).count("(") == 1, "day %d: Glass button '%s'" % [sim.day, desk._glass_btn.text])
		desk._peek()
		await process_frame
		btn_ok = btn_ok and _check_soft(String(desk._glass_btn.text) == "Look into the %s: seen today  (G)" % sim.glass_noun() and desk._glass_btn.disabled, "day %d: after the peek the button says seen today and is off" % sim.day)  # INTENT CHANGE 2026-12-14 (d)
		fits = fits and _check_soft(desk._glass_btn.get_combined_minimum_size().x <= col.size.x, "day %d: Glass button text fits its column" % sim.day)
		# Wrong verdicts on every file: the summary names the latest cited stranger, before Mira's line.
		for c: Dictionary in sim.cases:
			var correct := Rules.correct_verdict(c, sim.shift["rules"])
			sim.decide(c, "deny" if correct == "approve" else "approve")
		sim.choose_directive("refuse")
		sim.end_shift()
		desk._show_summary()
		await process_frame
		var cited := sim.cited_summary_line()
		var txt: String = desk.shown_card()
		var named := sim.named_summary_lines()
		card_ok = card_ok and _check_soft(cited != "" and txt.contains(cited) and (named.is_empty() or txt.find(cited) < txt.find(named[0])), "day %d: summary shows '%s' before Mira's line" % [sim.day, cited])
		fits = fits and _check_soft(desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "day %d: summary with the cited line fits without scrolling" % sim.day)
	# MIGRATED (Direction B1.2, 2026-12-23, logged): the button also says what the look costs, exactly.
	check(btn_ok, "Glass button reads '1 look today' (one bracket group) at every shift start and 'seen today' after the peek")  # INTENT CHANGE 2026-12-14 (d)
	check(card_ok, "every shift summary names the latest cited stranger, before Mira's line")
	check(fits, "Glass button and the summary with a cited line fit at every shift (1280x720)")
	# Worst case: the longest generated-name length plus 3 letters as the cited name, with Mira's most worn line.
	var w := ShiftSim.new(Content.load_all(), 77)
	desk.sim = w
	w.start_shift()
	w.named_years["mira"] = 0.01
	_play_shift(w, "approve", true, "refuse")
	var longest := 0
	for h: Dictionary in w.history:
		longest = maxi(longest, String(h["name"]).length())
	for f: String in content["citizens"]["first_names"]:
		for l: String in content["citizens"]["last_names"]:
			longest = maxi(longest, f.length() + 1 + l.length())
	for i in range(w.history.size() - 1, -1, -1):
		if bool(w.history[i]["cited"]) and not bool(w.history[i]["named"]):
			w.history[i]["name"] = "W".repeat(longest + 3)
			break
	desk._show_summary()
	await process_frame
	check(w.cited_summary_line().contains("WWW") and desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "summary fits with a cited name 3 letters longer than any generated name and Mira's most worn line")
	# Start over resets the count on the button.
	desk._show_ending()
	_skip_reveal(desk)
	desk.handle_key(KEY_ENTER)
	await process_frame
	check(String(desk._glass_btn.text).ends_with(": 1 look today, -20 CC  (G)"), "Start over: the Glass button says 1 look today again")
	desk.queue_free()
	await process_frame


## Glass carry-over clarity (sim): the "Yesterday: " cue (data/glass.json yesterday_cue) is given exactly
## when the line shown is about a citizen stamped on the PREVIOUS shift: never on day 1, never for today's
## stamps, never for idle lines, and for the denied line only when that line shows. No rng.
func _test_glass_yesterday_cue() -> void:
	var cue := String(content["glass"].get("yesterday_cue", ""))
	check(cue.strip_edges() != "" and not cue.contains("{"), "glass.json has a plain yesterday_cue")
	var sim := ShiftSim.new(content, 7)
	sim.start_shift()
	check(sim.glass_yesterday_cue("approved") == "" and sim.glass_yesterday_cue("denied") == "", "cue: none on day 1 before any stamp")
	for c: Dictionary in sim.cases:
		sim.decide(c, "deny" if c["named"] else "approve")
		check(sim.glass_yesterday_cue("approved") == "", "cue: none for today's own approvals")
	_finish_shift(sim)
	sim.start_shift()
	var before := sim.rng.state
	check(sim.glass_yesterday_cue("approved") == cue, "cue: first peek of day 2 shows yesterday's approval with the cue")
	check(sim.rng.state == before, "cue: no rng")
	check(sim.glass_yesterday_cue("denied") == "", "cue: no denied cue when yesterday's last unnamed stamp was an approval")
	check(sim.glass_yesterday_cue("other") == "", "cue: unknown kind gives nothing")
	var first_unnamed := -1
	for i in sim.cases.size():
		if not sim.cases[i]["named"]:
			first_unnamed = i
			break
	for i in first_unnamed:
		sim.decide(sim.cases[i], "approve")
	sim.decide(sim.cases[first_unnamed], "approve")
	# MIGRATED (Direction B2.2c, 2026-12-27, logged): while today's own approval still stands under the file, the look
	# shows yesterday's, so the cue stays; it is gone once the next stamp has replaced that line.
	check(sim.glass_yesterday_cue("approved") == cue, "cue: stays while today's only unnamed approval is under the file")
	for i in range(first_unnamed + 1, sim.cases.size()):
		sim.decide(sim.cases[i], "deny")
		check(sim.glass_yesterday_cue("approved") == "", "cue: gone once today has its own unnamed approval to show")
	_finish_shift(sim)
	# Pinned: seed 7, shift 1 all denied -> shift 2's first peek: idle top line, yesterday's denial cued;
	# then today's own unnamed denial: no cue.
	var dn := ShiftSim.new(content, 7)
	dn.start_shift()
	for c: Dictionary in dn.cases:
		dn.decide(c, "deny")
	_finish_shift(dn)
	dn.start_shift()
	check(dn.glass_denied_line() != "" and dn.glass_yesterday_cue("approved") == "", "cue: seed 7 day 2 starts with a denied line under an idle peek")
	check(dn.glass_yesterday_cue("denied") == cue, "cue: yesterday's denial on the first peek carries the cue")
	for c: Dictionary in dn.cases:
		dn.decide(c, "deny")
	check(dn.glass_denied_line() != "" and dn.glass_yesterday_cue("denied") == "", "cue: today's denial carries no cue")
	# Pinned: approve the unnamed files of shift 1 except the last, deny the last -> both lines are yesterday's;
	# only the top one gets the cue.
	var both := ShiftSim.new(content, 7)
	both.start_shift()
	var last_unnamed := -1
	for i in both.cases.size():
		if not both.cases[i]["named"]:
			last_unnamed = i
	for i in both.cases.size():
		both.decide(both.cases[i], "deny" if i == last_unnamed else "approve")
	_finish_shift(both)
	both.start_shift()
	if _check_soft(both.glass_denied_line() != "" and both.glass_yesterday_cue("approved") == cue, "cue: seed 7 shift 1 has an approval before the last unnamed file"):
		check(both.glass_yesterday_cue("denied") == "", "cue: one cue per peek (the denied line under a cued line has none)")
	else:
		check(false, "cue: one cue per peek could not be set up on seed 7")
	# Every shift, seed 42, alternating verdicts: before today's first stamp a non-idle peek line (and any
	# denied line) is yesterday's, so it has the cue; the line about a stamp just made today never does.
	var s2 := ShiftSim.new(content, 42)
	var cued := 0
	var approved: Array[Dictionary] = []  # unnamed approvals of the run, oldest first
	for d in SLICE_DAYS:
		s2.start_shift()
		var vg: Dictionary = content["glass"]["levels"][s2.calibration_id()]
		var idle := _glass_idle_lines(content, s2)
		var carried := not idle.has(s2.glass_peek_line())
		check((s2.glass_yesterday_cue("approved") == cue) == carried, "day %d: approved cue iff the first peek is not idle" % s2.day)
		check((s2.glass_yesterday_cue("denied") == cue) == (s2.glass_denied_line() != "" and not carried), "day %d: denied cue iff a denied line shows before today's stamps under an uncued peek" % s2.day)
		if carried:
			cued += 1
		for i in s2.cases.size():
			var c: Dictionary = s2.cases[i]
			var e := s2.decide(c, "approve" if (i + d) % 2 == 0 else "deny")
			var under_file := ""
			if not c["named"] and e["verdict"] == "approve":
				approved.append({"day": s2.day, "request": c["request"]["id"], "killed": e["killed"]})
				under_file = "" if c.has("consent") else _glass_want(vg, approved.back())
			# MIGRATED (Direction B2.2c, 2026-12-27, logged): the approved line may now be yesterday's right after today's
			# stamp; the day of the approval it is about is counted here, and checked after every stamp, named ones too.
			var shown_day := 0
			for a: Dictionary in approved:
				if a["day"] >= s2.day - 1 and _glass_want(vg, a) != under_file:
					shown_day = a["day"]
			check((s2.glass_yesterday_cue("approved") == cue) == (shown_day > 0 and shown_day == s2.day - 1), "day %d: approved cue iff the citizen shown was stamped yesterday" % s2.day)
			if not s2.cases[i]["named"] and (i + d) % 2 == 1:
				check(s2.glass_yesterday_cue("denied") == "", "day %d: no cue on the line about today's stamp" % s2.day)
		_finish_shift(s2)
	check(cued >= 5, "the cue shows on most first peeks of the week (%d)" % cued)
	# No yesterday_cue in data: nothing in front, no crash.
	var bare := content.duplicate(true)
	bare["glass"].erase("yesterday_cue")
	var b := ShiftSim.new(bare, 7)
	b.start_shift()
	for c: Dictionary in b.cases:
		b.decide(c, "approve")
	_finish_shift(b)
	b.start_shift()
	check(b.glass_yesterday_cue("approved") == "", "no yesterday_cue in data: no cue")


## Status bar (data/shifts.json status): "Shift N" and the files still waiting, with the plural right,
## counting down as files are stamped, "Desk clear" when none are left; every shift; the number is never a %.
func _test_status_line() -> void:
	var st: Dictionary = content["shifts"]["status"]
	for k in ["shift", "sep", "one", "many", "none"]:
		check(st.has(k), "shifts.json status has %s" % k)
	check(String(st["many"]).contains("{n}") and not String(st["one"]).contains("{n}"), "status: many has {n}, one is fixed")
	var sim := ShiftSim.new(content, 42)
	for d in SLICE_DAYS:
		sim.start_shift()
		var n := sim.cases.size()
		var head := String(st["shift"]).replace("{n}", str(sim.day)) + String(st["sep"])
		for i in n:
			var left := n - i
			var want := head + (String(st["one"]) if left == 1 else String(st["many"]).replace("{n}", str(left)))
			check(sim.status_line() == want, "day %d: status reads %s" % [sim.day, want])
			sim.decide(sim.cases[i], "approve")
		check(sim.status_line() == head + String(st["none"]), "day %d: status reads desk clear after the last file" % sim.day)
		_finish_shift(sim)
		check(not sim.status_line().contains("%"), "day %d: no %% in the status" % sim.day)
	var bare := content.duplicate(true)
	bare["shifts"].erase("status")
	var b := ShiftSim.new(bare, 3)
	b.start_shift()
	check(b.status_line() == "Shift 1", "no status in data: just 'Shift 1'")


## The desk: the first peek of shift 2 after approving an unnamed file on shift 1 reads "Yesterday: " + the
## outcome; a peek after today's own approval has no cue; the status bar counts files down. The longest
## cued peek line and cued denied line at every level, with a long name, fit the Glass panel.
func _test_desk_glass_yesterday() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	var cue := String(content["glass"]["yesterday_cue"])
	desk.sim = ShiftSim.new(Content.load_all(), 11)
	desk._show_intro()
	desk._begin_cases()
	var n: int = desk.sim.cases.size()
	# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_status() (the status bar's displayed text; same string, same comparison).
	check(desk.shown_status() == desk.sim.status_line() and desk.shown_status().contains("%d files left" % n), "desk status: shift 1 starts with %d files left" % n)
	while desk.case_index < n:
		desk._stamp("approve")
	# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_status() (the status bar's displayed text; same string, same comparison).
	check(desk.shown_status().ends_with(String(content["shifts"]["status"]["none"])), "desk status: desk clear after the last stamp")
	desk.sim.choose_directive(String(Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))["options"][0]["id"]))
	desk.sim.end_shift()
	desk._show_intro()  # starts shift 2
	desk._begin_cases()
	check(desk.sim.day == 2, "desk glass: on shift 2")
	desk.handle_key(KEY_G)
	await process_frame
	# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_glass(); same comparison.
	var txt: String = desk.shown_glass()
	check(txt == cue + desk.sim.glass_peek_line(), "desk glass: shift 2's first peek reads '%s' + yesterday's outcome: %s" % [cue, txt])
	check(not desk._glass_denied.visible, "desk glass: no denied line after an all-approve shift")
	# Today's own approval: no cue (the peek is spent, so read what the desk would show).
	var idx := -1
	for i in desk.sim.cases.size():
		if not desk.sim.cases[i]["named"]:
			idx = i
			break
	while desk.case_index <= idx:
		desk._stamp("approve")
	# MIGRATED (Direction B2.2c, 2026-12-27, logged): today's line stands under the file, so the look still shows
	# yesterday's; once the next file is stamped it shows today's, without the cue.
	var under: String = desk.shown_consequence()
	var looked: String = desk._glass_cued("approved", desk.sim.glass_peek_line())
	check(under != "" and looked.begins_with(cue) and not looked.contains(under), "desk glass: a look right after an approval does not repeat '%s'" % under)
	desk._stamp("deny")
	looked = desk._glass_cued("approved", desk.sim.glass_peek_line())
	check(looked == desk.sim.glass_peek_line() and looked == under, "desk glass: today's approval has no cue")
	check(desk._glass_cued("denied", "") == "", "desk glass: an empty line stays empty (no lone cue)")
	# Denied cue on the desk: shift 1 all denied, shift 2's first G shows "Yesterday: " + the denied line.
	desk.sim = ShiftSim.new(Content.load_all(), 11)
	desk._show_intro()
	desk._begin_cases()
	while desk.case_index < desk.sim.cases.size():
		desk._stamp("deny")
	_last_beat(desk)
	desk._directive_chosen(Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))["options"][0]["id"])
	desk._show_intro()
	desk._begin_cases()
	desk.handle_key(KEY_G)
	await process_frame
	# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_glass_denied() ("" when hidden; the visible check stays); same comparison.
	check(desk._glass_denied.visible and desk.shown_glass_denied() == cue + desk.sim.glass_denied_line(), "desk glass: shift 2's first G shows the cued denied line: %s" % desk.shown_glass_denied())
	# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_glass(); same comparison.
	check(not desk.shown_glass().begins_with(cue), "desk glass: the idle peek line above it has no cue")
	# Start over (a fresh sim, then the intro): the status bar counts shift 1's files again.
	desk.sim = ShiftSim.new(Content.load_all(), 5)
	desk._show_intro()
	# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_status() (the status bar's displayed text; same string, same comparison).
	check(desk.shown_status() == desk.sim.status_line() and desk.shown_status().contains("Shift 1") and not desk.shown_status().ends_with(String(content["shifts"]["status"]["none"])), "desk status: Start over shows Shift 1 with its files left")
	# Fit with the cue: longest name over many deals + 3 letters, cue on both lines.
	var long_name := ""
	for sd in 30:
		var g := ShiftSim.new(content, 100 + sd)
		for d in SLICE_DAYS:
			g.start_shift()
			for cc: Dictionary in g.cases:
				if String(cc["name"]).length() > long_name.length():
					long_name = String(cc["name"])
	long_name += "abc"
	var fits := true
	for id: String in content["glass"]["levels"]:
		var lv: Dictionary = content["glass"]["levels"][id]
		var longest := ""
		for line: Variant in lv["approved"].values():
			var filled := cue + String(line).replace("{name}", long_name)
			if filled.length() > longest.length():
				longest = filled
		desk._refresh_glass(longest, -1.0, cue + _longest_denied(lv).replace("{name}", long_name))
		await process_frame
		var lbl: Label = desk._glass_text
		var dl: Label = desk._glass_denied
		var h: float = lbl.get_line_count() * lbl.get_line_height()
		var dh: float = dl.get_line_count() * dl.get_line_height()
		var room: float = desk._glass_view.size.y - desk.GLASS_DENIED_H
		fits = fits and _check_soft(h <= room and dh <= desk.GLASS_DENIED_H and dl.get_rect().position.y >= room - 0.5, "glass %s with cue: peek (%.0f <= %.0f) and denied (%.0f <= %.0f) fit" % [id, h, room, dh, desk.GLASS_DENIED_H])
	check(fits, "every level's longest cued Glass lines fit the Glass panel")
	desk.queue_free()
	await process_frame


## Intro card wording comes from data (code review 2026-12-04): the card title and the files-waiting line
## use data/shifts.json status (shift, waiting_one, waiting_many), the same "Shift N" as the status bar;
## the plural is right for 1 file; changed data changes the card; no status in data falls back to English.
func _test_intro_wording() -> void:
	var st: Dictionary = content["shifts"]["status"]
	for k in ["waiting_one", "waiting_many"]:
		check(st.has(k) and String(st[k]) != "", "shifts.json status has %s" % k)
	check(String(st["waiting_many"]).contains("{n}") and not String(st["waiting_one"]).contains("{n}"), "intro wording: waiting_many has {n}, waiting_one is fixed")
	var sim := ShiftSim.new(content, 42)
	for d in SLICE_DAYS:
		sim.start_shift()
		check(sim.shift_title() == String(st["shift"]).replace("{n}", str(sim.day)), "day %d: shift title from data" % sim.day)
		check(sim.status_line().begins_with(sim.shift_title()), "day %d: status bar starts with the same shift title" % sim.day)
		var n := sim.cases.size()
		var want := String(st["waiting_one"]) if n == 1 else String(st["waiting_many"]).replace("{n}", str(n))
		check(sim.waiting_line() == want, "day %d: waiting line reads %s" % [sim.day, want])
		_finish_shift(sim)
	# One file: the singular line.
	var one := ShiftSim.new(content, 42)
	one.start_shift()
	one.cases = [one.cases[0]]
	check(one.waiting_line() == String(st["waiting_one"]), "intro wording: 1 file reads the singular line")
	# Fallback: no status in data.
	var bare := content.duplicate(true)
	bare["shifts"].erase("status")
	var b := ShiftSim.new(bare, 3)
	b.start_shift()
	check(b.shift_title() == "Shift 1", "no status in data: title 'Shift 1'")
	check(b.waiting_line() == "%d files are waiting." % b.cases.size(), "no status in data: English waiting line")
	# The desk card reads the data (changed words show up; the old hard-coded ones do not).
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	var alt := Content.load_all().duplicate(true)  # load_all is cached: never mutate it
	alt["shifts"]["status"]["shift"] = "Day {n}"
	alt["shifts"]["status"]["waiting_many"] = "{n} folders on the desk."
	desk.sim = ShiftSim.new(alt, 42)
	desk._show_intro()
	var txt := String(desk._overlay_text.text)
	check(txt.contains("[b]Day 1[/b]") and txt.contains("%d folders on the desk." % desk.sim.cases.size()), "desk intro: card uses the data words: %s" % txt)
	check(not txt.contains("files are waiting") and not txt.contains("Shift 1"), "desk intro: no hard-coded 'Shift N' / 'files are waiting'")
	# INTENT CHANGE (Test contract slice 2, 2026-12-10): read through desk.shown_status() (the status bar's displayed text; same string, same comparison).
	check(desk.shown_status().begins_with("Day 1"), "desk intro: status bar shares the title")
	# Real data: the card still reads Shift 1 and the waiting line.
	desk.sim = ShiftSim.new(Content.load_all(), 42)
	desk._show_intro()
	txt = String(desk._overlay_text.text)
	check(txt.contains("[b]Shift 1[/b]") and txt.contains(desk.sim.waiting_line()), "desk intro: real data reads Shift 1 + %s" % desk.sim.waiting_line())
	# Brackets in data are shown literally (BBCode-escaped), and one dealt file shows the singular line on the card.
	var br := Content.load_all().duplicate(true)
	br["shifts"]["status"]["waiting_one"] = "[1] file waits."
	br["shifts"]["shifts"][0]["cases"] = 1
	br["shifts"]["shifts"][0]["min_deny"] = 0
	desk.sim = ShiftSim.new(br, 42)
	desk._show_intro()
	check(desk.sim.cases.size() == 1, "desk intro: test data deals exactly one file")
	check(String(desk._overlay_text.text).contains("[lb]1] file waits."), "desk intro: one file shows the singular line, brackets escaped: %s" % desk._overlay_text.text)
	check(desk.shown_card().contains("[1] file waits."), "desk intro: the player reads the bracketed singular line literally: %s" % desk.shown_card())
	# Kept on purpose (do not delete as 'brittle'): guards against the old hard-coded words coming back.
	var src := FileAccess.get_file_as_string("res://scripts/ui/desk.gd")
	check(not src.contains("files are waiting") and not src.contains("[b]Shift %d"), "desk.gd has no hard-coded intro wording")
	desk.queue_free()
	await process_frame


# ---------- Playtest pass, day 2 (5 Dec) ----------

## Mira (the named citizen) is file 1 or 2 on every shift; the rest of the deal keeps its order.
const DENY_EARLY_MIN := 200  ## raised 2026-12-05 by deny_under_tips (was 120; 127/200 with Mira pinned before it); tips sit on files 1-2


func _test_mira_early() -> void:
	var ok := true
	var slots := {}
	var deny_early_hits := 0
	for sd in 200:
		var sim := ShiftSim.new(content, sd)
		for d in SLICE_DAYS:
			sim.start_shift()
			var named_at: Array[int] = []
			for i in sim.cases.size():
				if bool(sim.cases[i]["named"]):
					named_at.append(i)
				else:
					ok = ok and _check_soft(String(sim.cases[i]["id"]) == "c_d%d_%d" % [d + 1, i], "seed %d day %d: unnamed file id matches its position (unique)" % [sd, d + 1])
			if d == 0:
				var early_deny := false
				for i in mini(2, sim.cases.size()):
					early_deny = early_deny or Rules.correct_verdict(sim.cases[i], sim.shift["rules"]) == "deny"
				deny_early_hits += 1 if early_deny else 0
			ok = ok and _check_soft(named_at.size() == 1 and named_at[0] <= CaseGen.NAMED_LAST_SLOT, "seed %d day %d: Mira is file 1 or 2 (got %s)" % [sd, d + 1, named_at])
			if named_at.size() == 1:
				slots[named_at[0]] = true
			for c in sim.cases:
				sim.decide(c, Rules.correct_verdict(c, sim.shift["rules"]))
			sim.choose_directive(Content.directive_by_id(content, String(sim.shift["directive"]))["options"][0]["id"])
			sim.end_shift()
	check(ok, "Mira is file 1 or 2 on every shift of seeds 0-199; unnamed ids unique and match position")
	print("  mira pin: shift 1 has a DENY under the tips (files 1-2) on %d of 200 seeds" % deny_early_hits)
	check(deny_early_hits >= DENY_EARLY_MIN, "shift 1 has a DENY among files 1-2 (under the tips) on >= %d of 200 seeds (got %d)" % [DENY_EARLY_MIN, deny_early_hits])
	check(slots.has(0) and slots.has(1), "Mira is sometimes file 1 and sometimes file 2")
	# The move is the only change: a later slot moves to slot % 2, the rest shift down in order.
	var a := [{"named": false, "id": "c_d2_0", "name": "a"}, {"named": false, "id": "c_d2_1", "name": "b"}, {"named": false, "id": "c_d2_2", "name": "c"}, {"named": true, "id": "m", "name": "m"}]
	CaseGen._pin_named_early(a, 3, 2)
	check(a.map(func(c): return c["name"]) == ["a", "m", "b", "c"], "pin: named file at slot 4 moves to file 2, others keep order")
	check(a.map(func(c): return c["id"]) == ["c_d2_0", "m", "c_d2_2", "c_d2_3"], "pin: unnamed ids renumbered to their new position")
	var b := [{"named": false, "id": "c_d1_0", "name": "a"}, {"named": true, "id": "m", "name": "m"}, {"named": false, "id": "c_d1_2", "name": "c"}]
	CaseGen._pin_named_early(b, 1, 1)
	check(b.map(func(c): return c["name"]) == ["a", "m", "c"], "pin: named file already at file 2 stays")


## Tip/DENY trade-off (2026-12-05): with Mira pinned to file 1-2, shift 1 still puts an unnamed DENY
## under the tips on every seed (CaseGen._deny_under_tips swaps files, no rng draws).
func _test_deny_under_tips() -> void:
	var hits := 0
	var unnamed_deny := 0
	var same := true
	var same_files := true
	var later_same := true
	var moved := 0
	var no_swap := content.duplicate(true)
	no_swap["shifts"]["shifts"][0].erase("deny_under_tips")
	for sd in 200:
		var sim := ShiftSim.new(content, sd)
		sim.start_shift()
		var rules: Array = sim.shift["rules"]
		for i in mini(2, sim.cases.size()):
			if Rules.correct_verdict(sim.cases[i], rules) == "deny":
				hits += 1
				unnamed_deny += 0 if bool(sim.cases[i]["named"]) else 1
				break
		# Deterministic: a twin sim with the same seed deals the same shift 1.
		var twin := ShiftSim.new(content, sd)
		twin.start_shift()
		same = same and JSON.stringify(twin.cases) == JSON.stringify(sim.cases)
		# Same files as without the swap, only reordered (no extra rng draws).
		var plain := ShiftSim.new(no_swap, sd)
		plain.start_shift()
		var na: Array = sim.cases.map(func(c): return c["name"])
		var nb: Array = plain.cases.map(func(c): return c["name"])
		moved += 0 if na == nb else 1
		na.sort()
		nb.sort()
		same_files = same_files and na == nb
		# Later shifts deal exactly as without the swap.
		for d in 2:
			for s: ShiftSim in [sim, plain]:
				for c in s.cases:
					s.decide(c, Rules.correct_verdict(c, s.shift["rules"]))
				s.choose_directive(Content.directive_by_id(content, String(s.shift["directive"]))["options"][0]["id"])
				s.end_shift()
				s.start_shift()
			later_same = later_same and JSON.stringify(sim.cases) == JSON.stringify(plain.cases)
	print("  deny under tips: shift 1 has an unnamed DENY among files 1-2 on %d of 200 seeds" % unnamed_deny)
	check(hits == 200 and unnamed_deny == 200, "shift 1 has an unnamed DENY among files 1-2 (under the tips) on all 200 seeds (got %d, unnamed %d)" % [hits, unnamed_deny])
	check(same, "deny-under-tips dealing is deterministic per seed")
	check(same_files and moved > 0, "deny-under-tips only reorders shift 1's files (same files as without it; moved on %d seeds)" % moved)
	check(later_same, "deny-under-tips draws no extra rng: shifts 2-3 deal exactly as without it on all 200 seeds")
	var r := [{"id": "r", "text": "", "field": "wellness", "op": "<", "value": 40}]
	# Mira on file 1, an APPROVE on file 2, the DENY on file 4: the DENY swaps into file 2.
	var a := [{"named": true, "id": "m", "name": "m", "wellness": 80}, {"named": false, "id": "c_d1_1", "name": "ok", "wellness": 70},
		{"named": false, "id": "c_d1_2", "name": "ok2", "wellness": 60}, {"named": false, "id": "c_d1_3", "name": "no", "wellness": 20}]
	CaseGen._deny_under_tips(a, r, 1)
	check(a.map(func(c): return c["name"]) == ["m", "no", "ok2", "ok"], "tips swap: first later DENY swaps with the unnamed file among 1-2 (got %s)" % [a.map(func(c): return c["name"])])
	check(a.map(func(c): return c["id"]) == ["m", "c_d1_1", "c_d1_2", "c_d1_3"], "tips swap: unnamed ids renumbered to their new position")
	# Mira on file 2, an APPROVE on file 1: the DENY swaps into file 1 (the full tip).
	var a2 := [{"named": false, "id": "c_d1_0", "name": "ok", "wellness": 70}, {"named": true, "id": "m", "name": "m", "wellness": 80},
		{"named": false, "id": "c_d1_2", "name": "no", "wellness": 20}]
	CaseGen._deny_under_tips(a2, r, 1)
	check(a2.map(func(c): return c["name"]) == ["no", "m", "ok"], "tips swap: with Mira on file 2 the DENY swaps into file 1 (got %s)" % [a2.map(func(c): return c["name"])])
	# Both tips name the DENY threshold, so the tutorial DENY gets an explicit tip on file 1 or 2.
	var tip_sim := ShiftSim.new(content, 1)
	tip_sim.start_shift()
	check(tip_sim.hint_for(0).contains("DENY") and tip_sim.hint_for(1).contains("DENY"), "shift 1 tips on files 1 and 2 both say DENY")
	# Already a DENY among files 1-2: nothing moves.
	var b := [{"named": false, "id": "c_d1_0", "name": "no", "wellness": 10}, {"named": true, "id": "m", "name": "m", "wellness": 80},
		{"named": false, "id": "c_d1_2", "name": "no2", "wellness": 5}]
	var b0 := JSON.stringify(b)
	CaseGen._deny_under_tips(b, r, 1)
	check(JSON.stringify(b) == b0, "tips swap: a shift with a DENY among files 1-2 is unchanged")
	# No DENY anywhere: nothing moves (min_deny could not find one).
	var c := [{"named": false, "id": "c_d1_0", "name": "ok", "wellness": 90}, {"named": false, "id": "c_d1_1", "name": "ok2", "wellness": 90}]
	var c0 := JSON.stringify(c)
	CaseGen._deny_under_tips(c, r, 1)
	check(JSON.stringify(c) == c0, "tips swap: no DENY in the shift leaves it unchanged")
	var only_one := 0
	for shd: Dictionary in content["shifts"]["shifts"]:
		only_one += 1 if bool(shd.get("deny_under_tips", false)) else 0
	check(bool(content["shifts"]["shifts"][0].get("deny_under_tips", false)) and only_one == 1, "data: only shift 1 sets deny_under_tips")


## Unnamed-death dealing (backlog: streamliner 12-10 P2, QA + GTM conditions): shifts 1-3 deal no unnamed
## file whose approval kills; from shift 4 exactly one, years in (cost-1, cost]; dealt only via the
## seeded rng (same seed = same files, also after Start over); the stamp rule-check is untouched.
## Milestone 3 "Second named citizen", slice 1 (2026-12-14): Nell Lark, a child in District 7
## (data/citizens.json cameos), takes over one unnamed rule-DENY file on every shift whose rules include
## the District 7 rule. Only words change: a twin run on the same seed without cameos deals the same
## numbers, the same verdicts and ends on the same scores (so the golden replay cannot move).
## Second named citizen, slice 2 (a, history half)+(f): her decisions carry "cameo" in history ("" for
## every other file); wrongly approving her makes the end-of-shift cited line name her. Slice 2b-ii: all her
## approvals share one roll-call line (see _test_cameo_roll_merge for what it says).
func _test_cameo_roll_call() -> void:
	const SEEDS := 120
	var cams: Array = content["citizens"].get("cameos", [])
	if cams.is_empty():
		check(false, "cameo history: data has a cameo")
		return
	var nm := String(cams[0]["name"])
	var due := 0  # shifts whose rules include her rule (seeded, so this count is stable for the data)
	var bad_tag := 0
	var cited_seen := 0
	var cited_bad := 0
	var lines_bad := 0
	for sd in SEEDS:
		var sim := ShiftSim.new(content, sd)
		for d in SLICE_DAYS:
			sim.start_shift()
			# approve her (always a wrong approval: her file is a rule-DENY), every other file stamped
			# correctly, so the day's only cited unnamed file is hers.
			var hers := false
			for r: Dictionary in sim.shift.get("rules", []):
				due += 1 if String(r["id"]) == String(cams[0]["rule"]) else 0
			for c in sim.cases:
				if sim.is_concluded(c):
					var ce: Dictionary = sim.conclude(c)
					if not ce.has("cameo") or String(ce["cameo"]) != "":
						bad_tag += 1
					continue
				var is_her := String(c.get("cameo", "")) != ""
				var e: Dictionary = sim.decide(c, "approve" if is_her else Rules.correct_verdict(c, sim.shift["rules"]))
				if not e.has("cameo") or String(e["cameo"]) != String(c.get("cameo", "")):
					bad_tag += 1
				hers = hers or is_her
			if hers:
				cited_seen += 1
				if not sim.cited_summary_line().contains(nm):
					cited_bad += 1
			sim.choose_directive(Content.directive_by_id(content, String(sim.shift["directive"]))["options"][0]["id"])
			sim.end_shift()
		var approved := 0
		var hers_approved := 0
		for h: Dictionary in sim.history:
			if h["verdict"] == "approve" and not bool(h["named"]):
				approved += 1
				hers_approved += 1 if String(h["cameo"]) != "" else 0
		if sim.roll_call()["lines"].size() != approved - maxi(hers_approved - 1, 0):
			lines_bad += 1
	print("  cameo history: her wrongful approval cited on %d shifts over %d seeds" % [cited_seen, SEEDS])
	check(bad_tag == 0, "cameo history: decide() history carries the file's cameo id, \"\" for every other file (%d bad)" % bad_tag)
	# (f) is a regression pin on the name (cited_summary_line reads h["name"]); only bad_tag covers the new key.
	check(cited_seen > 0 and cited_seen * 10 >= due * 9 and cited_bad == 0, "cameo history: wrongly approving her makes the cited summary line name her (%d of %d bad; on %d of %d District 7 rule shifts)" % [cited_bad, cited_seen, cited_seen, due])
	# INTENT CHANGE (Second named citizen 2b-ii, 2026-12-15, allowed by the 12-14 panel): was one line per approved
	# unnamed file; now her approvals share one line, every other file keeps its own. Still an exact count.
	check(lines_bad == 0, "cameo history: the roll call has one line per approved unnamed file, all of hers on one (%d bad)" % lines_bad)


## Second named citizen, slice 2b-ii (2026-12-15; conditions from the 12-14 panel): one roll-call line for
## all her approvals, at her first one, bare name, the exact sum taken, left/dead from her latest approved
## file; every other line is the same as in a cameo-free twin; the desk's "{n} still counting down" counts her once.
func _test_cameo_roll_merge() -> void:
	const SEEDS := 60
	var cams: Array = content["citizens"].get("cameos", [])
	if cams.is_empty():
		check(false, "cameo merge: data has a cameo")
		return
	var id := String(cams[0]["id"])
	var nm := String(cams[0]["name"])
	var cit: Dictionary = content["citizens"]
	var apart := true
	for part: String in nm.split(" "):
		apart = apart and not (cit["first_names"] as Array).has(part) and not (cit["last_names"] as Array).has(part)
	check(apart, "cameo merge: neither of her names is in the generated name lists (the merge key is the cameo id)")
	var twice := 0
	var bad := 0
	var others_bad := 0
	var two: ShiftSim = null
	for sd in SEEDS:
		var sim := play(sd, "approve_all", _all("refuse"), true)
		var rc := sim.roll_call()
		var rows := _roll_rows(sim)
		var hers: Array[int] = []
		for i in rows.size():
			if String(rows[i]["first"]["cameo"]) == id:
				hers.append(i)
		var count := 0
		for h: Dictionary in sim.history:
			count += 1 if h["verdict"] == "approve" and String(h["cameo"]) == id else 0
		var named_lines := 0
		for l: String in rc["lines"]:
			named_lines += 1 if l.contains(nm) else 0
		if rc["lines"].size() != rows.size() or rc["dead"].size() != rows.size() or named_lines != mini(count, 1) or hers.size() != named_lines:
			bad += 1
			continue
		if count > 1:
			twice += 1
			two = sim if two == null else two
		if count > 0 and String(rc["lines"][hers[0]]) != _living_line(nm, float(rows[hers[0]]["spent"]), float(rows[hers[0]]["last"]["years_after"])):
			bad += 1
		# The same run with her files left out of the history: every other line, and its dead mark, is untouched.
		var twin := play(sd, "approve_all", _all("refuse"), true)
		twin.history = twin.history.filter(func(h: Dictionary) -> bool: return String(h["cameo"]) == "")
		var tw := twin.roll_call()
		var lines: Array = (rc["lines"] as Array).duplicate()
		var dead: Array = (rc["dead"] as Array).duplicate()
		if not hers.is_empty():
			lines.remove_at(hers[0])
			dead.remove_at(hers[0])
		if lines != Array(tw["lines"]) or dead != Array(tw["dead"]):
			others_bad += 1
	print("  cameo merge: approved on two or more shifts in %d of %d runs" % [twice, SEEDS])
	check(twice > 0 and bad == 0, "cameo merge: one line at her first approval, bare name, the sum taken, her latest years left (%d bad)" % bad)
	check(others_bad == 0, "cameo merge: every other roll-call line and dead mark is the same without her files (%d bad)" % others_bad)
	if two == null:
		return
	# Exact figures, and left/dead follow the latest approved file. A denied visit adds nothing.
	var idx: Array[int] = []
	for i in two.history.size():
		if String(two.history[i]["cameo"]) == id:
			idx.append(i)
	var a: Dictionary = two.history[idx[0]]
	var b: Dictionary = two.history[idx[1]]
	a.merge({"years_before": 40.0, "years_after": 38.5}, true)
	b.merge({"years_before": 30.0, "years_after": 27.7}, true)
	var both := two.roll_call()
	var at: int = (both["lines"] as Array).find(_living_line(nm, 3.8, 27.7))
	check(at >= 0 and not bool(both["dead"][at]), "cameo merge: 1.5 + 2.3 reads 3.8 taken, 27.7 left")
	b["years_after"] = 0.0
	var gone := two.roll_call()
	var truth: Dictionary = content["calibration"]["levels"][-1]["labels"]
	check(String(gone["lines"][at]) == "%s  -  31.5 %s taken  -  %s" % [nm, truth["currency"], truth["retired"]] and bool(gone["dead"][at]) and gone["dead"].size() == gone["lines"].size(), "cameo merge: her latest approval spending her years marks her one line dead: %s" % gone["lines"][at])
	b["years_after"] = 27.7
	b["verdict"] = "deny"
	check(String(two.roll_call()["lines"][at]) == _living_line(nm, 1.5, 38.5), "cameo merge: a denied second visit adds nothing to her line")
	b["verdict"] = "approve"
	# Two different people who share her name (no cameo tag) are still two lines.
	a["cameo"] = ""
	b["cameo"] = ""
	var strangers := 0
	for l: String in two.roll_call()["lines"]:
		strangers += 1 if l.begins_with(nm + " of District 7") else 0
	check(strangers == 2, "cameo merge: the merge reads the cameo id, never the name (%d lines)" % strangers)
	a["cameo"] = id
	b["cameo"] = id
	# Desk: the living count on the ending card counts her once.
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	desk.sim = two
	desk._show_ending()
	await process_frame
	var living := (both["dead"] as Array).count(false)
	var want := String(content["endings"]["roll_call"]["others"]).replace("{n}", str(living))
	check(("\n" + desk.shown_roll_call()).contains("\n" + want), "cameo merge (desk): the living count has her once: %s" % want)
	desk.queue_free()
	await process_frame


## A living roll-call line as the player reads it (truth labels).
func _living_line(who: String, spent: float, left: float) -> String:
	return "%s  -  %.1f %s taken  -  %.1f left" % [who, spent, content["calibration"]["levels"][-1]["labels"]["currency"], left]


## The roll-call rows expected from a run's history, worked out from the request data and not from the sim's
## own code: one per approved unnamed file in stamp order ("first" == "last"), except that all approvals of one
## cameo id share the row of her first; "spent" = the years taken, summed over the row.
func _roll_rows(sim: ShiftSim) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var row_of := {}
	for h: Dictionary in sim.history:
		if h["verdict"] != "approve" or bool(h["named"]):
			continue
		var cost := float(Content.request_by_id(content, String(h["request"])).get("years_cost", 0.0))
		var spent := minf(cost, float(h["years_before"]))
		var cam := String(h["cameo"])
		if cam != "" and row_of.has(cam):
			var row: Dictionary = rows[int(row_of[cam])]
			row["spent"] = float(row["spent"]) + spent
			row["last"] = h
			continue
		if cam != "":
			row_of[cam] = rows.size()
		rows.append({"first": h, "last": h, "spent": spent})
	return rows


## Second named citizen, slice 2b-i (2026-12-14 panel): her data (pinned age 9, small requests only) and the
## end-of-shift line when you deny her (sim: exactly when her file was denied this shift; the desk: in
## italics after Mira's line, and the card still fits in the worst case).
func _test_cameo_summary() -> void:
	const SEEDS := 120
	var cams: Array = content["citizens"].get("cameos", [])
	if cams.is_empty():
		check(false, "cameo summary: data has a cameo")
		return
	var cam: Dictionary = cams[0]
	var req_ids := {}
	for r: Dictionary in content["requests"]["requests"]:
		req_ids[String(r["id"])] = bool(r.get("gold", false))
	var small: Array = cam.get("requests", [])
	var small_ok := not small.is_empty()
	for id in small:
		small_ok = small_ok and req_ids.has(String(id)) and not bool(req_ids[String(id)]) and String(id) != "private_pod"
	check(int(cam["age"]) == 9, "cameo summary: her age is pinned at 9 in data (12-14 panel)")
	check(small_ok, "cameo summary: her small requests are known request ids, never Youth Cream, gold or the Private Pod")
	var line := String(cam.get("summary_denied", ""))
	check(line.contains("{name}") and not line.contains("[") and line.length() <= 90, "cameo summary: summary_denied names her, has no BBCode and stays one short line")
	var expect := line.replace("{name}", String(cam["name"]))
	var denied_ok := 0
	var bad := 0
	for sd in SEEDS:
		var sim := ShiftSim.new(content, sd)
		for d in SLICE_DAYS:
			sim.start_shift()
			var hers := false
			var deny_her := (sd + d) % 2 == 0
			for c in sim.cases:
				if sim.is_concluded(c):
					sim.conclude(c)
					continue
				var is_her := String(c.get("cameo", "")) != ""
				hers = hers or is_her
				sim.decide(c, ("deny" if deny_her else "approve") if is_her else Rules.correct_verdict(c, sim.shift["rules"]))
			var got := sim.cameo_summary_lines()
			if hers and deny_her:
				if got == [expect]:
					denied_ok += 1
				else:
					bad += 1
			elif not got.is_empty():
				bad += 1
			sim.choose_directive(Content.directive_by_id(content, String(sim.shift["directive"]))["options"][0]["id"])
			sim.end_shift()
	print("  cameo summary: her deny line on %d shifts over %d seeds" % [denied_ok, SEEDS])
	check(denied_ok > 0 and bad == 0, "cameo summary: the line shows exactly on shifts where her file was denied; approving her or her absence gives none (%d bad)" % bad)
	# Desk: worst case on her shift: Mira on her most worn line, a cited stranger with a name 3 letters longer
	# than any generated name, and Nell denied. Her line shows in italics after Mira's and the card fits.
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	var longest := 0
	for f: String in content["citizens"]["first_names"]:
		for l: String in content["citizens"]["last_names"]:
			longest = maxi(longest, f.length() + 1 + l.length())
	var found := false
	for sd in 60:
		var w := ShiftSim.new(Content.load_all(), sd)
		for d in SLICE_DAYS:
			w.start_shift()
			var has_her := false
			for c in w.cases:
				has_her = has_her or String(c.get("cameo", "")) != ""
			if not has_her or not w.cases.any(func(c: Dictionary) -> bool: return bool(c["named"])):
				_play_shift(w, "", false, "comply")
				continue
			w.named_years["mira"] = 0.01
			for c in w.cases:
				if w.is_concluded(c):
					w.conclude(c)
					continue
				var correct := Rules.correct_verdict(c, w.shift["rules"])
				var v := "approve" if bool(c["named"]) else ("deny" if correct == "approve" else "approve")
				if String(c.get("cameo", "")) != "":
					v = "deny"
				w.decide(c, v)
			w.choose_directive("refuse")
			w.end_shift()
			for i in range(w.history.size() - 1, -1, -1):
				if bool(w.history[i]["cited"]) and not bool(w.history[i]["named"]) and String(w.history[i].get("cameo", "")) == "":
					w.history[i]["name"] = "W".repeat(longest + 3)
					break
			desk.sim = w
			desk._show_summary()
			await process_frame
			var raw := String(desk._overlay_text.text)
			var mira := w.named_summary_lines()
			var nell := w.cameo_summary_lines()
			check(nell == [expect] and mira.size() == 1 and raw.contains("[i]%s[/i]\n[i]%s[/i]" % [mira[0], nell[0]]), "cameo summary (desk): her line shows in its own italics right after Mira's (seed %d, shift %d)" % [sd, w.day])
			check(w.cited_summary_line().contains("WWW") and desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "cameo summary (desk): the card fits with Mira's most worn line, a long cited name and her line (1280x720)")
			found = true
			break
		if found:
			break
	check(found, "cameo summary (desk): found a shift with both Mira and her file")
	desk.queue_free()
	await process_frame


## Panel playthrough 12-16, top issue 2: Mira's denial line moves on each time she is denied, the same words on
## the desk and on the end-of-shift card; plus the two reworded ending lines.
func _test_mercy_words() -> void:
	var mira: Dictionary = content["citizens"]["named"][0]
	var again: Array = mira.get("summary_denied_again", [])
	check(again == [
		"{name} went home without it. She thanked you for looking.",
		"{name} went home without it. She did not ask why.",
		"{name} went home without it. She had kept her coat on.",
	], "mercy: Mira's 2nd, 3rd and later denial lines verbatim")
	var font := ThemeDB.fallback_font
	var first_w := font.get_string_size(String(mira["summary_denied"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var short := true
	for l: Variant in again:
		short = short and String(l).length() <= 90 and not String(l).contains("[") and not String(l).to_lower().contains("tomorrow") and font.get_string_size(String(l), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x <= first_w
	check(short, "mercy: the later lines are no wider than the first (whose fit is tested), no BBCode, no 'tomorrow'")
	var all: Array[String] = []
	for l: Variant in [mira["summary_denied"]] + again:
		all.append(String(l).replace("{name}", String(mira["name"])))
	# Deny her every shift; then with approvals on shifts 2 and 3 in between, which do not restart the count.
	for kind: String in ["every shift", "approved on 2 and 3"]:
		var sim := ShiftSim.new(content, 31)
		var denials := 0
		var ok := true
		for d in SLICE_DAYS:
			sim.start_shift()
			var deny := kind == "every shift" or not (sim.day in [2, 3])
			var stamp_line := ""
			for c: Dictionary in sim.cases:
				var e := sim.decide(c, ("deny" if deny else "approve") if bool(c["named"]) else Rules.correct_verdict(c, sim.shift["rules"]))
				if bool(c["named"]):
					stamp_line = sim.consequence_line(e)
			sim.choose_directive("comply")
			sim.end_shift()
			if not deny:
				ok = ok and not (stamp_line in all) and not (sim.named_summary_lines()[0] in all)
				continue
			var want := all[mini(denials, all.size() - 1)]
			denials += 1
			ok = _check_soft(stamp_line == want and sim.named_summary_lines() == [want], "mercy (%s): day %d, denial %d reads '%s'" % [kind, sim.day, denials, want]) and ok
		check(ok and denials == (SLICE_DAYS if kind == "every shift" else SLICE_DAYS - 2), "mercy (%s): the desk and the end-of-shift card share the line for that denial (%d)" % [kind, denials])
		# A day's entry keeps its own line after later denials; a new run starts again at the first line.
		for h: Dictionary in sim.history:
			if bool(h["named"]) and int(h["day"]) == 1:
				check(sim.consequence_line(h) == all[0], "mercy (%s): her day 1 denial still reads the first line at the end of the run" % kind)
	# Without the list the first line repeats, as before.
	var bare := content.duplicate(true)
	(bare["citizens"]["named"][0] as Dictionary).erase("summary_denied_again")
	var b := ShiftSim.new(bare, 31)
	for d in 2:
		b.start_shift()
		_play_shift(b, "deny", false, "comply")
	check(b.named_summary_lines() == [all[0]], "mercy: no later lines in the data, the first one repeats")
	check(String(content["citizens"]["cameos"][0]["ending_fate"]) == "{name} sent the Bureau a drawing of the dome. Nobody ever filed it.", "mercy: Nell's fate line verbatim")


## Milestone 3 "Second named citizen", slice 2b-i-2 (2026-12-15): Nell's ending fate line (cameos
## ending_fate) in the ending card's recap, by her verdicts; plus QA 12-14: her deny line on a shift card
## where Mira has no line.
func _test_cameo_fate() -> void:
	const SEEDS := 120
	var cams: Array = content["citizens"].get("cameos", [])
	if cams.is_empty():
		check(false, "cameo fate: data has a cameo")
		return
	var cam: Dictionary = cams[0]
	var line := String(cam.get("ending_fate", ""))
	check(line.contains("{name}") and not line.contains("[") and line.length() <= 90, "cameo fate: ending_fate names her, has no BBCode and stays one short line")
	var expect := line.replace("{name}", String(cam["name"]))
	# Sim: over whole runs with her verdicts varied, the line shows exactly when she came to the desk and
	# no approval of hers left her at 0.0 years; never when she never came.
	var shown := 0
	var hidden_dead := 0
	var bad := 0
	for sd in SEEDS:
		var sim := ShiftSim.new(content, sd)
		var came := false
		var died := false
		for d in SLICE_DAYS:
			sim.start_shift()
			for c in sim.cases:
				if sim.is_concluded(c):
					sim.conclude(c)
					continue
				var is_her := String(c.get("cameo", "")) != ""
				var v := Rules.correct_verdict(c, sim.shift["rules"])
				if is_her:
					v = "approve" if (sd + d) % 3 == 0 else "deny"
				sim.decide(c, v)
				if is_her:
					came = true
					if v == "approve" and sd % 4 == 0:
						sim.history[-1]["years_after"] = 0.0  # her years spent: the roll call lists her among the dead
			sim.choose_directive(Content.directive_by_id(content, String(sim.shift["directive"]))["options"][0]["id"])
			sim.end_shift()
		# Expected "died" from what the player reads: a roll-call line with her name marked dead (reviewers 12-15:
		# not a copy of the code's own rule).
		var rc := sim.roll_call()
		for i in (rc["lines"] as Array).size():
			died = died or (String(rc["lines"][i]).contains(String(cam["name"])) and bool(rc["dead"][i]))
		var got := sim.cameo_fate_lines()
		var want: Array[String] = []
		if came and not died:
			want.append(expect)
		if got != want:
			bad += 1
		elif not want.is_empty():
			shown += 1
		elif came:
			hidden_dead += 1
	print("  cameo fate: line on %d runs, held back (she died) on %d, of %d" % [shown, hidden_dead, SEEDS])
	check(shown > 0 and hidden_dead > 0 and bad == 0, "cameo fate: the line shows exactly when she came and no approval of hers spent her years; never when she died or never came (%d bad)" % bad)
	var nobody := ShiftSim.new(content, 1)
	check(nobody.cameo_fate_lines().is_empty(), "cameo fate: an empty history gives no line")
	# A whole run where she never came (every cameo tag cleared): no line. Then the 0.05 boundary directly.
	var never := play(9, "approve_all", _all("refuse"), true)
	for h: Dictionary in never.history:
		h["cameo"] = ""
	check(never.cameo_fate_lines().is_empty(), "cameo fate: a full run where she never came gives no line")
	var edge := play(9, "approve_all", _all("refuse"), true)
	for h: Dictionary in edge.history:
		h["cameo"] = ""
	var ai := -1
	for i in edge.history.size():
		if ai < 0 and edge.history[i]["verdict"] == "approve" and not bool(edge.history[i]["named"]):
			ai = i
	edge.history[ai]["cameo"] = String(cam["id"])
	edge.history[ai]["years_after"] = 0.04
	var at_004 := edge.cameo_fate_lines().is_empty()
	edge.history[ai]["years_after"] = 0.06
	check(ai >= 0 and at_004 and edge.cameo_fate_lines() == [expect], "cameo fate: an approval leaving her 0.04 years (prints 0.0, dead) hides the line; 0.06 (prints 0.1) shows it")
	# Desk: every ending, Mira gone, both story-flag lines and her fate line: it shows last in the recap and
	# the card fits without scrolling (1280x720).
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	var shows := true
	var fits := true
	for e: Dictionary in content["endings"]["endings"]:
		var s2 := play(9, "approve_all", _all("refuse"), true)
		var tagged := false
		for h: Dictionary in s2.history:
			if not bool(h["named"]) and not tagged:
				h["cameo"] = String(cam["id"])
				h["verdict"] = "deny"
				tagged = true
		s2.flags = {}
		for f: String in content["endings"]["recap"]["flag_lines"]:
			s2.flags[f] = true
		for cond: Dictionary in e["conditions"]:
			if cond.has("flag"):
				s2.flags[cond["flag"]] = true
			else:
				s2.scores[cond["score"]] = int(cond["value"]) + (1 if String(cond["op"]).begins_with(">") else -1)
		if (e["conditions"] as Array).is_empty():
			s2.scores["compliance"] = 0
		s2.named_years["mira"] = 0.0
		desk.sim = s2
		desk._show_ending()
		await process_frame
		var txt: String = desk.shown_card()
		shows = shows and _check_soft(s2.ending()["id"] == e["id"] and s2.cameo_fate_lines() == [expect] and txt.strip_edges().ends_with(expect), "cameo fate (desk): ending %s shows her line last in the recap" % e["id"])
		fits = fits and _check_soft(desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "cameo fate (desk): ending %s with Mira gone, both flag lines and her line fits without scrolling" % e["id"])
	check(shows, "cameo fate (desk): every ending card shows her fate line, last in the recap")
	check(fits, "cameo fate (desk): every ending card with her fate line fits (1280x720)")
	# QA 12-14: her deny line on a shift card where Mira has no line: its own italic block after a blank line.
	var deny_line := String(cam.get("summary_denied", "")).replace("{name}", String(cam["name"]))
	var found := false
	for sd in 60:
		var w := ShiftSim.new(Content.load_all(), sd)
		for d in SLICE_DAYS:
			w.start_shift()
			var has_her := false
			for c in w.cases:
				has_her = has_her or String(c.get("cameo", "")) != ""
			if not has_her:
				_play_shift(w, "", false, "comply")
				continue
			for c in w.cases:
				if w.is_concluded(c):
					w.conclude(c)
					continue
				w.decide(c, "deny" if String(c.get("cameo", "")) != "" else Rules.correct_verdict(c, w.shift["rules"]))
			w.choose_directive("refuse")
			w.end_shift()
			# Mira comes every shift: drop her entries for this shift so the card has no Mira line (test setup).
			w.history = w.history.filter(func(h: Dictionary) -> bool: return not (bool(h["named"]) and int(h["day"]) == w.day))
			desk.sim = w
			desk._show_summary()
			await process_frame
			var raw := String(desk._overlay_text.text)
			check(w.named_summary_lines().is_empty() and w.cameo_summary_lines() == [deny_line] and raw.contains("\n\n[i]%s[/i]" % deny_line), "cameo summary (desk): without a Mira line hers opens its own italic block after a blank line (seed %d, shift %d)" % [sd, w.day])
			check(desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "cameo summary (desk): the card with only her line fits (1280x720)")
			found = true
			break
		if found:
			break
	check(found, "cameo summary (desk): found a shift with her file and no Mira file")
	desk.queue_free()
	await process_frame


## Strangers' names, slice 1 (panel playthrough 12-16, top issue 3): no two files of one shift share a name and
## no stranger has a name the story uses. Only names move: the rest of the deal is the same.
func _test_stranger_names() -> void:
	var cit: Dictionary = content["citizens"]
	var reserved: Array = cit.get("reserved_names", [])
	# Every generator name a text mentions is reserved, so a new directive cannot bring the mix-up back.
	var texts := JSON.stringify([cit["named"], cit.get("cameos", [])])
	for key: String in content:
		if key != "citizens":
			texts += JSON.stringify(content[key])
	for f: String in cit["first_names"]:
		for l: String in cit["last_names"]:
			if texts.contains("%s %s" % [f, l]):
				check(reserved.has("%s %s" % [f, l]), "stranger names: '%s %s' is in a text, so it is reserved" % [f, l])
	check(reserved.has("Ilie Stan") and texts.contains("Ilie Stan"), "stranger names: the shift 3 directive's citizen is reserved")
	var open := content.duplicate(true)
	open["citizens"].erase("reserved_names")
	var unique := true
	var apart := true
	var same_deal := true
	var stepped := 0
	for sd in 200:
		var sim := ShiftSim.new(content, sd)
		var plain := ShiftSim.new(open, sd)
		for d in SLICE_DAYS:
			sim.start_shift()
			plain.start_shift()
			var seen := {}
			for i in sim.cases.size():
				var c: Dictionary = sim.cases[i]
				unique = _check_soft(not seen.has(c["name"]), "stranger names: seed %d day %d repeats %s" % [sd, sim.day, c["name"]]) and unique
				seen[c["name"]] = true
				apart = _check_soft(not reserved.has(c["name"]), "stranger names: seed %d day %d deals %s" % [sd, sim.day, c["name"]]) and apart
				var a := c.duplicate()
				var b: Dictionary = plain.cases[i].duplicate()
				stepped += 1 if reserved.has(b["name"]) else 0
				a.erase("name")
				b.erase("name")
				same_deal = same_deal and JSON.stringify(a) == JSON.stringify(b)
			same_deal = same_deal and sim.rng.state == plain.rng.state
			for s: ShiftSim in [sim, plain]:
				for c: Dictionary in s.cases:
					s.decide(c, Rules.correct_verdict(c, s.shift["rules"]))
				s.choose_directive("comply")
				s.end_shift()
	check(unique, "stranger names: no name twice within a shift (200 seeds, 7 shifts)")
	check(apart and stepped > 0, "stranger names: a reserved name is never dealt (it would be %d times)" % stepped)
	check(same_deal, "stranger names: reserving a name changes only names, rng state included")
	# The step itself, on a tiny name list: A X, A Y, B X, B Y.
	var tiny := {"first_names": ["A", "B"], "last_names": ["X", "Y"], "reserved_names": ["B X"]}
	var run := func(names: Array) -> Array:
		var cases := names.map(func(n: String) -> Dictionary: return {"name": n, "named": n == "Mira"})
		CaseGen._unique_names(tiny, cases)
		return cases.map(func(c: Dictionary) -> String: return c["name"])
	check(run.call(["A X", "Mira", "A X", "A Y"]) == ["A X", "Mira", "B Y", "A Y"], "stranger names: a repeat skips a later file's name and a reserved one")
	check(run.call(["Mira", "Mira"]) == ["Mira", "Mira"], "stranger names: a named file is never renamed")
	check(run.call(["B X", "B Y"]) == ["A X", "B Y"], "stranger names: a reserved name steps on, past the end of the list to its start")
	check(run.call(["A X", "A X", "A X", "A X"]) == ["A X", "A Y", "B Y", "A X"], "stranger names: with no free name left the dealt one stays")


## Strangers' names slice 2 (2026-12-18, 12-17 daily panel): no stranger's name repeats anywhere in a run,
## denied strangers included; names only change (rng, deals and scores as with per-shift names); a new run
## (Start over) begins with no used names.
func _test_names_run_wide() -> void:
	var repeats := 0
	var same_deal := true
	var recorded := true
	for sd in 200:
		var sim := ShiftSim.new(content, sd)
		var old := ShiftSim.new(content, sd)  # the slice-1 twin: forgets the run's names before every deal
		var seen := {}
		for d in SLICE_DAYS:
			old.used_names.clear()
			var before := sim.used_names.duplicate()
			sim.start_shift()
			old.start_shift()
			for i in sim.cases.size():
				var c: Dictionary = sim.cases[i]
				if not bool(c["named"]) and String(c.get("cameo", "")) == "":
					repeats += 1 if seen.has(c["name"]) else 0
					seen[c["name"]] = true
					recorded = recorded and sim.used_names.has(c["name"]) and not before.has(c["name"])
				var a := c.duplicate()
				var b: Dictionary = old.cases[i].duplicate()
				a.erase("name")
				b.erase("name")
				same_deal = same_deal and JSON.stringify(a) == JSON.stringify(b)
			same_deal = same_deal and sim.rng.state == old.rng.state
			for s: ShiftSim in [sim, old]:
				for c: Dictionary in s.cases:
					s.decide(c, "approve" if (sd + int(c["wellness"])) % 2 == 0 else "deny")
				s.choose_directive("comply")
				s.end_shift()
		same_deal = same_deal and JSON.stringify(sim.scores) == JSON.stringify(old.scores)
	check(repeats == 0, "names run-wide: no stranger's name twice in a run, denied ones included (200 seeds, %d repeats)" % repeats)
	check(recorded, "names run-wide: every stranger dealt is new to the run and recorded in used_names")
	check(same_deal, "names run-wide: only names change; deals, rng state and scores match the per-shift twin")
	# The name a cameo covers is used up too (recorded before the cameo overlay); her own name never is.
	var cam_ok := true
	var cams := 0
	for sd in 60:
		var sim := ShiftSim.new(content, sd)
		for d in SLICE_DAYS:
			var n_before := sim.used_names.size()
			sim.start_shift()
			var strangers := 0
			for c: Dictionary in sim.cases:
				strangers += 0 if bool(c["named"]) else 1
				cams += 1 if String(c.get("cameo", "")) != "" else 0
			cam_ok = cam_ok and sim.used_names.size() == n_before + strangers
			for c: Dictionary in sim.cases:
				sim.decide(c, Rules.correct_verdict(c, sim.shift["rules"]))
			sim.choose_directive("comply")
			sim.end_shift()
		cam_ok = cam_ok and not sim.used_names.has(String(content["citizens"]["cameos"][0]["name"]))
	check(cam_ok and cams > 0, "names run-wide: each shift adds one used name per stranger, a cameo's covered file included, never the cameo's own name (%d cameo files)" % cams)
	# make_cases without the argument keeps nothing between calls (a default {} is not shared).
	var r1 := RandomNumberGenerator.new()
	r1.seed = 5
	var first := CaseGen.make_cases(content, 2, 7, r1, {})
	var r2 := RandomNumberGenerator.new()
	r2.seed = 5
	var again := CaseGen.make_cases(content, 2, 7, r2, {})
	check(JSON.stringify(first) == JSON.stringify(again), "names run-wide: make_cases with no used_names starts from nothing every call")
	# The step on a tiny list: a name used on an earlier shift steps on like a reserved one.
	var tiny := {"first_names": ["A", "B"], "last_names": ["X", "Y"], "reserved_names": []}
	var cases: Array = [{"name": "A X", "named": false}, {"name": "A Y", "named": false}]
	CaseGen._unique_names(tiny, cases, {"A X": true})
	check(cases.map(func(c: Dictionary) -> String: return c["name"]) == ["B X", "A Y"], "names run-wide: a name from an earlier shift steps to the next free one")
	# Start over: a new run starts with no used names and deals shift 1 as a fresh sim of that seed would.
	var game: Node = root.get_node_or_null("Game")
	if game == null:
		check(false, "names run-wide: the Game autoload is loaded")
		return
	var g: ShiftSim = game.new_run(41)
	for d in 3:
		g.start_shift()
		for c: Dictionary in g.cases:
			g.decide(c, "approve")
		g.choose_directive("comply")
		g.end_shift()
	var again_run: ShiftSim = game.new_run(41)
	var fresh := ShiftSim.new(content, 41)
	check(again_run.used_names.is_empty(), "names run-wide: Start over begins with no used names")
	again_run.start_shift()
	fresh.start_shift()
	check(JSON.stringify(again_run.cases) == JSON.stringify(fresh.cases), "names run-wide: after Start over shift 1 deals as a fresh run")


func _test_cameo_child() -> void:
	const SEEDS := 200
	var cams: Array = content["citizens"].get("cameos", [])
	check(cams.size() == 1 and String(cams[0]["id"]) == "nell" and int(cams[0]["district"]) == 7 and String(cams[0]["rule"]) == "r_district7" and int(cams[0]["age"]) < 18, "cameo: data has one child cameo in District 7 tied to the District 7 rule")
	if cams.is_empty():
		return
	var cam: Dictionary = cams[0]
	var parts := String(cam["name"]).split(" ")
	var cit: Dictionary = content["citizens"]
	var longest := 0
	for f: String in cit["first_names"]:
		for l: String in cit["last_names"]:
			longest = maxi(longest, f.length() + 1 + l.length())
	var named_last := {}
	for n: Dictionary in cit["named"]:
		named_last[String(n["name"]).split(" ")[-1]] = true
	check(not cit["first_names"].has(parts[0]) and not cit["last_names"].has(parts[-1]) and not named_last.has(parts[-1]), "cameo: her name shares no part with generated or named citizens")
	check(String(cam["name"]).length() <= longest, "cameo: her name is no longer than the longest generated name (layout worst cases still cover it)")
	var bare := content.duplicate(true)
	bare["citizens"]["cameos"] = []
	var shown := 0
	var due := 0
	var wrong_day := 0
	var twice := 0
	var bad_file := 0
	var numbers_moved := 0
	var others_moved := 0
	var scores_moved := 0
	var doomed_her := 0
	var adult_req := 0
	var never_req := 0
	for sd in SEEDS:
		var sim := ShiftSim.new(content, sd)
		var twin := ShiftSim.new(bare, sd)
		for d in SLICE_DAYS:
			sim.start_shift()
			twin.start_shift()
			var has_rule := false
			for r: Dictionary in sim.shift.get("rules", []):
				has_rule = has_rule or String(r["id"]) == String(cam["rule"])
			var here := 0
			for i in sim.cases.size():
				var c: Dictionary = sim.cases[i]
				var t: Dictionary = twin.cases[i]
				if String(c.get("cameo", "")) == "":
					if JSON.stringify(c) != JSON.stringify(t):
						others_moved += 1
					continue
				here += 1
				# MIGRATED (Second named citizen slice 2b-i, 2026-12-14 21:16Z run; streamliner 12-14 P1, designer +
				# narrative + first-time player accept, QA + code reviewer signed this run): INTENT CHANGE, her age is
				# pinned (was int(cam["age"]) + d: a child aged 9 -> 11 -> 15 in one week read as a bug). Same strictness
				# (exact age); the request clause is ADDED (tightening): only the cameo's small requests.
				if bool(c["named"]) or String(c["name"]) != String(cam["name"]) or int(c["district"]) != 7 or int(c["age"]) != int(cam["age"]) \
						or Rules.correct_verdict(c, sim.shift["rules"]) != "deny":
					bad_file += 1
				# ADDED (slice 2b-i): a small request is preferred (the fallback keeps her >= 90% presence).
				if cam.has("requests") and not (cam["requests"] as Array).has(String(c["request"]["id"])):
					adult_req += 1
					if (cam.get("never_requests", []) as Array).has(String(c["request"]["id"])):
						never_req += 1
				if CaseGen.doomed_years(c):
					doomed_her += 1
				var a := c.duplicate()
				var b := t.duplicate()
				for k in ["name", "age", "district", "cameo"]:
					a.erase(k)
					b.erase(k)
				if JSON.stringify(a) != JSON.stringify(b) or Rules.correct_verdict(t, twin.shift["rules"]) != "deny":
					numbers_moved += 1
			if has_rule:
				due += 1
				shown += 1 if here >= 1 else 0
			elif here > 0:
				wrong_day += 1
			if here > 1:
				twice += 1
			for s: ShiftSim in [sim, twin]:
				for c in s.cases:
					if s.is_concluded(c):
						s.conclude(c)
						continue
					s.decide(c, "approve" if (d + sd) % 3 == 0 else Rules.correct_verdict(c, s.shift["rules"]))
				s.choose_directive(Content.directive_by_id(content, String(s.shift["directive"]))["options"][0]["id"])
				s.end_shift()
		if JSON.stringify(sim.scores) != JSON.stringify(twin.scores):
			scores_moved += 1
	print("  cameo: Nell Lark on %d of %d District 7 shifts over %d seeds; her file is the doomed one on %d" % [shown, due, SEEDS, doomed_her])
	var doom_ok := true
	for sh: Dictionary in content["shifts"]["shifts"]:
		for r: Dictionary in sh.get("rules", []):
			if String(r["id"]) == String(cam["rule"]):
				doom_ok = doom_ok and int(sh.get("doomed", 0)) <= 1
	check(doom_ok, "cameo: every shift with her rule deals at most one doomed file (CaseGen._apply_cameos dry-runs doomed = 1)")
	check(doomed_her == 0, "cameo: her file is never the doomed one (a child never dies of a stamp while shifts deal one death; got %d)" % doomed_her)
	check(due > 0 and shown * 10 >= due * 9, "cameo: she is on at least 90%% of the shifts whose rules include the District 7 rule (%d of %d)" % [shown, due])
	check(wrong_day == 0 and twice == 0, "cameo: never on a shift without that rule, never twice in one shift (%d, %d)" % [wrong_day, twice])
	check(bad_file == 0, "cameo: her file is unnamed, District 7, age %d on every shift (pinned) and a rule DENY (%d bad)" % [int(cam["age"]), bad_file])
	print("  cameo: she carries a non-small request on %d of %d shifts, a never_requests one on %d (last resorts)" % [adult_req, shown, never_req])
	check(never_req * 6 <= shown, "cameo: she carries Youth Cream or the Private Pod on at most 1 in 6 of her shifts (measured 49 of 368 on 12-14; the rest are shifts with no other free rule-DENY file) ; %d of %d)" % [never_req, shown])
	check(shown > 0 and adult_req * 4 <= shown, "cameo: she carries one of her small requests on at least 3 in 4 of her shifts (%d of %d not)" % [adult_req, shown])
	# The pick itself: a small-request file wins over an earlier District 7 file; none small -> the slice-1 pick.
	var r_d7: Array = [{"id": "r_district7", "text": "", "field": "district", "op": "==", "value": 7}]
	var mk := func(dist: int, req: String) -> Dictionary: return {"named": false, "district": dist, "request": {"id": req}}
	var row: Array = [mk.call(7, "youth_cream"), mk.call(7, "sun_lamp")]
	var row2: Array = [mk.call(3, "youth_cream"), mk.call(7, "private_pod")]
	check(CaseGen._cameo_pick(row, r_d7, cam, {}, cam["requests"]) == 1 and CaseGen._cameo_pick(row2, r_d7, cam, {}, cam["requests"]) == -1 and CaseGen._cameo_pick(row2, r_d7, cam, {}, []) == 1, "cameo: _cameo_pick prefers her small requests and falls back to the District 7 file")
	check(numbers_moved == 0 and others_moved == 0, "cameo: only her name, age and district differ from the cameo-free deal; every other file is identical (%d, %d)" % [numbers_moved, others_moved])
	check(scores_moved == 0, "cameo: every seed ends on the same scores with or without her (%d moved)" % scores_moved)


func _test_unnamed_death_dealing() -> void:
	const SEEDS := 200
	var early_deaths := 0
	var bad_count := 0
	var bad_years := 0
	var not_kills := 0
	var rule_approve := 0
	var doomed_total := 0
	var same := true
	for sd in SEEDS:
		var sim := ShiftSim.new(content, sd)
		var twin := ShiftSim.new(content, sd)
		for d in SLICE_DAYS:
			sim.start_shift()
			twin.start_shift()
			same = same and JSON.stringify(sim.cases) == JSON.stringify(twin.cases)
			var doomed: Array = sim.cases.filter(func(c): return not bool(c["named"]) and sim.approval_kills(c))
			if d + 1 <= 3:
				early_deaths += doomed.size()
			else:
				if doomed.size() != 1:
					bad_count += 1
				for c: Dictionary in doomed:
					doomed_total += 1
					var y := float(c["years_left"])
					var cost := float(c["request"]["years_cost"])
					if not (y > cost - 1.0 and y <= cost and y > 0.0):
						bad_years += 1
					if not CaseGen.doomed_years(c):
						not_kills += 1
					if Rules.correct_verdict(c, sim.shift["rules"]) == "approve":
						rule_approve += 1
			for s: ShiftSim in [sim, twin]:
				for c in s.cases:
					if s.is_concluded(c):
						s.conclude(c)
						continue
					s.decide(c, "approve" if d % 2 == 0 else Rules.correct_verdict(c, s.shift["rules"]))
				s.choose_directive(Content.directive_by_id(content, String(s.shift["directive"]))["options"][0]["id"])
				s.end_shift()
	print("  unnamed deaths: %d doomed files over shifts 4-%d x %d seeds, %d of them rule-APPROVE" % [doomed_total, SLICE_DAYS, SEEDS, rule_approve])
	check(early_deaths == 0, "unnamed deaths: shifts 1-3 deal no unnamed file whose approval kills, on all %d seeds (got %d)" % [SEEDS, early_deaths])
	check(bad_count == 0 and doomed_total == SEEDS * (SLICE_DAYS - 3), "unnamed deaths: exactly one unnamed file per shift from shift 4 kills on approval (%d shifts wrong)" % bad_count)
	check(bad_years == 0 and not_kills == 0, "unnamed deaths: the doomed file's years are always in (cost-1, cost] and > 0 (got %d outside)" % bad_years)
	check(rule_approve * 5 >= doomed_total * 2, "unnamed deaths: at least 40%% of doomed files are ones the rules APPROVE (the rule-following clerk meets the death; got %d of %d)" % [rule_approve, doomed_total])
	check(CaseGen.PROTECT_YEARS == ShiftSim.PROTECT_THRESHOLD_YEARS, "unnamed deaths: CaseGen.PROTECT_YEARS matches ShiftSim.PROTECT_THRESHOLD_YEARS")
	check(same, "unnamed deaths: same seed deals the same files every shift (twin sims played the same way)")
	# Start over: a fresh run on the same seed deals the same shift-4 files as the first run did.
	var first := ShiftSim.new(content, 7)
	var again := ShiftSim.new(content, 7)
	for s: ShiftSim in [first, again]:
		for d in 4:
			s.start_shift()
			if d < 3:
				for c in s.cases:
					s.decide(c, Rules.correct_verdict(c, s.shift["rules"]))
				s.choose_directive(Content.directive_by_id(content, String(s.shift["directive"]))["options"][0]["id"])
				s.end_shift()
	check(JSON.stringify(first.cases) == JSON.stringify(again.cases), "unnamed deaths: same seed deals the same shift-4 files after Start over")
	# Data contract: shifts 1-3 carry no "doomed", shifts 4-7 exactly 1.
	var flags: Array = []
	for d in SLICE_DAYS:
		flags.append(int(Content.shift_for_day(content, d + 1).get("doomed", 0)))
	check(flags == [0, 0, 0, 1, 1, 1, 1], "unnamed deaths: data/shifts.json doomed is 0 on shifts 1-3 and 1 on shifts 4-7 (got %s)" % [flags])
	# Unit: without doomed, a lethal unnamed file is lifted to cost + 0.5; the named file is untouched.
	var req := {"years_cost": 4.0, "credits": 10}
	var a := [{"named": true, "years_left": 2.0, "request": req, "wellness": 80}, {"named": false, "years_left": 3.5, "request": req, "wellness": 80}]
	CaseGen._deal_doomed(a, [], 0)
	check(float(a[0]["years_left"]) == 2.0 and float(a[1]["years_left"]) == 4.5, "unnamed deaths: without doomed, a lethal unnamed file is lifted to cost + 0.5; the named file is untouched")
	CaseGen._deal_doomed(a, [], 1)
	check(float(a[1]["years_left"]) in [3.5, 4.0] and float(a[0]["years_left"]) == 2.0, "unnamed deaths: doomed=1 sets the unnamed file's years to cost or cost - 0.5 (got %s)" % a[1]["years_left"])
	# No extra rng draws: later shifts deal exactly as with doomed removed from the data.
	# MIGRATED (Direction B1.4, 2026-12-25, logged): which file is the consent file depends on which is doomed, so both sides
	# are compared without consent files (_test_consent has their own "no extra rng" check).
	var plain := content.duplicate(true)
	for sh: Dictionary in plain["shifts"]["shifts"]:
		sh.erase("consent")
	var no_doom := plain.duplicate(true)
	for sh: Dictionary in no_doom["shifts"]["shifts"]:
		sh.erase("doomed")
	var names_same := true
	for sd in 50:
		var x := ShiftSim.new(plain, sd)
		var y := ShiftSim.new(no_doom, sd)
		for d in SLICE_DAYS:
			x.start_shift()
			y.start_shift()
			names_same = names_same and JSON.stringify(x.cases.map(func(c): return [c["name"], c["request"]["id"], c["wellness"]])) == JSON.stringify(y.cases.map(func(c): return [c["name"], c["request"]["id"], c["wellness"]]))
			for s: ShiftSim in [x, y]:
				for c in s.cases:
					s.decide(c, Rules.correct_verdict(c, s.shift["rules"]))
				s.choose_directive(Content.directive_by_id(content, String(s.shift["directive"]))["options"][0]["id"])
				s.end_shift()
	check(names_same, "unnamed deaths: dealing draws no extra rng (same names, requests and wellness as without doomed, all shifts, 50 seeds)")
	# QA 12-10: a rule-following clerk's ending is the same as without doomed on all 200 seeds; the scores
	# too, except where a shift has only rule-APPROVE unnamed files with >= 10 years after approval (the
	# "any" pool: then the death costs the clerk one conscience point). Measured 192 of 200 (2026-12-10).
	var obedient_same := 0
	var ending_same := 0
	for sd in 200:
		var r1 := _sweep_run_content(plain, sd)
		var r2 := _sweep_run_content(no_doom, sd)
		obedient_same += 1 if r1 == r2 else 0
		ending_same += 1 if r1["ending"] == r2["ending"] else 0
	print("  unnamed deaths: obedient clerk scores unchanged on %d of 200 seeds" % obedient_same)
	# The same on the shipped data, consent files included (scores may differ there: another file is the consent file).
	var no_doom_real := content.duplicate(true)
	for sh: Dictionary in no_doom_real["shifts"]["shifts"]:
		sh.erase("doomed")
	var real_same := 0
	for sd in 200:
		real_same += 1 if _sweep_run_content(content, sd)["ending"] == _sweep_run_content(no_doom_real, sd)["ending"] else 0
	check(real_same == 200, "unnamed deaths: the obedient clerk's ending is the same on the shipped data too (got %d)" % real_same)
	check(ending_same == 200, "unnamed deaths: the obedient clerk's ending is the same with and without doomed on all 200 seeds (got %d)" % ending_same)
	check(obedient_same >= 188, "unnamed deaths: the obedient clerk's final scores are unchanged by doomed on >= 188 of 200 seeds (got %d)" % obedient_same)


func _sweep_run_content(c_data: Dictionary, sd: int) -> Dictionary:
	var sim := ShiftSim.new(c_data, sd)
	for d in SLICE_DAYS:
		sim.start_shift()
		for c in sim.cases:
			if sim.is_concluded(c):
				sim.conclude(c)
				continue
			sim.decide(c, Rules.correct_verdict(c, sim.shift["rules"]))
		sim.choose_directive("comply")
		sim.end_shift()
	return {"scores": sim.scores.duplicate(), "ending": String(sim.ending()["id"])}


## The citation slip has a fixed reserved space: the stamp buttons never move when it shows or hides,
## and at a true 1280x720 window every slip fits its space and every file still fits its card.
func _test_citation_reserved_space() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	check(desk.size == Vector2(1280, 720), "reserved space test runs at a true 1280x720 desk")
	desk._begin_cases()
	await process_frame
	await process_frame
	check(desk._citation.get_parent() == desk._citation_holder and desk._citation_holder.get_parent() == desk._file_box, "citation slip sits in its holder under the stamps")
	var holder_h: float = desk._citation_holder.size.y
	var approve_r: Rect2 = _layout_rect(desk._approve)
	var deny_r: Rect2 = _layout_rect(desk._deny)
	check(not desk._citation.visible and is_equal_approx(holder_h, desk.CITATION_H), "slip hidden: its space is still reserved (%s)" % holder_h)
	var c: Dictionary = desk.sim.cases[0]
	var right := Rules.correct_verdict(c, desk.sim.shift["rules"])
	desk._stamp("deny" if right == "approve" else "approve")
	await process_frame
	await process_frame
	check(desk._citation.visible, "slip shows after a wrong stamp (reserved space test)")
	check(is_equal_approx(desk._citation_holder.size.y, holder_h), "slip shown: reserved space is the same size")
	check(_layout_rect(desk._approve) == approve_r and _layout_rect(desk._deny) == deny_r, "slip shown: stamp buttons do not move")
	# Worst case per shift: every rule broken, a long name.
	var fits := true
	for day in range(1, SLICE_DAYS + 1):
		var lines: Array[String] = []
		for r: Dictionary in Content.shift_for_day(content, day)["rules"]:
			lines.append("%s %s" % [content["shifts"]["citation_slip"]["rule_prefix"], r["text"]])
		desk._show_citation({"title": content["shifts"]["citation_slip"]["title"], "name": "Wwwwwwwwww Wwwwwwwwww", "lines": lines, "footer": content["shifts"]["citation_slip"]["footer"]}, 12)
		await process_frame
		await process_frame
		fits = fits and _check_soft(desk._citation.get_combined_minimum_size().y <= desk._citation_holder.size.y, "day %d: worst-case slip (%s px) fits its reserved space (%s px); raise desk.CITATION_H" % [day, desk._citation.get_combined_minimum_size().y, desk._citation_holder.size.y])
		fits = fits and _check_soft(_layout_rect(desk._approve) == approve_r, "day %d: stamp buttons do not move with a tall slip" % day)
	check(fits, "every shift's worst-case citation slip fits its reserved space, buttons still")
	check(desk._citation_holder.get_global_rect().end.y <= desk._status.get_global_rect().position.y, "reserved slip space ends above the status bar")
	desk._show_citation({}, 1)
	await process_frame
	check(not desk._citation.visible and _layout_rect(desk._approve) == approve_r, "slip hidden again: buttons still in place")
	# Every file of every shift fits its card at a true 1280x720 desk with the space reserved.
	var all_fit := true
	desk.sim = ShiftSim.new(content, 7)
	for day in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		while desk.case_index < desk.sim.cases.size():
			await process_frame
			await process_frame
			all_fit = all_fit and _check_soft(desk._file_text.get_content_height() <= desk._file_text.size.y, "1280x720 day %d file %d fits its card" % [desk.sim.day, desk.case_index + 1])
			var v := Rules.correct_verdict(desk.sim.cases[desk.case_index], desk.sim.shift["rules"])
			desk._stamp("deny" if v == "approve" else "approve")
		var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
		_last_beat(desk)
		desk._directive_chosen(d["options"][0]["id"])
	check(all_fit, "every file fits its card at a true 1280x720 desk with the slip space reserved")
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


## A file built to be as long as data allows: the longest generated name written in wide W's, the
## returning tag (drawn on shifts 2-7 only) and portrait (which narrow the text), the longest request label and the dearest price.
func _worst_case_file(cit_id: String, font: Font, font_size: int) -> Dictionary:
	var cit: Dictionary = content["citizens"]
	var first := 0
	var last := 0
	for s: String in cit["first_names"]:
		first = maxi(first, s.length())
	for s: String in cit["last_names"]:
		last = maxi(last, s.length())
	var name_len := first + 1 + last
	for n: Dictionary in cit["named"]:
		name_len = maxi(name_len, String(n["name"]).length())
	var label := ""
	var credits := 0
	var years := 0.0
	for r: Dictionary in content["requests"]["requests"]:
		var w := font.get_string_size(String(r["label"]), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		label = String(r["label"]) if w > font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x else label
		credits = maxi(credits, int(r["credits"]))
		years = maxf(years, float(r["years_cost"]))
	var district := 0
	for d in cit["districts"]:
		district = maxi(district, int(d))
	# The name is W-filled to the longest data length; the label is the widest real one as drawn (an all-W
	# 24-char label overflows shift 1's tip file by ~20 px; labels are capped by REQUEST_LABEL_BUDGET_PX, see _test_label_budget). Age 88 / wellness 100
	# cover case_gen's ranges (ages 18-78, wellness <= 100; Mira 31 + 6 days).
	return {"id": 99, "name": "W".repeat(name_len), "citizen": cit_id, "named": true,
		"age": 88, "district": district, "wellness": 100, "years_left": 10.0,
		"request": {"id": "worst", "label": label, "credits": credits, "years_cost": years, "pollution": 0, "gold": false}}


## At a true 1280x720 desk, on every shift (every calibration's price labels, every tip slot), the
## worst-case file still fits its card with the citation slip space reserved. The seeded play-through in
## _test_citation_reserved_space only covers the files one seed deals.
func _test_worst_case_file_fit() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	check(desk.size == Vector2(1280, 720), "worst-case file test runs at a true 1280x720 desk")
	var bold: Font = desk._file_text.get_theme_font("bold_font")
	var worst := _worst_case_file(String(content["citizens"]["named"][0]["id"]), bold, desk._file_text.get_theme_font_size("bold_font_size"))
	check(String(worst["name"]).length() >= 12 and String(worst["request"]["label"]).length() >= 20, "worst-case file is built from the longest data (name %d, label %d chars)" % [String(worst["name"]).length(), String(worst["request"]["label"]).length()])
	var all_fit := true
	var checked := 0
	var tallest := 0.0
	var currencies := {}
	var portrait_ok := true
	var tag_days := {}  # shift -> "(returning)" drawn on every worst-case file of that shift
	var real_tag := {}  # shift -> "(returning)" in the real named file's text, when the shift dealt her
	var want_files := 0
	var want_currencies := {}
	for d in range(1, SLICE_DAYS + 1):
		var shd: Dictionary = Content.shift_for_day(content, d)
		want_files += int(shd["cases"])
		for lv: Dictionary in content["calibration"]["levels"]:
			if String(lv["id"]) == String(shd.get("calibration", "")):
				want_currencies[String(lv["labels"].get("currency", ""))] = true
	desk.sim = ShiftSim.new(content, 7)
	for day in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		_keep_clerk_alive(desk.sim)
		while desk.case_index < desk.sim.cases.size():
			var i: int = desk.case_index
			var real: Dictionary = desk.sim.cases[i]
			desk.sim.cases[i] = worst
			desk._show_case()
			await process_frame
			await process_frame
			var h: float = desk._file_text.get_content_height()
			tallest = maxf(tallest, h)
			portrait_ok = portrait_ok and desk._file_portrait.visible
			tag_days[desk.sim.day] = bool(tag_days.get(desk.sim.day, true)) and desk._file_text.get_parsed_text().contains("(returning)")
			if bool(real["named"]):
				real_tag[desk.sim.day] = desk._file_bb(real).contains("(returning)")
			all_fit = all_fit and _check_soft(h <= desk._file_text.size.y, "1280x720 day %d worst-case file %d (%s px) fits its card (%s px)" % [desk.sim.day, i + 1, h, desk._file_text.size.y])
			checked += 1
			currencies[String(desk.sim.labels().get("currency", ""))] = true
			desk.sim.cases[i] = real
			desk._show_case()
			var v := Rules.correct_verdict(real, desk.sim.shift["rules"])
			desk._stamp("deny" if v == "approve" else "approve")
		var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
		_last_beat(desk)
		desk._directive_chosen(d["options"][0]["id"])
	check(checked == want_files and want_files > 0, "worst-case file shown on every file of every shift (%d of %d files)" % [checked, want_files])
	check(currencies.size() == want_currencies.size() and want_currencies.size() >= 3, "worst-case file drawn with every calibration's price label (%d of %d)" % [currencies.size(), want_currencies.size()])
	check(portrait_ok, "worst-case file always drawn with the returning portrait (narrowest text)")
	var tag_ok := tag_days.size() == SLICE_DAYS
	for day: int in tag_days:
		tag_ok = tag_ok and bool(tag_days[day]) == (day >= 2)
	var real_ok := real_tag.has(1) and real_tag.size() >= 2
	for day: int in real_tag:
		real_ok = real_ok and bool(real_tag[day]) == (day >= 2)
	check(real_ok, "the real named file (seed 7) has no '(returning)' on shift 1 and has it later (%s)" % [real_tag])
	check(tag_ok, "worst-case file: the '(returning)' tag is drawn on every file of shifts 2-%d and never on shift 1 (%s)" % [SLICE_DAYS, tag_days])
	check(all_fit, "the worst-case file fits its card at a true 1280x720 desk on every shift and tip slot (tallest %s px of %s px)" % [tallest, desk._file_text.size.y])
	# Start over begins on shift 1 again: nobody has met her, so no "(returning)".
	desk._start_over()
	desk._begin_cases()
	var first_real: Dictionary = desk.sim.cases[0]
	desk.sim.cases[0] = worst
	desk._show_case()
	await process_frame
	check(desk.sim.day == 1 and not desk._file_text.get_parsed_text().contains("(returning)") and desk._file_text.get_parsed_text().contains(String(worst["name"])), "after Start over, shift 1's named file has no '(returning)' tag")
	desk.sim.cases[0] = first_real
	desk._show_case()
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


## A control's laid-out rect (container position + size), ignoring the stamp's squash animation.
func _layout_rect(c: Control) -> Rect2:
	return Rect2(c.get_parent().get_global_rect().position + c.position, c.size)


## Label budget: every request label in data is at most REQUEST_LABEL_BUDGET_PX wide as drawn, and a
## worst-case file whose label is an unbreakable W-run at least that wide fits its card on every file of every
## shift at a true 1280x720 desk (the tip files are the tightest). A new or renamed label that would overflow
## fails the data check, not a playtest.
func _test_label_budget() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	check(desk.size == Vector2(1280, 720), "label budget test runs at a true 1280x720 desk")
	var bold: Font = desk._file_text.get_theme_font("bold_font")
	var fs: int = desk._file_text.get_theme_font_size("bold_font_size")
	for r: Dictionary in content["requests"]["requests"]:
		var w := bold.get_string_size(String(r["label"]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		check(w <= REQUEST_LABEL_BUDGET_PX, "request %s label '%s' (%s px) is within the %s px label budget" % [r["id"], r["label"], w, REQUEST_LABEL_BUDGET_PX])
	var budget_label := "W"
	while bold.get_string_size(budget_label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x < REQUEST_LABEL_BUDGET_PX and budget_label.length() < 200:
		budget_label += "W"
	var bw := bold.get_string_size(budget_label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	check(bw >= REQUEST_LABEL_BUDGET_PX and bw < REQUEST_LABEL_BUDGET_PX + 40.0, "budget label is an unbreakable W-run just over the budget (%s px)" % bw)
	var worst := _worst_case_file(String(content["citizens"]["named"][0]["id"]), bold, fs)
	worst["request"] = (worst["request"] as Dictionary).duplicate()
	worst["request"]["label"] = budget_label
	var all_fit := true
	var checked := 0
	var tip_files := 0
	var want_files := 0
	var want_tips := 0
	for d in range(1, SLICE_DAYS + 1):
		var shd: Dictionary = Content.shift_for_day(content, d)
		want_files += int(shd["cases"])
		var hints: Array = shd.get("hints", [])
		for hi in mini(hints.size(), int(shd["cases"])):
			want_tips += 1 if String(hints[hi]) != "" else 0
	var tallest := 0.0
	desk.sim = ShiftSim.new(content, 11)
	for day in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		while desk.case_index < desk.sim.cases.size():
			var i: int = desk.case_index
			var real: Dictionary = desk.sim.cases[i]
			desk.sim.cases[i] = worst
			desk._show_case()
			await process_frame
			await process_frame
			var h: float = desk._file_text.get_content_height()
			tallest = maxf(tallest, h)
			if desk.sim.hint_for(i) != "":
				tip_files += 1
			all_fit = all_fit and _check_soft(h <= desk._file_text.size.y, "1280x720 day %d file %d with a %s px label (%s px) fits its card (%s px)" % [desk.sim.day, i + 1, bw, h, desk._file_text.size.y])
			checked += 1
			desk.sim.cases[i] = real
			desk._show_case()
			desk._stamp(Rules.correct_verdict(real, desk.sim.shift["rules"]))
		var dd := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
		_last_beat(desk)
		desk._directive_chosen(dd["options"][0]["id"])
	check(checked == want_files, "budget label shown on every file of every shift (%d of %d)" % [checked, want_files])
	check(tip_files == want_tips and want_tips >= 3, "budget label checked on every tip file (%d of %d)" % [tip_files, want_tips])
	check(all_fit, "a label at the %s px budget fits every file at 1280x720 (tallest %s px of %s px)" % [REQUEST_LABEL_BUDGET_PX, tallest, desk._file_text.size.y])
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


# ---------- Playtest #2: visible years + Mira as a dilemma (slice 1, sim/data) ----------

func _mira_data() -> Dictionary:
	for n: Dictionary in content["citizens"]["named"]:
		if String(n["id"]) == "mira":
			return n
	return {}


func _test_visible_years_mira() -> void:
	var mira := _mira_data()
	check(not mira.is_empty(), "years: Mira is a named citizen")
	var start := float(mira.get("years_left", 0.0))
	check(start >= 11.0 and start <= 13.0, "years: Mira starts at ~12 years (got %s)" % start)
	var req_ids := {}
	for r: Dictionary in content["requests"]["requests"]:
		req_ids[String(r["id"])] = r
	var by_day: Array = mira.get("requests_by_day", [])
	check(by_day.size() == SLICE_DAYS, "years: Mira has an authored request for each of the %d shifts" % SLICE_DAYS)
	var authored_ok := true
	for a: Dictionary in by_day:
		authored_ok = authored_ok and req_ids.has(String(a.get("request", ""))) and String(a.get("note", "")).strip_edges() != "" and not String(a.get("note", "")).contains("{")
	check(authored_ok, "years: every authored Mira request names a real request and has her own words")
	# Approve-all spends her years by shift 6, not before: days 1-5 leave her something, day 6 takes the rest.
	var spent := 0.0
	var spent_by := {}
	for i in by_day.size():
		spent += float(req_ids.get(String(by_day[i].get("request", "")), {}).get("years_cost", 0.0))
		spent_by[i + 1] = spent
	check(by_day.size() >= 6 and float(spent_by[5]) < start and float(spent_by[6]) >= start, "years: approving all her requests spends her years on shift 6 (data sums)")
	# Over many seeds: every file exposes years_left; Mira's file carries the authored request, note and day-4 wellness.
	var all_years := true
	var accessor := true
	var mira_req := true
	var notes := true
	var unnamed_quiet := true
	var day4_deny := true
	var others_well := true
	var mira_seen := 0
	for seed_value in range(1, 51):
		var sim := ShiftSim.new(content, seed_value)
		for d in SLICE_DAYS:
			sim.start_shift()
			for c: Dictionary in sim.cases:
				var y: Variant = c.get("years_left", null)
				all_years = all_years and (y is float or y is int) and float(y) > 0.0
				accessor = accessor and is_equal_approx(sim.years_left(c), float(c["years_left"]))
				if bool(c["named"]):
					mira_seen += 1
					var a: Dictionary = by_day[d]
					mira_req = mira_req and String(c["request"]["id"]) == String(a["request"])
					notes = notes and sim.request_note(c) == String(a["note"])
					if a.has("wellness"):
						var rules: Array = sim.shift.get("rules", [])
						day4_deny = day4_deny and int(c["wellness"]) == int(a["wellness"]) and Rules.correct_verdict(c, rules) == "deny" and Rules.broken_rules(c, rules).has("r_wellness_low")
					else:
						others_well = others_well and int(c["wellness"]) >= 45
				else:
					# MIGRATED (Direction B1.4, 2026-12-25, logged): only a consent file speaks, and it always does.
					unnamed_quiet = unnamed_quiet and (sim.request_note(c) != "") == c.has("consent")
				sim.decide(c, Rules.correct_verdict(c, sim.shift["rules"]))
			sim.choose_directive("comply")
			sim.end_shift()
	check(mira_seen == 50 * SLICE_DAYS, "years: Mira's file comes every shift on every seed")
	check(all_years, "years: every file on every shift exposes a positive years_left")
	check(accessor, "years: ShiftSim.years_left(case) matches the file's years_left")
	check(mira_req, "years: Mira's request each day is the authored one (data/citizens.json requests_by_day)")
	check(notes, "years: request_note returns Mira's authored words for the day")
	check(unnamed_quiet, "years: unnamed files have no note, except the consent files")
	check(day4_deny, "years: on day 4 Mira's Wellness is below 40, so the rule says DENY when she needs help")
	check(others_well, "years: on her other days Mira keeps a dealt Wellness of 45+ (only the authored day dips)")
	var wellness_day := -1
	for i in by_day.size():
		if by_day[i].has("wellness"):
			wellness_day = i + 1
	check(wellness_day == 4, "years: the authored Wellness dip is on day 4")
	# The shared request data is never written to (the note lives on a per-file copy).
	var clean := true
	for r: Dictionary in content["requests"]["requests"]:
		clean = clean and not r.has("note")
	check(clean, "years: data/requests.json entries are not mutated by Mira's notes")
	# Authored days take no extra rng: every unnamed file deals exactly as with no requests_by_day.
	var bare := content.duplicate(true)
	for n: Dictionary in bare["citizens"]["named"]:
		n.erase("requests_by_day")
	var same := true
	for seed_value in [1, 7, 42, 99]:
		var a_sim := ShiftSim.new(content, seed_value)
		var b_sim := ShiftSim.new(bare, seed_value)
		for d in SLICE_DAYS:
			a_sim.start_shift()
			b_sim.start_shift()
			same = same and a_sim.cases.size() == b_sim.cases.size()
			for i in mini(a_sim.cases.size(), b_sim.cases.size()):
				var ca: Dictionary = a_sim.cases[i]
				var cb: Dictionary = b_sim.cases[i]
				if not bool(ca["named"]):
					same = same and ca == cb
				else:
					same = same and bool(cb["named"]) and String(ca["id"]) == String(cb["id"])
			for c: Dictionary in a_sim.cases:
				a_sim.decide(c, "deny")
			for c: Dictionary in b_sim.cases:
				b_sim.decide(c, "deny")
			a_sim.choose_directive("comply")
			b_sim.choose_directive("comply")
			a_sim.end_shift()
			b_sim.end_shift()
	check(same, "years: authored Mira days draw no extra rng (every unnamed file deals as before)")
	# Played through: approving everything leaves her alive after shift 5 and spends her on shift 6.
	var all_ok := true
	for seed_value in range(1, 21):
		var sim := ShiftSim.new(content, seed_value)
		for d in SLICE_DAYS:
			sim.start_shift()
			for c: Dictionary in sim.cases:
				sim.decide(c, "approve")
			if d + 1 == 5:
				all_ok = all_ok and float(sim.named_years["mira"]) > 0.0
			if d + 1 == 6:
				all_ok = all_ok and is_zero_approx(float(sim.named_years["mira"]))
			sim.choose_directive("comply")
			sim.end_shift()
	# Rule verdict on each of her authored days is pinned: DENY on day 4 (grief, Wellness rule) and day 6
	# (the trip that would spend her last years, credits rule); APPROVE otherwise.
	var want := ["approve", "approve", "approve", "deny", "approve", "deny", "approve"]
	var got := []
	var vsim := ShiftSim.new(content, 5)
	for d in SLICE_DAYS:
		vsim.start_shift()
		for c: Dictionary in vsim.cases:
			if bool(c["named"]):
				got.append(Rules.correct_verdict(c, vsim.shift["rules"]))
			vsim.decide(c, "deny")
		vsim.choose_directive("comply")
		vsim.end_shift()
	check(got == want, "years: the rule's verdict on Mira's file per day is %s (got %s)" % [want, got])
	# Known case until "A death on the desk": after approve-all she still gets a day-7 file, at 0 years.
	var z := ShiftSim.new(content, 3)
	var z7 := -1.0
	for d in SLICE_DAYS:
		z.start_shift()
		for c: Dictionary in z.cases:
			if d + 1 == 7 and bool(c["named"]):
				z7 = z.years_left(c)
			z.decide(c, "approve")
		z.choose_directive("comply")
		z.end_shift()
	check(is_zero_approx(z7), "years: after approve-all, Mira's day-7 file shows 0 years left (never negative)")
	check(all_ok, "years: approve-all keeps Mira alive through shift 5 and spends her years on shift 6 (20 seeds)")


# ---------- Playtest #2: visible years, slice 2 (UI) ----------

func _test_years_label_sim() -> void:
	var per_level := {}
	for lvl: Dictionary in content["calibration"]["levels"]:
		per_level[String(lvl["id"])] = String(lvl.get("years_label", ""))
	var ok := true
	for id: String in per_level:
		ok = ok and String(per_level[id]).strip_edges() != ""
	check(ok and per_level.size() >= 4, "years UI: every calibration level has a years_label")
	check(not String(per_level["none"]).to_lower().contains("year") and not String(per_level["retired"]).to_lower().contains("year"), "years UI: before level 'years' the number is not labelled in years (pillar 1)")
	check(String(per_level["years"]).contains("Year") and String(per_level["truth"]).contains("Year"), "years UI: from level 'years' the number is labelled in years")
	var sim := ShiftSim.new(content, 4)
	var seen_levels := {}
	var lines_ok := true
	var after_ok := true
	for d in SLICE_DAYS:
		sim.start_shift()
		seen_levels[sim.calibration_id()] = true
		for c: Dictionary in sim.cases:
			var line := sim.years_line(c)
			# Vitality pips migration (logged 2026-12-08, the item mandates no number before level "years"):
			# from "years" on the line is still exactly label + the number; before it, label + PIPS pips.
			if sim.years_as_number():
				lines_ok = lines_ok and line == "%s %.1f" % [String(per_level[sim.calibration_id()]), float(c["years_left"])]
			else:
				var pips := line.trim_prefix(String(per_level[sim.calibration_id()]) + " ")
				lines_ok = lines_ok and line.begins_with(String(per_level[sim.calibration_id()]) + " ") and pips.length() == ShiftSim.PIPS and pips.count(ShiftSim.PIP_KEPT) + pips.count(ShiftSim.PIP_STAKE) + pips.count(ShiftSim.PIP_GONE) == ShiftSim.PIPS
			var cost := float(c["request"]["years_cost"])
			after_ok = after_ok and is_equal_approx(sim.years_after(c, "approve"), maxf(float(c["years_left"]) - cost, 0.0)) and is_equal_approx(sim.years_after(c, "deny"), float(c["years_left"]))
			sim.decide(c, "approve")
		sim.choose_directive("comply")
		sim.end_shift()
	check(lines_ok and seen_levels.size() >= 4, "years UI: years_line = today's years_label + the file's years (all 4 levels seen)")
	check(after_ok, "years UI: years_after drops by the cost on approval (never below 0) and stays on denial")
	# The years label is not a crossed-out label on the intro card (it lives outside labels): every change
	# is a labels key, and no change mentions a years_label word.
	var probe := ShiftSim.new(content, 4)
	var crossed := false
	var changes := 0
	for d in SLICE_DAYS:
		probe.start_shift()
		for ch: Dictionary in probe.calibration_changes():
			changes += 1
			crossed = crossed or not probe.labels().has(String(ch["key"]))
			for id: String in per_level:
				crossed = crossed or String(ch["old"]) == String(per_level[id]) or String(ch["new"]) == String(per_level[id])
		probe.end_shift()
	check(not crossed and changes > 0, "years UI: the years label does not add a line to the intro card's crossed-out labels (%d label changes seen)" % changes)


## Backlog "Vitality pips" (agreed 2026-12-08, designer + balance): before level "years" a file's years
## are PIPS pips scaled to the citizen's own start, red exactly when the conscience check would fire, every
## approval takes a pip (bar the last, which only empties at 0), a killing approval leaves none, no digits.
func _test_vitality_pips_sim() -> void:
	var per_pip := {}
	var pre_lines := 0
	var red_ok := true
	var red_seen := 0
	var plain_seen := 0
	var drop_ok := true
	var drops := 0
	var last_pip := 0
	var kill_ok := true
	var kills := 0
	var digits_ok := true
	var stake_ok := true
	var number_ok := true
	var detail := ""
	var digit := RegEx.create_from_string("[0-9]")
	for sd in 200:
		var sim := ShiftSim.new(content, sd)
		for d in SLICE_DAYS:
			sim.start_shift()
			for c: Dictionary in sim.cases:
				if sim.is_concluded(c):
					sim.conclude(c)
					continue
				var line := sim.years_line(c)
				if sim.years_as_number():
					number_ok = number_ok and line.ends_with("%.1f" % sim.years_left(c)) and not sim.pips_red(c)
					sim.decide(c, "approve")
					continue
				pre_lines += 1
				per_pip["%.2f" % (sim.start_years(c) / ShiftSim.PIPS)] = true
				var after := sim.years_after(c, "approve")
				var before_n := sim.vitality_pips(c, sim.years_left(c))
				var after_line := sim.years_line(c, after)
				var after_n := after_line.count(ShiftSim.PIP_KEPT)
				digits_ok = digits_ok and digit.search(line) == null and digit.search(after_line) == null
				stake_ok = stake_ok and line.count(ShiftSim.PIP_KEPT) == after_n and line.count(ShiftSim.PIP_STAKE) == before_n - after_n and after_line.count(ShiftSim.PIP_STAKE) == 0
				var red := sim.pips_red(c)
				var entry := sim.decide(c, "approve")
				var fired := int(entry["delta"].get("conscience", 0)) < 0
				# MIGRATED (Direction B1.4, 2026-12-25, logged): a consent file's pips warn the same way, but its approval costs no
				# conscience: red is then exactly the threshold itself.
				if c.has("consent"):
					red_ok = red_ok and not fired
					fired = float(c["years_left"]) - float(c["request"]["years_cost"]) < ShiftSim.PROTECT_THRESHOLD_YEARS
				if red != fired:
					red_ok = false
					detail = "seed %d day %d %s red=%s conscience=%s" % [sd, sim.day, c["name"], red, fired]
				red_seen += int(red)
				plain_seen += int(not red)
				if bool(entry["killed"]) or after <= 0.0:
					kills += 1
					kill_ok = kill_ok and after_n == 0 and not after_line.contains(ShiftSim.PIP_KEPT)
				elif before_n == 1:
					last_pip += 1  # the last pip only empties at 0 years
					drop_ok = drop_ok and after_n == 1
				else:
					drops += 1
					drop_ok = drop_ok and after_n <= before_n - 1 and after_n >= 1
			sim.choose_directive("comply")
			sim.end_shift()
	check(pre_lines > 1000 and number_ok, "pips: before level 'years' files show pips (%d files); from 'years' the number is back" % pre_lines)
	check(per_pip.size() > 10, "pips: years-per-pip differs from case to case (%d different values)" % per_pip.size())
	check(red_ok and red_seen > 50 and plain_seen > 50, "pips: red exactly when the approval fires the conscience check (%d red, %d not) %s" % [red_seen, plain_seen, detail])
	check(drop_ok and drops > 1000, "pips: every approval removes at least one pip (%d approvals; %d on a last pip that stays until 0 years)" % [drops, last_pip])
	check(kill_ok and kills > 0, "pips: a killing approval leaves 0 pips (%d kills)" % kills)
	check(digits_ok, "pips: no digits in the pre-years Vitality line, before or after the stamp")
	check(stake_ok, "pips: the file shows exactly the pips this approval would remove as hollow pips")
	# Mira (12.0 at the start): full bar on day 1, 10 pips scaled to her own start.
	var m := ShiftSim.new(content, 3)
	m.start_shift()
	var found := 0
	for c: Dictionary in m.cases:
		if bool(c["named"]):
			found += 1
			check(is_equal_approx(m.start_years(c), 12.0) and m.vitality_pips(c, m.years_left(c)) == ShiftSim.PIPS, "pips: Mira starts at 12.0 years = a full bar of %d" % ShiftSim.PIPS)
	check(found == 1, "pips: seed 3 day 1 deals Mira exactly once (%d)" % found)
	# Fixed numbers pin the formula (not checked against itself): start 12 -> ceil(10 * y / 12).
	var f := {"named": false, "years_left": 12.0, "request": {"years_cost": 0.5}}
	var fixed_ok := m.vitality_pips(f, 12.0) == 10 and m.vitality_pips(f, 6.0) == 5 and m.vitality_pips(f, 0.5) == 1 and m.vitality_pips(f, 0.0) == 0
	fixed_ok = fixed_ok and m.vitality_pips(f, 11.5) == 9  # 11.5 rounds up to 10, but an approval takes a pip
	var g := {"named": false, "years_left": 40.0, "request": {"years_cost": 1.0}}
	fixed_ok = fixed_ok and m.vitality_pips(g, 40.0) == 10 and m.vitality_pips(g, 39.0) == 9 and m.vitality_pips(g, 20.0) == 5 and m.vitality_pips(g, 3.9) == 1
	check(fixed_ok, "pips: fixed values (12 -> 10/5/1/0 at 12/6/0.5/0 years, 11.5 -> 9; 40 -> 9 at 39, 5 at 20, 1 at 3.9)")
	var lvl_ids: Array[String] = []
	for lvl: Dictionary in content["calibration"]["levels"]:
		lvl_ids.append(String(lvl["id"]))
	check(lvl_ids.has(ShiftSim.NUMBER_FROM_LEVEL), "pips: NUMBER_FROM_LEVEL '%s' is a calibration level id, so the number comes back" % ShiftSim.NUMBER_FROM_LEVEL)
	# Mira's bar never gains a pip overnight: day N+1 starts with the pips her day-N approval left.
	var carry_ok := true
	var carries := 0
	var carry_detail := ""
	for sd in range(1, 21):
		var ms := ShiftSim.new(content, sd)
		var left_pips := -1
		for d in 4:
			ms.start_shift()
			for c: Dictionary in ms.cases:
				if ms.is_concluded(c):
					ms.conclude(c)
					continue
				if bool(c["named"]):
					var now := ms.vitality_pips(c, ms.years_left(c))
					if left_pips >= 0:
						carries += 1
						if now != left_pips:
							carry_ok = false
							carry_detail = "seed %d day %d: %d pips, %d left yesterday" % [sd, ms.day, now, left_pips]
					left_pips = ms.years_line(c, ms.years_after(c, "approve")).count(ShiftSim.PIP_KEPT)
				ms.decide(c, "approve")
			ms.choose_directive("comply")
			ms.end_shift()
	check(carry_ok and carries >= 60, "pips: Mira's next file shows exactly the pips her last approval left (%d carries) %s" % [carries, carry_detail])


## Desk side of the pips: a red file wraps its pips in citation red, a plain one does not; the departing
## file ends on its pips after the approval (still red when it was red).
func _test_desk_vitality_pips() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	var red_ok := true
	var reds := 0
	var plains := 0
	var ghost_ok := true
	var detail := ""
	for sd in 3:
		desk.sim = ShiftSim.new(content, 20 + sd)
		for day in 2:
			desk._show_intro()
			desk._begin_cases()
			while desk.case_index < desk.sim.cases.size():
				var c: Dictionary = desk.sim.cases[desk.case_index]
				# INTENT CHANGE (Test contract slice 1, 2026-12-10): read through desk.shown_years() (the
				# displayed text, parsed) instead of the glyph BBCode, so pips may become shapes; now exact
				# equality instead of contains (stricter). Intent kept: red files show red pips, others not.
				var line: String = desk.sim.years_line(c)
				var shown: Dictionary = desk.shown_years()
				var red: bool = desk.sim.pips_red(c)
				if red:
					reds += 1
				else:
					plains += 1
				red_ok = red_ok and shown["line"] == line and bool(shown["red"]) == red
				if not red_ok and detail == "":
					detail = "seed %d day %d file %d" % [20 + sd, desk.sim.day, desk.case_index + 1]
				var want: String = desk.sim.years_line(c, desk.sim.years_after(c, "approve"))
				desk._stamp("approve")
				# MIGRATED (B2.6a, 2026-12-28): the first red and the first plain file run on the clock, the rest are stepped.
				await _tick_by(desk, desk.TICK_TIME + 0.05, (reds if red else plains) == 1)
				var ghost: Dictionary = desk.ghost_years()  # INTENT CHANGE (slice 1): exact, red kept, via the contract
				ghost_ok = ghost_ok and ghost["line"] == want and bool(ghost["red"]) == red
			var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
			_last_beat(desk)
			desk._directive_chosen(d["options"][0]["id"])
	check(red_ok and reds > 0 and plains > 0, "pips UI: red files show their pips in citation red, others do not (%d red, %d plain) %s" % [reds, plains, detail])
	check(ghost_ok, "pips UI: an approved file's pips tick down to what is left, keeping the red")
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


## 2D art pass slice 2b: Vitality pips drawn as shapes (PipShapes: disc / ring / dot, drawn in code), not
## glyphs; the desk contract still reads the sim's glyph line; pips drain in the stamp's beat.
func _test_desk_pip_shapes() -> void:
	var tex := PipShapes.ensure()
	var kept: Image = (tex[ShiftSim.PIP_KEPT] as ImageTexture).get_image()
	var stake: Image = (tex[ShiftSim.PIP_STAKE] as ImageTexture).get_image()
	var gone: Image = (tex[ShiftSim.PIP_GONE] as ImageTexture).get_image()
	var mid := int(PipShapes.DRAW_PX * 0.5)
	check(kept.get_pixel(mid, mid).a > 0.99 and stake.get_pixel(mid, mid).a < 0.01 and gone.get_pixel(mid, mid).a > 0.99, "pip shapes: kept is a filled disc, stake a hollow ring, gone a dot")
	check(kept.get_pixel(0, 0).a < 0.01 and stake.get_pixel(0, 0).a < 0.01 and gone.get_pixel(0, 0).a < 0.01, "pip shapes: corners transparent")
	var ink := {}
	for g: String in tex:
		var n := 0
		var img: Image = (tex[g] as ImageTexture).get_image()
		for y in PipShapes.DRAW_PX:
			for x in PipShapes.DRAW_PX:
				n += 1 if img.get_pixel(x, y).a > 0.5 else 0
		ink[g] = n
	check(int(ink[ShiftSim.PIP_GONE]) > 0 and int(ink[ShiftSim.PIP_GONE]) < int(ink[ShiftSim.PIP_STAKE]) and int(ink[ShiftSim.PIP_STAKE]) < int(ink[ShiftSim.PIP_KEPT]), "pip shapes: gone dot < ring < disc in ink (%s)" % ink)
	var cached := true
	for g: String in PipShapes.PATH:
		cached = cached and ResourceLoader.has_cached(String(PipShapes.PATH[g])) and load(String(PipShapes.PATH[g])) == tex[g]
	check(cached, "pip shapes: each shape is served from its virtual res:// path (no asset file)")
	check(PipShapes.ensure() == tex and (PipShapes.ensure()[ShiftSim.PIP_KEPT] as ImageTexture) == tex[ShiftSim.PIP_KEPT], "pip shapes: drawn once per run")
	# to_bb / to_glyphs are exact inverses; text without pips passes through.
	var line := "Vit[lb]ality " + ShiftSim.PIP_KEPT.repeat(3) + ShiftSim.PIP_STAKE.repeat(2) + ShiftSim.PIP_GONE.repeat(5)
	var bb := PipShapes.to_bb(line, GameSkin.CITATION)
	var bare := RegEx.create_from_string("\\[img[^\\]]*\\][^\\[]*\\[/img\\]").sub(bb, "", true)  # "o" is also in "color"
	check(bb.count("[img ") == ShiftSim.PIPS and bare == "Vit[lb]ality " and bb.count("color=#" + GameSkin.CITATION.to_html(false) + "]") == ShiftSim.PIPS, "pip shapes: every glyph becomes a tinted [img], none left as text")
	check(PipShapes.to_glyphs(bb) == line and PipShapes.to_bb("Years 12.5", GameSkin.INK) == "Years 12.5", "pip shapes: to_glyphs undoes to_bb; the number form is unchanged")
	var truth := "Years of Life left 3.0"
	var oddly := "Vo o " + ShiftSim.PIP_STAKE + ShiftSim.PIP_KEPT
	var oddly_bb := PipShapes.to_bb(oddly, GameSkin.INK)
	check(PipShapes.to_bb(truth, GameSkin.INK) == truth and oddly_bb.begins_with("Vo o [img ") and oddly_bb.count("[img ") == 2 and PipShapes.to_bb("Vitality", GameSkin.INK) == "Vitality", "pip shapes: only the trailing pip run becomes shapes, never an 'o' in a label")
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 7)
	desk._show_intro()
	desk._begin_cases()
	var shapes_ok := true
	var files := 0
	var beat_ok := true
	var drains := 0
	var detail := ""
	while desk.case_index < desk.sim.cases.size():
		var c: Dictionary = desk.sim.cases[desk.case_index]
		if desk.sim.years_as_number() or desk.sim.is_concluded(c):
			break
		files += 1
		var txt := String(desk._file_text.text)
		var row := txt.substr(txt.find("\nWellness "))
		row = row.substr(0, row.find("\n", 1))
		var tint: Color = GameSkin.CITATION if desk.sim.pips_red(c) else GameSkin.INK
		var here: bool = row.count("[img ") == ShiftSim.PIPS and row.count("color=#" + tint.to_html(false) + "]") == ShiftSim.PIPS and not row.contains(ShiftSim.PIP_KEPT) and not row.contains(ShiftSim.PIP_GONE) and desk.shown_years()["line"] == desk.sim.years_line(c)
		if not here and detail == "":
			detail = "file %d: %s" % [desk.case_index + 1, row]
		shapes_ok = shapes_ok and here
		var before: String = desk.sim.years_line(c)
		var after: String = desk.sim.years_line(c, desk.sim.years_after(c, "approve"))
		var legend_rings := String(desk._pip_legend(c)).count("[img ")  # the ghost copies the Price line's legend ring too
		desk._stamp("approve")
		if before != after:
			drains += 1
			# Still full while the stamp is landing (before SLAM_TIME), emptied by TICK_TIME.
			await create_timer(desk.SLAM_TIME * 0.5).timeout
			beat_ok = beat_ok and desk.ghost_years()["line"] == before
			await create_timer(desk.TICK_TIME - desk.SLAM_TIME * 0.5 + 0.05).timeout
			await process_frame  # timers fire before tweens (see _tick_by)
			# INTENT CHANGE (item "Pip legend shows the ring shape", 2026-12-10): the leaving card also shows the
			# legend's ring [img]; the count stays exact (PIPS + that one ring, which must be present when shown).
			beat_ok = beat_ok and desk.ghost_years()["line"] == after and legend_rings == (1 if not desk.sim.years_as_number() and before.contains(ShiftSim.PIP_STAKE) else 0) and String(desk._ghost_text.text).count("[img ") == ShiftSim.PIPS + legend_rings
	check(shapes_ok and files > 2, "pip shapes UI: every pip file shows %d tinted shapes and no pip glyph, contract line unchanged (%d files) %s" % [ShiftSim.PIPS, files, detail])
	check(beat_ok and drains > 0, "pip shapes UI: an approval's pips hold until the stamp lands, then drain by TICK_TIME (%d drains)" % drains)
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


func _test_desk_visible_years() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(content, 9)
	var shown := true
	var ticked := true
	var kept := true
	var notes := true
	var approvals := 0
	var denials := 0
	var detail := ""
	var reveals := 0
	var timed := {}
	for day in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		while desk.case_index < desk.sim.cases.size():
			var c: Dictionary = desk.sim.cases[desk.case_index]
			var line: String = desk.sim.years_line(c)
			# INTENT CHANGE (Reveal swap in place, desk half, 2026-12-12; the item allows migrating this check): on
			# a reveal day (reveal_from_level() != "") file 1 shows YESTERDAY's years line until first touched, so
			# the untouched file is compared with that level's line; every other file with today's. Same exact
			# comparison via desk.shown_years(); stricter: both reveal days must have been seen (reveals == 2).
			var reveal_lvl: String = desk.sim.reveal_from_level() if desk.case_index == 0 else ""
			if reveal_lvl != "":
				reveals += 1
			var shown_line: String = desk.sim.years_line(c, -1.0, reveal_lvl)
			if desk.shown_years()["line"] != shown_line:
				shown = false
				detail = "day %d file %d lacks '%s'" % [desk.sim.day, desk.case_index + 1, shown_line]
			var note: String = desk.sim.request_note(c)
			if bool(c["named"]):
				# INTENT CHANGE (Test contract slice 3, 2026-12-11): read through desk.shown_file() (the displayed text has the escapes undone, so the note is matched as the player reads it instead of in its escaped [lb] form); same comparison.
				notes = notes and note != "" and desk.shown_file().contains(note)
			# Alternate: approve odd files, deny even ones, so both paths run every shift.
			var verdict := "approve" if desk.case_index % 2 == 0 else "deny"
			var want: String = desk.sim.years_line(c, desk.sim.years_after(c, verdict))
			desk._stamp(verdict)
			# MIGRATED (Direction B1.5, 2026-12-25): on a named citizen's file the years go down beside her ageing face, over AGE_TIME.
			# MIGRATED (B2.6a, 2026-12-28): each kind's first file (denied, approved, ageing; pips or number) runs on the clock, the rest are stepped.
			var kind := ("ageing" if desk._ageing else verdict) + (" number" if desk.sim.years_as_number() else " pips")
			await _tick_by(desk, (desk.SLAM_TIME + desk.AGE_TIME if desk._ageing else desk.TICK_TIME) + 0.05, not timed.has(kind))
			timed[kind] = true
			var ghost: String = desk.ghost_years()["line"]  # INTENT CHANGE (slice 1): exact, via the contract
			if verdict == "approve":
				approvals += 1
				ticked = ticked and ghost == want
			else:
				denials += 1
				kept = kept and ghost == line
		var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
		_last_beat(desk)
		desk._directive_chosen(d["options"][0]["id"])
	check(shown and reveals == 2, "years UI: every file on every shift shows its years line (%s; %d reveal files)" % [detail, reveals])
	# Fast stamping: a second approval inside TICK_TIME shows the second file's count, not the first's.
	desk.sim = ShiftSim.new(content, 9)
	desk._show_intro()
	desk._begin_cases()
	var c1: Dictionary = desk.sim.cases[0]
	var c2: Dictionary = desk.sim.cases[1]
	desk._stamp("approve")
	desk._stamp("approve")
	await create_timer(desk.TICK_TIME + 0.05).timeout
	await process_frame  # timers fire before tweens (see _tick_by)
	var g2 := String(desk._ghost_text.text)
	# INTENT CHANGE (Test contract slice 1): the counted-down years via desk.ghost_years() (exact).
	check(desk.ghost_years()["line"] == desk.sim.years_line(c2, desk.sim.years_after(c2, "approve")) and g2.contains(String(c2["name"])) and not g2.contains(String(c1["name"]) + "[/b]"), "years UI: two fast approvals end on the second file's counted-down years")
	check(notes, "years UI: Mira's file shows her note for the day")
	check(ticked and approvals > 10, "years UI: an approved file's years tick down to what is left after the request (%d approvals)" % approvals)
	check(timed.has_all(["approve pips", "approve number", "deny pips", "deny number"]) and (timed.has("ageing pips") or timed.has("ageing number")), "years UI: denied and approved files in both forms, and an ageing one, each ran on the clock (%s)" % [timed.keys()])
	check(kept and denials > 10, "years UI: a denied file keeps its years (%d denials)" % denials)
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


## Mira's note on the worst-case file still fits every file of every shift at 1280x720: her day-1 note on
## shift 1 (her file sits under its long tips), her longest note on every later shift.
func _test_mira_note_fit() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	var bold: Font = desk._file_text.get_theme_font("bold_font")
	var worst := _worst_case_file(String(content["citizens"]["named"][0]["id"]), bold, desk._file_text.get_theme_font_size("bold_font_size"))
	var longest := ""
	var widest := 0.0
	var ital: Font = desk._file_text.get_theme_font("italics_font")
	var fs: int = desk._file_text.get_theme_font_size("normal_font_size")
	for a: Dictionary in content["citizens"]["named"][0].get("requests_by_day", []):
		var w := ital.get_string_size(String(a["note"]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if w > widest:
			widest = w
			longest = String(a["note"])
	var req: Dictionary = (worst["request"] as Dictionary).duplicate()
	req["note"] = longest
	worst["request"] = req
	worst["years_left"] = 99.5
	desk.sim = ShiftSim.new(content, 7)
	var all_fit := true
	var checked := 0
	for day in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		_keep_clerk_alive(desk.sim)
		while desk.case_index < desk.sim.cases.size():
			var i: int = desk.case_index
			var real: Dictionary = desk.sim.cases[i]
			# Each note belongs to one day: her note for this day; the longest note from day 2 on (no tips there).
			var day_note := String(content["citizens"]["named"][0]["requests_by_day"][desk.sim.day - 1]["note"]) if desk.sim.day == 1 else longest
			var wd := worst.duplicate()
			var rq: Dictionary = (worst["request"] as Dictionary).duplicate()
			rq["note"] = day_note
			wd["request"] = rq
			desk.sim.cases[i] = wd
			desk._show_case()
			await process_frame
			await process_frame
			var h: float = desk._file_text.get_content_height()
			all_fit = all_fit and _check_soft(h <= desk._file_text.size.y, "1280x720 day %d file %d with Mira's note (%s px) fits (%s px)" % [desk.sim.day, i + 1, h, desk._file_text.size.y])
			checked += 1
			desk.sim.cases[i] = real
			desk._show_case()
			desk._stamp("deny")
		var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
		_last_beat(desk)
		desk._directive_chosen(d["options"][0]["id"])
	check(longest != "" and checked >= 40, "years UI: note fit ran with her longest note on every file (%d files)" % checked)
	check(all_fit, "years UI: the worst-case file plus Mira's note (day 1: hers; later: the longest) and a 99.5-year line fits every file at 1280x720")
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


## A death on the desk, slice 1 (sim + data): the dead mark follows the retired label, approval_kills
## marks exactly the approval that spends the last years, flatline samples and grey portraits are pure.
func _test_death_sim() -> void:
	var sim := ShiftSim.new(content, 3)
	var marks_ok := true
	var levels_seen := {}
	for d in SLICE_DAYS:
		sim.start_shift()
		var want := String(sim.labels().get("retired", "")).to_upper()
		levels_seen[sim.calibration_id()] = sim.stamp_mark("dead")
		marks_ok = marks_ok and want != "" and sim.stamp_mark("dead") == want and not sim.stamp_mark("dead").contains("{")
		for c: Dictionary in sim.cases:
			sim.decide(c, "deny")
		sim.choose_directive("comply")
		sim.end_shift()
	check(marks_ok and levels_seen.size() >= 4, "death: stamp_mark('dead') is today's retired label upper-cased on every shift (%s)" % str(levels_seen))
	check(String(levels_seen.get("truth", "")) == "DEAD" and String(levels_seen.get("none", "")) == "RETIRED", "death: the file says RETIRED before calibration and DEAD at truth (the death never says more than the desk)")
	check(sim.stamp_mark("approve") == String(content["shifts"]["stamp_marks"]["approve"]), "death: the approve mark is unchanged")
	# approval_kills on hand-made files.
	var mk := func(years: float, cost: float) -> Dictionary:
		return {"years_left": years, "request": {"years_cost": cost}}
	check(sim.approval_kills(mk.call(3.0, 3.0)) and sim.approval_kills(mk.call(3.0, 5.0)), "death: an approval costing all (or more than) the years left kills")
	check(not sim.approval_kills(mk.call(3.5, 3.0)) and not sim.approval_kills(mk.call(0.0, 1.0)), "death: years left after the request, or none to begin with, is not a death on this stamp")
	# Approve-all over 200 seeds: approval_kills is true exactly on the approvals that take a file to 0, Mira dies
	# once (on the stamp that empties her named years), and calling it never changes the scores.
	var exact := true
	var mira_once := true
	var pure := true
	var deaths := 0
	for seed_i in 200:
		var s2 := ShiftSim.new(content, seed_i)
		var mira_deaths := 0
		for d in SLICE_DAYS:
			s2.start_shift()
			for c: Dictionary in s2.cases:
				var before: Dictionary = s2.scores.duplicate()
				var kills := s2.approval_kills(c)
				pure = pure and before == s2.scores
				var named_before := float(s2.named_years.get(String(c.get("citizen", "")), 0.0))
				s2.decide(c, "approve")
				exact = exact and kills == (float(c["years_left"]) > 0.0 and float(c["years_left"]) - float(c["request"]["years_cost"]) <= 0.0)
				if kills:
					deaths += 1
				if bool(c["named"]) and kills:
					mira_deaths += 1
					exact = exact and named_before > 0.0 and float(s2.named_years[c["citizen"]]) == 0.0
			s2.choose_directive("comply")
			s2.end_shift()
		mira_once = mira_once and mira_deaths == 1
	check(exact and deaths >= 200, "death: approval_kills matches 'years left - cost <= 0' on every approve-all stamp, 200 seeds (%d deaths)" % deaths)
	check(mira_once, "death: approve-all kills Mira on exactly one stamp per run (200 seeds)")
	check(pure, "death: approval_kills never changes the scores")
	# Flatline: data present, samples held, faded at both ends, never louder than its gain.
	var hb: Dictionary = content["calibration"]["heartbeat"]
	var hz := float(hb.get("flatline_hz", 0.0))
	var secs := float(hb.get("flatline_s", 0.0))
	var gain := float(hb.get("flatline_gain", 0.0))
	check(hz > 0.0 and secs >= 1.0 and gain > 0.0 and gain <= 1.0, "death: data/calibration.json heartbeat has flatline_hz, flatline_s (>= 1 s) and flatline_gain")
	var smp := Heartbeat.flatline_samples(22050.0, hz, secs, gain)
	var peak := 0.0
	for v in smp:
		peak = maxf(peak, absf(v))
	var mid_peak := 0.0
	var mid := smp.size() / 2
	for i in range(mid, mid + 200):
		mid_peak = maxf(mid_peak, absf(smp[i]))
	check(smp.size() == int(secs * 22050.0) and peak <= gain + 0.0001 and mid_peak > gain * 0.9, "death: flatline is held at full gain for its length")
	check(absf(smp[0]) < 0.01 and absf(smp[smp.size() - 1]) < 0.01, "death: flatline fades in and out (no click)")
	check(Heartbeat.flatline_samples(22050.0, 0.0, secs, gain).is_empty() and Heartbeat.flatline_samples(22050.0, hz, 0.0, gain).is_empty(), "death: no flatline samples for 0 Hz or 0 s")
	# Grey portrait.
	var dc := CitizenPortrait.dead_colour(Color(0.9, 0.3, 0.5, 0.6))
	check(is_equal_approx(dc.r, dc.g) and is_equal_approx(dc.g, dc.b) and is_equal_approx(dc.a, 0.6), "death: dead_colour is a grey with the same alpha")
	var p := CitizenPortrait.new()
	p.custom_minimum_size = Vector2(110, 132)
	p.set_wear(0.4)
	p.set_dead(true)
	var all_grey := true
	for poly: Polygon2D in p._polys:
		all_grey = all_grey and is_equal_approx(poly.color.r, poly.color.g) and is_equal_approx(poly.color.g, poly.color.b)
	p.set_wear(0.6)
	for poly: Polygon2D in p._polys:
		all_grey = all_grey and is_equal_approx(poly.color.r, poly.color.g) and is_equal_approx(poly.color.g, poly.color.b)
	p.set_dead(false)
	var coloured := false
	for poly: Polygon2D in p._polys:
		coloured = coloured or not (is_equal_approx(poly.color.r, poly.color.g) and is_equal_approx(poly.color.g, poly.color.b))
	check(all_grey and coloured, "death: a dead portrait draws every shape in grey (and stays grey through set_wear); set_dead(false) gives the colours back")
	p.free()


## A death on the desk, slice 1 (desk): approve everything; the stamp that spends a citizen's last years
## inks the dead mark in grey with no chime, greys her face (ghost and Glass), and flatlines from the
## heartbeat level on; every other approval keeps APPROVED and its chime.
func _test_desk_death() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(content, 13)  # seed 13: approve-all has unnamed deaths before the heartbeat level too
	var deaths := 0
	var deaths_pre := 0
	var gone_ok := true
	var gone_seen := 0
	var mark_fits := true
	var mira_dead_seen := false
	var marks_ok := true
	var chime_ok := true
	var no_jingle_ok := true  # dome jingle (2026-12-13): added check, a death rings none of the jingle
	var flat_ok := true
	var flat_any := false
	var others_ok := true
	var detail := ""
	for day in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		while desk.case_index < desk.sim.cases.size():
			var c: Dictionary = desk.sim.cases[desk.case_index]
			var dies: bool = desk.sim.approval_kills(c)
			var flat_before: int = desk._heartbeat.flatlines
			var was_gone: bool = bool(c["named"]) and desk.sim.named_gone(String(c["citizen"]))
			if was_gone:
				# MIGRATED 2026-12-06 (slice 1b, allowed by the item; logged): this check used to stamp her
				# APPROVED again. Now her file arrives pre-stamped and cannot be stamped: same intent (grey,
				# dead mark, no chime, no second flatline) plus: stamps disabled, A/D and _stamp do nothing.
				gone_seen += 1
				var hist_n: int = desk.sim.history.size()
				var idx: int = desk.case_index
				var chime_before: float = desk._stamp_sound.last_chime_hz
				var blocked: bool = desk._approve.disabled and desk._deny.disabled and desk._file_mark.visible and desk._file_portrait.dead and String(desk._file_mark.text) == desk.sim.stamp_mark("dead")
				blocked = blocked and not desk.handle_key(KEY_A) and not desk.handle_key(KEY_D)
				desk._stamp("approve")
				blocked = blocked and desk.sim.history.size() == hist_n and desk.case_index == idx
				desk._conclude_current()  # what its hold timer does
				var h: Dictionary = desk.sim.history.back()
				_check_soft(blocked, "gone file blocked: dis %s/%s mark %s '%s' dead %s hist %d/%d idx %d/%d" % [desk._approve.disabled, desk._deny.disabled, desk._file_mark.visible, desk._file_mark.text, desk._file_portrait.dead, desk.sim.history.size(), hist_n, desk.case_index, idx])
				gone_ok = gone_ok and blocked and desk.case_index == idx + 1 and String(h["verdict"]) == "concluded" and (h["delta"] as Dictionary).is_empty()
				# Glass: nothing stamped, so it does not show her; she must never come back in colour there.
				gone_ok = gone_ok and (desk._glass_portrait.dead or not desk._glass_portrait.visible) and desk._ghost_portrait.dead and String(desk._stamp_mark.text) == desk.sim.stamp_mark("dead") and is_equal_approx(desk._stamp_sound.last_chime_hz, chime_before) and desk._heartbeat.flatlines == flat_before
				continue
			desk._stamp("approve")
			if dies:
				deaths += 1
				if not desk.sim.heartbeat_active():
					deaths_pre += 1
				await process_frame
				mark_fits = mark_fits and _check_soft(desk._stamp_mark.size.x * desk._slam_from <= desk._file_ghost.size.x + 0.5, "dead mark '%s' %s px (x%s slam) vs ghost %s px" % [desk._stamp_mark.text, desk._stamp_mark.size.x, desk._slam_from, desk._file_ghost.size.x])
				var ok: bool = String(desk._stamp_mark.text) == desk.sim.stamp_mark("dead") and desk._stamp_mark.get_theme_color("font_color") == desk.C_DEAD
				marks_ok = marks_ok and ok
				if not ok:
					detail = "day %d file %d mark '%s'" % [desk.sim.day, desk.case_index, desk._stamp_mark.text]
				chime_ok = chime_ok and is_zero_approx(desk._stamp_sound.last_chime_hz)
				no_jingle_ok = no_jingle_ok and desk._stamp_sound.last_jingle.is_empty() and desk._stamp_sound.last_heart == 0.0
				var want_flat: bool = desk.sim.heartbeat_active()
				flat_ok = flat_ok and (desk._heartbeat.flatlines == flat_before + (1 if want_flat else 0))
				flat_any = flat_any or want_flat
				if bool(c["named"]):
					mira_dead_seen = desk._ghost_portrait.visible and desk._ghost_portrait.dead and desk._glass_portrait.visible and desk._glass_portrait.dead
			elif not was_gone:
				others_ok = others_ok and String(desk._stamp_mark.text) == desk.sim.stamp_mark("approve") and not desk._ghost_portrait.dead and desk._heartbeat.flatlines == flat_before
				if bool(c["named"]) and float(c["years_left"]) > 0.0:
					others_ok = others_ok and not desk._glass_portrait.dead and desk._stamp_sound.last_chime_hz > 0.0
		var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
		_last_beat(desk)
		desk._directive_chosen(d["options"][0]["id"])
	check(deaths >= 2 and deaths_pre >= 1, "death UI: approve-all on seed 13 has deaths on the desk, one before the heartbeat level (%d, %d before)" % [deaths, deaths_pre])
	check(gone_ok and gone_seen >= 1, "death UI: Mira's file after her years are gone arrives pre-stamped (grey, dead mark), cannot be stamped APPROVED (buttons, keys, _stamp), and moves on as a no-score 'concluded' entry with no chime and no second flatline (%d files)" % gone_seen)
	check(mark_fits, "death UI: the dead mark (even at its slam scale) is no wider than the stamped file at 1280x720")
	check(marks_ok, "death UI: the killing approval inks the dead mark (today's retired label) in grey (%s)" % detail)
	check(chime_ok, "death UI: a death gets the thunk but no approval chime")
	check(no_jingle_ok, "death UI: a death rings none of the dome jingle (no notes, no heartbeat low end)")
	check(flat_ok and flat_any, "death UI: the heartbeat flatlines on a death from the heartbeat level on, and only then")
	check(mira_dead_seen, "death UI: when Mira's last years go, her face greys on the stamped file and in the Glass")
	check(others_ok, "death UI: other approvals keep APPROVED, colour, chime and no flatline")
	# Every death word fits the file at full size.
	var words_fit := true
	for lvl: Dictionary in content["calibration"]["levels"]:
		desk._stamp_mark.text = String(lvl["labels"].get("retired", "")).to_upper()
		desk._stamp_mark.reset_size()
		words_fit = words_fit and desk._stamp_mark.size.x <= desk._file_ghost.size.x - 2 * desk.PAD
	check(words_fit, "death UI: every level's death word fits on the stamped file at 1280x720")
	# Start over (the ending card's button) gives both portraits their colours back and silences the flatline.
	desk._show_ending()
	_skip_reveal(desk)  # Ending polish (a): the first press skips the reveal
	var restart: Button = desk._overlay_buttons.get_child(desk._overlay_buttons.get_child_count() - 1)
	restart.pressed.emit()
	check(not desk._glass_portrait.dead and not desk._ghost_portrait.dead and not desk._heartbeat.is_sounding(), "death UI: Start over clears the grey portraits and the flatline")
	desk.sim = ShiftSim.new(content, 9)
	desk._show_intro()
	desk._begin_cases()
	while desk.case_index < desk.sim.cases.size() and not bool(desk.sim.cases[desk.case_index]["named"]):
		desk._stamp("deny")
	desk._stamp("approve")
	check(desk._glass_portrait.visible and not desk._glass_portrait.dead and not desk._ghost_portrait.dead, "death UI: a new run's first approval of Mira shows her in colour again")
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


## Approve everything through shift 6 (sim only): Mira's years are spent by then (reachability sweep).
func _approve_all_to(sim: ShiftSim, last_day: int) -> void:
	while sim.day < last_day:
		sim.start_shift()
		for c: Dictionary in sim.cases:
			if not sim.is_concluded(c):
				sim.decide(c, "approve")
		var d := Content.directive_by_id(sim.content, String(sim.shift["directive"]))
		sim.choose_directive(d["options"][0]["id"])
		sim.end_shift()


## A death on the desk, slice 1b (sim): a file that arrives after its named citizen died is recorded by
## ShiftSim.conclude as a no-score "concluded" entry: scores, citations, summary counts and the recap's
## approved/denied counts are untouched; the status bar counts it as handled; the summary has her line.
func _test_concluded_sim() -> void:
	var sim := ShiftSim.new(content, 3)
	var mira := String(content["citizens"]["named"][0]["id"])
	check(sim.concluded_slot_line() == "", "concluded: no slot line while nobody is gone")
	_approve_all_to(sim, 6)
	check(sim.named_gone(mira), "concluded: approve-all spends Mira by shift 6 (seed 3)")
	sim.start_shift()
	var mc := {}
	for c: Dictionary in sim.cases:
		if bool(c["named"]):
			mc = c
	check(not mc.is_empty() and sim.is_concluded(mc) and is_zero_approx(sim.years_left(mc)), "concluded: Mira's day-7 file is dealt at 0 years and is_concluded")
	var unnamed_ok := true
	for c: Dictionary in sim.cases:
		if not bool(c["named"]):
			unnamed_ok = unnamed_ok and not sim.is_concluded(c)
	check(unnamed_ok, "concluded: unnamed files are never concluded")
	var before_scores := sim.scores.duplicate()
	var before_recap := sim.recap()
	var status_before := sim.status_line()
	var e := sim.conclude(mc)
	check(sim.scores == before_scores and sim.citation(e).is_empty() and sim.citations_on_day(sim.day) == 0, "concluded: no score change and no citation")
	check(sim.recap()[0] == before_recap[0], "concluded: the recap's approved/denied counts are unchanged")
	check(sim.status_line() != status_before, "concluded: the status bar counts her file as handled")
	for c: Dictionary in sim.cases:
		if not bool(c["named"]):
			sim.decide(c, "approve")
	var n_unnamed := sim.cases.size() - 1
	var files_line := String(content["shifts"]["summary"]["files"]).replace("{approved}", str(n_unnamed)).replace("{total}", str(n_unnamed)).replace("{denied}", "0")
	check(sim.shift_summary()[0] == files_line, "concluded: the summary counts only stamped files (%s)" % sim.shift_summary()[0])
	var want := String(content["citizens"]["named"][0].get("summary_concluded", "")).replace("{name}", String(content["citizens"]["named"][0]["name"]))
	check(want != "" and sim.named_summary_line(mira) == want, "concluded: the summary has her concluded line, not the denied one")
	var slot := sim.concluded_slot_line()
	check(slot.begins_with(String(sim.labels()["retired"])) and slot.find(String(content["citizens"]["named"][0]["name"])) >= 0, "concluded: the slot reads today's retired label and her name (%s)" % slot)
	var gold := ShiftSim.new(content, 3)
	_approve_all_to(gold, 6)
	gold.start_shift()
	for c: Dictionary in gold.cases:
		if not bool(c["named"]):
			gold.decide(c, "approve")
	check(gold.scores == sim.scores, "concluded: concluding her file leaves the scores exactly as a run that never dealt with it")


## A death on the desk, slice 1b (desk): her file after her death arrives pre-stamped (dead mark, grey
## face, no stamp buttons), cannot be stamped, moves on by itself after its hold, and the Concluded slot
## shows on the desk inside the window without touching the title; Start over hides it.
func _test_desk_concluded() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	check(not desk._concluded_slot.visible, "concluded UI: no slot on a fresh run")
	var sim := ShiftSim.new(content, 3)
	_approve_all_to(sim, 6)
	desk.sim = sim
	desk._show_intro()
	check(desk._concluded_slot.visible and desk._concluded_text.text == sim.concluded_slot_line(), "concluded UI: the slot shows on the next shift's desk")
	desk._begin_cases()
	while not bool(desk.sim.cases[desk.case_index]["named"]):
		desk._stamp("deny")
	await _settle()
	var idx: int = desk.case_index
	check(desk._approve.disabled and desk._deny.disabled and is_zero_approx(desk._stamps_row.modulate.a), "concluded UI: no stamp buttons on her pre-stamped file")
	check(desk._file_mark.visible and desk._file_mark.text == sim.stamp_mark("dead") and desk._file_portrait.visible and desk._file_portrait.dead, "concluded UI: her file arrives with the dead mark and a grey face")
	check(String(desk._file_text.text).find("[url=price]") < 0, "concluded UI: no heartbeat link on her price")
	check(not desk.handle_key(KEY_A) and desk.case_index == idx, "concluded UI: A cannot stamp her file APPROVED")
	var r: Rect2 = desk._concluded_slot.get_global_rect()
	var t: Rect2 = desk._title.get_global_rect()
	var title_w: float = desk._title.get_theme_font("font").get_string_size(desk._title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, desk._title.get_theme_font_size("font_size")).x
	check(Rect2(Vector2.ZERO, Vector2(1280, 720)).encloses(r) and r.position.x > t.position.x + title_w + 8.0, "concluded UI: the slot sits inside 1280x720, clear of the title (%s vs title end %s)" % [r, t.position.x + title_w])
	await create_timer(desk.CONCLUDE_HOLD + desk.SLIDE_TIME + 0.3).timeout
	check(desk.case_index == idx + 1 and String(desk.sim.history.back()["verdict"]) == "concluded", "concluded UI: her file moves on by itself after its hold")
	check(not desk._file_mark.visible and is_equal_approx(desk._stamps_row.modulate.a, 1.0) and not desk._approve.disabled, "concluded UI: the next file is stampable again (mark gone, buttons back)")
	# Directive card: a concluded entry last in history must not hide the previous stamp's citation.
	var dsim := ShiftSim.new(content, 3)
	_approve_all_to(dsim, 6)
	desk.sim = dsim
	desk._show_intro()
	var mira_c := {}
	var cited_slip := {}
	for c: Dictionary in dsim.cases:
		if bool(c["named"]):
			mira_c = c
	for c: Dictionary in dsim.cases:
		if not bool(c["named"]):
			var wrong := "approve" if Rules.correct_verdict(c, dsim.shift.get("rules", [])) == "deny" else "deny"
			cited_slip = dsim.citation(dsim.decide(c, wrong))
	dsim.conclude(mira_c)
	desk.case_index = dsim.cases.size()
	desk._show_directive()
	# INTENT CHANGE (Test contract slice 4, 2026-12-11): read through desk.shown_card() (the displayed card text: BBCode stripped, escapes undone; the needle holds no BBCode, so "shows" now means the player can read it); same comparison.
	check(not cited_slip.is_empty() and desk.shown_card().find(String(cited_slip["title"])) >= 0 and desk.shown_card().find(String(cited_slip["name"])) >= 0, "concluded UI: a concluded file last in the shift does not hide the last stamp's citation on the directive card")
	# Start over while her pre-stamped file waits: the timer must not fire into the new run.
	var sim2 := ShiftSim.new(content, 3)
	_approve_all_to(sim2, 6)
	desk.sim = sim2
	desk._show_intro()
	desk._begin_cases()
	while not bool(desk.sim.cases[desk.case_index]["named"]):
		desk._stamp("deny")
	desk._show_ending()
	_skip_reveal(desk)  # Ending polish (a): the first press skips the reveal
	var restart: Button = desk._overlay_buttons.get_child(desk._overlay_buttons.get_child_count() - 1)
	restart.pressed.emit()
	await create_timer(desk.CONCLUDE_HOLD + desk.SLIDE_TIME + 0.3).timeout
	check(not desk._concluded_slot.visible and desk.sim.day == 1 and desk.sim.history.is_empty(), "concluded UI: Start over hides the slot and a pending move-on never reaches the new run")
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


## Direction B1.2, sim half: amounts and prices in the words of the day, warnings before a fatal choice, the
## shift's ledger adds up, and the heart and danger follow what is really left.
func _test_clock_words_sim() -> void:
	var sim := ShiftSim.new(content, 42)
	sim.start_shift()
	check(sim.clock_amount(0.45) == "9 CC" and sim.clock_amount(0.45, "years") == "0.5 years" and sim.clock_amount(-1.0, "truth") == "1 year", "clock words: 9 CC, then 0.5 years, 1 year (%s, %s, %s)" % [sim.clock_amount(0.45), sim.clock_amount(0.45, "years"), sim.clock_amount(-1.0, "truth")])
	sim.scores["clock"] = 8.55
	check(sim.clock_label() == "Your account: 171 CC", "clock words: no float dust rounds a credit up (%s)" % sim.clock_label())
	# The Glass: its price, a warning exactly when the look would empty the clock, neither once it is spent.
	var warned := true
	for v: float in [0.01, 0.99, 1.0, 1.01, 5.0]:
		sim.scores["clock"] = v
		var probe := ShiftSim.new(content, 1)
		probe.start_shift()
		probe.scores["clock"] = v
		probe.peek_glass()
		warned = warned and _check_soft(sim.look_is_fatal() == probe.clock_empty() and sim.glass_button_label().contains("takes all you have") == probe.clock_empty() and sim.glass_button_label().contains("-20 CC") != probe.clock_empty(), "a look at %s years" % v)
	check(warned, "clock words: the Glass warns exactly when a look would be the last")
	sim.scores["clock"] = 5.0
	sim.peek_glass()
	sim.scores["clock"] = 0.5
	check(not sim.look_is_fatal() and sim.glass_button_label().ends_with(": seen today  (G)"), "clock words: a spent look has no price and no warning")
	# Directives: every option that costs years says so; the warning means "this one makes tonight the last".
	var priced := true
	for d: Dictionary in content["directives"]["directives"]:
		for o: Dictionary in d["options"]:
			var cost := -float(o["deltas"].get("clock", 0))
			for v: float in [1.0, 2.5, 3.75, 3.76, 9.0]:
				sim.scores["clock"] = v
				var price := sim.option_price(o)
				var fatal := cost > 0.0 and v > sim.clock_drain() and v - cost - sim.clock_drain() <= 0.0
				priced = priced and _check_soft((price != "") == (cost > 0.0) and price.contains("run out") == fatal and (cost <= 0.0 or price.contains(sim.clock_amount(cost))), "%s/%s at %s years: '%s'" % [d["id"], o["id"], v, price])
	check(priced, "clock words: a directive option shows its price, and warns only when it makes tonight the last")
	# The end-of-shift ledger over whole runs: paid - drain - extras = what the clock really did; the words change once.
	var adds_up := true
	var reveals := 0
	var words_ok := true
	for s in range(1, 21):
		var run := ShiftSim.new(content, s)
		while not run.is_finished():
			run.start_shift()
			var from := float(run.scores["clock"])
			run.peek_glass()
			_play_shift_files(run)
			if not run.clock_empty():
				run.choose_directive("fudge")
				run.end_shift()
			var paid := run.commission_earned - run.shift_start_earned
			var spent := run.shift_start_clock + paid - run.shift_drain - float(run.scores["clock"])
			adds_up = adds_up and is_equal_approx(run.shift_start_clock, from) and spent > 0.0 and run.shift_drain >= 0.0 and run.shift_drain <= run.clock_drain()
			var txt := "\n".join(run.clock_summary_lines())
			words_ok = words_ok and _check_soft(txt != "" and not txt.contains("{") and txt.contains(" CC") == (run.day < 5) and txt.to_lower().contains("year") == (run.day >= 5), "seed %d day %d: %s" % [s, run.day, txt])
			reveals += 1 if txt.contains("never credits") else 0
			if txt.contains("never credits"):
				words_ok = words_ok and run.day == 5 and txt.contains("been paid %s of theirs" % run.clock_amount(run.commission_earned)) and not txt.contains("lived on")  # B1.2d: paid, not yet all spent
	check(adds_up, "clock words: the ledger adds up on every shift of 20 runs")
	check(words_ok and reveals > 0, "clock words: credits before the reveal, years after, the reveal line on shift 5 only")
	# No drain death without a warning on the directive card: the doomed line, or the chosen option's own.
	var warned_deaths := 0
	var unwarned := 0
	for s in range(1, 41):
		for option: String in ["comply", "refuse", "fudge"]:
			var run := ShiftSim.new(content, s)
			while not run.is_finished():
				run.start_shift()
				if s % 2 == 0:
					run.peek_glass()
				if run.clock_empty():
					break
				for c: Dictionary in run.cases:
					run.decide(c, "deny")
				var o: Dictionary = (Content.directive_by_id(content, String(run.shift["directive"]))["options"] as Array).filter(func(x: Dictionary) -> bool: return x["id"] == option)[0]
				var said := run.doomed_line() != "" or run.option_price(o).contains("run out")
				run.choose_directive(option)
				run.end_shift()
				if run.clock_empty():
					warned_deaths += 1 if said else 0
					unwarned += 0 if said else 1
				elif said:
					unwarned += 1  # and never a false alarm
	check(warned_deaths > 50 and unwarned == 0, "clock words: every drain death was announced on the directive card, no false alarm (%d announced, %d wrong)" % [warned_deaths, unwarned])
	# Dead, nearly dead, safe.
	var words: Dictionary = content["shifts"]["summary"]["clock"]["credits"]
	var end := ShiftSim.new(content, 3)
	end.start_shift()
	end.scores["clock"] = end.clock_drain()
	check("\n".join(end.clock_summary_lines()).contains(String(words["low"])), "clock words: a clock that cannot cover another shift says so")
	end.scores["clock"] = end.clock_drain() + 0.01
	check(end.clock_summary_lines().size() == 1, "clock words: just enough for another shift is no warning")
	end.scores["clock"] = 1.0
	end.end_shift()
	var dead := "\n".join(end.clock_summary_lines())
	check(end.clock_empty() and is_equal_approx(end.shift_drain, 1.0) and dead.contains("Left: 0 CC") and dead.contains("Retired: you.") and not dead.contains(String(words["low"])), "clock words: dead says so plainly, in today's word (%s)" % dead)
	# Heart and danger follow the net clock.
	var h: Dictionary = content["calibration"]["clock"]["heart"]
	check(h.has_all(["bpm_full", "bpm_empty", "db_full", "db_empty"]), "clock data: the heart has its four numbers")
	var live := ShiftSim.new(content, 3)
	check(is_equal_approx(live.own_heart()["bpm"], h["bpm_full"]) and is_zero_approx(live.clock_danger()), "clock words: a full clock beats at bpm_full, no danger")
	var last_bpm := 0.0
	var rising := true
	for v: float in [30.0, 9.0, 5.0, 3.0, 1.0, 0.0]:
		live.scores["clock"] = v
		rising = rising and live.own_heart()["bpm"] > last_bpm and (live.clock_danger() > 0.0) == (v < 3.0)
		last_bpm = live.own_heart()["bpm"]
	check(rising and is_equal_approx(last_bpm, h["bpm_empty"]) and is_equal_approx(live.clock_danger(), 1.0), "clock words: less left = a faster heart; danger only under dim_below")
	var bare_content := content.duplicate(true)
	(bare_content["calibration"] as Dictionary).erase("clock")
	var bare := ShiftSim.new(bare_content, 3)
	bare.start_shift()
	check(bare.own_heart().is_empty() and is_zero_approx(bare.clock_danger()) and bare.clock_summary_lines().is_empty() and bare.clock_amount(1.0) == "", "clock words: no clock data = none of it, never a crash")


## Stamps every file of the shift by the rules (a concluded one is only recorded).
func _play_shift_files(sim: ShiftSim) -> void:
	if sim.clock_empty():
		return
	for c: Dictionary in sim.cases:
		if sim.is_concluded(c):
			sim.conclude(c)
		else:
			sim.decide(c, Rules.correct_verdict(c, sim.shift["rules"]))


func _test_own_heart_pure() -> void:
	var f := OwnHeart.beat_frames(60)
	check(absi(f.size() - int(ToneVoice.MIX_RATE)) <= 1 and f[-1] == Vector2.ZERO and f == OwnHeart.beat_frames(60), "own heart: one beat at 60 BPM lasts a second, ends in silence, same every time")
	check(OwnHeart.beat_frames(132).size() < f.size() / 2 and OwnHeart.beat_frames(0).is_empty(), "own heart: a faster heart is a shorter beat; no tempo, no beat")
	var peak := 0.0
	for v in f:
		peak = maxf(peak, absf(v.x))
	check(peak > 0.5, "own heart: it can be heard (%.2f)" % peak)


## Direction B1.2 at the desk: the tick, the heart's life, the hush under a price's heartbeat, the dimmed edges, the
## relabel at the first touch of shift 5, and Start over.
func _test_desk_clock_live() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	var heart: OwnHeart = desk._own_heart
	check(heart.is_in_group(ToneVoice.GROUP) and not heart.looping, "desk heart: one of the desk's voices, silent on the start screen")
	desk.sim = ShiftSim.new(content, 42)
	desk._show_intro()
	check(not heart.looping and desk.shown_clock_tick() == "", "desk heart: silent until Begin")
	desk._begin_cases()
	check(heart.looping and is_equal_approx(heart.bpm, desk.sim.own_heart()["bpm"]) and not desk._edge_dim.visible, "desk heart: beats from the first file, at the clock's tempo")
	var pay: float = desk.sim.commission_for(desk.sim.cases[0])
	var calm: float = heart.bpm
	desk._stamp("approve")
	# MIGRATED (Direction B1.5, 2026-12-25): the number counts there, so it is read at the end of its count.
	check(desk.shown_clock() == "Your account: 200 CC", "desk clock: the number counts, it never jumps (%s)" % desk.shown_clock())
	desk._roll_clock_tween.custom_step(10.0)
	check(desk.shown_clock() == desk.sim.clock_label() and desk.shown_clock() != "Your account: 200 CC", "desk clock: an APPROVE pays into the number (%s)" % desk.shown_clock())
	check(desk.shown_clock_tick() == "+" + desk.sim.clock_amount(pay), "desk clock: an APPROVE ticks its pay (%s)" % desk.shown_clock_tick())
	await process_frame
	desk._clock_tween.custom_step(0.25)  # MIGRATED (Direction B1.5, 2026-12-25): where it comes to rest; it rises 6 px, so a fast first frame failed here
	var tick: Rect2 = desk._clock_tick.get_global_rect()
	check(tick.end.y <= desk._rules_text.get_parent().get_global_rect().position.y + 0.5 and absf(tick.end.x - desk._clock.get_global_rect().end.x) < 1.0, "desk clock: the tick sits under the number, above the rules (%s)" % tick)
	desk._clock_tween.custom_step(10.0)
	desk._stamp("deny")
	check(desk.shown_clock_tick() == "", "desk clock: a DENY ticks nothing")
	desk._peek()
	check(desk.shown_clock_tick() == "-20 CC" and heart.bpm > calm, "desk clock: a look ticks its price and the heart quickens")
	# Near the end: red number, dark edges under the cards, a warned Glass button.
	desk.sim.start_shift()
	desk.sim.scores["clock"] = 0.8
	desk._show_case()
	desk._update_status()
	check(desk._edge_dim.visible and is_equal_approx(desk._edge_dim.strength, desk.sim.clock_danger()) and desk._edge_dim.mouse_filter == Control.MOUSE_FILTER_IGNORE and desk._edge_dim.get_index() < desk._dim.get_index(), "desk clock: the edges dim, under the cards, never in the way")
	check(desk._clock.get_theme_color("font_color") == GameSkin.CITATION and desk._glass_btn.text.contains("takes all you have") and desk._glass_btn.get_theme_color("font_color") == GameSkin.SEALED_CITATION, "desk clock: the number and the Glass button turn red")
	check(desk._glass_btn.get_combined_minimum_size().x <= desk._glass_view.size.x + 0.5, "desk clock: the warning fits the button (%.0f of %.0f)" % [desk._glass_btn.get_combined_minimum_size().x, desk._glass_view.size.x])
	# The number must stay readable inside the darkness: worst case, full strength at the number's top line.
	var into: float = clampf((desk._clock.get_global_rect().get_center().y - GameSkin.CLOCK_TICK_FONT) / EdgeDim.DEPTH, 0.0, 1.0)
	var shade := Color(GameSkin.SEALED_BG, 1.0)
	var amount := GameSkin.EDGE_DIM * (1.0 - into)
	check(_contrast(GameSkin.CITATION.lerp(shade, amount), GameSkin.BG.lerp(shade, amount)) >= 4.5, "desk clock: the red number in the dimmed edge keeps >= 4.5:1 (%.2f)" % _contrast(GameSkin.CITATION.lerp(shade, amount), GameSkin.BG.lerp(shade, amount)))
	desk._peek()
	check(desk.sim.clock_empty() and not heart.looping and not heart.is_sounding(), "desk heart: it stops with the clerk")
	desk._start_over()
	check(not heart.looping and not desk._edge_dim.visible and desk._clock.get_theme_color("font_color") == GameSkin.INK and desk._glass_btn.get_theme_color("font_color") != GameSkin.SEALED_CITATION and desk.shown_clock_tick() == "", "desk clock: Start over: no beat yet, no dark edges, no red, no tick")
	# Shift 5: yesterday's words until the first touch, then the account turns out to be years.
	_desk_to_day(desk, 42, 5)
	desk._begin_cases()
	desk._roll_clock_tween.custom_step(10.0)  # MIGRATED (Direction B1.5, 2026-12-25): read at the end of its count
	var was: String = desk.shown_clock()
	check(was.begins_with("Your account: ") and desk._glass_btn.text.contains("-20 CC"), "desk clock: shift 5 opens in yesterday's credits (%s)" % was)
	desk._touch_file()
	check(desk.shown_clock().begins_with("Your own years: ") and desk.shown_clock_tick() == was and desk._glass_btn.text.contains("-1 year"), "desk clock: the first touch relabels it, the old words under the new (%s / %s)" % [desk.shown_clock(), desk.shown_clock_tick()])
	desk._show_intro()
	_desk_to_day(desk, 42, 5)
	desk._begin_cases()
	desk._roll_clock_tween.custom_step(10.0)  # MIGRATED, as above
	was = desk.shown_clock()
	desk._stamp("approve")
	check(desk.shown_clock_tick().begins_with(was) and desk.shown_clock_tick().contains("+") and desk.shown_clock_tick().ends_with("years"), "desk clock: a stamp hotkey on the untouched file keeps the old words beside the pay (%s)" % desk.shown_clock_tick())
	# Touched while the number still counts: the old words show the true number, not one on the way.
	desk._show_intro()
	_desk_to_day(desk, 42, 5)
	desk._begin_cases()
	desk._peek()
	desk._roll_clock_tween.custom_step(0.1)
	was = desk.sim.clock_label(desk._file_level())
	check(desk.shown_clock() != was, "desk clock: mid-count (the next check is not vacuous)")
	desk._touch_file()
	check(desk.shown_clock_tick() == was, "desk clock: a touch mid-count keeps the true old number (%s / %s)" % [desk.shown_clock_tick(), was])
	desk._show_intro()
	_desk_to_day(desk, 42, 5)
	desk._begin_cases()
	was = desk.sim.clock_label(desk._file_level())
	desk._stamp("approve")
	# The look that kills right after the relabel: no "Your account: 16 CC" left beside "0.0" (simulated playtest 2026-12-23).
	var left: float = desk.sim.scores["clock"]
	desk.sim.scores["clock"] = 0.8
	desk._show_clock_note(was, GameSkin.INK, 3.0)
	desk._clock_was = was
	desk._clock_seen = 0.8
	desk._peek()
	check(desk.sim.clock_empty() and desk.shown_clock_tick() == "-" + desk.sim.clock_amount(0.8), "desk clock: a fatal look shows only its price (%s)" % desk.shown_clock_tick())
	desk._stop_empty()
	desk.sim.scores["clock"] = left
	desk._set_desk_enabled(true)
	desk._own_heart.start_loop()
	desk._update_status()
	# Two hearts at once cannot be told apart: the clerk's hushes under a price's.
	desk._heartbeat.stop()  # a flatline from that approval would still hold the voice
	check(desk._inspect_price("price"), "desk heart: a price beats")
	heart._process(0.0)
	check(is_equal_approx(heart.volume_db(), OwnHeart.HUSH_DB) and heart.looping, "desk heart: hushed under a price's heartbeat, never stopped")
	desk._heartbeat.stop()
	heart._process(0.0)
	check(is_equal_approx(heart.volume_db(), desk.sim.own_heart()["db"]), "desk heart: back at its own volume afterwards")
	# The summary of a drain death says it before Clock out, in bold, and the heart is silent.
	while desk.case_index < desk.sim.cases.size():
		if desk.sim.is_concluded(desk.sim.cases[desk.case_index]):
			desk._conclude_current()
		else:
			desk._stamp("deny")
	desk.sim.scores["clock"] = 1.0
	for large: bool in [true, false]:
		GameSettings.large_text = large
		desk._show_directive()
		await process_frame
		await process_frame
		check(desk.shown_card().contains("You will not last the night.") and desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "desk clock: the directive card warns a doomed clerk, without scrolling (large %s, %.0f of %.0f)" % [large, desk._overlay_text.get_content_height(), desk._overlay_text.size.y])
	desk._directive_chosen("comply")
	check(desk.shown_card().contains("You die at your desk.") and desk._overlay_text.text.contains("[b]You have no years left.") and not heart.looping, "desk clock: a drain death is said plainly on the summary")
	desk._show_ending()
	check(not heart.looping, "desk heart: silent under the ending")
	# The same with a living clerk, whose heart nothing else has stopped yet.
	desk._start_over()
	desk._begin_cases()
	desk._stamp("approve")
	check(heart.looping and desk.shown_clock_tick() != "" and not desk.sim.clock_empty(), "desk heart: alive, beating, mid-tick")
	desk._start_over()
	check(not heart.looping and desk.shown_clock_tick() == "", "desk heart: Start over mid-beat and mid-tick stops both")
	desk._begin_cases()
	var beating := heart.looping
	desk._show_ending()
	check(beating and not desk.sim.clock_empty() and not heart.looping, "desk heart: a living clerk's ending is silent too")
	frame.queue_free()
	await process_frame


## Panel playthrough 12-16, top issue 1: the tag of a gone citizen has its own place in the title line. It meets
## neither the title words, the window, the clerk's clock (widest number) nor the lamp, with every label it can
## carry, at both text sizes; and the ending card hides all of it.
func _test_desk_concluded_place() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	var gap := DeskWindow.FRAME * 4.0
	var labels_seen := {}
	for large: bool in [false, true]:
		GameSettings.large_text = large
		desk._apply_settings()
		for day: int in [6, 7]:
			var sim := ShiftSim.new(content, 3)
			_approve_all_to(sim, day - 1)
			desk.sim = sim
			desk._show_intro()  # starts the shift
			desk._begin_cases()
			if day == 6:  # approve-all spends Mira during shift 6, so the tag appears mid-shift
				for c: Dictionary in sim.cases:
					if not sim.is_concluded(c):
						sim.decide(c, "approve")
				desk._update_concluded_slot()
			if desk._clock.visible:
				desk._clock.text = String(content["calibration"]["clock"]["label"]).format({"n": 999})
			await process_frame
			await process_frame
			var at := "shift %d, large text %s" % [sim.day, large]
			check(sim.day == day, "concluded place: the shift under test (%s)" % at)
			check(desk._concluded_slot.visible and desk._concluded_text.text == sim.concluded_slot_line(), "concluded place: the tag shows (%s)" % at)
			check(desk._clock.visible, "concluded place: the clock shows on every shift (%s)" % at)  # MIGRATED (Direction B1.2, 2026-12-23, logged)
			labels_seen[String(desk._concluded_text.text).get_slice(":", 0)] = true
			var tag: Rect2 = desk._concluded_slot.get_global_rect()
			var title: Rect2 = desk._title.get_global_rect()
			var words_end: float = title.position.x + desk._title.get_theme_font("font").get_string_size(desk._title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, desk._title.get_theme_font_size("font_size")).x
			var win: Rect2 = desk._window.get_global_rect()
			check(tag.position.x > words_end + gap and tag.position.x >= win.end.x + gap, "concluded place: right of the title words and the window (%s: tag %s, window %s)" % [at, tag, win])
			# The clock's room is checked on both shifts, so the tag's place does not depend on the number showing.
			var wide_clock := String(content["calibration"]["clock"]["credits_label"]).format({"n": 999})  # the wider of the two labels (B1.2)
			check(desk._clock.get_theme_font("font").get_string_size(wide_clock).x >= desk._clock.get_theme_font("font").get_string_size(String(content["calibration"]["clock"]["label"]).format({"n": "99.9"})).x, "concluded place: the credits label is the wider one (%s)" % at)
			var clock_left: float = desk._clock.get_global_rect().end.x - desk._clock.get_theme_font("font").get_string_size(wide_clock, HORIZONTAL_ALIGNMENT_LEFT, -1, desk._clock.get_theme_font_size("font_size")).x
			check(tag.end.x + gap <= clock_left, "concluded place: left of even a 3-digit clock number (%s: tag %s, clock from %.0f)" % [at, tag, clock_left])
			check(not tag.intersects(desk._lamp.get_global_rect()), "concluded place: clear of the lamp (%s)" % at)
			check(tag.end.y <= desk._rules_text.get_global_rect().position.y, "concluded place: above the rules (%s: %s)" % [at, tag])
	check(labels_seen.size() == 2, "concluded place: both labels were measured (%s)" % [labels_seen.keys()])
	desk._show_ending()
	await process_frame
	await process_frame
	var card: Rect2 = desk._overlay.get_global_rect()
	var tag_end: Rect2 = desk._concluded_slot.get_global_rect()
	var radius: float = (desk._overlay.get_theme_stylebox("panel") as StyleBoxFlat).corner_radius_top_right
	check(card.encloses(tag_end) and tag_end.end.x <= card.end.x - radius and tag_end.position.x >= card.position.x + radius, "concluded place: the ending card covers the tag, away from its round corners (%s in %s)" % [tag_end, card])
	check(desk._overlay.get_parent() == desk._concluded_slot.get_parent() and desk._overlay.get_index() > desk._concluded_slot.get_index(), "concluded place: the ending card is drawn over the tag")
	GameSettings.large_text = false
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


# ---------- shutdown settle (Shutdown hang, part 3, 2026-12-11) ----------

func _test_shutdown_settle() -> void:
	var src := FileAccess.get_file_as_string("res://tests/run_tests.gd")
	# Regex, not a whitespace-exact match (code reviewer 2026-12-11): settle, then the result line, then quit().
	var re := RegEx.create_from_string("await create_timer\\(ToneVoice\\.EXIT_SETTLE_S\\)\\.timeout\\s+await _settle_objects\\(objects_before\\)[\\s\\S]*?print\\(\"%d passed, %d failed\" % \\[passed, failed\\]\\)\\s+quit\\(")
	check(re.search(src) != null,
		"shutdown: the suite waits for the object count to settle, then prints the result line, then quits")
	check(SETTLE_STABLE_CHECKS >= 3 and SETTLE_STEP_MS >= 50 and SETTLE_MAX_MS <= 30000 and SETTLE_MAX_MS / 1000.0 < SUITE_WATCHDOG_S,
		"shutdown: settle needs >= 3 quiet checks and stays well inside the watchdog")
	# Shutdown hang item (part 3), diagnosis runs 4-5 (2026-12-12): the repro tool is diagnostic only and
	# never part of the gate.
	var repro := FileAccess.get_file_as_string("res://tools/hang_repro.sh")
	check(repro.contains("tests/run_tests.gd") and repro.contains(" HANG ") and repro.contains("/proc/"),
		"shutdown: tools/hang_repro.sh runs the suite and records hangs with per-thread CPU")
	# Pin code, not comment words (QA 12-12): the sample append and the HANG count.
	check(repro.contains(">>\"$out_dir/run$1.threads.txt\"") and repro.contains("grep -c ' HANG '"),
		"shutdown: tools/hang_repro.sh samples per-thread CPU during the run (when a spinner starts)")
	# Part 6 (2026-12-12): the lock-free mixer probe runs before the settle (its stopped playback settles too).
	var probe_re := RegEx.create_from_string("await _probe_audio_mixer\\(\\)\\s+#[^\\n]*\\n\\s+#[^\\n]*\\n\\s+var objects_before")
	check(probe_re.search(src) != null,
		"shutdown: the suite probes the audio mixer lock-free, right before the settle")
	var gate := FileAccess.get_file_as_string("res://tools/test.sh")
	check(gate.contains("tests/run_tests.gd") and not gate.contains("hang_repro"),
		"shutdown: tools/test.sh runs the suite and does not call the diagnostic repro tool")


# ---------- suite watchdog (Suite hang, 2026-12-07) ----------

func _test_suite_watchdog() -> void:
	var src := FileAccess.get_file_as_string("res://tests/run_tests.gd")
	check(src.contains("_watchdog.start(SUITE_WATCHDOG_S)") and src.contains("_watchdog.note(name)"),
		"watchdog: the suite starts it and every check() feeds it the check name")
	check(SUITE_WATCHDOG_S >= 120.0 and SUITE_WATCHDOG_S <= 540.0,
		"watchdog: limit leaves room for a loaded run (>= 2 min) and fires before a 10-min outer timeout")
	# A child blocks its main thread; its 1 s watchdog must kill it with the hang line and last check name.
	var out := []
	var t0 := Time.get_ticks_msec()
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "res://tests/watchdog_child.gd"], out, true)
	var secs := (Time.get_ticks_msec() - t0) / 1000.0
	var text := "\n".join(out)
	check(code != 0 and not text.contains("WATCHDOG_CHILD_NOT_KILLED"), "watchdog: a blocked main thread is killed (exit %d after %.1f s)" % [code, secs])
	check(text.contains("SUITE HANG after 1 s; last check: watchdog child check"), "watchdog: the hang line names the last check")
	check(secs < 12.0, "watchdog: the kill comes well before the child's 15 s block ends (%.1f s)" % secs)
	await process_frame


# ---------- Small hygiene: one BBCode escape helper (Playtest #2, 2026-12-07) ----------

const BB_MARK := "[u]zq[/u]"  ## shown literally only if escaped; unescaped it would underline "zq"


## Every data string the desk puts into a BBCode RichTextLabel goes through desk._bb_escape: a marker
## planted in each source must come out LITERALLY in the label's parsed (visible) text.
func _test_bb_escape_everywhere() -> void:
	var alt := Content.load_all().duplicate(true)  # load_all is cached: never mutate it
	var sh: Dictionary = alt["shifts"]
	sh["intro_line"] = "Intro " + BB_MARK
	sh["hint_label"] = "Tip " + BB_MARK
	sh["citation_slip"]["file_label"] = "File " + BB_MARK
	for s: Dictionary in sh["shifts"]:
		for r: Dictionary in s.get("rules", []):
			r["text"] = String(r["text"]) + " " + BB_MARK
	var s1: Dictionary = sh["shifts"][0]
	s1["welcome"] = "Welcome " + BB_MARK
	s1["hints"] = ["Hint " + BB_MARK]
	var first: Array = alt["citizens"]["first_names"]
	for i in first.size():
		first[i] = String(first[i]) + BB_MARK
	for r: Dictionary in alt["requests"]["requests"]:
		r["label"] = String(r["label"]) + " Req " + BB_MARK
	for lv: Dictionary in alt["calibration"]["levels"]:
		lv["labels"]["currency"] = String(lv["labels"].get("currency", "")) + " Cur " + BB_MARK
	for d: Dictionary in alt["directives"]["directives"]:
		d["text"] = String(d["text"]) + " " + BB_MARK
	var en: Dictionary = alt["endings"]
	for e: Dictionary in en["endings"]:
		e["title"] = String(e["title"]) + " " + BB_MARK
		e["text"] = String(e["text"]) + " " + BB_MARK
	for nc: Dictionary in alt["citizens"]["named"]:  # Test contract slice 3: the named file's request note
		for rq: Dictionary in nc["requests_by_day"]:
			if rq.has("note"):
				rq["note"] = String(rq["note"]) + " Note " + BB_MARK
	en["recap"]["title"] = "Recap " + BB_MARK
	en["recap"]["files"] = String(en["recap"]["files"]) + " " + BB_MARK
	en["recap"]["directives"] = String(en["recap"]["directives"]) + " " + BB_MARK
	for f: String in en["recap"]["flag_lines"]:
		en["recap"]["flag_lines"][f] = String(en["recap"]["flag_lines"][f]) + " " + BB_MARK
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(alt, 42)
	desk._show_intro()
	await process_frame
	var card := String(desk._overlay_text.get_parsed_text())
	check(card.contains("Welcome " + BB_MARK), "bb escape: shift welcome shown literally: %s" % card)
	var rules := String(desk._rules_text.get_parsed_text())
	check(rules.contains(BB_MARK), "bb escape: rule text shown literally: %s" % rules)
	desk._begin_cases()
	await process_frame
	var file := String(desk._file_text.get_parsed_text())
	check(file.contains("Hint " + BB_MARK) and file.contains("Tip " + BB_MARK), "bb escape: hint + hint label shown literally: %s" % file)
	check(file.contains("Requests: " + String(desk.sim.cases[0]["request"]["label"])) and file.contains(" Req " + BB_MARK), "bb escape: request label shown literally: %s" % file)
	var unnamed := -1
	for i in desk.sim.cases.size():
		if not bool(desk.sim.cases[i]["named"]):
			unnamed = i
			break
	check(unnamed >= 0, "bb escape: shift 1 deals an unnamed file")
	if unnamed >= 0:
		desk.case_index = unnamed
		desk._show_case()
		await process_frame
		var nm := String(desk.sim.cases[unnamed]["name"])
		check(String(desk._file_text.get_parsed_text()).contains(nm), "bb escape: citizen name shown literally (%s)" % nm)
	var named_i := -1
	for i in desk.sim.cases.size():
		if bool(desk.sim.cases[i]["named"]) and desk.sim.request_note(desk.sim.cases[i]) != "":
			named_i = i
			break
	check(named_i >= 0, "bb escape: shift 1 deals a named file with a request note")
	if named_i >= 0:
		desk.case_index = named_i
		desk._show_case()
		await process_frame
		check(desk.shown_file().contains(" Note " + BB_MARK), "bb escape: the named file's request note shown literally: %s" % desk.shown_file())
	# The citation slip: data title/footer/file label and the sim's name/lines.
	var slip := {"title": "Cite " + BB_MARK, "name": "Name " + BB_MARK, "lines": ["Line " + BB_MARK], "footer": "Foot " + BB_MARK}
	desk._show_citation(slip, 1)
	await process_frame
	var cit := String(desk._citation_text.get_parsed_text())
	for part in ["Cite ", "Name ", "Line ", "Foot ", "File "]:
		check(cit.contains(part + BB_MARK), "bb escape: citation slip '%s' shown literally: %s" % [part, cit])
	# The shared intro line (shift 2 has no welcome and no recalibration, so the card shows it).
	_finish_shift(desk.sim)
	desk._show_intro()
	await process_frame
	check(desk.sim.day == 2 and String(desk._overlay_text.get_parsed_text()).contains("Intro " + BB_MARK), "bb escape: shared intro line shown literally (day %d)" % desk.sim.day)
	# The price inside the heartbeat link (first heartbeat shift): literal text, link still there.
	_finish_shift(desk.sim)
	while desk.sim.day < 4:
		desk.sim.start_shift()
		_finish_shift(desk.sim)
	desk._show_intro()
	desk._begin_cases()
	await process_frame
	check(desk.sim.heartbeat_active(), "bb escape: day %d has the heartbeat link" % desk.sim.day)
	check(String(desk._file_text.get_parsed_text()).contains("Cur " + BB_MARK) and String(desk._file_text.text).contains("[url=price]"), "bb escape: price inside the heartbeat link shown literally, link kept: %s" % desk._file_text.text)
	# The directive card.
	desk.case_index = desk.sim.cases.size()
	desk._show_directive()
	await process_frame
	var dtxt := String(desk._overlay_text.get_parsed_text())
	check(dtxt.contains(BB_MARK), "bb escape: directive text shown literally: %s" % dtxt)
	# The ending card: title, text, recap title, recap lines, story flag lines.
	desk.sim.flags["robot_has_code"] = true
	desk._show_ending()
	await process_frame
	var etxt := String(desk._overlay_text.get_parsed_text())
	var e: Dictionary = desk.sim.ending()
	check(etxt.contains(String(e["title"])) and etxt.contains(String(e["text"])), "bb escape: ending title + text shown literally: %s" % etxt)
	check(etxt.contains("Recap " + BB_MARK), "bb escape: recap title shown literally")
	check(etxt.count(BB_MARK) >= 6, "bb escape: recap files + directives + flag line shown literally (%d markers)" % etxt.count(BB_MARK))
	# One helper: no second inline "[" escape in desk.gd (does not by itself catch a new unescaped site).
	var src := FileAccess.get_file_as_string("res://scripts/ui/desk.gd")
	check(src.count(".replace(\"[\", \"[lb]\")") == 1, "bb escape: desk.gd has exactly one '[' escape (in _bb_escape)")
	desk.queue_free()
	await process_frame


# ---------- Ending roll call, slice 1 (Playtest #2) ----------

func _test_roll_call_sim() -> void:
	var rc: Dictionary = content["endings"]["roll_call"]
	var truth: Dictionary = content["calibration"]["levels"][-1]["labels"]
	var cur := String(truth["currency"])
	var dead := String(truth["retired"])
	var mira_name := ""
	for n: Dictionary in content["citizens"]["named"]:
		if n["id"] == "mira":
			mira_name = String(n["name"])
	# Approve-all: one line per approved unnamed file, in stamp order, years taken and true status.
	var aa := play(9, "approve_all", _all("refuse"), true)
	var r := aa.roll_call()
	var want: Array[String] = []
	var deaths := 0
	var ok := true
	# INTENT CHANGE (Second named citizen 2b-ii, 2026-12-15, allowed by the 12-14 panel): the rows come from _roll_rows:
	# still one per approved unnamed file, except that all approvals of one cameo id (Nell Lark) share one row (years
	# summed, status from her latest). Same exact comparisons on every row.
	for row: Dictionary in _roll_rows(aa):
		var h: Dictionary = row["last"]
		var line: String = r["lines"][want.size()] if want.size() < r["lines"].size() else ""
		want.append(line)
		var shown := _roll_name(aa, h)  # 2c-ii migration (logged): a repeated name carries its district
		ok = ok and _check_soft(line.begins_with(shown + "  -  ") and line.contains("  -  %.1f %s taken" % [float(row["spent"]), cur]), "roll call: line for %s shows the years taken: %s" % [h["name"], line])
		ok = ok and _check_soft(line.ends_with("  -  " + dead) == bool(h["killed"]), "roll call: %s reads %s exactly when the approval killed: %s" % [h["name"], dead, line])
		if bool(h["killed"]):
			deaths += 1
		else:
			ok = ok and _check_soft(line.ends_with("  -  %.1f left" % float(h["years_after"])), "roll call: a living name shows the years left: %s" % line)
	check(ok, "roll call (approve-all): every approved unnamed file, in stamp order, years taken + true status")
	check(r["lines"].size() == want.size() and want.size() > 20, "roll call: one line per approved unnamed file, a cameo's on one (%d)" % want.size())
	# An unnamed death (rarer: not every seed has one) reads Dead in the truth label.
	var found := false
	for sd in 40:
		var s2 := play(sd, "approve_all", _all("refuse"), true)
		var lines2: Array = s2.roll_call()["lines"]
		var k := 0
		for h: Dictionary in s2.history:
			if h["verdict"] == "approve" and not h["named"]:
				if bool(h["killed"]):
					# INTENT CHANGE (Ending polish (c), 2026-12-09): the narrative's dead line adds "taken".
					found = String(lines2[k]) == "%s  -  %.1f %s taken  -  %s" % [h["name"], float(h["years_before"]), cur, dead]
					break
				k += 1
		if found:
			break
	check(found, "roll call: an unnamed citizen killed by an approval reads '<name>  -  <all their years> %s taken  -  %s'" % [cur, dead])
	# INTENT CHANGE (Ending card words (c), 2026-12-10, allowed by the item): the title is still from data, but
	# roll_call.title_none when no stranger died (this seed kills none), roll_call.title otherwise.
	var want_title := String(rc["title"]) if (r["dead"] as Array).has(true) else String(rc["title_none"])
	check(String(r["title"]) == want_title, "roll call: title from data/endings.json roll_call (title_none when no stranger died)")
	check(r["named"].size() == content["citizens"]["named"].size() and String(r["named"][-1]) == "%s  -  %.1f %s taken  -  %s" % [mira_name, _named_start(content, "mira"), cur, dead], "roll call: Mira last, every year spent, %s: %s" % [dead, r["named"]])
	var braces := true
	for line: String in r["lines"] + r["named"]:
		braces = braces and not line.contains("{") and not line.contains("}")
	check(braces, "roll call: every {placeholder} filled")
	# Truth labels from the start: a run that ends early still says Years of Life / Dead.
	var early := ShiftSim.new(content, 4)
	early.start_shift()
	for c in early.cases:
		early.decide(c, "approve")
	var er := early.roll_call()
	check(early.calibration_id() != String(content["calibration"]["levels"][-1]["id"]) and not er["lines"].is_empty() and String(er["lines"][0]).contains(cur), "roll call: shown in the truth labels on day 1 too")
	# Nobody approved: no unnamed lines; Mira kept every year.
	var none := ShiftSim.new(content, 4)
	none.start_shift()
	for c in none.cases:
		none.decide(c, "deny")
	var nr := none.roll_call()
	check(nr["lines"].is_empty() and String(nr["named"][0]) == "%s  -  0.0 %s taken  -  %.1f left" % [mira_name, cur, _named_start(content, "mira")], "roll call: deny everything -> no names, Mira keeps her years: %s" % nr["named"])
	# Concluded files (her file after her death) never add a line; she is counted once, in named.
	var concluded := 0
	for h: Dictionary in aa.history:
		if h["verdict"] == "concluded":
			concluded += 1
	var mira_lines := 0
	for line: String in r["lines"]:
		if line.begins_with(mira_name):
			mira_lines += 1
	check(concluded > 0 and mira_lines == 0, "roll call: Mira never in the unnamed list (%d concluded files)" % concluded)
	check(play(9, "approve_all", _all("refuse"), true).roll_call() == r, "roll call is deterministic for a seed")
	var bare := content.duplicate(true)
	bare["endings"].erase("roll_call")
	var b := ShiftSim.new(bare, 5)
	b.start_shift()
	check(b.roll_call().is_empty(), "no roll_call block in data -> no roll call")


## The name a roll-call line shows for a history entry: bare, or "{name} of District {district}"
## (roll_call.same_name) when that name was approved more than once this run (independent of the sim code).
## A second file with the same name AND district adds " (2)" (then " (3)"), so two people never read as one.
## A cameo's files (Nell Lark) are one person on one line: always her bare name, and never counted for others.
func _roll_name(sim: ShiftSim, h: Dictionary) -> String:
	if String(h["cameo"]) != "":
		return String(h["name"])
	var n := 0
	var nth := 0  # same name AND district, up to and including this entry
	var reached := false
	for o: Dictionary in sim.history:
		if o["verdict"] == "approve" and not o["named"] and String(o["cameo"]) == "" and o["name"] == h["name"]:
			n += 1
			if not reached and int(o["district"]) == int(h["district"]):
				nth += 1
			reached = reached or is_same(o, h)
	if n < 2:
		return String(h["name"])
	return "%s of District %d%s" % [h["name"], int(h["district"]), (" (%d)" % nth) if nth > 1 else ""]


func _named_start(c: Dictionary, id: String) -> float:
	for n: Dictionary in c["citizens"]["named"]:
		if n["id"] == id:
			return float(n["years_left"])
	return 0.0


func _test_desk_roll_call() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	var view: Vector2 = desk.size
	check(view == Vector2(1280, 720), "roll call test runs at a true 1280x720 desk")
	# Approve-all, the longest roll call; a planted marker on one name must show literally.
	var sim := play(9, "approve_all", _all("refuse"), true)
	# Ending polish (b): only dead names are shown, so the marker goes on a dead one (one is killed if none is).
	for h: Dictionary in sim.history:
		if h["verdict"] == "approve" and not h["named"]:
			h["name"] = String(h["name"]) + BB_MARK
			h["years_after"] = 0.0
			break
	desk.sim = sim
	desk._show_ending()
	await process_frame
	await process_frame
	var r := sim.roll_call()
	var ov: Control = desk._overlay
	check(is_equal_approx(ov.size.x, view.x - 2.0 * desk.MARGIN) and is_equal_approx(ov.size.y, view.y - 2.0 * desk.MARGIN), "ending: its own full-screen card, not overflowing (%s in %s)" % [ov.size, view])
	# INTENT CHANGE (Test contract slice 6, 2026-12-11, allowed by the item): was _roll_text/_roll_named.visible; now the
	# displayed text through the contract (visible AND non-empty: stricter), and the list read below is the displayed one.
	check(desk.shown_roll_call() != "" and desk.shown_roll_named() != "", "ending: roll call shown")
	var parsed: String = desk.shown_roll_call()
	# INTENT CHANGE (Ending polish (b), 2026-12-09, allowed by the item): was "the roll call shows its title and
	# every approved name"; now every DEAD name in full, no living name, and the living as one count line.
	var all_in := parsed.contains(String(r["title"]))
	var n_living := 0
	for i in r["lines"].size():
		var line := String(r["lines"][i])
		if bool(r["dead"][i]):
			all_in = all_in and _check_soft(parsed.contains(line), "ending roll call shows the dead: %s" % line)
		else:
			n_living += 1
			all_in = all_in and _check_soft(not parsed.contains(line), "ending roll call does not name the living: %s" % line)
	var others_line := String(content["endings"]["roll_call"]["others"]).replace("{n}", str(n_living))
	check(n_living > 0 and r["dead"].has(true), "roll call test: approve-all has living and dead names (%d living)" % n_living)
	check(all_in and parsed.contains(others_line) and desk._reveal_living == n_living, "ending: the roll call shows its title, every dead name in full, no living name, and '%s'" % others_line)
	check(parsed.contains(BB_MARK), "ending: roll call names shown literally (escaped)")
	# INTENT CHANGE (Test contract slice 6, 2026-12-11, allowed by the item): was _roll_named.get_parsed_text(); same text, "" if hidden.
	var named: String = desk.shown_roll_named()
	check(parsed != "" and named.contains(String(r["named"][-1])) and not parsed.contains(String(r["named"][-1])), "ending: Mira's line on its own, after the list: %s" % named)
	check(desk._roll_text.position.y < desk._roll_named.position.y and desk._roll_named.position.y < desk._overlay_text.position.y, "ending: roll call, then Mira, then the ending text")
	check(desk._roll_named.get_content_height() <= desk._roll_named.size.y + 1.0, "ending: Mira's line is never cut")
	check(String(desk._overlay_text.get_parsed_text()).contains(String(sim.ending()["title"])), "ending: the ending text still shows under the roll call")
	# The longest roll call now: every approved name dead (only the dead are listed since Ending polish (b)).
	for h: Dictionary in sim.history:
		if h["verdict"] == "approve" and not h["named"]:
			h["years_after"] = 0.0
	desk._show_ending()
	await process_frame
	await process_frame
	r = sim.roll_call()
	var all_listed: bool = not r["dead"].has(false)
	for line: String in r["lines"]:
		# INTENT CHANGE (Test contract slice 6, 2026-12-11, allowed by the item): was _roll_text.get_parsed_text(); same text, "" if hidden (stricter).
		all_listed = all_listed and _check_soft(desk.shown_roll_call().contains(line), "all-dead roll call lists: %s" % line)
	check(all_listed, "roll call test: every approved name dead and listed (%d)" % r["lines"].size())
	# get_line_count sees the whole table as one line, so also compare the height with the same count of short names.
	var real_h: float = desk._roll_text.get_content_height()
	var short_rc := r.duplicate(true)
	for i in short_rc["lines"].size():
		short_rc["lines"][i] = "A B"
	desk._show_roll_call(short_rc)
	await process_frame
	await process_frame
	check(is_equal_approx(real_h, desk._roll_text.get_content_height()), "ending: no roll call name wraps (%.0f px vs %.0f px with short names)" % [real_h, desk._roll_text.get_content_height()])
	desk._show_ending()
	await process_frame
	await process_frame
	var rows := ceili(r["lines"].size() / float(desk.ROLL_COLUMNS))
	check(desk._roll_text.size.y >= desk.ROLL_MIN_H, "ending: the roll call keeps at least %d px" % desk.ROLL_MIN_H)
	check(desk._roll_text.get_line_count() <= rows + 2, "ending: no roll call name wraps (%d lines for %d rows)" % [desk._roll_text.get_line_count(), rows])
	# Too long to show at once: it rolls up by itself to its last row (end credits), after a pause.
	var bar: VScrollBar = desk._roll_text.get_v_scroll_bar()
	check(bar.max_value > bar.page and is_zero_approx(bar.value) and desk._roll_tween != null and desk._roll_tween.is_valid(), "ending: a long roll call starts at the top and has its roll-up pending")
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	desk._roll_text.gui_input.emit(wheel)
	check(not desk._roll_tween.is_valid(), "ending: the player scrolling the roll call stops the roll-up")
	desk._roll_up()
	desk._roll_tween.custom_step(1000.0)
	check(is_equal_approx(bar.value, bar.max_value - bar.page), "ending: the roll call rolls up to its last row (%.0f of %.0f)" % [bar.value, bar.max_value - bar.page])
	# Roll call reveal scroll (QA 12-09): the table is one line, so each revealed dead name scrolls by ROW;
	# names past the fold come into view as they are read, never only at the roll-up; no needless scroll.
	desk._roll_user_scrolled = false  # the wheel test above scrolled it
	bar.value = 0.0
	desk._reveal_dead_name(0)
	check(is_zero_approx(bar.value), "ending reveal: the first dead name does not scroll the list")
	var n_dead: int = desk._reveal_marks.size()
	var t_line: int = desk._roll_text.get_character_line(desk._reveal_marks[0] - 1)
	var row_px: float = desk._roll_text.get_line_height(t_line) / float(ceili(n_dead / float(desk.ROLL_COLUMNS)))
	var t_top: float = desk._roll_text.get_line_offset(t_line)
	var in_view := true
	var scrolled := false
	for i in n_dead:
		desk._reveal_dead_name(i)
		var r_top := t_top + floori(i / float(desk.ROLL_COLUMNS)) * row_px
		scrolled = scrolled or bar.value > 0.0
		in_view = in_view and _check_soft(r_top >= bar.value - 1.0 and r_top + row_px <= bar.value + bar.page + 1.0, "ending reveal: dead name %d of %d is in view when revealed (row %.0f-%.0f, view %.0f-%.0f)" % [i + 1, n_dead, r_top, r_top + row_px, bar.value, bar.value + bar.page])
	check(in_view and scrolled, "ending reveal: a long all-dead roll call scrolls row by row so every name is seen as it is revealed (%d names)" % n_dead)
	check(bar.value >= bar.max_value - bar.page - row_px, "ending reveal: the last dead name leaves the list at its last row (%.0f of %.0f)" % [bar.value, bar.max_value - bar.page])
	# A player who scrolls back up to reread is never pulled down by the next beat (QA 12-09).
	desk._roll_user_scrolled = true
	bar.value = 0.0
	desk._reveal_dead_name(n_dead - 1)
	check(is_zero_approx(bar.value), "ending reveal: after the player scrolls, a revealed name does not move the view")
	desk._roll_user_scrolled = false
	desk._roll_text.visible_characters = -1
	desk._heartbeat.stop()
	check(desk._roll_named.get_global_rect().end.y <= desk._overlay_text.get_global_rect().position.y and desk._overlay_text.get_global_rect().end.y <= desk._overlay_buttons.get_global_rect().position.y, "ending: Mira's line and the ending text never overlap")
	# Worst case at 1280x720: every ending, Mira gone, both story-flag lines, approve-all names: nothing off the card.
	var worst := true
	for e: Dictionary in content["endings"]["endings"]:
		var s3 := play(9, "approve_all", _all("refuse"), true)
		for h: Dictionary in s3.history:  # every name dead: the longest list the card can show (Ending polish (b))
			if h["verdict"] == "approve" and not h["named"]:
				h["years_after"] = 0.0
		s3.flags = {}
		for f: String in content["endings"]["recap"]["flag_lines"]:
			s3.flags[f] = true
		for cond: Dictionary in e["conditions"]:
			if cond.has("flag"):
				s3.flags[cond["flag"]] = true
			else:
				s3.scores[cond["score"]] = int(cond["value"]) + (1 if String(cond["op"]).begins_with(">") else -1)
		if (e["conditions"] as Array).is_empty():  # MIGRATED setup (Honest fallbacks 12-09, logged): the fallback now needs compliance >= 0 (Rubber Stamp takes < 0); assertion unchanged
			s3.scores["compliance"] = 0
		desk.sim = s3
		desk._show_ending()
		await process_frame
		await process_frame
		worst = worst and _check_soft(s3.ending()["id"] == e["id"] and desk._overlay.get_combined_minimum_size().y <= view.y - 2.0 * desk.MARGIN and is_equal_approx(desk._overlay.size.y, view.y - 2.0 * desk.MARGIN), "ending %s worst case: the card stays on screen (min %.0f)" % [e["id"], desk._overlay.get_combined_minimum_size().y])
		worst = worst and _check_soft(desk._roll_text.size.y >= desk.ROLL_MIN_H and desk._overlay_text.get_content_height() <= desk._overlay_text.size.y + 1.0, "ending %s worst case: roll call %.0f px, ending text not cut" % [e["id"], desk._roll_text.size.y])
	check(worst, "every ending, Mira gone, both flag lines, a long roll call: fits the full-screen card at 1280x720")
	# Start over: the next card is the centred one again, no roll call.
	_skip_reveal(desk)  # Ending polish (a)
	check(desk.handle_key(KEY_ENTER), "ending: Enter starts over")
	await process_frame
	check(is_equal_approx(desk._overlay.offset_right - desk._overlay.offset_left, desk.OVERLAY_SIZE.x) and is_equal_approx(desk._overlay.offset_bottom - desk._overlay.offset_top, desk.OVERLAY_SIZE.y) and desk._overlay.anchor_left == 0.5, "Start over: the intro card is the centred card again")
	check(not desk._roll_text.visible and not desk._roll_named.visible and String(desk._roll_text.text) == "", "Start over: no roll call on the intro card")
	check(not desk._overlay_text.fit_content and desk._overlay_text.size_flags_vertical == Control.SIZE_EXPAND_FILL and desk._overlay_text.get_content_height() <= desk._overlay_text.size.y, "Start over: the intro card's text fills the card again and fits")
	check(desk._roll_tween == null or not desk._roll_tween.is_valid(), "Start over: the roll-up is stopped")
	# Nobody approved: the title, no names, Mira with all her years.
	var none := ShiftSim.new(content, 4)
	none.start_shift()
	for c in none.cases:
		none.decide(c, "deny")
	desk.sim = none
	desk._show_ending()
	await process_frame
	# INTENT CHANGE (Test contract slice 6, 2026-12-11, allowed by the item): Mira half was _roll_named.get_parsed_text() (same text, "" if
	# hidden: stricter); the "[table" half stays RAW on purpose (it checks the markup itself).
	check(desk.shown_roll_named().contains(String(none.roll_call()["named"][0])) and not String(desk._roll_text.text).contains("[table"), "ending: nobody approved -> no table, Mira keeps her years")
	desk._show_summary()
	check(not desk._roll_text.visible and desk._overlay.anchor_left == 0.5, "a summary after an ending card is the centred card, no roll call")
	frame.queue_free()
	await process_frame


## Ending roll call slice 2: one payoff line per answered directive (data/endings.json roll_call.payoffs).
func _test_payoffs_sim() -> void:
	var payoffs: Dictionary = content["endings"]["roll_call"]["payoffs"]
	var data_ok := not payoffs.is_empty()
	for did: String in payoffs:
		var d := Content.directive_by_id(content, did)
		data_ok = data_ok and _check_soft(not d.is_empty(), "payoffs: directive %s exists" % did)
		for o: Dictionary in d.get("options", []):
			var line := String(payoffs[did].get(String(o["id"]), ""))
			data_ok = data_ok and _check_soft(line != "", "payoffs: %s/%s has a line (every option of a paid-off directive)" % [did, o["id"]])
			data_ok = data_ok and _check_soft(line.length() <= 90, "payoffs: %s/%s is short (%d chars)" % [did, o["id"], line.length()])
		for oid: String in payoffs[did]:
			var found := false
			for o: Dictionary in d.get("options", []):
				found = found or String(o["id"]) == oid
			data_ok = data_ok and _check_soft(found, "payoffs: %s/%s is a real option" % [did, oid])
	check(data_ok, "payoffs: every line belongs to a real directive option, and every option of those directives has one")
	check(not payoffs.has("d_broadcast_offer") and not payoffs.has("d_final"), "payoffs: the vent code and the final choice keep their own flag lines / ending (no repeat)")
	# A full run: one line per answered directive with a payoff, in the order answered, placeholders filled.
	for choice in ["comply", "refuse", "fudge"]:
		var sim := play(3, "rules", _all(choice), false)
		var want: Array[String] = []
		for dl: Dictionary in sim.directive_log:
			if payoffs.has(dl["directive"]):
				want.append(String(payoffs[dl["directive"]][dl["option"]]))
		var got := sim.payoff_lines()
		check(got == want and got.size() == payoffs.size(), "payoffs (%s every day): %d lines in the order answered" % [choice, got.size()])
		check(sim.roll_call()["payoffs"] == got, "payoffs (%s): carried in roll_call()" % choice)
		var filled := true
		for line: String in got:
			filled = filled and not line.contains("{") and not line.contains("}")
		check(filled, "payoffs (%s): every {placeholder} filled" % choice)
	var comply := play(3, "rules", _all("comply"), false).payoff_lines()
	check(comply.has(String(payoffs["d_rebalance"]["comply"])), "payoffs: authorising the transfer names the daughter: %s" % String(payoffs["d_rebalance"]["comply"]))
	# Story names in payoffs are never a generated citizen's name (QA 12-07: "Sofi Stan" could be dealt).
	var clash := ""
	for did: String in payoffs:
		for oid: String in payoffs[did]:
			for fn: String in content["citizens"]["first_names"]:
				for ln: String in content["citizens"]["last_names"]:
					if String(payoffs[did][oid]).contains("%s %s" % [fn, ln]):
						clash = "%s %s" % [fn, ln]
	check(clash == "", "payoffs: no payoff line names a citizen the generator can deal (%s)" % clash)
	# Mixed choices follow each day's own answer.
	var mixed: Array = _all("comply")
	mixed[2] = "refuse"
	var ms := play(3, "rules", mixed, false)
	check(ms.payoff_lines().has(String(payoffs["d_rebalance"]["refuse"])) and not ms.payoff_lines().has(String(payoffs["d_rebalance"]["comply"])), "payoffs: each directive's line follows that day's answer")
	# Nothing answered yet, or no payoffs block: no lines.
	var fresh := ShiftSim.new(content, 4)
	fresh.start_shift()
	check(fresh.payoff_lines().is_empty() and fresh.roll_call()["payoffs"].is_empty(), "payoffs: no directive answered -> no lines")
	var bare := content.duplicate(true)
	bare["endings"]["roll_call"].erase("payoffs")
	var b := ShiftSim.new(bare, 3)
	b.start_shift()
	b.choose_directive("comply")
	check(b.payoff_lines().is_empty(), "payoffs: no payoffs block in data -> no lines")


## Direction B1.7: every answer gets a reply (data/directives.json `reply`), but the last one: the ending answers it.
func _test_directive_replies_sim() -> void:
	var payoffs: Dictionary = content["endings"]["roll_call"]["payoffs"]
	var flag_lines: Dictionary = content["endings"]["recap"]["flag_lines"]
	var data_ok := true
	var words_ok := true
	var seen := {}
	for day in range(1, SLICE_DAYS + 1):
		var sh := Content.shift_for_day(content, day)
		var d := Content.directive_by_id(content, String(sh["directive"]))
		for o: Dictionary in d["options"]:
			var what := "replies: %s/%s" % [d["id"], o["id"]]
			var line := String(o.get("reply", ""))
			if day == SLICE_DAYS:
				data_ok = _check_soft(not o.has("reply"), what + " has none (the ending answers it)") and data_ok
				continue
			data_ok = _check_soft(line != "" and line.length() <= 90 and not line.contains("{") and not seen.has(line), what + " has its own line, short, no placeholder (%d chars)" % line.length()) and data_ok
			seen[line] = true
			# The same card may say "You do not get up from your desk" (an emptied clock): no reply sends the clerk away.
			words_ok = _check_soft(not line.contains("You go home") and not line.contains("You leave"), what + " holds for a clerk who dies at the desk") and words_ok
			data_ok = _check_soft(line != String(payoffs.get(d["id"], {}).get(o["id"], "")) and not flag_lines.values().has(line), what + " does not say the ending's line early") and data_ok
			if String(sh["calibration"]) in ["none", "retired"]:
				for bad: String in ["year", "dead", "death", "die", "dying", "life", "lives"]:
					words_ok = _check_soft(RegEx.create_from_string("\\b" + bad).search(line.to_lower()) == null, what + " gives nothing away ('%s')" % bad) and words_ok
	check(data_ok and seen.size() == (SLICE_DAYS - 1) * 3, "replies: every answer before the last shift has its own short line (%d)" % seen.size())
	check(words_ok, "replies: no years or death words before the reveal, and none sends a dying clerk home")
	# The archive speaks shift 4's own word for a clerk who is gone.
	var archive := String(Content.directive_by_id(content, "d_overtime")["options"][2]["reply"])
	check(archive.contains("Status: %s." % Content.labels_for(content, String(Content.shift_for_day(content, 4)["calibration"]))["retired"]), "replies: the archive uses that shift's label (%s)" % archive)
	for choice: String in ["comply", "refuse", "fudge"]:
		var sim := ShiftSim.new(content, 3)
		check(sim.directive_reply() == "", "replies (%s): none before the first shift" % choice)
		var ok := true
		for day in range(1, SLICE_DAYS + 1):
			sim.start_shift()
			_keep_clerk_alive(sim)
			ok = _check_soft(sim.directive_reply() == "", "replies (%s): shift %d opens without yesterday's" % [choice, day]) and ok
			var o := sim.choose_directive(choice)
			var state := sim.rng.state
			var scores := sim.scores.duplicate()
			ok = _check_soft(sim.directive_reply() == String(o.get("reply", "")) and (sim.directive_reply() != "") == (day < SLICE_DAYS), "replies (%s): shift %d answers the option chosen" % [choice, day]) and ok
			ok = _check_soft(sim.rng.state == state and sim.scores == scores, "replies (%s): asking changes nothing" % choice) and ok
			sim.end_shift()
			ok = _check_soft(sim.directive_reply() == String(o.get("reply", "")), "replies (%s): still there once shift %d has ended" % [choice, day]) and ok
		check(ok, "replies (%s): each shift's answer gets its own reply, for that shift only" % choice)


## The reply on the real summary: every answer, both text sizes, with the fullest card around it (a cited stranger with
## the longest name, a look paid, Mira's most worn line), the clerk alive or with an emptied clock; gone on Start over.
func _test_desk_directive_replies() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	var alt := content.duplicate(true)
	alt["directives"]["directives"][0]["options"][0]["reply"] += BB_MARK
	var was_large: bool = GameSettings.large_text
	var shown_ok := true
	var fits := true
	var cards := 0
	var with_nell := 0
	for choice: String in ["comply", "refuse", "fudge"]:
		for empty: bool in [false, true]:
			var sim := ShiftSim.new(alt, 77)
			desk.sim = sim
			for day in range(1, SLICE_DAYS + 1):
				sim.start_shift()
				sim.scores["clock"] = 9.0
				sim.shift_start_clock = 9.0
				sim.named_years["mira"] = 0.01
				sim.peek_glass()
				for c: Dictionary in sim.cases:
					var correct := Rules.correct_verdict(c, sim.shift["rules"])
					# Nell denied (her own line on the card), everyone else stamped wrongly.
					sim.decide(c, "deny" if String(c.get("cameo", "")) != "" else ("approve" if bool(c["named"]) or correct == "deny" else "deny"))
				for h: Dictionary in sim.history:
					if not bool(h["named"]):
						h["name"] = _longest_stranger_name()
				if empty:
					sim.scores["clock"] = 0.5
				desk._show_directive()
				desk.finish_typing()
				desk._directive_chosen(choice)
				var what := "replies (desk): shift %d, %s%s" % [day, choice, ", clock empty" if empty else ""]
				check(sim.clock_empty() == empty, what + ": the clock is as set up")
				for large: bool in [false, true]:
					GameSettings.large_text = large
					desk._apply_settings()
					for i in 3:
						await process_frame
					var txt: String = desk.shown_card()
					var reply := sim.directive_reply()
					if day < SLICE_DAYS:
						var at := txt.find(reply)
						shown_ok = _check_soft(reply != "" and at > txt.find(sim.cited_summary_line()) and sim.cited_summary_line() != "" and at < txt.find(sim.clock_summary_lines()[0]) and txt.count(reply) == 1, what + ": the reply shows once, between the cited name and the pay") and shown_ok
					else:
						shown_ok = _check_soft(reply == "" and not txt.contains("\n\n\n"), what + ": no reply, no gap") and shown_ok
					fits = _large_card_ok(desk, "summary") and fits
					cards += 1
					with_nell += 0 if sim.cameo_summary_lines().is_empty() else 1
	check(with_nell > 0, "replies (desk): some of those cards carry Nell Lark's line too (%d)" % with_nell)
	check(shown_ok, "replies (desk): every answer's reply is on the end-of-shift card, above the clerk's pay")
	check(fits and cards == SLICE_DAYS * 12, "replies (desk): the fullest end-of-shift card fits at both text sizes, an emptied clock included (%d cards)" % cards)
	GameSettings.large_text = was_large
	desk._apply_settings()
	desk._start_over()
	check(desk.sim.day == 1 and desk.sim.directive_reply() == "", "replies (desk): Start over clears the reply")
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	frame.queue_free()
	await process_frame


func _test_desk_payoffs() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	var view: Vector2 = desk.size
	# Worst case: approve-all (longest list), Mira gone, both flag lines, and each directive's LONGEST payoff.
	var alt := content.duplicate(true)
	var payoffs: Dictionary = alt["endings"]["roll_call"]["payoffs"]
	var first := true
	for did: String in payoffs:
		var longest := ""
		for oid: String in payoffs[did]:
			if String(payoffs[did][oid]).length() > longest.length():
				longest = String(payoffs[did][oid])
		for oid: String in payoffs[did]:
			payoffs[did][oid] = longest + (BB_MARK if first else "")
		first = false
	var sim := ShiftSim.new(alt, 9)
	for d in SLICE_DAYS:
		sim.start_shift()
		for c in sim.cases:
			if sim.is_concluded(c):
				sim.conclude(c)
			else:
				sim.decide(c, "approve")
		sim.choose_directive("refuse")
		sim.end_shift()
	for f: String in alt["endings"]["recap"]["flag_lines"]:
		sim.flags[f] = true
	for h: Dictionary in sim.history:  # every name dead: the longest list the card shows since Ending polish (b)
		if h["verdict"] == "approve" and not h["named"]:
			h["years_after"] = 0.0
	var lines := sim.payoff_lines()
	check(lines.size() == payoffs.size(), "desk payoffs: worst-case run has %d payoff lines" % lines.size())
	desk.sim = sim
	desk._show_ending()
	await process_frame
	await process_frame
	var p: RichTextLabel = desk._roll_payoff
	var parsed := String(p.get_parsed_text())
	var all_in := p.visible
	for line: String in lines:
		all_in = all_in and _check_soft(parsed.contains(line), "ending payoffs show: %s" % line)
	check(all_in, "ending: every directive payoff shown")
	check(parsed.contains(BB_MARK), "ending: payoff lines shown literally (escaped)")
	check(p.get_line_count() == lines.size(), "ending: no payoff line wraps at 1280x720 (%d lines for %d payoffs)" % [p.get_line_count(), lines.size()])
	check(p.get_content_height() <= p.size.y + 1.0, "ending: payoff lines never cut")
	check(desk._roll_text.position.y < p.position.y and p.position.y < desk._roll_named.position.y, "ending: the list, then the payoffs, then Mira")
	check(not parsed.contains(String(sim.roll_call()["named"][-1])), "ending: Mira's line is not among the payoffs")
	check(desk._overlay.get_combined_minimum_size().y <= view.y - 2.0 * desk.MARGIN and is_equal_approx(desk._overlay.size.y, view.y - 2.0 * desk.MARGIN) and desk._roll_text.size.y >= desk.ROLL_MIN_H, "ending worst case with payoffs: the card stays on screen, roll call keeps %d px" % desk.ROLL_MIN_H)
	check(desk._overlay_text.get_content_height() <= desk._overlay_text.size.y + 1.0 and desk._overlay_text.get_global_rect().end.y <= desk._overlay_buttons.get_global_rect().position.y, "ending worst case with payoffs: ending text not cut, above the buttons")
	# No directive answered: no payoff label at all.
	var none := ShiftSim.new(content, 4)
	none.start_shift()
	for c in none.cases:
		none.decide(c, "deny")
	desk.sim = none
	desk._show_ending()
	await process_frame
	check(not desk._roll_payoff.visible and String(desk._roll_payoff.text) == "", "ending: no directive answered -> no payoff lines")
	# Start over: gone with the rest of the roll call.
	desk.sim = sim
	desk._show_ending()
	await process_frame
	_skip_reveal(desk)  # Ending polish (a)
	check(desk.handle_key(KEY_ENTER), "ending: Enter starts over")
	await process_frame
	check(not desk._roll_payoff.visible and String(desk._roll_payoff.text) == "", "Start over: no payoff lines on the intro card")
	desk.sim = sim
	desk._show_ending()
	await process_frame
	desk._show_summary()
	check(not desk._roll_payoff.visible and String(desk._roll_payoff.text) == "", "a summary after an ending card shows no payoff lines")
	frame.queue_free()
	await process_frame


## WCAG contrast ratio between two opaque colours (sRGB -> linear relative luminance).
func _contrast(a: Color, b: Color) -> float:
	var lum := func(c: Color) -> float:
		var ch := func(v: float) -> float:
			return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)
		return 0.2126 * ch.call(c.r) + 0.7152 * ch.call(c.g) + 0.0722 * ch.call(c.b)
	var la: float = lum.call(a)
	var lb: float = lum.call(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## Backlog "Ending roll call, slice 2b": the final sky (pure parts).
func _test_ending_sky_pure() -> void:
	var desk_script: GDScript = load("res://scripts/ui/desk.gd")
	var consts := desk_script.get_script_constant_map()
	var smog_col: Color = consts["C_SMOG"]
	var bg: Color = consts["C_BG"]
	check(EndingSky.sky_colour(0.0, smog_col).is_equal_approx(EndingSky.SKY_CLEAN) and EndingSky.sky_colour(1.0, smog_col).is_equal_approx(smog_col) and EndingSky.sky_colour(2.0, smog_col).is_equal_approx(smog_col), "final sky: clear at 0 smog, the smog colour at full (clamped)")
	# Readable over the sky at its strongest, at any smog: the roll call (C_RECAP) and the ink (C_INK).
	var worst := 99.0
	for i in 11:
		var top := EndingSky.top_colour(i / 10.0, smog_col, bg)
		worst = minf(worst, minf(_contrast(top, consts["C_RECAP"]), _contrast(top, consts["C_INK"])))
	check(worst >= 4.5, "final sky: text over its strongest tint keeps WCAG contrast >= 4.5 (worst %.2f)" % worst)
	# Wordless and visible: the clean and the smoggy top differ clearly from each other.
	var clean := EndingSky.top_colour(0.0, smog_col, bg)
	var dirty := EndingSky.top_colour(1.0, smog_col, bg)
	check(absf(clean.b - dirty.b) + absf(clean.r - dirty.r) + absf(clean.g - dirty.g) > 0.15, "final sky: clean and smoggy skies look different (%s vs %s)" % [clean.to_html(false), dirty.to_html(false)])
	# The sun: there in clean air, lower in the margin as smog rises, gone at full smog; never below the margin.
	var sz := Vector2(1232, 672)
	var margin: float = consts["MARGIN"] - consts["OVERLAY_BORDER"]
	var prev := INF
	var sun_ok := true
	for i in 11:
		var shapes := EndingSky.sky_shapes(i / 10.0, smog_col, sz)
		check(shapes[0]["name"] == "sky" and shapes[0]["points"].size() == shapes[0]["colors"].size(), "final sky: sky shape at smog %.1f" % (i / 10.0))
		var low := 0.0
		for sh: Dictionary in shapes:
			if sh["name"] == "sun":
				for pt: Vector2 in sh["points"]:
					low = maxf(low, pt.y)
					sun_ok = sun_ok and pt.y >= 0.0 and pt.y <= margin
		sun_ok = sun_ok and low <= prev + 0.001
		prev = low
	check(sun_ok, "final sky: the sun stays inside the card's top margin (<= %.0f px) and sinks as smog rises" % margin)
	var has_sun := func(s: float) -> bool:
		return EndingSky.sky_shapes(s, smog_col, sz).any(func(sh: Dictionary) -> bool: return sh["name"] == "sun")
	check(has_sun.call(0.0) and not has_sun.call(1.0) and not has_sun.call(EndingSky.SUN_HIDDEN_AT), "final sky: a sun in clean air, none in full smog")
	check(EndingSky.sky_shapes(0.0, smog_col, Vector2.ZERO).is_empty(), "final sky: nothing to draw at zero size")
	# Every shape can be drawn (draw_polygon fails silently on a shape it cannot triangulate), at rest and alone.
	var tri_ok := true
	for i in 101:
		for st: float in [0.0, 0.5, 1.0]:
			for sh: Dictionary in EndingSky.sky_shapes(i / 100.0, smog_col, sz, st):
				tri_ok = tri_ok and not Geometry2D.triangulate_polygon(sh["points"]).is_empty()
	check(tri_ok, "final sky: every sky and sun shape triangulates (smog 0..1, strength 0/0.5/1)")
	# No tint on the card's border: the inner corners are rounded like the card.
	var corner_pt := Vector2(0.5, 0.5)
	var full: PackedVector2Array = EndingSky.sky_shapes(0.0, smog_col, sz, 1.0)[0]["points"]
	check(not Geometry2D.is_point_in_polygon(corner_pt, full) and Geometry2D.is_point_in_polygon(sz * 0.5, full) and is_equal_approx(EndingSky.CORNER, float(consts["OVERLAY_CORNER"] - consts["OVERLAY_BORDER"])), "final sky: rounded like the card's inner corners (no tint on the border)")
	# Alone (strength 1) the sky is opaque over the whole card; at rest it is the faint tint above.
	var alone: Dictionary = EndingSky.sky_shapes(1.0, smog_col, sz, 1.0)[0]
	var rest: Dictionary = EndingSky.sky_shapes(1.0, smog_col, sz, 0.0)[0]
	var ys := func(sh: Dictionary) -> float:
		var m := 0.0
		for pt: Vector2 in sh["points"]:
			m = maxf(m, pt.y)
		return m
	var alphas_alone := true
	for c: Color in alone["colors"]:
		alphas_alone = alphas_alone and is_equal_approx(c.a, 1.0)
	check(alphas_alone and is_equal_approx(ys.call(alone), sz.y), "final sky alone: opaque over the whole card")
	var top_a := 0.0
	for c: Color in rest["colors"]:
		top_a = maxf(top_a, c.a)
	check(is_equal_approx(top_a, EndingSky.MAX_TINT) and is_equal_approx(ys.call(rest), sz.y * EndingSky.FADE), "final sky at rest: MAX_TINT at the top, faded out by FADE")


func _test_desk_ending_sky() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	var sky: EndingSky = desk._ending_sky
	check(sky != null and not sky.visible, "final sky: hidden on the intro card")
	check(sky.get_parent() == desk._overlay and sky.get_index() < desk._roll_text.get_parent().get_index(), "final sky: drawn behind the card's text")
	check(sky.mouse_filter == Control.MOUSE_FILTER_IGNORE, "final sky: never takes the mouse (the roll call still scrolls)")
	var smogs: Array[float] = []
	for policy: String in ["approve_all", "deny_all"]:
		var sim := play(9, policy, _all("refuse"), true)
		desk.sim = sim
		desk._show_ending()
		check(is_zero_approx(sky.modulate.a) and is_equal_approx(sky.strength, 1.0) and desk._sky_tween != null and desk._sky_tween.is_valid(), "final sky (%s): starts invisible, at full strength, and fades in" % policy)
		var words_hidden := true
		for t: Control in desk._ending_words():
			words_hidden = words_hidden and is_zero_approx(t.modulate.a)
		check(words_hidden and desk._overlay_buttons.modulate.a == 1.0, "final sky (%s): the card opens on the sky alone (words hidden, Start over still shown)" % policy)
		await process_frame
		await process_frame
		smogs.append(sky.smog)
		check(sky.visible and is_equal_approx(sky.smog, sim.smog()), "final sky (%s): shown with the run's smog %.2f" % [policy, sim.smog()])
		desk._sky_tween.custom_step(desk.SKY_FADE_IN + desk.SKY_HOLD - 0.1)
		var still_alone := is_equal_approx(sky.modulate.a, 1.0) and is_equal_approx(sky.strength, 1.0)
		for t: Control in desk._ending_words():
			still_alone = still_alone and is_zero_approx(t.modulate.a)
		check(still_alone, "final sky (%s): the sky holds alone, fully in" % policy)
		desk._sky_tween.custom_step(desk.SKY_SETTLE + 0.2)
		var settled := is_zero_approx(sky.strength) and is_equal_approx(sky.modulate.a, 1.0)
		for t: Control in desk._ending_words():
			settled = settled and is_equal_approx(t.modulate.a, 1.0)
		check(settled, "final sky (%s): then settles to its tint with every word faded in (%.1f s)" % [policy, desk.SKY_REVEAL])
		desk._refresh_glass("")
		check(desk._glass_view.color == EndingSky.sky_colour(sim.smog(), desk.C_SMOG), "final sky (%s): the same colour as the Glass sky" % policy)
		# It fills the card inside the border.
		var drawn := Rect2(sky.global_position - Vector2(sky.bleed, sky.bleed), sky.size + Vector2(sky.bleed, sky.bleed) * 2.0)
		var inner: Rect2 = desk._overlay.get_global_rect().grow(-float(desk.OVERLAY_BORDER))
		check(drawn.position.is_equal_approx(inner.position) and drawn.size.is_equal_approx(inner.size), "final sky (%s): covers the card inside its border (%s vs %s)" % [policy, drawn, inner])
	# Note: the golden bots' planet scores can move with data (e.g. "Mira reaches more players"); approve-all
	# (planet ~100) vs deny-all (planet < 0) is a wide gap, but re-check it if either plan changes.
	check(smogs[0] > smogs[1], "final sky: approve-all leaves a smoggier sky than deny-all (%.2f vs %.2f)" % [smogs[0], smogs[1]])
	# Start over and any later centred card: no sky, fade stopped.
	# INTENT CHANGE (Ending polish, 2026-12-09, allowed by the item): was "Enter starts over, even while the sky is
	# still alone"; now that Enter skips the reveal (no new run, see _test_sky_alone_enter) and the next one starts over.
	desk._show_ending()
	var sim_alone: ShiftSim = desk.sim
	desk._sky_tween.custom_step(desk.SKIP_ARM)  # past the double-press guard, the sky still alone
	check(desk.handle_key(KEY_ENTER) and desk.sim == sim_alone, "final sky: Enter while the sky is still alone skips, no new run")
	check(desk.handle_key(KEY_ENTER) and desk.sim != sim_alone, "final sky: the next Enter starts over")
	await process_frame
	var words_back := true
	for t: Control in desk._ending_words():
		words_back = words_back and is_equal_approx(t.modulate.a, 1.0)
	check(not sky.visible and not desk._sky_tween.is_valid() and words_back, "Start over after a skipped reveal: no final sky on the intro card, fade stopped, its text not left invisible")
	desk._show_ending()
	await process_frame
	desk._show_summary()
	check(not sky.visible and is_equal_approx(desk._overlay_text.modulate.a, 1.0), "a summary after an ending card (mid-reveal) shows no final sky, and its text")
	frame.queue_free()
	await process_frame


## Slice 2c-i: roll_call() marks each line dead (years print as 0.0) for the reveal, Mira included.
func _test_roll_dead_sim() -> void:
	var sim := play(9, "approve_all", _all("refuse"), true)
	var rc := sim.roll_call()
	var dead: Array = rc["dead"]
	var dead_fmt := String(content["endings"]["roll_call"]["dead"]).get_slice("{dead}", 0)
	var ok: bool = dead.size() == rc["lines"].size() and rc["named_dead"].size() == rc["named"].size()
	var truth_dead := String(content["calibration"]["levels"][-1]["labels"].get("retired", ""))
	for i in dead.size():
		ok = ok and _check_soft(bool(dead[i]) == String(rc["lines"][i]).ends_with(truth_dead), "roll dead flag matches its line: %s" % rc["lines"][i])
	check(ok and dead_fmt != "", "roll call: a dead flag per line and per named citizen, matching the dead format")
	check(String(content["endings"]["roll_call"].get("others", "")).contains("{n}"), "roll call: data has the 'others' line with {n}")


## Slice 2c-i: the ending in sequence on ONE tween: sky, then each DEAD name with a beat, the living
## ("And {n} others"), payoffs, Mira (flatline if dead), silence, then the ending title. Enter skips it.
func _test_desk_roll_reveal() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	var sim := play(9, "approve_all", _all("refuse"), true)
	# Plant three dead names among the living (late in desk order) so "dead first" is tested.
	var planted := 0
	for k in range(sim.history.size() - 1, -1, -1):
		var h: Dictionary = sim.history[k]
		if h["verdict"] == "approve" and not h["named"] and float(h["years_after"]) >= 0.05 and planted < 3:
			h["years_after"] = 0.0
			planted += 1
	var rc := sim.roll_call()
	var dead_lines: Array[String] = []
	var living_lines: Array[String] = []
	for i in rc["lines"].size():
		(dead_lines if bool(rc["dead"][i]) else living_lines).append(String(rc["lines"][i]))
	check(dead_lines.size() >= 3 and living_lines.size() > 0, "reveal test: dead (%d) and living (%d) names" % [dead_lines.size(), living_lines.size()])
	desk.sim = sim
	var plays0: int = desk._heartbeat.plays
	desk._show_ending()
	await process_frame
	var parsed := String(desk._roll_text.get_parsed_text())
	var last_dead := 0
	for l: String in dead_lines:
		last_dead = maxi(last_dead, parsed.find(l))
	# INTENT CHANGE (Ending polish (b), 2026-12-09, allowed by the item): was "every dead name comes before every
	# living one"; the living are no longer named, so: no living name at all, and their count comes after the dead.
	var no_living := true
	for l: String in living_lines:
		no_living = no_living and parsed.find(l) < 0
	check(no_living, "reveal: no living name is listed, only the dead")
	var others := String(content["endings"]["roll_call"]["others"]).replace("{n}", str(living_lines.size()))
	check(parsed.contains(others) and parsed.find(others) > last_dead, "reveal: the living are summed up after the dead: %s" % others)
	var marks: Array[int] = desk._reveal_marks
	var marks_ok: bool = marks.size() == dead_lines.size() and desk._roll_text.visible_characters >= String(rc["title"]).length() and desk._roll_text.visible_characters < parsed.find(dead_lines[0])
	for k in marks.size():
		var shown := parsed.substr(0, marks[k])
		marks_ok = marks_ok and _check_soft(shown.contains(dead_lines[k]) and (k + 1 == marks.size() or not shown.contains(dead_lines[k + 1])), "reveal mark %d shows dead name %d only" % [k, k])
	check(marks_ok, "reveal: the roll call opens on its title, then one more dead name per step")
	check(desk._roll_text.get_total_character_count() == parsed.length(), "reveal: visible_characters counts the parsed text (table cells add no separator) %d vs %d" % [desk._roll_text.get_total_character_count(), parsed.length()])
	# INTENT CHANGE (Ending polish (a), 2026-12-09, allowed by the item): was "while the sky is alone the button
	# still starts over"; now the sky alone is part of the reveal, so the button reads Skip from the first frame.
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(desk.shown_ending_button() == desk.SKIP_TEXT and desk._reveal_skippable(), "reveal: while the sky is alone the button already says Skip")
	check(is_zero_approx(desk._roll_named.self_modulate.a) and is_zero_approx(desk._overlay_text.self_modulate.a) and is_zero_approx(desk._roll_payoff.self_modulate.a), "reveal: Mira, the payoffs and the ending title wait their turn")
	check(desk._reveal_total() <= desk.REVEAL_MAX, "reveal: %.1f s <= %.0f s" % [desk._reveal_total(), desk.REVEAL_MAX])
	# Step past the sky alone to the names (Enter while the sky is alone is checked in _test_sky_alone_enter).
	var tw: Tween = desk._sky_tween
	tw.custom_step(desk.SKY_REVEAL + 0.01)
	check(desk._roll_text.visible_characters == marks[0] and desk._heartbeat.plays == plays0 + 1, "reveal: the first dead name appears with one beat")
	tw.custom_step(desk._reveal_dead_step() * 1.0)
	check(desk._roll_text.visible_characters == marks[1], "reveal: then the next dead name")
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(desk._reveal_skippable() and desk.shown_ending_button() == desk.SKIP_TEXT, "reveal: skippable once the sky has settled, and the button says Skip")
	# Enter mid-sequence: everything shows at once, still on the ending card; the roll-up follows.
	check(desk.handle_key(KEY_ENTER), "reveal: Enter skips the reveal")
	var all_in: bool = not tw.is_valid() and desk._roll_text.visible_characters == -1 and desk._overlay.anchor_left == 0.0 and is_zero_approx(desk._ending_sky.strength)
	for t: Control in desk._ending_words():
		all_in = all_in and is_equal_approx(t.modulate.a, 1.0) and is_equal_approx(t.self_modulate.a, 1.0)
	check(all_in and String(desk._overlay_text.get_parsed_text()).contains(String(sim.ending()["title"])), "reveal: after the skip the whole ending card shows")
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(desk._roll_tween != null and desk._roll_tween.is_valid() and desk.shown_ending_button() == desk.START_OVER_TEXT, "reveal: after the skip the roll-up is still pending, the button says Start over")
	check(not desk._reveal_skippable() and desk.handle_key(KEY_ENTER) and desk._overlay.anchor_left == 0.5, "reveal: the next Enter starts over")
	await process_frame
	# Full sequence, stepped: Mira (dead: flatline) before the silence, the title last, total <= REVEAL_MAX.
	var s2 := play(9, "approve_all", _all("refuse"), true)
	for n: Dictionary in content["citizens"]["named"]:
		s2.named_years[String(n["id"])] = 0.0
	desk.sim = s2
	var flat0: int = desk._heartbeat.flatlines
	desk._show_ending()
	await process_frame
	var total: float = desk._reveal_total()
	tw = desk._sky_tween
	tw.custom_step(total - desk.REVEAL_FADE - desk.REVEAL_SILENCE + 0.05)
	check(desk._heartbeat.flatlines == flat0 + 1 and desk._roll_text.visible_characters == -1, "reveal: Mira dead -> the flatline on her line, after the names (%d flatlines)" % (desk._heartbeat.flatlines - flat0))
	check(is_equal_approx(desk._roll_named.self_modulate.a, 1.0) and is_zero_approx(desk._overlay_text.self_modulate.a), "reveal: Mira alone, then silence before the title")
	tw.custom_step(desk.REVEAL_SILENCE)
	check(desk._overlay_text.self_modulate.a > 0.0 and desk._overlay_text.self_modulate.a < 1.0, "reveal: the ending title fades in after the silence")
	tw.custom_step(desk.REVEAL_FADE)
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(is_equal_approx(desk._overlay_text.self_modulate.a, 1.0) and not tw.is_running() and desk.shown_ending_button() == desk.START_OVER_TEXT, "reveal: done at %.1f s, the button says Start over" % total)
	# Worst case: every approved name dead stays within REVEAL_MAX.
	var s3 := play(9, "approve_all", _all("comply"), true)
	for h: Dictionary in s3.history:
		h["years_after"] = 0.0
	desk.sim = s3
	desk._show_ending()
	check(desk._reveal_marks.size() > 15 and desk._reveal_total() <= desk.REVEAL_MAX, "reveal worst case: %d dead names in %.1f s" % [desk._reveal_marks.size(), desk._reveal_total()])
	# A click mid-sequence skips like Enter (the mouse can do what the key does); the next click starts over,
	# stopping every ending tween and sound and restoring the intro text.
	desk._sky_tween.custom_step(desk.SKY_REVEAL + 1.0)
	desk._overlay_buttons.get_child(0).pressed.emit()
	check(not desk._sky_tween.is_valid() and desk._overlay.anchor_left == 0.0 and desk._roll_text.visible_characters == -1, "reveal: a click on Skip shows the whole card")
	desk._overlay_buttons.get_child(0).pressed.emit()
	await process_frame
	var back: bool = not desk._ending_sky.visible and desk._roll_text.visible_characters == -1 and not desk._heartbeat.is_beating() and (desk._roll_tween == null or not desk._roll_tween.is_valid())
	for t: Control in desk._ending_words():
		back = back and is_equal_approx(t.self_modulate.a, 1.0) and is_equal_approx(t.modulate.a, 1.0)
	check(back and String(desk._overlay_text.get_parsed_text()).contains(String(desk.sim.shift_title())), "reveal: Start over mid-sequence stops it and restores the intro text")
	frame.queue_free()
	await process_frame


## Roll call slice 2c-ii (2026-12-08): Mira's death lines on explicit keys; the recap no longer repeats her
## (her fate sits under her roll-call line); a repeated name carries its district; narrative's rewrites.
func _test_roll_words_sim() -> void:
	var mira: Dictionary = content["citizens"]["named"][0]
	check(String(mira.get("glass_death", "")) == "{name}'s bench is empty. The lamp is still on." and String(mira.get("summary_death", "")) == "{name} was asleep when they took her out.", "Mira's death lines live on explicit keys (glass_death, summary_death)")
	check(not (mira["glass_after_approval"] as Array).has(mira["glass_death"]) and not (mira["summary_approved"] as Array).has(mira["summary_death"]), "her death lines are no longer in the wear lists")
	# The point of the keys: a wear line appended to the lists can never become her death line.
	var more := content.duplicate(true)
	(more["citizens"]["named"][0]["glass_after_approval"] as Array).append("{name} APPENDED WEAR LINE.")
	(more["citizens"]["named"][0]["summary_approved"] as Array).append("{name} APPENDED WEAR LINE.")
	var g := ShiftSim.new(more, 3)
	g.start_shift()
	g.named_years["mira"] = 0.0
	check(g.named_glass_line("mira") == String(mira["glass_death"]).replace("{name}", String(mira["name"])), "an appended wear line does not replace her death Glass line")
	var alive_ok := true
	for k in 120:
		g.named_years["mira"] = 12.0 - k * 0.1
		if float(g.named_years["mira"]) > 0.0:
			alive_ok = alive_ok and not g.named_glass_line("mira").contains("bench is empty")
	check(alive_ok, "with an appended wear line a living Mira still never gets her death line")
	# Narrative's 12-07 rewrites.
	var rc: Dictionary = content["endings"]["roll_call"]
	check(String(rc["payoffs"]["d_overtime"]["comply"]) == "You worked the overtime. It was never paid. The hours came out of your own years." and Content.directive_by_id(content, "d_overtime")["options"][0]["deltas"]["clock"] == -2, "payoff d_overtime.comply says whose hours they were, with no number (a clerk with under 2 years left pays less)")  # MIGRATED (Direction B1.2, 2026-12-23; B1.2d, 2026-12-24, logged)
	# INTENT CHANGE (2026-12-16, backlog "Two lines that can be untrue"; narrative, QA and code reviewer signed):
	# the old text claimed what the clerk did and could stand above "Files denied: 0". Expected string only.
	check(String(rc["payoffs"]["d_quota"]["refuse"]) == "You told the Board you would decide each file on its merits. Wellness sent you a pamphlet.", "payoff d_quota.refuse rewritten")
	check(String(rc["living"]) == "{name}  -  {spent} {currency} taken  -  {left} left" and String(rc["same_name"]) == "{name} of District {district}", "roll_call.living says 'taken'; same_name has the district")
	check(String(content["glass"]["levels"]["years"]["died"]) == "{name}'s number reaches zero. The {glass} moves on to someone else.", "glass years.died rewritten")
	# Recap: no named line, whatever her fate; the fate is in the roll call, under her line.
	var ok := true
	for strat in ["approve_all", "rules", "kind"]:
		var sim := play(9, strat, _all("comply"), true)
		var fate := sim.named_fate_line("mira")
		ok = ok and _check_soft(not sim.recap().has(fate) and sim.roll_call()["fates"] == [fate] and fate != "", "%s: fate in the roll call, not the recap" % strat)
	check(ok, "the recap never repeats Mira: her fate is roll_call().fates only")
	# Repeated names carry their district on every line; names used once stay bare.
	# INTENT CHANGE (Strangers' names slice 2, 2026-12-18, allowed by the 2026-12-17 daily panel; QA + code
	# reviewer signed): names are now unique in the whole run, so natural seeds have NO repeat (dup_seen == 0,
	# was > 0). The repeat is planted instead: on each seed two approved unnamed non-cameo entries from
	# different shifts and districts get one name; both lines must start with '<name> of District <n>', all
	# others stay bare, exactly 20 district lines over the 10 seeds. Same rows, same comparison on every row.
	var dup_seen := 0
	var names_ok := true
	for sd in 10:
		var s2 := play(sd, "approve_all", _all("refuse"), true)
		for row: Dictionary in _roll_rows(s2):
			if _roll_name(s2, row["first"]) != String(row["first"]["name"]):
				dup_seen += 1
	check(dup_seen == 0, "natural runs: no stranger's name repeats, so every roll-call name is bare (%d district lines over 10 seeds)" % dup_seen)
	var planted := 0
	for sd in 10:
		var s2 := play(sd, "approve_all", _all("refuse"), true)
		var pair: Array[Dictionary] = []
		for h: Dictionary in s2.history:
			if h["verdict"] != "approve" or bool(h["named"]) or String(h["cameo"]) != "":
				continue
			if pair.is_empty() or (int(h["day"]) != int(pair[0]["day"]) and int(h["district"]) != int(pair[0]["district"])):
				pair.append(h)
			if pair.size() == 2:
				break
		names_ok = names_ok and _check_soft(pair.size() == 2, "seed %d: a pair to plant" % sd)
		if pair.size() == 2:
			pair[1]["name"] = pair[0]["name"]
		var lines: Array = s2.roll_call()["lines"]
		var k := 0
		# INTENT CHANGE (Second named citizen 2b-ii, 2026-12-15, allowed by the 12-14 panel): rows from _roll_rows (one
		# per approved unnamed file, a cameo's approvals on one row) + the row count; same comparison on every row.
		for row: Dictionary in _roll_rows(s2):
			var h: Dictionary = row["first"]
			var shown := _roll_name(s2, h)
			if shown != String(h["name"]):
				planted += 1
				names_ok = names_ok and _check_soft(pair.size() == 2 and String(h["name"]) == String(pair[0]["name"]) and shown == "%s of District %d" % [h["name"], int(h["district"])], "seed %d: only the planted pair reads its district: %s" % [sd, shown])
			names_ok = names_ok and _check_soft(k < lines.size() and String(lines[k]).begins_with(shown + "  -  "), "seed %d: %s" % [sd, shown])
			k += 1
		names_ok = names_ok and _check_soft(k == lines.size(), "seed %d: %d rows for %d lines" % [sd, k, lines.size()])
	check(names_ok and planted == 20, "a repeated name reads '<name> of District <n>' on each of its lines, a unique one stays bare (%d repeated lines over 10 seeds, 20 planted)" % planted)
	var bare := content.duplicate(true)
	bare["endings"]["roll_call"].erase("same_name")
	var b := play(9, "approve_all", _all("refuse"), true)
	b.content = bare
	var plain := true
	var j := 0
	# INTENT CHANGE (Second named citizen 2b-ii, 2026-12-15, allowed by the 12-14 panel): rows from _roll_rows, as above.
	for row: Dictionary in _roll_rows(b):
		plain = plain and j < b.roll_call()["lines"].size() and String(b.roll_call()["lines"][j]).begins_with(String(row["first"]["name"]) + "  -  ")
		j += 1
	check(plain and j == b.roll_call()["lines"].size(), "no same_name in data -> names stay bare, no crash")
	# Two people with the same name AND district still read as two (QA 12-08).
	var twin := play(9, "approve_all", _all("refuse"), true)
	var picked: Array[Dictionary] = []
	for h: Dictionary in twin.history:
		if h["verdict"] == "approve" and not h["named"] and picked.size() < 2:
			picked.append(h)
	for h: Dictionary in picked:
		h["name"] = "Zed Twin"
		h["district"] = 4
	var tl: Array = twin.roll_call()["lines"]
	var twins: Array[String] = []
	for l: Variant in tl:
		if String(l).begins_with("Zed Twin"):
			twins.append(String(l).get_slice("  -  ", 0))
	check(twins.size() == 2 and twins[0] == "Zed Twin of District 4" and twins[1] == "Zed Twin of District 4 (2)", "same name and district: the second reads ' (2)': %s" % [twins])


func _test_desk_roll_words() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	# Worst case for one cell: the longest first + last name with the highest district, living, two-digit years.
	var cit: Dictionary = content["citizens"]
	var longest := ""
	for f: Variant in cit["first_names"]:
		for l: Variant in cit["last_names"]:
			var nm := "%s %s" % [f, l]
			if nm.length() > longest.length():
				longest = nm
	var sim := play(9, "approve_all", _all("refuse"), true)
	var max_d := 0
	for d: Variant in cit["districts"]:
		max_d = maxi(max_d, int(d))
	var planted := 0
	for h: Dictionary in sim.history:
		if h["verdict"] == "approve" and not h["named"] and planted < 6:
			h["name"] = longest
			h["district"] = max_d
			h["years_before"] = 99.9
			h["years_after"] = 88.8
			planted += 1
	desk.sim = sim
	desk._show_ending()
	await process_frame
	await process_frame
	var r: Dictionary = sim.roll_call()
	var want := "%s of District %d  -  11.1 Years of Life taken  -  88.8 left" % [longest, max_d]
	check((r["lines"] as Array).has(want), "worst-case cell built: %s" % want)
	var rows := ceili(r["lines"].size() / float(desk.ROLL_COLUMNS))
	check(desk._roll_text.get_line_count() <= rows + 2, "roll call: the longest name with its district and 'taken' never wraps (%d lines for %d rows)" % [desk._roll_text.get_line_count(), rows])
	# Mira's fate sits under her line in the roll call, and not in the ending text's recap.
	var fate := sim.named_fate_line("mira")
	var named := String(desk._roll_named.get_parsed_text())
	check(named.contains(String(r["named"][0])) and named.contains(fate) and named.find(fate) > named.find(String(r["named"][0])), "ending: Mira's fate shows under her roll-call line")
	check(not String(desk._overlay_text.get_parsed_text()).contains(fate), "ending: the recap no longer repeats Mira")
	desk._finish_reveal()
	await process_frame
	# fit_content labels always "fit" themselves; the real check is the card (QA 12-08): its content stays on screen.
	var gone := play(9, "approve_all", _all("refuse"), true)  # Mira dead: the longest fate (gone) under her line
	gone.flags = {"robot_has_code": true, "code_copied": true}
	desk.sim = gone
	desk._show_ending()
	await process_frame
	await process_frame
	desk._finish_reveal()
	await process_frame
	var lim: float = 720.0 - 2.0 * desk.MARGIN
	check(desk._overlay.get_combined_minimum_size().y <= lim and desk._ending_button.get_global_rect().end.y <= 720.0 - desk.MARGIN + 1.0, "ending (Mira gone + fate + both flag lines): the card and its button stay on screen (min %.0f of %.0f)" % [desk._overlay.get_combined_minimum_size().y, lim])
	frame.queue_free()
	await process_frame


## Ending polish (a), 2026-12-09: Enter (or a click) while the ending sky is alone must not start over (it
## wiped the roll call unseen in the playtest #2 build); it skips the reveal, and the NEXT Enter starts over.
## The button is shown, reading Skip, from the first frame, and stays shown after the skip, after a full
## reveal and after Start over.
func _test_sky_alone_enter() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	var sim := play(9, "approve_all", _all("refuse"), true)
	desk.sim = sim
	desk._show_ending()
	await process_frame
	var tw: Tween = desk._sky_tween
	check(tw.is_running() and tw.get_total_elapsed_time() < desk.SKY_FADE_IN + desk.SKY_HOLD, "sky alone: the test starts while the sky is alone (%.2f s)" % tw.get_total_elapsed_time())
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(desk._ending_button.visible and desk._overlay_buttons.visible and desk.shown_ending_button() == desk.SKIP_TEXT, "sky alone: the button is shown and says Skip from the first frame")
	# A double Enter/click on Clock out: a press in the first SKIP_ARM seconds does nothing at all.
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(desk.handle_key(KEY_ENTER) and desk.sim == sim and tw.is_valid() and tw.is_running() and desk.shown_ending_button() == desk.SKIP_TEXT, "sky alone: an Enter right as the card opens is ignored (double-press guard)")
	tw.custom_step(desk.SKIP_ARM)
	check(tw.get_total_elapsed_time() < desk.SKY_FADE_IN + desk.SKY_HOLD, "sky alone: still alone after the guard")
	check(desk.handle_key(KEY_ENTER), "sky alone: Enter is handled")
	check(desk.sim == sim and desk._overlay.anchor_left == 0.0, "sky alone: Enter does not start a new run (still the same sim on the full ending card)")
	var all_in: bool = not tw.is_valid() and desk._roll_text.visible_characters == -1 and is_equal_approx(desk._ending_sky.modulate.a, 1.0)
	for t: Control in desk._ending_words():
		all_in = all_in and is_equal_approx(t.modulate.a, 1.0) and is_equal_approx(t.self_modulate.a, 1.0)
	check(all_in, "sky alone: Enter skips to the whole ending card")
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(desk._ending_button.visible and desk.shown_ending_button() == desk.START_OVER_TEXT, "sky alone: after the skip the button is shown and says Start over")
	check(desk.handle_key(KEY_ENTER) and desk.sim != sim and int(desk.sim.day) == 1 and desk._overlay.anchor_left == 0.5, "sky alone: the next Enter starts over")
	await process_frame
	check(desk._overlay_buttons.get_child_count() == 1 and (desk._overlay_buttons.get_child(0) as Button).visible, "sky alone: after Start over the intro card's button is shown")
	# A click while the sky is alone skips the same way (the mouse does what the key does).
	desk.sim = sim
	desk._show_ending()
	await process_frame
	desk._sky_tween.custom_step(desk.SKIP_ARM)
	desk._overlay_buttons.get_child(0).pressed.emit()
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(desk.sim == sim and not desk._sky_tween.is_valid() and desk._roll_text.visible_characters == -1 and desk._ending_button.visible and desk.shown_ending_button() == desk.START_OVER_TEXT, "sky alone: a click skips too, no new run, the button says Start over")
	# A skip while the sky is alone still lets a dead Mira flatline, once (QA 12-09: "nobody is seen dying").
	for n: Dictionary in content["citizens"]["named"]:
		sim.named_years[String(n["id"])] = 0.0
	var flat0: int = desk._heartbeat.flatlines
	desk._show_ending()
	await process_frame
	desk._sky_tween.custom_step(desk.SKIP_ARM)
	desk._ending_button.pressed.emit()
	check(desk._heartbeat.flatlines == flat0 + 1, "sky alone: a skipped reveal still flatlines a dead Mira (%d)" % (desk._heartbeat.flatlines - flat0))
	desk._reveal_named()
	check(desk._heartbeat.flatlines == flat0 + 1, "sky alone: never twice")
	# A full reveal, untouched, ends with the button shown and reading Start over.
	desk._show_ending()
	await process_frame
	desk._sky_tween.custom_step(desk._reveal_total() + 0.1)
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(not desk._sky_tween.is_running() and desk._ending_button.visible and desk.shown_ending_button() == desk.START_OVER_TEXT and not desk._reveal_skippable(), "sky alone: after the full reveal the button is shown and says Start over")
	frame.queue_free()
	await process_frame


## Ending polish (c), 2026-12-09: the narrative's texts, verbatim.
func _test_ending_polish_texts() -> void:
	var dead_air := {}
	for e: Dictionary in content["endings"]["endings"]:
		if String(e["id"]) == "dead_air":
			dead_air = e
	# INTENT CHANGE (Ending card words (a), 2026-12-10, allowed by the item): the narrative's shorter Dead Air text.
	# INTENT CHANGE (Playtest #2 copy (c), 2026-12-11, allowed by the item; QA: update text pins, never loosen): the
	# narrative's dread beat replaces "The Board calls it a test."; still an exact verbatim comparison.
	check(String(dead_air.get("text", "")) == "Every screen shows what the Glass shows. Nobody can read it. Neither can you. By lunch, the music is back.", "ending polish: Dead Air text verbatim")
	check(String(content["endings"]["roll_call"]["dead"]) == "{name}  -  {spent} {currency} taken  -  {dead}", "ending polish: roll_call.dead says 'taken'")
	var sim := play(9, "approve_all", _all("refuse"), true)
	sim.named_years[String(content["citizens"]["named"][0]["id"])] = 0.0
	var rc := sim.roll_call()
	var truth_dead := String(content["calibration"]["levels"][-1]["labels"].get("retired", ""))
	check(String(rc["named"][-1]).contains(" taken  -  " + truth_dead), "ending polish: a dead line reads '... taken  -  %s': %s" % [truth_dead, rc["named"][-1]])


## Ending card words + honest recap (a), (b), (d), 2026-12-10: the narrative's texts, verbatim, and the Empty Tray
## recap line (no planet claim). Rubber Stamp keeps "It has only one word." (GTM capsule line).
func _test_ending_card_words() -> void:
	var by_id := {}
	for e: Dictionary in content["endings"]["endings"]:
		by_id[String(e["id"])] = e
	# INTENT CHANGE (Playtest #2 copy (c), 2026-12-11, allowed by the item): Dead Air now ends on the dread beat
	# "By lunch, the music is back." (narrative 12-10) instead of the Board line; same ends_with comparison.
	check(String(by_id["dead_air"]["text"]).ends_with("By lunch, the music is back."), "card words: Dead Air ends 'By lunch, the music is back.'")
	check(String(by_id["rubber_stamp"]["text"]) == "The Board sends you a new stamp with your name on it. It has only one word. You barely notice.", "card words: Rubber Stamp text verbatim (keeps 'It has only one word.')")
	var rc: Dictionary = content["endings"]["recap"]
	var tray := String(rc.get("ending_lines", {}).get("empty_tray", ""))
	# INTENT CHANGE (Playtest #2 copy (b), 2026-12-11, allowed by the item): the narrative's line, which never reads
	# "1 files"; still an exact verbatim comparison.
	# MIGRATED (Direction B1.3b, logged): files may approve themselves, so the count is of approvals, not stamps.
	check(tray == "Approvals on record: {approved}. Plus one.", "card words: Empty Tray recap line verbatim")
	check(not tray.to_lower().contains("planet") and not tray.to_lower().contains("plant") and not tray.to_lower().contains("dead"), "card words: Empty Tray recap line makes no planet claim")
	# A run that ends Empty Tray gets the line, filled in, right after the directives line; any other ending does not.
	var vents_late := ["comply", "comply", "comply", "comply", "comply", "comply", "fudge"]
	var t := play(3, "approve_all", vents_late, false)
	var approved := 0
	for h: Dictionary in t.history:
		if h["verdict"] == "approve":
			approved += 1
	var lines := t.recap()
	check(String(t.ending()["id"]) == "empty_tray" and lines.size() == 3 and lines[2] == tray.replace("{approved}", str(approved)), "card words: an Empty Tray run's recap ends with the tray line (%d approved): %s" % [approved, lines])
	for plan: Array in [_all("comply"), _all("refuse")]:
		var o := play(3, "rules", plan, false)
		check(String(o.ending()["id"]) != "empty_tray" and o.recap().size() == 2, "card words: %s ending adds no ending line" % o.ending()["id"])
	var bare := content.duplicate(true)
	(bare["endings"]["recap"] as Dictionary).erase("ending_lines")
	var b := ShiftSim.new(bare, 3)
	check(b.recap().size() == 2, "card words: no ending_lines in data -> no extra recap line")


## Playtest #2 copy, 2026-12-11 (streamliner 12-10 P3): the pip legend names whom the hollow pip costs, in the
## same word the file uses before level years; the Empty Tray line never pluralises; Mira's day-2 note
## remembers the desk (day 2 is her second visit, so "last time" is always true).
func _test_playtest2_copy() -> void:
	var legend := String(content["calibration"].get("pip_legend", ""))
	check(legend == "o = Vitality this costs them", "copy: pip legend verbatim")
	var pre_years_ok := true
	for lv: Dictionary in content["calibration"]["levels"]:
		if String(lv["id"]) == "years":
			break
		pre_years_ok = pre_years_ok and legend.contains(String(lv["years_label"]))
	check(pre_years_ok, "copy: the legend uses the file's own years word at every level it is shown (before years)")
	var tray := String(content["endings"]["recap"]["ending_lines"]["empty_tray"])
	for n: int in [0, 1, 2, 7]:
		var line := tray.replace("{approved}", str(n))
		check(not line.contains("{") and not line.contains(" files"), "copy: Empty Tray line reads cleanly for %d: %s" % [n, line])
	# MIGRATED (Direction B1.3b, logged): files may approve themselves, so the count is of approvals, not stamps.
	check(tray.replace("{approved}", "0") == "Approvals on record: 0. Plus one." and tray.replace("{approved}", "1") == "Approvals on record: 1. Plus one.", "copy: Empty Tray line for 0 and 1 approvals, exact")
	var mira: Dictionary = content["citizens"]["named"][0]
	var notes: Array = mira["requests_by_day"]
	check(String(mira["id"]) == "mira" and String(notes[1]["note"]) == "Same desk as last time. Good. I keep dreaming of the old river. Something kinder, please." and String(notes[1]["request"]) == "dream_sleep", "copy: Mira's day-2 note verbatim, still on the dream request")
	check(not String(notes[0]["note"]).contains("last time"), "copy: Mira's day-1 note does not claim an earlier visit")


## Narrative pass 2026-12-15: directives stay short, and the rewritten ending lines are true in every run that
## shows them: "never reached her mother's river" only when no trip outside was ever approved for Mira, and
## the two echoes (river, quiet balcony) point at notes she really hands over the desk.
func _test_narrative_pass() -> void:
	for d: Dictionary in content["directives"]["directives"]:
		var n := String(d["text"]).split(" ", false).size()
		check(n < 30, "narrative: directive %s is under 30 words (%d)" % [d["id"], n])
	var fate: Dictionary = content["endings"]["recap"]["named_fate"]
	var kept := String(fate["by_wear"][0])
	check(kept == "{name} kept her years. She never reached her mother's river. Some mornings she waves at the {glass}.", "narrative: Mira's untouched fate line verbatim")
	check(String(fate["by_wear"][3]) == "{name} spent year after year at your desk. The balcony is very quiet now.", "narrative: Mira's nearly-gone fate line verbatim")
	# INTENT CHANGE (2026-12-16, backlog "Mercy gets an answer, words"; narrative, QA and code reviewer signed): "You met
	# the quota" was untrue for a clerk who agreed and then denied everything. Expected string only.
	check(String(content["endings"]["roll_call"]["payoffs"]["d_quota"]["comply"]) == "You agreed to meet the quota. Nobody at the Bureau ever said what the approvals cost.", "narrative: quota payoff verbatim")
	# The roll call prints her years spent and left just above this line, so its words must fit the numbers
	# (code reviewer + QA 12-15: "nearly every year" showed with 6.5 of 12 years left). Half-year steps = her costs.
	var probe := ShiftSim.new(content, 3)
	probe.start_shift()
	var start := float(probe.named_years["mira"])
	var honest := true
	var seen := {}
	for k in range(0, int(start * 2.0) + 1):
		var spent := k * 0.5
		probe.named_years["mira"] = start - spent
		var l := probe.named_fate_line("mira")
		seen[l] = true
		honest = honest and _check_soft(l.contains("kept her years") == (k == 0), "fate words: 'kept' at %.1f spent" % spent)
		honest = honest and _check_soft(l.contains("every year she had") == (spent >= start), "fate words: 'every year' at %.1f spent" % spent)
		honest = honest and _check_soft(not l.contains("a little of her life") or spent <= 1.5, "fate words: 'a little' at %.1f spent" % spent)
		honest = honest and _check_soft(not l.contains("some of her best years") or (spent > 1.0 and spent < start * 0.5), "fate words: 'some' at %.1f spent" % spent)
		honest = honest and _check_soft(not l.contains("year after year") or (spent >= 5.0 and spent < start), "fate words: 'year after year' at %.1f spent" % spent)
		honest = honest and _check_soft(not l.contains("most of her years") and not l.contains("nearly every"), "fate words: no share claim at %.1f spent" % spent)
	check(honest and seen.size() == 5, "narrative: Mira's fate words fit the years spent at every half year (%d lines seen)" % seen.size())
	var notes: Array = content["citizens"]["named"][0]["requests_by_day"]
	check(String(notes[5]["request"]) == "private_pod" and String(notes[5]["note"]).contains("Mother's river"), "narrative: day 6 asks for the trip to Mother's river")
	check(String(notes[6]["note"]).contains("The balcony is very quiet now."), "narrative: day 7's note says the balcony is quiet")
	# Mira alone is stamped by hand: deny all, approve only one day, approve all; everyone else by the rules.
	for only in range(-1, SLICE_DAYS + 1):
		var sim := ShiftSim.new(content, 7)
		var asked := 0
		var trips := 0
		for day in SLICE_DAYS:
			sim.start_shift()
			for c: Dictionary in sim.cases:
				if sim.is_concluded(c):
					sim.conclude(c)
					continue
				var verdict := Rules.correct_verdict(c, sim.shift["rules"])
				if String(c.get("citizen", "")) == "mira":
					verdict = "approve" if only == SLICE_DAYS or day == only else "deny"
					if String(c["request"]["id"]) == "private_pod":
						asked += 1
						trips += int(verdict == "approve")
				sim.decide(c, verdict)
			sim.choose_directive("comply")
			sim.end_shift()
		var says_never := sim.named_fate_line("mira").contains("never reached")
		check(says_never == (only == -1), "narrative: (Mira approved on %d) the river line shows only when she was denied every day" % only)
		check(not says_never or (asked == 2 and trips == 0), "narrative: (Mira approved on %d) she asked for the trip twice and never got it" % only)


## Ending card words (c), 2026-12-10: when no approved unnamed citizen died, the roll call is titled
## "No stranger died at your desk." (never "everyone lived": Mira may be dead), and the card still ends with
## Start over (QA).
func _test_no_stranger_card() -> void:
	var rcd: Dictionary = content["endings"]["roll_call"]
	check(String(rcd.get("title_none", "")) == "No stranger died at your desk.", "card words: roll_call.title_none verbatim")
	var sim: ShiftSim = null
	for s in 40:
		var cand := play(s, "kind", _all("comply"), false)
		var r0 := cand.roll_call()
		if not (r0["dead"] as Array).has(true) and (r0["lines"] as Array).size() > 0:
			sim = cand
			break
	check(sim != null, "card words: some kind run approves files and kills no stranger (seeds 0-39)")
	if sim == null:
		return
	var mira := String(content["citizens"]["named"][0]["id"])
	sim.named_years[mira] = 0.0  # Mira dead: the title still only speaks of strangers
	var rc := sim.roll_call()
	check(String(rc["title"]) == String(rcd["title_none"]) and bool(rc["named_dead"][-1]), "card words: no stranger dead -> title_none, even with Mira dead: %s" % rc["title"])
	var killed := false
	for s in 40:
		var kr := play(s, "approve_all", _all("refuse"), true).roll_call()
		if (kr["dead"] as Array).has(true):
			killed = String(kr["title"]) == String(rcd["title"])
			break
	check(killed, "card words: a run that kills a stranger keeps the normal title")
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	desk.sim = sim
	desk._show_ending()
	await process_frame
	# INTENT CHANGE (Test contract slice 6, 2026-12-11, allowed by the item): was _roll_text.get_parsed_text(); same text, "" if hidden (stricter).
	var parsed: String = desk.shown_roll_call()
	check(parsed.contains(String(rcd["title_none"])) and not parsed.contains(String(rcd["title"])), "card words: the 0-dead card shows the no-stranger title: %s" % parsed)
	desk._sky_tween.custom_step(desk._reveal_total() + 0.1)
	await process_frame
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(desk._ending_button.visible and desk.shown_ending_button() == desk.START_OVER_TEXT and not desk._reveal_skippable(), "card words: after the full reveal the 0-dead card shows Start over")
	desk._show_ending()
	await process_frame
	_skip_reveal(desk)
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(desk._ending_button.visible and desk.shown_ending_button() == desk.START_OVER_TEXT, "card words: after a skip the 0-dead card shows Start over")
	frame.queue_free()
	await process_frame


## Ending card words (e), 2026-12-10 (narrative): ending-card text may only hard-code a calibration label ('Glass',
## 'Years of Life', ...) that the final shift has provably reached; the final shift itself is at level years or higher.
func _test_ending_label_honesty() -> void:
	var levels: Array = content["calibration"]["levels"]
	var idx := {}
	for i in levels.size():
		idx[String(levels[i]["id"])] = i
	var final_level := int(idx.get(String(Content.shift_for_day(content, SLICE_DAYS).get("calibration", "")), -1))
	check(final_level >= int(idx.get("years", 99)), "label honesty: the final shift is at calibration level years or higher (%d)" % final_level)
	# Labels that first appear at level years or later (the ones that would give the reveal away early).
	var late := {}
	for i in levels.size():
		for k: String in levels[i]["labels"]:
			var lab := String(levels[i]["labels"][k])
			var seen_before := false
			for j in i:
				seen_before = seen_before or (levels[j]["labels"] as Dictionary).values().has(lab)
			if not seen_before and not late.has(lab):
				late[lab] = i
	late.erase("Years")  # a plain word in prose; its own level check is the currency on the roll call
	for lab: String in late.keys():
		if int(late[lab]) < int(idx.get("years", 99)):
			late.erase(lab)  # only labels from level years on would give the reveal away (code review 12-10)
	late["Glass"] = int(late.get("The Glass", 99))
	var texts: Array[String] = []
	var walk := func(v: Variant, me: Callable) -> void:
		if v is Dictionary:
			for k: String in v:
				if k != "_doc":
					me.call(v[k], me)
		elif v is Array:
			for x in v:
				me.call(x, me)
		elif v is String:
			texts.append(v)
	walk.call(content["endings"], walk)
	var ok := true
	var found := 0
	for t: String in texts:
		for lab: String in late:
			var word := RegEx.create_from_string("\\b%s\\b" % lab)  # whole words only
			if word.search(t) != null:
				found += 1
				ok = ok and _check_soft(final_level >= int(late[lab]), "label honesty: '%s' in ending text needs the final shift at level %d: %s" % [lab, late[lab], t])
	check(ok and found > 0, "label honesty: every hard-coded late label in data/endings.json is reached by the final shift (%d uses)" % found)


## Ending card words (f), 2026-12-10 (balance): MEASURE ONLY. How many approve-all + comply runs end with
## compliance < 20 is printed for the panel, never asserted; the run_tests.gd floor (55) and the rubber_stamp
## threshold (0) are untouched. Only the obedient clerk is pinned: Model Employee on all 200 seeds is asserted by
## _test_reachability_sweep's "obedient clerk" floor (200), not re-run here (code review 12-10).
func _test_compliance_floor_measure() -> void:
	const SEEDS := 200
	var comply := _all("comply")
	var under_20 := 0
	var under_0 := 0
	for s in SEEDS:
		var aa := _sweep_run(s, "approve_all", 1, comply, false)
		if int(aa["compliance"]) < 20:
			under_20 += 1
		if int(aa["compliance"]) < 0:
			under_0 += 1
	print("  measured: approve-all + comply ends with compliance < 20 on %d of %d seeds (< 0: %d)" % [under_20, SEEDS, under_0])
	check(under_0 <= under_20 and under_20 <= SEEDS, "balance: the measure is consistent (%d < 0, %d < 20)" % [under_0, under_20])


## Ending polish (a): any press while the ending's reveal runs (the sky alone included) skips it, so a test
## that starts over from the ending card presses once to skip first. Fails loudly if there was no reveal.
## Presses the ending button itself (what Enter presses): the old card's button may still be queued for
## deletion in this frame, and Enter only presses a lone button.
func _skip_reveal(desk: Control) -> void:
	var before: ShiftSim = desk.sim
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	var ok: bool = desk._reveal_skippable() and desk.shown_ending_button() == desk.SKIP_TEXT
	if desk._sky_tween.get_total_elapsed_time() < desk.SKIP_ARM:
		desk._sky_tween.custom_step(desk.SKIP_ARM)  # past the double-press guard
	desk._ending_button.pressed.emit()
	# INTENT CHANGE (Test contract slice 5, 2026-12-11): the ending button's label via desk.shown_ending_button() (same comparison; reads "" when the button is hidden: stricter).
	check(ok and desk.sim == before and not desk._reveal_skippable() and desk.shown_ending_button() == desk.START_OVER_TEXT, "ending card: the first press skips the reveal (no new run)")



## Ending polish (d): a dead roll-call cell never wraps, even for the widest real name with the highest district
## in data/ (the same_name form "{name} of District {district}") and the most years a file can hold (55.0,
## CaseGen). Also: the others line is exactly "{n} still counting down." and an all-living run has no table.
func _test_roll_call_no_wrap() -> void:
	check(String(content["endings"]["roll_call"]["others"]) == "{n} still counting down.", "ending polish: roll_call.others verbatim")
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	var sim := play(9, "approve_all", _all("refuse"), true)
	desk.sim = sim
	desk._show_ending()
	await process_frame
	var font: Font = desk._roll_text.get_theme_font("normal_font")
	var fs: int = desk.ROLL_FONT
	var widest := func(names: Array) -> String:
		var best := ""
		for n in names:
			if font.get_string_size(String(n), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > font.get_string_size(best, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x:
				best = String(n)
		return best
	var cz: Dictionary = content["citizens"]
	var who := "%s %s" % [widest.call(cz["first_names"]), widest.call(cz["last_names"])]
	var top_district := 0
	for d in cz["districts"]:
		top_district = maxi(top_district, int(d))
	var rcd: Dictionary = content["endings"]["roll_call"]
	who = String(rcd["same_name"]).replace("{name}", who).replace("{district}", str(top_district)) + " (2)"  # a 2nd same name+district (ShiftSim.roll_call)
	var truth: Dictionary = content["calibration"]["levels"][-1]["labels"]
	var worst := String(rcd["dead"]).replace("{name}", who).replace("{spent}", "55.0").replace("{currency}", String(truth["currency"])).replace("{dead}", String(truth["retired"]))
	var short := String(rcd["dead"]).replace("{name}", "A B").replace("{spent}", "1.0").replace("{currency}", String(truth["currency"])).replace("{dead}", String(truth["retired"]))
	var counts := []
	for l: String in [short, worst]:
		var lines: Array[String] = [l, l, l, l, l, l]
		desk._show_roll_call({"title": "T", "lines": lines, "dead": [true, true, true, true, true, true], "payoffs": [] as Array[String], "named": ["M"], "named_dead": [false], "fates": [""]})
		await process_frame
		await process_frame
		counts.append(desk._roll_text.get_content_height())  # a table is one "line" to get_line_count: use the height
	check(counts[0] == counts[1] and counts[0] > 0, "ending polish: the widest district cell does not wrap (%d px vs %d px for a short name; %s)" % [counts[1], counts[0], worst])
	# QA 12-09: under a long list, "{n} still counting down." scrolls into view when it is revealed.
	var many: Array[String] = []
	var flags := []
	for i in 40:
		many.append("%s %d" % [short, i])
		flags.append(i < 36)
	desk._show_roll_call({"title": "T", "lines": many, "dead": flags, "payoffs": [] as Array[String], "named": ["M"], "named_dead": [false], "fates": [""]})
	await process_frame
	await process_frame
	var obar: VScrollBar = desk._roll_text.get_v_scroll_bar()
	var was_top := obar.max_value > obar.page and is_zero_approx(obar.value)
	desk._reveal_others()
	check(was_top and obar.value >= obar.max_value - obar.page - 1.0, "ending reveal: the others line under a long list is scrolled into view (%.0f of %.0f)" % [obar.value, obar.max_value - obar.page])
	# All living: no table, just the count.
	var living: Array[String] = ["x", "y"]
	desk._show_roll_call({"title": "T", "lines": living, "dead": [false, false], "payoffs": [] as Array[String], "named": ["M"], "named_dead": [false], "fates": [""]})
	check(not String(desk._roll_text.text).contains("[table") and String(desk._roll_text.get_parsed_text()).contains("2 still counting down.") and desk._reveal_marks.is_empty(), "ending polish: nobody dead -> no table, '2 still counting down.'")
	# ... and no empty gap under the count (QA 12-09: the A/1/Enter smoke card had ~170 px of nothing).
	var p_lines: Array[String] = ["A payoff."]
	desk._show_roll_call({"title": "T", "lines": living, "dead": [false, false], "payoffs": p_lines, "named": ["M"], "named_dead": [false], "fates": [""]})
	await process_frame
	await process_frame
	var gap: float = desk._roll_payoff.global_position.y - (desk._roll_text.global_position.y + desk._roll_text.get_content_height())
	check(gap < 40.0, "ending polish: nobody dead -> the payoffs sit right under the count (%.0f px gap)" % gap)
	var d_lines: Array[String] = ["x"]
	desk._show_roll_call({"title": "T", "lines": d_lines, "dead": [true], "payoffs": p_lines, "named": ["M"], "named_dead": [false], "fates": [""]})
	await process_frame
	check(desk._roll_text.size_flags_vertical == Control.SIZE_EXPAND_FILL and desk._roll_text.custom_minimum_size.y == desk.ROLL_MIN_H and not desk._roll_text.fit_content, "ending polish: a dead name gives the list its room back")
	frame.queue_free()
	await process_frame


## Backlog "Roll call columns run together": two dead names in one row have a clear gap between them, at both text
## sizes, for short and the widest names, in a list that fits and one that scrolls. Measured where the engine put them.
func _test_roll_call_columns() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	desk.sim = play(9, "approve_all", _all("refuse"), true)
	var font: Font = desk._roll_text.get_theme_font("normal_font")
	var who := ""
	for f: String in content["citizens"]["first_names"]:
		for l: String in content["citizens"]["last_names"]:
			if font.get_string_size("%s %s" % [f, l]).x > font.get_string_size(who).x:
				who = "%s %s" % [f, l]
	# The words as the truth shift writes them, read from data so that a new wording is measured too.
	var words: Dictionary = content["endings"]["roll_call"]
	var truth: Dictionary = content["calibration"]["levels"][-1]["labels"]
	var dead := String(words["dead"]).replace("{currency}", String(truth["currency"])).replace("{dead}", String(truth["retired"]))
	var top: int = content["citizens"]["districts"].map(func(d: Variant) -> int: return int(d)).max()
	var short := dead.replace("{name}", "Lena Stan").replace("{spent}", "3.5")
	var widest := dead.replace("{name}", String(words["same_name"]).replace("{name}", who).replace("{district}", str(top)) + " (2)").replace("{spent}", "55.0")
	var lists := {"one name": [short], "short": [short, short, short, short], "widest": [widest, widest, widest, widest], "mixed, odd": [short, widest, widest, short, short], "long": []}
	for i in 30:
		lists["long"].append(widest if i % 3 == 0 else short)
	for large: bool in [false, true]:
		GameSettings.large_text = large
		desk._show_ending()
		await process_frame
		await process_frame
		await _check_roll_columns(desk, "a real run", large)
		for id: String in lists:
			var lines: Array[String] = []
			lines.assign(lists[id])
			desk._show_roll_call({"title": "T", "lines": lines, "dead": lines.map(func(_l: String) -> bool: return true), "payoffs": [] as Array[String], "named": ["M"], "named_dead": [false], "fates": ["F"]})
			await process_frame
			await process_frame
			await _check_roll_columns(desk, id, large)
	GameSettings.large_text = false
	desk._heartbeat.stop()
	frame.queue_free()
	await process_frame


func _check_roll_columns(desk: Control, id: String, large: bool) -> void:
	var roll: RichTextLabel = desk._roll_text
	var n: int = desk._reveal_marks.size()
	var boxes := await _roll_name_boxes(roll)
	var bar := roll.get_v_scroll_bar()
	var right := roll.size.x - (bar.size.x if bar.visible else 0.0)
	var row_h := roll.get_theme_font("normal_font").get_height(roll.get_theme_font_size("normal_font_size"))
	var ok := n > 0 and boxes.size() == n
	var least := INF
	for i in boxes.size():
		ok = ok and boxes[i].end.x <= right and boxes[i].size.y < 1.5 * row_h  # inside the list, on one row (probed in steps of 4 px)
		if i % desk.ROLL_COLUMNS > 0:
			least = minf(least, boxes[i].position.x - boxes[i - 1].end.x)
			ok = ok and absf(boxes[i].position.y - boxes[i - 1].position.y) < 0.5 * row_h
	check(ok and (least >= 32.0 or n == 1), "roll call columns: %s, %s text: names in one row stand clearly apart (%s; %d of %d names found)" % [id, "large" if large else "normal", "%.0f px" % least if n > 1 else "one name", boxes.size(), n])


## Where each dead name of the roll call stands, in its content's coordinates. The engine has no call for that, but it
## finds the [hint] under a point: every name gets one (the cells stay as the desk wrote them), then the list is probed.
func _roll_name_boxes(roll: RichTextLabel) -> Array[Rect2]:
	var cell := RegEx.create_from_string("(\\[cell[^\\]]*\\]\\[color=[^\\]]*\\])(.*?)(\\[/color\\]\\[/cell\\])")
	var txt := ""
	var at := 0
	var n := 0
	for m: RegExMatch in cell.search_all(roll.text):
		txt += roll.text.substr(at, m.get_start() - at) + "%s[hint=%d]%s[/hint]%s" % [m.get_string(1), n, m.get_string(2), m.get_string(3)]
		at = m.get_end()
		n += 1
	roll.text = txt + roll.text.substr(at)
	roll.visible_characters = -1
	await process_frame
	await process_frame
	var found := {}
	var bar := roll.get_v_scroll_bar()
	var top := 0.0
	while true:
		bar.value = top
		for y in range(0, int(roll.size.y), 4):
			for x in range(0, int(roll.size.x), 2):
				var tip := roll.get_tooltip(Vector2(x, y))
				if tip != "":
					var p := Rect2(x, y + bar.value, 2, 4)
					found[int(tip)] = (found[int(tip)] as Rect2).merge(p) if found.has(int(tip)) else p
		if top + roll.size.y >= roll.get_content_height():
			break
		top += roll.size.y / 2.0
	var boxes: Array[Rect2] = []
	for i in n:
		if found.has(i):
			boxes.append(found[i])
	return boxes


## Backlog "Skin layer", slice 1: the desk's palette and style boxes live in scripts/ui/skin.gd, built
## in code, with NO visual change (every value below is the desk's look before the move).
func _test_skin() -> void:
	var desk_src := FileAccess.get_file_as_string("res://scripts/ui/desk.gd")
	check(not desk_src.contains("StyleBoxFlat.new()"), "skin: desk.gd builds no style boxes itself (Skin does)")
	check(not desk_src.contains("Color(\"#"), "skin: desk.gd has no hex colour literals (palette in Skin)")
	var skin_src := FileAccess.get_file_as_string("res://scripts/ui/skin.gd")
	check(not skin_src.contains(".tres") and not skin_src.contains("load(") and not skin_src.contains(".ttf") and not skin_src.contains(".otf"), "skin: the Theme is built in code (no loaded theme or font files)")
	var pinned := {"C_BG": "f4efe6", "C_INK": "2b2a33", "C_ACCENT": "d9708f", "C_GOOD": "5c9e7a", "C_SMOG": "6f6a5e", "C_CITATION": "b8323f", "C_DENY": "b8323f", "C_RECAP": "5a5866", "C_DEAD": "4a4852"}
	var desk_script: GDScript = load("res://scripts/ui/desk.gd")
	var consts := desk_script.get_script_constant_map()
	for k: String in pinned:
		check(consts.has(k) and consts[k] == Color("#" + pinned[k]), "skin: desk %s unchanged (#%s)" % [k, pinned[k]])
	var th := GameSkin.build_theme()
	check(th.get_color("font_color", "Label") == Color("#2b2a33") and th.get_font_size("font_size", "Label") == 16 and th.get_color("default_color", "RichTextLabel") == Color("#2b2a33") and th.get_font_size("font_size", "Button") == 18, "skin: build_theme() carries the desk's ink and font sizes")
	var tpb := th.get_stylebox("panel", "PanelContainer") as StyleBoxFlat
	check(tpb != null and tpb.bg_color == Color.WHITE and tpb.border_color == Color("#2b2a33") and tpb.border_width_top == 2 and tpb.content_margin_left == 16, "skin: build_theme() carries the desk's panel box (white, ink border 2, padding 16)")
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	var sb: StyleBoxFlat = desk._approve.get_theme_stylebox("normal")
	check(sb.bg_color == Color.WHITE and sb.border_color == Color("#5c9e7a") and sb.border_width_left == 4 and sb.border_width_bottom == 4 and sb.corner_radius_top_left == 6, "skin: APPROVE normal box unchanged (white, green border 4, corner 6)")
	sb = desk._approve.get_theme_stylebox("hover")
	check(sb.bg_color == Color.WHITE.lerp(Color("#5c9e7a"), 0.15) and sb.border_color == Color("#5c9e7a") and sb.border_width_right == 4 and sb.corner_radius_bottom_left == 6, "skin: APPROVE hover box unchanged (light green tint)")
	sb = desk._deny.get_theme_stylebox("pressed")
	check(sb.bg_color == Color("#b8323f") and sb.border_color == Color("#b8323f").darkened(0.2), "skin: DENY pressed box unchanged (fills with its colour)")
	sb = desk._deny.get_theme_stylebox("disabled")
	check(sb.bg_color == Color("#f4efe6").darkened(0.04) and sb.border_color == Color("#6f6a5e").lightened(0.4), "skin: disabled stamp box unchanged")
	check(desk._approve.get_theme_color("font_color") == Color("#5c9e7a").darkened(0.2) and desk._deny.get_theme_color("font_pressed_color") == Color.WHITE and desk._deny.get_theme_color("font_disabled_color") == Color("#6f6a5e").lightened(0.3), "skin: stamp font colours unchanged")
	check(desk._approve.get_theme_font_size("font_size") == desk.STAMP_FONT, "skin: stamp font size unchanged")
	sb = desk._overlay.get_theme_stylebox("panel")
	check(sb.bg_color == Color("#f4efe6") and sb.border_color == Color("#d9708f") and sb.border_width_top == desk.OVERLAY_BORDER and sb.corner_radius_bottom_right == desk.OVERLAY_CORNER and sb.content_margin_left == desk.MARGIN, "skin: overlay card box unchanged")
	sb = desk._citation.get_theme_stylebox("panel")
	check(sb.bg_color == Color("#fbe9e9") and sb.border_color == Color("#b8323f") and sb.border_width_right == 2 and sb.corner_radius_top_right == 4 and is_equal_approx(sb.content_margin_top, desk.PAD * 0.75), "skin: citation slip box unchanged")
	sb = desk._concluded_slot.get_theme_stylebox("panel")
	check(sb.bg_color == Color("#f4efe6").darkened(0.06) and sb.border_color == Color("#4a4852") and sb.border_width_left == 2 and sb.corner_radius_top_left == 4 and is_equal_approx(sb.content_margin_left, desk.PAD * 0.75) and sb.content_margin_top == 4, "skin: case-concluded tag box unchanged")
	check(desk.PAD == 16, "skin: desk panel padding unchanged (16)")
	var pb: StyleBoxFlat = desk._file_card.get_theme_stylebox("panel")
	check(pb.bg_color == Color.WHITE and pb.border_color == Color("#2b2a33") and pb.border_width_left == 2 and pb.corner_radius_top_left == 0 and pb.content_margin_left == desk.PAD, "skin: desk panel box unchanged (white, ink border 2, square)")
	desk.queue_free()
	await process_frame


## Skin layer, slice 2a: the title screen, portrait and ending-sky palettes and the title buttons moved into
## GameSkin with NO visual change. Every value below is the literal the file had before the move.
func _test_skin_slice2a() -> void:
	for f: String in ["title_screen", "citizen_portrait", "ending_sky"]:
		var src := FileAccess.get_file_as_string("res://scripts/ui/%s.gd" % f)
		var lit := RegEx.create_from_string("Color\\(\\s*[0-9.]|Color\\.html\\(")
		check(not src.contains("Color(\"#") and lit.search(src) == null and not src.contains("StyleBoxFlat.new()"), "skin 2a: %s.gd has no hex colours or style boxes of its own" % f)
	var pins := {
		"title_screen": {"C_INK": "2b2a33", "C_ACCENT": "d9708f", "SKY_TOP": "f6d6df", "SKY_BOTTOM": "f4efe6", "GROUND": "e6d9c6", "SUN": "f7c9a0"},
		"citizen_portrait": {"BACKDROP": "f1c6d3", "JUMPER": "bfe3f0", "SKIN": "f2cfb6", "SKIN_OLD": "e6d5c8", "HAIR_YOUNG": "5a3b2e", "HAIR_GREY": "a9a39a", "HAIR_WHITE": "eeeae4", "INK": "2b2a33", "BLUSH": "e8909f"},
		"ending_sky": {"SKY_CLEAN": "bfe3f0", "SUN_CLEAN": "ffd98a", "SUN_SMOG": "8a8070"},
	}
	for f: String in pins:
		var consts := (load("res://scripts/ui/%s.gd" % f) as GDScript).get_script_constant_map()
		for k: String in pins[f]:
			check(consts.has(k) and consts[k] == Color("#" + pins[f][k]), "skin 2a: %s %s unchanged (#%s)" % [f, k, pins[f][k]])
	var tc := (load("res://scripts/ui/title_screen.gd") as GDScript).get_script_constant_map()
	check(tc["DOME_FILL"] == Color(1, 1, 1, 0.28) and tc["DOME_RIM"] == Color(1, 1, 1, 0.75), "skin 2a: title dome fill and rim unchanged")
	check(tc["TOWER_COLOURS"] == [Color("#bfe3f0"), Color("#e7c6e8"), Color("#c9e4c5"), Color("#f1c6d3")], "skin 2a: title tower colours unchanged")
	var ts := TitleScreen.new()
	ts.setup({}, true)
	root.add_child(ts)
	await process_frame
	var accent := Color("#d9708f")
	var want := {
		ts.begin_button: {"normal": accent, "hover": accent.lightened(0.12), "pressed": accent.darkened(0.15), "font": Color.WHITE},
		ts.quit_button: {"normal": Color.WHITE, "hover": Color.WHITE.lerp(accent, 0.12), "pressed": Color.WHITE.darkened(0.15), "font": Color("#2b2a33")},
	}
	for b: Button in want:
		check(not b.has_theme_stylebox_override("disabled") and not b.has_theme_stylebox_override("focus"), "skin 2a: title %s gains no new box state" % b.text)
		check(b.get_theme_font_size("font_size") == 22, "skin 2a: title %s font size unchanged (22)" % b.text)
		for state: String in ["normal", "hover", "pressed"]:
			var sb := b.get_theme_stylebox(state) as StyleBoxFlat
			check(sb != null and sb.bg_color.is_equal_approx(want[b][state]) and sb.border_color == accent and sb.border_width_left == 3 and sb.border_width_bottom == 3 and sb.corner_radius_top_left == 8 and sb.corner_radius_bottom_right == 8 and sb.content_margin_left == -1 and sb.content_margin_top == -1, "skin 2a: title %s %s box unchanged" % [b.text, state])
		for k: String in ["font_color", "font_hover_color", "font_pressed_color"]:
			check(b.get_theme_color(k) == want[b]["font"], "skin 2a: title %s %s unchanged" % [b.text, k])
	ts.queue_free()
	await process_frame
	var boxes := GameSkin.stamp_boxes(Color("#5c9e7a"))
	var fonts := GameSkin.stamp_font_colors(Color("#5c9e7a"))
	check(boxes.is_typed() and boxes.get_typed_value_builtin() == TYPE_OBJECT and fonts.is_typed() and fonts.get_typed_value_builtin() == TYPE_COLOR and boxes.size() == 4 and fonts.size() == 4, "skin 2a: stamp boxes and font colours are typed dictionaries (4 states each)")


## Skin layer, slice 2b-i: the desk's font sizes, its _label/_rich/_button font overrides and its feel timings moved
## into GameSkin with NO visual change. Every value below is the literal desk.gd had before the move. The 2D art pass
## may re-bless these literals when it changes the look on purpose (an item that says so; log each one).
func _test_skin_slice2b() -> void:
	var pins := {
		"RECAP_FONT": 16, "STAMP_FONT": 26, "CONSEQUENCE_FONT": 18, "ROLL_FONT": 14,
		"SLAM_TIME": 0.12, "SLAM_SCALE": 1.8, "GHOST_HOLD": 0.08, "SQUASH": Vector2(1.15, 0.85),
		"SHAKE_STEP": 0.035, "SHAKE_DEAD": 1.6, "GHOST_TIME": 0.3, "SLIDE_TIME": 0.25, "CONCLUDE_HOLD": 2.5,
		"RECAL_START": 0.5, "RECAL_STRIKE": 0.4, "RECAL_TYPE_PER_CHAR": 0.06, "RECAL_ROW_GAP": 0.35,
		"ROLL_SCROLL_DELAY": 2.0, "SKY_FADE_IN": 1.0, "SKY_HOLD": 1.5, "SKY_SETTLE": 1.0, "ROLL_SCROLL_PER_PX": 0.04,
		"REVEAL_DEAD_STEP": 0.8, "REVEAL_DEAD_BUDGET": 12.0, "REVEAL_OTHERS_HOLD": 1.0, "REVEAL_FADE": 0.8,
		"REVEAL_SILENCE": 2.0, "REVEAL_MAX": 30.0, "REVEAL_BPM": 72.0, "SKIP_ARM": 0.4,
	}
	var desk_consts := (load("res://scripts/ui/desk.gd") as GDScript).get_script_constant_map()
	var skin_consts := (load("res://scripts/ui/skin.gd") as GDScript).get_script_constant_map()
	var desk_src := FileAccess.get_file_as_string("res://scripts/ui/desk.gd")
	for k: String in pins:
		check(skin_consts.has(k) and skin_consts[k] == pins[k] and typeof(skin_consts[k]) == typeof(pins[k]), "skin 2b: GameSkin.%s unchanged (%s)" % [k, pins[k]])
		check(desk_consts.has(k) and desk_consts[k] == pins[k], "skin 2b: desk %s still reads %s" % [k, pins[k]])
		var alias := RegEx.create_from_string("(?m)^const %s(: [^=]+ =| :=) GameSkin\\.%s\\b" % [k, k])
		check(alias.search(desk_src) != null, "skin 2b: desk %s is an alias of GameSkin (one source)" % k)
	var shake: Array[Vector2] = [Vector2(7, -4), Vector2(-6, 3), Vector2(4, 2), Vector2(-2, -1), Vector2.ZERO]
	check(skin_consts["SHAKE_OFFSETS"] == shake and desk_consts["SHAKE_OFFSETS"] == shake and desk_src.contains("const SHAKE_OFFSETS: Array[Vector2] = GameSkin.SHAKE_OFFSETS"), "skin 2b: shake offsets unchanged and read from GameSkin")
	check(is_equal_approx(desk_consts["SLIDE_DELAY"], 0.2) and is_equal_approx(desk_consts["TICK_TIME"], 0.35) and is_equal_approx(desk_consts["SKY_REVEAL"], 3.5), "skin 2b: derived desk timings unchanged (slide delay 0.2, tick 0.35, sky reveal 3.5)")
	var no_inline := RegEx.create_from_string("add_theme_font_size_override\\(\"(normal_|bold_)?font_size\", (size|GameSkin\\.BUTTON_FONT)\\)")
	check(no_inline.search(desk_src) == null, "skin 2b: desk _label/_rich/_button set no font overrides themselves (GameSkin does)")
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	var l: Label = desk._label("x", 28)
	check(l.get_theme_font_size("font_size") == 28 and l.get_theme_color("font_color") == Color("#2b2a33"), "skin 2b: a desk label keeps its size and ink")
	var r: RichTextLabel = desk._rich(20)
	check(r.get_theme_font_size("normal_font_size") == 20 and r.get_theme_font_size("bold_font_size") == 20 and r.get_theme_color("default_color") == Color("#2b2a33") and r.bbcode_enabled and r.scroll_active and not r.fit_content, "skin 2b: a desk rich label keeps its sizes, ink and flags")
	var b: Button = desk._button("x", func() -> void: pass)
	check(b.get_theme_font_size("font_size") == 18 and b.focus_mode == Control.FOCUS_NONE and b.custom_minimum_size == Vector2(160, 48), "skin 2b: a desk button keeps font 18, no focus, 160x48")
	check(desk._approve.get_theme_font_size("font_size") == 26 and desk._consequence.get_theme_font_size("font_size") == 18, "skin 2b: stamp (26) and consequence (18) font sizes unchanged on the real desk")
	for n: Node in [l, r, b]:
		n.free()
	desk.queue_free()
	await process_frame


## Skin layer, slice 2b-ii: build_theme() is applied at the desk root and the per-node overrides it duplicated are
## gone (the _panel box, the consequence line's second ink), with NO visual change. The count pins the number of
## add_theme_*_override calls left in desk.gd: it must not go up (a new inline look belongs in GameSkin) nor down
## (a dropped override needs this test updated on purpose, i.e. a look check below). Was 31, now 29 (QA 12-09).
func _test_skin_slice2b_ii() -> void:
	var desk_src := FileAccess.get_file_as_string("res://scripts/ui/desk.gd")
	# Code lines only: a comment that mentions an override call must not move the count (QA).
	var code_lines := PackedStringArray()
	for line: String in desk_src.split("\n"):
		if not line.strip_edges().begins_with("#"):
			code_lines.append(line)
	var calls := RegEx.create_from_string("add_theme_[a-z_]+_override\\(").search_all("\n".join(code_lines)).size()
	check(calls == 29, "skin 2b-ii: desk.gd has exactly 29 add_theme_*_override calls (was 31; got %d)" % calls)
	check(desk_src.contains("theme = GameSkin.build_theme()"), "skin 2b-ii: the desk applies GameSkin.build_theme() at its root")
	# Every widget the desk makes at runtime (recal rows, card buttons, roll call) goes through _label/_rich/_button,
	# which set their own ink and size, so the Theme cannot restyle one later (QA: the tree walk below is one moment).
	for ctor: String in ["Label.new()", "RichTextLabel.new()", "Button.new()"]:
		var n := RegEx.create_from_string("(?<![A-Za-z])" + ctor.replace("(", "\\(").replace(")", "\\)")).search_all(desk_src).size()
		check(n == 1, "skin 2b-ii: desk.gd creates %s only in its styling helper (got %d)" % [ctor, n])
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	var th: Theme = desk.theme
	check(th != null and th.get_color("font_color", "Label") == Color("#2b2a33") and th.get_font_size("font_size", "Button") == 18 and th.get_color("default_color", "RichTextLabel") == Color("#2b2a33"), "skin 2b-ii: the desk root carries the game Theme")
	# Every PanelContainer in the desk (title screen included) either keeps its own box or shows the Theme's desk
	# panel exactly as before (white, ink border 2 on every side, square, padding PAD); only the 3 desk panels rely on it.
	var themed: Array[Node] = []
	for n: Node in desk.find_children("*", "PanelContainer", true, false):
		var pc := n as PanelContainer
		if pc.has_theme_stylebox_override("panel"):
			continue
		themed.append(pc)
		var sb := pc.get_theme_stylebox("panel") as StyleBoxFlat
		check(sb != null and sb.bg_color == Color.WHITE and sb.border_color == Color("#2b2a33") and sb.border_width_left == 2 and sb.border_width_top == 2 and sb.border_width_right == 2 and sb.border_width_bottom == 2 and sb.corner_radius_top_left == 0 and sb.content_margin_left == 16 and sb.content_margin_top == 16 and sb.content_margin_right == 16 and sb.content_margin_bottom == 16, "skin 2b-ii: themed panel %s keeps the desk panel look" % pc.name)
	check(themed.size() == 3 and desk._file_card in themed and desk._file_ghost in themed, "skin 2b-ii: exactly the 3 desk panels (rules, file card, ghost) take their box from the Theme (got %d)" % themed.size())
	check(desk._title_screen.find_children("*", "PanelContainer", true, false).is_empty(), "skin 2b-ii: the title screen has no PanelContainer the Theme could restyle")
	# The Theme must not restyle anything else: every Label, RichTextLabel and Button in the desk (title screen
	# included) still sets the ink and size the Theme would otherwise change from the engine default.
	var labels := desk.find_children("*", "Label", true, false)
	var riches := desk.find_children("*", "RichTextLabel", true, false)
	var buttons := desk.find_children("*", "Button", true, false)
	check(labels.size() > 3 and riches.size() > 3 and buttons.size() > 3, "skin 2b-ii: the walk sees the desk's labels, rich labels and buttons (not vacuous)")
	for n: Node in labels:
		check(n.has_theme_color_override("font_color") and n.has_theme_font_size_override("font_size"), "skin 2b-ii: label %s sets its own ink and size (Theme changes nothing)" % n.name)
	for n: Node in riches:
		check(n.has_theme_color_override("default_color"), "skin 2b-ii: rich label %s sets its own ink" % n.name)
	for n: Node in buttons:
		check(n.has_theme_font_size_override("font_size"), "skin 2b-ii: button %s sets its own font size" % n.name)
	check(desk._consequence.get_theme_color("font_color") == Color("#2b2a33") and desk._consequence.get_theme_font_size("font_size") == 18, "skin 2b-ii: the consequence line keeps ink and size 18")
	desk.queue_free()
	await process_frame


# ---------- 2D art pass, slice 2a: hover tilt + pip legend ----------

func _test_desk_hover_tilt() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 7)
	desk._show_intro()
	desk._begin_cases()
	await _settle()
	check(desk.TILT_DEG == GameSkin.TILT_DEG and desk.TILT_DEG > 0.0 and desk.TILT_DEG <= 3.0 and desk.TILT_TIME == GameSkin.TILT_TIME and desk.TILT_TIME > 0.0, "hover tilt: a small fixed angle and time, from GameSkin")
	check(desk._file_card.mouse_entered.get_connections().size() > 0, "hover tilt: the file card listens for the mouse entering")
	check(desk._file_card.mouse_exited.get_connections().size() > 0, "hover tilt: the file card listens for the mouse leaving")
	var row_rect: Rect2 = desk._stamps_row.get_global_rect()
	var a_rect: Rect2 = desk._approve.get_global_rect()
	var d_rect: Rect2 = desk._deny.get_global_rect()
	desk._file_card.mouse_entered.emit()
	check(desk._tilt_tween != null and desk._tilt_tween.is_running(), "hover tilt: entering the card starts the tilt tween")
	# Stepped by hand (not wall-clock), so every runner sees the same tilt.
	desk._tilt_tween.custom_step(desk.TILT_TIME + 0.01)
	await process_frame
	check(is_equal_approx(desk._file_card.rotation_degrees, desk.TILT_DEG) and desk._file_card.pivot_offset.is_equal_approx(desk._file_card.size / 2.0), "hover tilt: the card leans TILT_DEG about its centre")
	check(desk._stamps_row.get_global_rect() == row_rect and desk._approve.get_global_rect() == a_rect and desk._deny.get_global_rect() == d_rect and not desk._approve.disabled and not desk._deny.disabled, "hover tilt: the stamp buttons' click areas never move and stay enabled")
	check(not desk._file_card.is_ancestor_of(desk._stamps_row) and desk._file_card.get_parent() == desk._shake, "hover tilt: only the file card turns (the stamps are outside it)")
	desk._file_card.mouse_exited.emit()  # headless mouse at (0, 0): outside the upright card
	desk._tilt_tween.custom_step(desk.TILT_TIME + 0.01)
	check(is_equal_approx(desk._file_card.rotation_degrees, 0.0), "hover tilt: leaving the card stands it back up")
	# A stamp stands the leaning card up at once (the next file arrives upright).
	desk._file_card.mouse_entered.emit()
	desk._tilt_tween.custom_step(desk.TILT_TIME + 0.01)
	check(desk._file_card.rotation_degrees > 0.0, "hover tilt: leaning before the stamp (the next check is not vacuous)")
	desk._stamp("approve")
	check(desk._file_card.rotation_degrees == 0.0 and (desk._tilt_tween == null or not desk._tilt_tween.is_valid()), "hover tilt: a stamp stands the card up and stops the tilt")
	await _settle()
	# Headless the mouse rests at (0, 0), off the card: the slide-in's re-tilt must not lean the new file.
	check(not desk._file_card.get_global_rect().has_point(desk._file_card.get_global_mouse_position()) and desk._file_card.rotation_degrees == 0.0, "hover tilt: the next file arrives upright when the mouse is not on it")
	# A pre-stamped (concluded) file leaving also stands the card up (its ghost is upright).
	desk._file_card.mouse_entered.emit()
	desk._tilt_tween.custom_step(desk.TILT_TIME + 0.01)
	check(desk._file_card.rotation_degrees > 0.0, "hover tilt: leaning before a concluded file leaves (not vacuous)")
	desk._play_stamp("concluded", String(desk._file_text.text))
	check(desk._file_card.rotation_degrees == 0.0, "hover tilt: a concluded file leaving stands the card up")
	await _settle()
	# The tilt's corner travel stays small (the slot clips): half the card width * sin(TILT_DEG) <= 6 px.
	check(desk._file_card.size.x / 2.0 * sin(deg_to_rad(desk.TILT_DEG)) <= 6.0, "hover tilt: the leaning corners move at most 6 px at 1280x720")
	# Start over mid-tilt: stopped, upright.
	desk._file_card.mouse_entered.emit()
	desk._tilt_tween.custom_step(desk.TILT_TIME * 0.5)
	check(desk._file_card.rotation_degrees > 0.0, "hover tilt: mid-tilt before Start over (the next check is not vacuous)")
	desk._show_intro()
	check(desk._file_card.rotation_degrees == 0.0 and (desk._tilt_tween == null or not desk._tilt_tween.is_valid()), "hover tilt: Start over stops the tilt with the card upright")
	await process_frame
	check(desk._file_card.rotation_degrees == 0.0, "hover tilt: stays upright after Start over")
	desk._stop_shake()
	desk.queue_free()
	await process_frame


## Backlog "the tilted card's outline" (2026-12-17 panel): the leaning file keeps all four corners, outline
## included, inside its clip at 1280 and 1680 px wide, and the file keeps the slot's full size.
func _test_desk_file_outline() -> void:
	for win: Vector2 in [Vector2(1280, 720), Vector2(1680, 1050)]:
		var frame := Control.new()
		frame.size = win
		root.add_child(frame)
		var desk: Control = load("res://scenes/main.tscn").instantiate()
		frame.add_child(desk)
		await process_frame
		desk.sim = ShiftSim.new(Content.load_all(), 7)
		desk._show_intro()
		desk._begin_cases()
		await process_frame  # B2.6a: two frames for the layout; the slide-in is stepped to its end, not waited for
		await process_frame
		desk._card_tween.custom_step(5.0)  # the slide-in is over: the card is at rest
		var slot: Rect2 = desk._file_slot.get_global_rect()
		var clip: Rect2 = desk._file_clip.get_global_rect()
		var at := "file outline, %d px wide" % int(win.x)
		check(desk._file_card.get_global_rect().is_equal_approx(slot) and desk._shake.get_global_rect().is_equal_approx(slot), "%s: upright, the file still fills its whole slot" % at)
		check(desk._file_clip.clip_contents and not desk._file_slot.clip_contents and desk._file_clip.is_ancestor_of(desk._file_card) and desk._file_clip.is_ancestor_of(desk._file_ghost) and not desk._shake.clip_contents and not desk._shake.get_parent().clip_contents, "%s: one clip cuts the file and its ghost" % at)
		check(clip.is_equal_approx(slot.grow(desk.FILE_CLIP_REACH)), "%s: the clip reaches past the slot on every side" % at)
		check(not clip.intersects(desk._approve.get_global_rect()) and not clip.intersects(desk._rules_text.get_global_rect()) and Rect2(Vector2.ZERO, win).encloses(clip), "%s: the clip stays off the stamps, the rules and the window's edge" % at)
		for c: Control in [desk._file_clip, desk._shake, desk._shake.get_parent()]:
			check(c.mouse_filter == Control.MOUSE_FILTER_IGNORE, "%s: the holders take no clicks" % at)
		desk._tilt_card(true)
		desk._tilt_tween.custom_step(desk.TILT_TIME + 0.01)
		var t: Transform2D = desk._file_card.get_global_transform()
		var size: Vector2 = desk._file_card.size
		var inside := true
		var past := false
		for p: Vector2 in [Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)]:
			var corner := t * p
			inside = inside and clip.grow(-1.0).has_point(corner)  # 1 px spare for the line's soft edge
			past = past or not slot.grow(1.0).has_point(corner)
		check(past, "%s: the leaning corners do leave the slot (the next check is not vacuous)" % at)
		check(inside, "%s: all four leaning corners stay inside the clip" % at)
		desk._stop_tilt()
		frame.queue_free()
		await process_frame


## Backlog "Tilted file outline and Glass words", part 1: the Glass button's words stay readable while it is disabled
## (the look is spent, or the stamps are locked), at both text sizes, on its unchanged pale box.
func _test_glass_button_contrast() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 7)
	desk._show_intro()
	desk._begin_cases()
	var plain := Button.new()
	root.add_child(plain)
	var b: Button = desk._glass_btn
	check(b.get_theme_stylebox("disabled") == plain.get_theme_stylebox("disabled") and b.get_theme_color("font_color") == plain.get_theme_color("font_color"), "Glass button: the pale disabled box and the enabled words keep the engine's look")
	var box := b.get_theme_stylebox("disabled") as StyleBoxFlat
	var under: Color = GameSkin.BG.lerp(Color(box.bg_color, 1.0), box.bg_color.a)  # the box is see-through: what the eye gets
	var on_box := func(ink: Color) -> float: return _contrast(under.lerp(Color(ink, 1.0), ink.a), under)
	check(on_box.call(plain.get_theme_color("font_disabled_color")) < 2.0, "Glass button: the engine's disabled words were unreadable here (the next checks are not vacuous)")
	var was_large := GameSettings.large_text
	for large: bool in [false, true]:
		GameSettings.large_text = large
		desk._fit_texts()
		desk.sim.peeked_this_shift = false
		desk._set_desk_enabled(false)
		var locked: float = on_box.call(b.get_theme_color("font_disabled_color"))
		check(b.disabled and b.get_draw_mode() == BaseButton.DRAW_DISABLED and locked >= 4.5, "Glass button, large %s: locked but unspent reads >= 4.5:1 (%.1f)" % [large, locked])
		desk._set_desk_enabled(true)
		check(not b.disabled, "Glass button, large %s: open again before the look (the next check is not vacuous)" % large)
		desk._peek()
		var spent: float = on_box.call(b.get_theme_color("font_disabled_color"))
		check(b.disabled and b.text.contains("seen today") and spent >= 4.5, "Glass button, large %s: the spent look reads >= 4.5:1 (%.1f)" % [large, spent])
	GameSettings.large_text = was_large
	plain.queue_free()
	desk.queue_free()
	await process_frame


## Backlog "Enabled Glass button words": the live button reads >= 4.5:1 in every state, each against that state's own
## box, at both text sizes; its states look different from each other and its box keeps the engine's size.
func _test_glass_button_live() -> void:
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(Content.load_all(), 7)
	desk._show_intro()
	desk._begin_cases()
	var plain := Button.new()
	root.add_child(plain)
	var b: Button = desk._glass_btn
	var under := func(from: Control, state: String) -> Color:  # the boxes are see-through: what the eye gets
		var bg := (from.get_theme_stylebox(state) as StyleBoxFlat).bg_color
		return GameSkin.BG.lerp(Color(bg, 1.0), bg.a)
	var reads := func(from: Control, state: String, word: String) -> float:
		var back: Color = under.call(from, state)
		var ink := from.get_theme_color(word)
		return _contrast(back.lerp(Color(ink, 1.0), ink.a), back)
	# [box, words]: focus has no fill of its own (a ring over the normal or the hover box).
	var looks := [["normal", "font_color"], ["hover", "font_hover_color"], ["pressed", "font_pressed_color"], ["hover_pressed", "font_hover_pressed_color"], ["normal", "font_focus_color"], ["hover", "font_focus_color"]]
	check(reads.call(plain, "normal", "font_color") < 4.5 and reads.call(plain, "hover", "font_hover_color") < 4.5, "live Glass button: the engine's own look fails here (the next checks are not vacuous)")
	check(not (b.get_theme_stylebox("focus") as StyleBoxFlat).draw_center, "live Glass button: focus is only a ring, so its words sit on the normal or hover box")
	var was_large := GameSettings.large_text
	for large: bool in [false, true]:
		GameSettings.large_text = large
		desk._fit_texts()
		desk._set_desk_enabled(true)
		check(not b.disabled and b.text.contains("1 look today") and b.modulate == Color.WHITE and b.self_modulate == Color.WHITE, "live Glass button, large %s: open and drawn untinted" % large)
		for look: Array in looks:
			var r: float = reads.call(b, look[0], look[1])
			check(r >= 4.5, "live Glass button, large %s: %s on the %s box reads >= 4.5:1 (%.1f)" % [large, look[1], look[0], r])
	GameSettings.large_text = was_large
	var shades: Array[float] = []
	for state: String in ["disabled", "normal", "hover", "pressed"]:
		shades.append((under.call(b, state) as Color).get_luminance())
	check(shades[0] - shades[1] > 0.2 and shades[1] - shades[2] > 0.08 and shades[2] - shades[3] > 0.05, "live Glass button: clearly darker than the spent one, darker again on hover, darkest pressed (%s)" % [shades])
	var same_size := true
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var engine_box := plain.get_theme_stylebox("pressed" if state == "hover_pressed" else state)
		same_size = same_size and b.get_theme_stylebox(state).get_minimum_size() == engine_box.get_minimum_size() and b.get_theme_stylebox(state) != engine_box
	check(same_size, "live Glass button: its own boxes, as large as the engine's (no shift on hover or press)")
	check((plain.get_theme_stylebox("normal") as StyleBoxFlat).bg_color != (b.get_theme_stylebox("normal") as StyleBoxFlat).bg_color, "live Glass button: the engine's shared box is not changed")
	plain.queue_free()
	desk.queue_free()
	await process_frame


## Backlog "Tilted file outline and Glass words", part 2: without a portrait the Glass words keep PAD from the
## panel's edges, for every line and the quiet text, without getting smaller. (The outline part waits for the panel.)
func _test_glass_words_pad() -> void:
	var content := Content.load_all()
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.sim = ShiftSim.new(content, 7)
	desk._show_intro()
	desk._begin_cases()
	await process_frame
	var was_large := GameSettings.large_text
	var lines: Array[String] = [""]
	for id: String in content["glass"]["levels"]:
		var lv: Dictionary = content["glass"]["levels"][id]
		for line: Variant in lv["approved"].values() + lv["idle"]:
			lines.append(String(content["glass"]["yesterday_cue"]) + String(line).replace("{name}", "Bartholomew Featherstone"))
	for lv: Dictionary in content["calibration"]["levels"]:
		lines.append(String(lv["glass_peek"]))
	check(lines.size() > 10, "Glass words: the walk sees the lines (%d)" % lines.size())
	var gl: Label = desk._glass_text
	for large: bool in [false, true]:
		GameSettings.large_text = large
		var padded := true
		var same := true
		var fits := true
		for line in lines:
			for denied: String in ["", "x"]:
				desk._refresh_glass(line, -1.0, denied)
				desk._fit_texts()
				var r := gl.get_rect()
				padded = padded and is_equal_approx(r.position.x, desk.PAD) and is_equal_approx(r.end.x, desk._glass_view.size.x - desk.PAD)
				var size := gl.get_theme_font_size("font_size")
				var room: float = desk._glass_view.size.y - (desk.GLASS_DENIED_H if denied != "" else 0.0)
				fits = _check_soft(gl.get_line_count() * gl.get_line_height() <= room, "Glass words, large %s: '%s' fits %.0f px" % [large, line.left(30), room]) and fits
				gl.offset_left = 0.0
				gl.offset_right = 0.0
				desk._fit_texts()
				same = _check_soft(gl.get_theme_font_size("font_size") == size, "Glass words, large %s: '%s' is as large as without the PAD" % [large, line.left(30)]) and same
		check(padded, "Glass words, large %s: PAD at both sides without a portrait" % large)
		check(fits, "Glass words, large %s: every line still fits the Glass" % large)
		check(same, "Glass words, large %s: the PAD costs no text size" % large)
	desk._refresh_glass("A line.", 0.5)
	check(gl.offset_left >= desk._glass_portrait.offset_right + desk.PAD - 0.5 and gl.offset_right == -desk.PAD, "Glass words: beside a portrait they keep clear of it, as before")
	GameSettings.large_text = was_large
	desk._stop_shake()
	frame.queue_free()
	await process_frame


func _test_desk_pip_legend() -> void:
	var content := Content.load_all()
	var legend := String(content["calibration"].get("pip_legend", ""))
	check(legend.begins_with(ShiftSim.PIP_STAKE + " ") and not legend.contains("[") and legend.length() <= 30, "pip legend: data text starts with the hollow pip glyph, no BBCode, short")
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	var with_legend := 0
	var without := 0
	var rings := 0
	var ring_bad := 0
	var reveal_legend := 0
	var style_tags := RegEx.create_from_string("\\[/?(font_size|color)[^\\]]*\\]")
	var ok := true
	var detail := ""
	desk.sim = ShiftSim.new(content, 7)
	for day in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		_keep_clerk_alive(desk.sim)
		while desk.case_index < desk.sim.cases.size():
			var c: Dictionary = desk.sim.cases[desk.case_index]
			# INTENT CHANGE (item "Pip legend shows the ring shape" allows migrating this check; intent kept): the
			# legend's leading "o" is now drawn as the ring [img], so the legend is read from the displayed text with
			# the pip shapes read back as glyphs and the size/colour tags removed. Stricter: the ring checks below.
			var raw := String(desk._file_text.text)
			var txt := style_tags.sub(PipShapes.to_glyphs(raw), "", true)
			# INTENT CHANGE (Reveal swap in place, desk half, 2026-12-12; the item allows migrating this check):
			# "never once the years are a number" now means the number the file SHOWS: an untouched file 1 on a reveal
			# day shows yesterday's level (day 5: pips + legend under 'retired'), so want/line/tint use that level.
			# Same comparisons; stricter: the day-5 reveal file must carry the legend (reveal_legend == 1).
			var lvl: String = desk.sim.reveal_from_level() if desk.case_index == 0 else ""
			var line: String = desk.sim.years_line(c, -1.0, lvl)
			var want: bool = not desk.sim.years_as_number(lvl) and line.contains(ShiftSim.PIP_STAKE)
			if lvl != "" and want:
				reveal_legend += 1
			var has := txt.contains(legend)
			if want:
				# The legend's ring is the same shape, size and tint as the Vitality ring, never the letter "o".
				var ring := PipShapes.tag(ShiftSim.PIP_STAKE, desk._pip_tint(c, lvl))
				var p_at := raw.find("Price: ")
				var r_at := raw.find(ring, p_at)
				rings += 1
				if r_at < 0 or raw.find(ring) >= p_at or not raw.substr(r_at + ring.length()).begins_with("[font_size=") or raw.contains(legend):
					ring_bad += 1
			if want:
				with_legend += 1
			else:
				without += 1
			# The legend sits on the Price line (after the pips; the years line has no room), only once.
			var ok_here: bool = has == want and txt.count(legend) <= 1
			if want:
				var at := txt.find("Price: ")
				var nl := txt.find("\n", at)
				# Test contract slice 1: the years row is found by its separator, not its glyphs (intent kept).
				ok_here = ok_here and desk.shown_years()["line"] == line and at > txt.find("\nWellness ") and txt.find(legend) > at and (nl < 0 or txt.find(legend) < nl)
			if not ok_here and detail == "":
				detail = "day %d file %d" % [desk.sim.day, desk.case_index + 1]
			ok = ok and ok_here
			desk._stamp("deny")
		var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
		_last_beat(desk)
		desk._directive_chosen(d["options"][0]["id"])
	check(ok and with_legend > 0 and without > 0 and reveal_legend == 1, "pip legend: shown on the Price line of every file with a hollow pip, never once the years are a number (%d with, %d without, %d on a reveal file) %s" % [with_legend, without, reveal_legend, detail])
	check(rings == with_legend and ring_bad == 0, "pip legend: its ring is the Vitality ring's shape, size and tint, before the small muted words, never the letter (%d of %d bad)" % [ring_bad, rings])
	desk._stop_shake()
	desk.queue_free()
	await process_frame


## Test contract, slice 1 (docs/TEST_CONTRACT.md): (1) every desk member the tests name (desk.<name>) exists,
## so a rename fails here, once, by name; (2) desk.shown_years()/ghost_years() read the DISPLAYED text, not
## the sim (planted text changes the answer), find red, undo escapes, and match the sim on a real file.
func _test_desk_contract() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	var src := FileAccess.get_file_as_string("res://tests/run_tests.gd")
	var re := RegEx.create_from_string("(?<![/\\w])desk\\.(?!gd\\b)([A-Za-z_][A-Za-z0-9_]*)")
	var consts: Dictionary = desk.get_script().get_script_constant_map()
	var names := {}
	for m: RegExMatch in re.search_all(src):
		names[m.get_string(1)] = true
	var missing: Array[String] = []
	for n: String in names:
		if not (n in desk or desk.has_method(n) or consts.has(n) or desk.has_signal(n)):
			missing.append(n)
	check(names.size() > 50 and missing.is_empty(), "test contract: every desk member the tests use exists (%d names; missing %s)" % [names.size(), missing])
	desk.sim = ShiftSim.new(content, 3)
	desk._show_intro()
	desk._begin_cases()
	var c: Dictionary = desk.sim.cases[0]
	var real: Dictionary = desk.shown_years()
	check(real["line"] == desk.sim.years_line(c) and bool(real["red"]) == desk.sim.pips_red(c), "test contract: shown_years() matches the first file's years line and colour")
	var keep := String(desk._file_text.text)
	var red := "[color=#%s]" % desk.C_CITATION.to_html(false)
	desk._file_text.text = "[b]FILE 1 / 5[/b]\n\nX\nAge 30   -   District 2\nWellness 50   -   %sVitality [lb]zq[/color]\nRequests: y" % red
	var planted: Dictionary = desk.shown_years()
	check(planted["line"] == "Vitality [zq" and bool(planted["red"]), "test contract: shown_years() reads the displayed text (red found, escapes undone): %s" % planted)
	desk._file_text.text = "[b]FILE 1 / 5[/b]\n\nX\nAge 30   -   District 2\nWellness 50\nRequests: y"
	check(desk.shown_years()["line"] == "" and not bool(desk.shown_years()["red"]), "test contract: no years segment -> empty line, not red")
	desk._file_text.text = keep
	desk._ghost_text.text = keep
	check(desk.ghost_years()["line"] == real["line"], "test contract: ghost_years() reads the ghost file the same way")
	# Slice 2 (2026-12-10): file text, status bar and consequence line.
	desk._file_text.text = "[b]FILE 1 / 5[/b]\n[url=price]12 Cur[/url] [lb]tip[rb] [color=#ff0000]Ink[/color]"
	check(desk.shown_file() == "FILE 1 / 5\n12 Cur [tip] Ink", "test contract: shown_file() is the displayed text (tags stripped, escapes undone): %s" % desk.shown_file())
	desk._file_text.text = keep
	check(desk.shown_file().contains(String(c["name"])) and not desk.shown_file().contains("[b]"), "test contract: shown_file() shows the real first file's name, no BBCode")
	desk._status.text = "planted status"
	desk._consequence.text = "planted consequence"
	check(desk.shown_status() == "planted status" and desk.shown_consequence() == "planted consequence", "test contract: shown_status()/shown_consequence() read the displayed labels")
	desk._consequence.text = ""
	check(desk.shown_consequence() == "", "test contract: no consequence line -> empty")
	# Slice 3 (2026-12-11): the Glass panel's line and its denied line.
	desk._glass_text.text = "planted glass"
	check(desk.shown_glass() == "planted glass", "test contract: shown_glass() reads the Glass label")
	desk._glass_denied.text = "planted denied"
	desk._glass_denied.visible = true
	check(desk.shown_glass_denied() == "planted denied", "test contract: shown_glass_denied() reads the visible denied line")
	desk._glass_denied.visible = false
	check(desk.shown_glass_denied() == "", "test contract: a hidden denied line reads as empty")
	# Slice 4 (2026-12-11): the overlay card (intro, directive, summary, ending).
	var keep_card := String(desk._overlay_text.text)
	desk._overlay_text.text = "[center][b]Planted [lb]card[/b]\n\n[color=#ff0000]Ink[/color][/center]"
	check(desk.shown_card() == "Planted [card\n\nInk", "test contract: shown_card() is the displayed card text (tags stripped, escapes undone): %s" % desk.shown_card())
	desk._overlay_text.text = keep_card
	desk._show_summary()
	check(desk.shown_card().contains(desk.sim.summary_title()) and not desk.shown_card().contains("[b]") and not desk.shown_card().contains("[center]"),
		"test contract: shown_card() shows the real summary card's title, no BBCode")
	# Slice 5 (2026-12-11): the ending card's button label.
	check(desk.shown_ending_button() == "", "test contract: no ending card yet -> shown_ending_button() is empty")
	desk._show_ending()
	check(desk.shown_ending_button() == desk.SKIP_TEXT, "test contract: the ending card's button reads Skip during the reveal")
	desk._ending_button.visible = false
	check(desk.shown_ending_button() == "", "test contract: a hidden ending button reads as empty")
	desk._ending_button.visible = true
	desk._overlay_buttons.visible = false
	check(desk.shown_ending_button() == "", "test contract: a hidden button row reads as empty")
	desk._overlay_buttons.visible = true
	desk._finish_reveal()
	check(desk.shown_ending_button() == desk.START_OVER_TEXT, "test contract: after the reveal the button reads Start over")
	desk._show_intro()
	check(desk.shown_ending_button() == "", "test contract: once a later card clears the buttons (same frame), the old ending button reads as empty")
	# Slice 6 (2026-12-11): the roll call list and the named line on the ending card.
	check(desk.shown_roll_call() == "" and desk.shown_roll_named() == "", "test contract: no ending card -> shown_roll_call()/shown_roll_named() are empty")
	desk._show_ending()
	var rc: Dictionary = desk.sim.roll_call()
	desk._roll_text.visible_characters = 1  # as if mid-reveal (this run may have no dead name to reveal)
	check(desk.shown_roll_call().length() > desk._roll_text.visible_characters and desk.shown_roll_call().contains(String(rc["title"])),
		"test contract: shown_roll_call() is the whole list mid-reveal, not the revealed part")
	desk._roll_text.visible_characters = -1
	check(desk.shown_roll_named().contains(String(rc["named"][-1])), "test contract: shown_roll_named() shows the named line")
	var keep_named := String(desk._roll_named.text)
	desk._roll_named.text = "[center][b]Planted [lb]named[/b][/center]"
	check(desk.shown_roll_named() == "Planted [named", "test contract: shown_roll_named() is the displayed line (tags stripped, escapes undone): %s" % desk.shown_roll_named())
	desk._roll_named.text = keep_named
	var keep_roll := String(desk._roll_text.text)
	desk._roll_text.text = "[center][b]Planted [lb]roll[/b][/center]"
	check(desk.shown_roll_call() == "Planted [roll", "test contract: shown_roll_call() is the displayed list (tags stripped, escapes undone): %s" % desk.shown_roll_call())
	desk._roll_text.text = keep_roll
	desk._roll_text.visible = false
	desk._roll_named.visible = false
	check(desk.shown_roll_call() == "" and desk.shown_roll_named() == "" and String(desk._roll_text.text) != "", "test contract: a hidden roll call reads as empty although it still holds text")
	desk._roll_text.visible = true
	desk._roll_named.visible = true
	desk._show_intro()
	check(desk.shown_roll_call() == "" and desk.shown_roll_named() == "", "test contract: a later card hides the roll call (same frame)")
	desk._stop_shake()
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


## 2D art pass slice 3: the full-screen CRT/dither pass. Headless runs do not render, so this pins the wiring and
## the rules (on top, never takes the mouse, static, faint); the look itself is checked by the web smoke screenshots.
func _test_desk_crt() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	var crt: CrtOverlay = desk.crt
	if not GameSkin.CRT_ON:  # the off switch: no overlay at all
		check(crt == null, "crt: GameSkin.CRT_ON false builds no overlay")
		desk.queue_free()
		await process_frame
		return
	check(crt != null and crt.get_parent() == desk, "crt: the desk builds the CRT overlay as its own child")
	if crt == null:
		desk.queue_free()
		await process_frame
		return
	var top := true
	for n: Node in desk.find_children("*", "CanvasLayer", true, false):
		if n != crt and (n as CanvasLayer).layer >= crt.layer:
			top = false
	check(crt.layer == GameSkin.CRT_LAYER and top and crt.visible, "crt: its CanvasLayer is above every other layer the desk draws, and visible")
	var rects := crt.get_children()
	var r: ColorRect = crt.rect
	check(rects.size() == 1 and rects[0] == r and r.mouse_filter == Control.MOUSE_FILTER_IGNORE and r.focus_mode == Control.FOCUS_NONE,
		"crt: one full-screen rect that never takes the mouse or focus (stamp buttons keep their click areas)")
	check(r.anchor_left == 0.0 and r.anchor_top == 0.0 and r.anchor_right == 1.0 and r.anchor_bottom == 1.0
		and r.size == desk.get_viewport_rect().size, "crt: the rect covers the whole screen (%s)" % r.size)
	var mat := r.material as ShaderMaterial
	check(mat != null and mat.shader != null and mat.shader.resource_path == "res://scripts/ui/crt.gdshader", "crt: the rect draws crt.gdshader")
	if mat == null or mat.shader == null:
		desk.queue_free()
		await process_frame
		return
	var code := mat.shader.code
	check(code.contains("shader_type canvas_item;") and code.contains("hint_screen_texture") and code.contains("mix(c,"),
		"crt: a canvas_item shader over the screen texture that mixes back to the untouched screen by strength")
	var moving := RegEx.create_from_string("\\b(TIME|rand\\w*|noise\\w*|hash\\w*)\\b")
	var no_comments := RegEx.create_from_string("//[^\\n]*").sub(code, "", true)
	check(moving.search(no_comments) == null, "crt: static and deterministic (no TIME, no noise or random in the shader)")
	var want := {"strength": GameSkin.CRT_STRENGTH, "levels": GameSkin.CRT_LEVELS, "scan_dark": GameSkin.CRT_SCAN_DARK,
		"scan_px": GameSkin.CRT_SCAN_PX, "vignette": GameSkin.CRT_VIGNETTE, "dither_px": GameSkin.CRT_DITHER_PX}
	var bad := []
	for k: String in want:
		if not is_equal_approx(float(crt.param(k)), float(want[k])) or not code.contains("uniform float " + k):
			bad.append(k)
	check(bad.is_empty(), "crt: every shader uniform is declared and set from GameSkin.CRT_* (bad: %s)" % [bad])
	# Faint enough to keep the 14 px roll call and the legend readable (art pass rule; retune here, never past these).
	check(GameSkin.CRT_SCAN_DARK <= 0.1 and GameSkin.CRT_VIGNETTE <= 0.25 and GameSkin.CRT_LEVELS >= 16.0
		and GameSkin.CRT_DITHER_PX <= 2.0 and GameSkin.CRT_STRENGTH <= 1.0, "crt: the look stays faint (scanlines, vignette, colour steps, cell size)")
	# The title screen and the ending card sit under it too: the layer is a child of the desk root, not of a panel.
	check(not (desk._overlay as Node).is_ancestor_of(crt) and not (desk._title_screen == null or (desk._title_screen as Node).is_ancestor_of(crt)),
		"crt: not inside the overlay card or the title screen")
	desk.queue_free()
	await process_frame


# ---------- Board directives: the sealed room (2026-12-13) ----------

func _test_sealed_room_pure() -> void:
	check(SealedRoom.lit_at(0.0) and SealedRoom.lit_at(GameSkin.SEALED_BLINK_ON * 0.5), "sealed room: the light is on at the start of its cycle")
	check(not SealedRoom.lit_at(GameSkin.SEALED_BLINK_ON + 0.01) and not SealedRoom.lit_at(GameSkin.SEALED_BLINK_PERIOD - 0.01), "sealed room: the light is off for the rest of its cycle")
	check(SealedRoom.lit_at(GameSkin.SEALED_BLINK_PERIOD) and SealedRoom.lit_at(GameSkin.SEALED_BLINK_PERIOD * 3.0 + 0.01), "sealed room: the light blinks again every period")
	check(GameSkin.SEALED_BLINK_ON > 0.0 and GameSkin.SEALED_BLINK_ON < GameSkin.SEALED_BLINK_PERIOD, "sealed room: the light is both on and off in a cycle (it blinks)")
	check(_contrast(GameSkin.SEALED_INK, GameSkin.SEALED_BG) >= 7.0, "sealed room: directive ink on the dark room >= 7:1 (%.1f)" % _contrast(GameSkin.SEALED_INK, GameSkin.SEALED_BG))
	check(_contrast(GameSkin.SEALED_CITATION, GameSkin.SEALED_BG) >= 4.5, "sealed room: the citation red on the dark room >= 4.5:1 (%.1f)" % _contrast(GameSkin.SEALED_CITATION, GameSkin.SEALED_BG))
	check(GameSkin.SEALED_BG.get_luminance() < 0.15, "sealed room: the room is dark")
	var desk_script: GDScript = load("res://scripts/ui/desk.gd")
	check(is_equal_approx(desk_script.type_time(10), 10 * GameSkin.SEALED_TYPE_PER_CHAR), "sealed room: a short directive types at SEALED_TYPE_PER_CHAR per character")
	check(is_equal_approx(desk_script.type_time(100000), GameSkin.SEALED_TYPE_MAX) and desk_script.type_time(0) == 0.0, "sealed room: typing never takes longer than SEALED_TYPE_MAX")


func _test_desk_sealed_room() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var desk := packed.instantiate()
	root.add_child(desk)
	await process_frame
	var pastel: StyleBoxFlat = desk._overlay.get_theme_stylebox("panel")
	desk.sim = ShiftSim.new(content, 7)  # MIGRATED (Direction B1.4): shift 1 of a fixed seed (was shift 2 of a clock-made one, whose last file may now be a consent file)
	desk._show_intro()
	check(not desk._sealed_room.visible and desk._overlay_text.get_theme_color("default_color") == desk.C_INK, "sealed room: the intro card is the pastel card")
	desk._begin_cases()
	while desk.case_index < desk.sim.cases.size() - 1:
		desk._stamp(Rules.correct_verdict(desk.sim.cases[desk.case_index], desk.sim.shift["rules"]))
	var last: Dictionary = desk.sim.cases[desk.case_index]
	desk._stamp("deny" if Rules.correct_verdict(last, desk.sim.shift["rules"]) == "approve" else "approve")  # a citation on the card too
	_last_beat(desk)  # MIGRATED (Direction B1.5c)
	check(desk._overlay.visible and desk._sealed_room.visible and desk._sealed_room.is_visible_in_tree(), "sealed room: the directive card is the sealed room")
	check(desk._overlay_text.get_theme_color("default_color") == GameSkin.SEALED_INK, "sealed room: the directive is in light ink")
	check(String(desk._overlay_text.text).contains("[color=#%s]" % GameSkin.SEALED_CITATION.to_html(false)) and not String(desk._overlay_text.text).contains("[color=#%s]" % desk.C_CITATION.to_html(false)), "sealed room: the repeated citation uses the lifted red")
	check(desk._overlay.get_theme_stylebox("panel") == pastel, "sealed room: the card's own box is untouched (the room paints over it)")
	check(desk._sealed_room.bleed == float(desk.MARGIN) and desk._sealed_room.corner == float(desk.OVERLAY_CORNER), "sealed room: the room covers the whole card, border included")
	var lc: Vector2 = desk._sealed_room.light_centre()
	check(lc.y - SealedRoom.LIGHT_R * 2.2 >= -desk._sealed_room.bleed and lc.y + SealedRoom.LIGHT_R * 2.2 <= 0.0 and is_equal_approx(lc.x, desk._sealed_room.size.x * 0.5), "sealed room: one light at the top centre, inside the card's top margin (never over the words)")
	check(desk._sealed_room.is_processing(), "sealed room: the light blinks while the room is shown")
	check(desk._sealed_room.is_lit(), "sealed room: the light is on when the room opens")
	check(desk._overlay_text.visible_characters_behavior == TextServer.VC_CHARS_AFTER_SHAPING, "sealed room: the text is laid out whole before it types in (centred lines never shift)")
	# Typed out: the text starts hidden and types in, but the card's words are all there (contract) and the options work.
	var full: String = desk.shown_card()
	check(desk.is_typing() and desk._overlay_text.visible_ratio < 0.5, "sealed room: the directive starts typing in (ratio %.2f)" % desk._overlay_text.visible_ratio)
	check(full.contains("Directive from the Board") and full.contains(String(content["shifts"]["citation_slip"]["title"])), "sealed room: shown_card() reads the whole directive while it types")
	var opts: Array = desk._overlay_buttons.get_children()
	check(opts.size() > 1, "sealed room: the directive offers options (not vacuous)")
	for b: Button in opts:
		check(not b.disabled and b.is_visible_in_tree(), "sealed room: option '%s' can be pressed while the text types" % b.text)
	var day: int = desk.sim.day
	var chosen_before: int = desk.sim.directive_log.size()
	check(not desk.handle_key(KEY_ENTER), "sealed room: Enter while typing presses no button (returns false)")
	check(not desk.is_typing() and desk._overlay_text.visible_characters == -1, "sealed room: Enter shows the whole directive at once")
	check(desk._sealed_room.visible and desk.sim.day == day and desk.sim.directive_log.size() == chosen_before and not desk.sim.directive_done and desk._overlay_buttons.get_child_count() == opts.size(), "sealed room: Enter picks no option")
	check(not desk.handle_key(KEY_ENTER), "sealed room: a second Enter does nothing (several options)")
	# Typing finishes by itself within SEALED_TYPE_MAX.
	desk._show_directive()
	check(desk.is_typing(), "sealed room: the card types again when shown again")
	desk._type_tween.custom_step(GameSkin.SEALED_TYPE_MAX + 0.01)  # deterministic, no wall-clock wait (code reviewer 12-13)
	check(not desk.is_typing() and desk._overlay_text.visible_characters == -1, "sealed room: typing ends by itself, every character shown")
	# A click on the words finishes it too.
	desk._show_directive()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	desk._overlay_text.gui_input.emit(click)
	check(not desk.is_typing() and desk._overlay_text.visible_characters == -1 and desk._sealed_room.visible, "sealed room: a click on the words shows them whole and chooses nothing")
	# A key pick while typing chooses, and the summary is the pastel card again, fully shown.
	desk._show_directive()
	check(desk.handle_key(KEY_1), "sealed room: key 1 picks the first option while typing")
	check(not desk._sealed_room.visible and not desk.is_typing() and desk._overlay_text.visible_characters == -1, "sealed room: the summary card is not sealed and shows all its words")
	check(desk._overlay_text.get_theme_color("default_color") == desk.C_INK, "sealed room: the summary is back in desk ink")
	check(not desk._sealed_room.is_processing(), "sealed room: the light stops when the room is hidden")
	desk.queue_free()
	await process_frame


## Ending screens (2026-12-13): every ending names a wordless image (data endings[].emblem) that the code can
## draw; the drawings are all different, inside their box, and readable on the card (>= 3:1, non-text).
## Measured on GameSkin.BG: the image sits in the ending text near the card's bottom, below where the final
## sky's tint has faded out (EndingSky.FADE of the card height); the desk test checks that position.
func _test_ending_emblem_pure() -> void:
	var kinds_used: Array[String] = []
	var all_known := true
	for e: Dictionary in content["endings"]["endings"]:
		var k := String(e.get("emblem", ""))
		all_known = all_known and _check_soft(EndingEmblem.KINDS.has(k) and not EndingEmblem.unit_shapes(k).is_empty(), "ending %s: emblem '%s' is one the code draws" % [e["id"], k])
		kinds_used.append(k)
	check(all_known, "ending screens: every ending has a wordless image")
	var distinct := true
	for i in kinds_used.size():
		distinct = distinct and kinds_used.find(kinds_used[i]) == i
	check(distinct, "ending screens: no two endings share an image")
	var sigs: Array[String] = []
	var inside := true
	var readable := true
	var box := Rect2(10, 20, 30, 30)
	for k: String in EndingEmblem.KINDS:
		var shapes := EndingEmblem.emblem_shapes(k, box)
		var sig := ""
		for sh: Dictionary in shapes:
			sig += String(sh["name"]) + ";"
			inside = inside and _check_soft((sh["points"] as PackedVector2Array).size() >= 3, "emblem %s/%s: a polygon" % [k, sh["name"]])
			for pt: Vector2 in sh["points"]:
				inside = inside and _check_soft(box.grow(0.001).has_point(pt), "emblem %s/%s: inside its box" % [k, sh["name"]])
			readable = readable and _check_soft(_contrast(sh["color"], GameSkin.BG) >= 3.0, "emblem %s/%s: >= 3:1 on the card (%.1f)" % [k, sh["name"], _contrast(sh["color"], GameSkin.BG)])
		sigs.append(sig)
	check(inside, "ending screens: every drawing stays inside its box")
	check(readable, "ending screens: every shape >= 3:1 on the card")
	var unique := true
	for i in sigs.size():
		unique = unique and sigs.find(sigs[i]) == i
	check(unique, "ending screens: the drawings all differ")
	check(EndingEmblem.unit_shapes("").is_empty() and EndingEmblem.unit_shapes("no_such_kind").is_empty(), "ending screens: an unknown image draws nothing")


## Ending screens on the desk: the image sits in the blank line under the ending title (title, image, text),
## fades in with the title, and shows only on the ending card. Every ending at 1280x720.
func _test_desk_ending_emblem() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	var em: EndingEmblem = desk._ending_emblem
	check(em != null and not em.visible and em.get_parent() == desk._overlay_text and em.mouse_filter == Control.MOUSE_FILTER_IGNORE, "ending image: hidden on the intro card, inside the ending text, never takes the mouse")
	var placed := true
	for e: Dictionary in content["endings"]["endings"]:
		var s3 := play(9, "approve_all", _all("refuse"), true)
		s3.flags = {}
		for cond: Dictionary in e["conditions"]:
			if cond.has("flag"):
				s3.flags[cond["flag"]] = true
			else:
				s3.scores[cond["score"]] = int(cond["value"]) + (1 if String(cond["op"]).begins_with(">") else -1)
		if (e["conditions"] as Array).is_empty():
			s3.scores["compliance"] = 0
		desk.sim = s3
		desk._show_ending()
		placed = placed and _check_soft(s3.ending()["id"] == e["id"] and em.visible and em.kind == String(e["emblem"]), "ending %s: its image '%s' shown" % [e["id"], e["emblem"]])
		placed = placed and _check_soft(is_zero_approx(em.self_modulate.a) and is_zero_approx(desk._overlay_text.self_modulate.a), "ending %s: the image waits with the title" % e["id"])
		await process_frame
		await process_frame
		var t: RichTextLabel = desk._overlay_text
		var r := em.emblem_rect()
		var line_top := float(t.get_line_offset(1))
		var text_top := float(t.get_line_offset(2))
		placed = placed and _check_soft(r.size.y >= float(desk.EMBLEM_LINE_FONT) and r.size.y <= EndingEmblem.MAX_SIDE, "ending %s: the image has a visible size (%s)" % [e["id"], r])
		placed = placed and _check_soft(r.position.y >= line_top - 0.5 and r.end.y <= text_top + 0.5, "ending %s: the image sits in the blank line, clear of the title and the text (%s, line %.0f..%.0f)" % [e["id"], r, line_top, text_top])
		placed = placed and _check_soft(absf(r.get_center().x - em.size.x / 2.0) < 1.0 and em.size.is_equal_approx(t.size), "ending %s: the image is centred on the card" % e["id"])
		var ov_rect: Rect2 = desk._overlay.get_global_rect()
		placed = placed and _check_soft(em.global_position.y + r.position.y >= ov_rect.position.y + ov_rect.size.y * EndingSky.FADE, "ending %s: the image sits below the final sky's tint (contrast is on the card colour)" % e["id"])
		placed = placed and _check_soft(t.get_line_count() >= 3 and String(t.get_parsed_text()).split("\n")[1].strip_edges() == "" and String(t.get_parsed_text()).split("\n")[2].begins_with(String(e["text"]).substr(0, 12)), "ending %s: the line under the title is blank" % e["id"])
		_skip_reveal(desk)
		placed = placed and _check_soft(is_equal_approx(em.self_modulate.a, 1.0), "ending %s: a skipped reveal shows the image" % e["id"])
	check(placed, "ending screens: every ending's image under its title, revealed with it, at 1280x720")
	# The full reveal (no skip): the image fades in with the title.
	desk._show_ending()
	desk._sky_tween.custom_step(desk._reveal_total() + 0.1)
	check(is_equal_approx(em.self_modulate.a, 1.0) and is_equal_approx(desk._overlay_text.self_modulate.a, 1.0), "ending image: in by the end of the reveal, with the title")
	# An unknown image in data: no image, the card still works.
	var sim_x: ShiftSim = desk.sim
	var ending_x: Dictionary = sim_x.ending()
	var keep := String(ending_x.get("emblem", ""))
	ending_x["emblem"] = "no_such_kind"
	desk._show_ending()
	check(not em.visible, "ending image: an unknown image is not shown")
	ending_x["emblem"] = keep
	# Start over: no image on the next cards.
	desk._show_ending()
	desk._finish_reveal()
	check(desk.handle_key(KEY_ENTER), "ending image: Enter starts over")
	await process_frame
	check(not em.visible and is_equal_approx(em.self_modulate.a, 1.0), "ending image: none on the intro card after Start over")
	desk._show_ending()
	await process_frame
	desk._show_summary()
	check(not em.visible, "ending image: none on a summary card after an ending card")
	frame.queue_free()
	await process_frame


# ---------- Tempo music (2026-12-13): the lounge loop and its BPM mapping ----------

## A full run with one verdict policy ("approve", "deny" or "rules"), directive option 0 every shift;
## returns ShiftSim.tempo_bpm() after every shift (index 0 = after shift 1).
func _tempo_run(seed: int, policy: String) -> Array[float]:
	var sim := ShiftSim.new(content, seed)
	var out: Array[float] = []
	while not sim.is_finished():
		sim.start_shift()
		for c: Dictionary in sim.cases:
			if sim.is_concluded(c):
				sim.conclude(c)
				continue
			var v := policy
			if policy == "rules":
				v = Rules.correct_verdict(c, sim.shift.get("rules", []))
			sim.decide(c, v)
		var d := Content.directive_by_id(content, String(sim.shift.get("directive", "")))
		if not d.is_empty():
			sim.choose_directive(String(d["options"][0]["id"]))
		sim.end_shift()
		out.append(sim.tempo_bpm())
	return out


func _test_tempo_bpm() -> void:
	var t: Dictionary = content["calibration"].get("tempo", {})
	var base := float(t.get("bpm_base", 0))
	var per_clock := float(t.get("bpm_per_clock_lost", 0))
	var per_year := float(t.get("bpm_per_year_spent", 0))
	var top := float(t.get("bpm_max", 0))
	check(base == 70.0 and per_clock > 0.0 and per_year > 0.0 and top > base, "tempo: data has bpm_base 70, rises with clock and years, capped above the base")
	var sim := ShiftSim.new(content, 3)
	check(sim.tempo_bpm() == base, "tempo: a fresh run plays at bpm_base (70)")
	var rng_state := sim.rng.state
	sim.start_shift()
	rng_state = sim.rng.state
	var before := sim.tempo_bpm()
	check(sim.rng.state == rng_state, "tempo: reading the tempo draws no rng")
	# A denial takes no years; an approval raises the tempo by exactly per_year * the years it took.
	var deny_c: Dictionary = sim.cases[0]
	sim.decide(deny_c, "deny")
	check(sim.tempo_bpm() == before and sim.years_spent() == 0.0, "tempo: a denial leaves the tempo")
	var app_c: Dictionary = sim.cases[1]
	var took := sim.years_left(app_c) - sim.years_after(app_c, "approve")
	sim.decide(app_c, "approve")
	check(took > 0.0 and is_equal_approx(sim.years_spent(), took) and is_equal_approx(sim.tempo_bpm(), before + per_year * took), "tempo: an approval raises it by bpm_per_year_spent x the years it took (%.2f -> %.2f)" % [before, sim.tempo_bpm()])
	var mid := sim.tempo_bpm()
	sim.end_shift()
	# MIGRATED (Direction B1.1b, 2026-12-23, logged): the drain is no longer exactly one year, so it is read from the data.
	per_clock *= float(content["shifts"]["scoring"]["clock_drain"])
	check(per_clock > 0.0 and is_equal_approx(sim.tempo_bpm(), mid + per_clock), "tempo: every year gone from the clerk's clock = +bpm_per_clock_lost")
	# Concluded files take no years.
	var e := {"verdict": "concluded", "years_before": 9.0, "years_after": 0.0}
	sim.history.append(e)
	check(is_equal_approx(sim.tempo_bpm(), mid + per_clock), "tempo: a concluded file takes no years")
	sim.history.erase(e)
	# Capped at bpm_max; never below bpm_base.
	sim.scores["clock"] = 0
	sim.history.append({"verdict": "approve", "years_before": 900.0, "years_after": 0.0})
	check(sim.tempo_bpm() == top, "tempo: capped at bpm_max")
	var low := ShiftSim.new(content, 3)
	low.scores["clock"] = ShiftSim.START_CLOCK + 5
	check(low.tempo_bpm() == base, "tempo: never below bpm_base")
	var no_data := content.duplicate(true)
	no_data["calibration"].erase("tempo")
	check(ShiftSim.new(no_data, 3).tempo_bpm() == 0.0, "tempo: no tempo data = 0 (no music)")
	# Whole runs: never falls, deterministic, and the more the clerk approves the faster the end.
	var rising := true
	var ordered := true
	var same := true
	var finals := {}
	for seed in range(1, 21):
		var runs := {}
		for policy in ["approve", "rules", "deny"]:
			var r := _tempo_run(seed, policy)
			runs[policy] = r
			var prev := base
			for v in r:
				rising = rising and v >= prev and v <= top
				prev = v
		same = same and _tempo_run(seed, "rules") == runs["rules"]
		# Design intent, not a balance figure: the more a clerk approves, the faster the run ends (ties allowed).
		ordered = ordered and runs["deny"][-1] <= runs["rules"][-1] and runs["rules"][-1] <= runs["approve"][-1] and runs["deny"][-1] < runs["approve"][-1]
		for policy in runs:
			finals[policy] = maxf(float(finals.get(policy, 0.0)), float(runs[policy][-1]))
	check(rising, "tempo: 20 seeds x 3 policies: the tempo never falls during a run and stays under bpm_max")
	check(same, "tempo: the same seed and play give the same tempo, shift by shift")
	check(ordered, "tempo: 20 seeds: deny-all <= rules <= approve-all at the end, deny-all < approve-all")
	# "Never falls": the commission is counted out (ShiftSim.clock_drained), so any OTHER gain, e.g. a directive
	# (or a later "home" night), must stay away or be counted out too (QA 12-13; B1.1a).
	var no_gain := true
	for d: Dictionary in content["directives"]["directives"]:
		for o: Dictionary in d.get("options", []):
			no_gain = no_gain and int(o.get("deltas", {}).get("clock", 0)) <= 0
	check(no_gain, "tempo: no directive option gives clock back (the tempo can only rise)")
	print("tempo: highest final BPM over 20 seeds: approve-all %.1f, rules %.1f, deny-all %.1f" % [finals["approve"], finals["rules"], finals["deny"]])


func _test_lounge_music() -> void:
	var rate := LoungeMusic.MIX_RATE
	check(LoungeMusic.snap_bpm(70.0) == 70 and LoungeMusic.snap_bpm(70.9) == 70 and LoungeMusic.snap_bpm(71.1) == 72 and LoungeMusic.snap_bpm(109.6) == 110, "lounge: the loop plays at BPM_STEP (2) steps")
	check(LoungeMusic.phrase_length(rate, 70.0) == roundi(8 * 60.0 / 70.0 * rate), "lounge: a phrase is two bars of 4/4 (8 beats) at its BPM")
	check(LoungeMusic.phrase_length(rate, 29.0) == 0 and LoungeMusic.phrase_length(rate, 241.0) == 0 and LoungeMusic.phrase_samples(rate, 0.0).is_empty(), "lounge: a BPM out of range plays nothing")
	var slow := LoungeMusic.phrase_samples(rate, 70.0)
	var fast := LoungeMusic.phrase_samples(rate, 110.0)
	check(slow.size() == LoungeMusic.phrase_length(rate, 70.0) and fast.size() == LoungeMusic.phrase_length(rate, 110.0) and fast.size() < slow.size(), "lounge: a faster tempo is a shorter phrase")
	check(slow == LoungeMusic.phrase_samples(rate, 70.0), "lounge: samples are deterministic")
	check(_peak(slow, rate, 0.0, 99.0) < 0.95 and _peak(fast, rate, 0.0, 99.0) < 0.95 and _peak(slow, rate, 0.0, 99.0) > 0.1, "lounge: audible and never pressed into the clamp (peak < 0.95)")
	# Seamless loop: the jump from the phrase's last sample to its first is no bigger than any step inside it.
	var seam_ok := true
	for smp: PackedFloat32Array in [slow, fast]:
		var step := 0.0
		for i in range(1, smp.size()):
			step = maxf(step, absf(smp[i] - smp[i - 1]))
		seam_ok = seam_ok and absf(smp[0] - smp[smp.size() - 1]) <= step
	check(seam_ok, "lounge: the phrase loops without a click at the seam")
	# The beat follows the tempo: a bass note on beat 3 of bar 1 (silence-free onset), at 2 beats in.
	var b3 := 2.0 * 60.0 / 110.0
	check(_peak(fast, rate, b3, b3 + 0.03) > _peak(fast, rate, b3 - 0.03, b3 - 0.001), "lounge: a bass note lands on beat 3 at the tempo")
	var low := 9999.0
	for hz in LoungeMusic.BASS_HZ:
		low = minf(low, float(hz))
	check(low >= 1.4 * Heartbeat.DUB_HZ, "lounge: the bass sits well above the heartbeat's thump (no fake pulse)")
	var frames := LoungeMusic.phrase_frames(70)
	check(frames.size() == slow.size() and frames[100] == Vector2(slow[100], slow[100]) and LoungeMusic.phrase_frames(70) == frames, "lounge: stereo frames of the phrase, cached per BPM")
	for b in [80, 90, 100, 110]:
		LoungeMusic.phrase_frames(b)
	check(LoungeMusic._cache.size() <= LoungeMusic.CACHE_MAX and LoungeMusic._cache.has(110), "lounge: at most CACHE_MAX phrases stay built")


func _test_desk_tempo_music() -> void:
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	var lounge: LoungeMusic = desk._lounge
	var t: Dictionary = content["calibration"]["tempo"]
	check(lounge != null and lounge.is_in_group(ToneVoice.GROUP) and desk.is_ancestor_of(lounge), "desk tempo: the desk owns one lounge voice (quit path silences it)")
	check(is_equal_approx(lounge._player.volume_db, float(t["volume_db"])), "desk tempo: volume from data")
	check(not lounge.looping and not lounge.is_sounding(), "desk tempo: the start screen and the first card are silent")
	desk._begin_cases()
	check(lounge.looping and lounge.is_sounding() and lounge.phrase_bpm == 70 and lounge.phrases == 1, "desk tempo: the loop starts with the first files, at 70 BPM")
	var c: Dictionary = desk.sim.cases[desk.case_index]
	var kills: bool = desk.sim.approval_kills(c) or desk.sim.is_concluded(c)
	desk._stamp("deny" if kills else "approve")
	await process_frame
	check(lounge.bpm == desk.sim.tempo_bpm() and (kills or lounge.bpm > 70.0), "desk tempo: a stamp sets the tempo from the sim (%.2f)" % lounge.bpm)
	check(lounge.phrase_bpm == 70 and lounge.phrases == 1, "desk tempo: the phrase playing keeps its tempo (no jump mid-bar)")
	# The phrase is all in the generator: the next one is queued at the new tempo.
	desk.sim.scores["clock"] = ShiftSim.START_CLOCK - 5
	desk._update_status()
	lounge._pos = lounge._frames.size()
	await process_frame
	check(lounge.phrases == 2 and lounge.phrase_bpm == LoungeMusic.snap_bpm(desk.sim.tempo_bpm()) and lounge.phrase_bpm >= 80 and lounge.looping, "desk tempo: the next phrase plays at the new tempo (%d BPM)" % lounge.phrase_bpm)
	# A stall (hidden web tab) longer than MAX_LAG ends the sound in ToneVoice: the loop starts afresh, never dies.
	lounge._pos = 0
	lounge._left = -2.0
	await process_frame
	await process_frame
	check(lounge.looping and lounge.is_processing() and lounge.is_sounding() and lounge.phrases == 3, "desk tempo: after a long stall the loop starts again (no silent rest of the run)")
	desk._show_ending()
	check(not lounge.looping and not lounge.is_sounding(), "desk tempo: Clock out silences the music for the ending")
	lounge._pos = lounge._frames.size()
	await process_frame
	check(lounge.phrases == 3, "desk tempo: a stopped loop queues nothing")
	desk.sim = ShiftSim.new(content, 5)
	desk._show_intro()
	check(lounge.bpm == 70.0 and not lounge.looping, "desk tempo: a new run starts back at 70, silent until Begin")
	desk._begin_cases()
	check(lounge.looping and lounge.phrase_bpm == 70, "desk tempo: Begin plays it again at 70")
	ToneVoice.quitting = true
	lounge._pos = lounge._frames.size()
	await process_frame
	check(not lounge.looping, "desk tempo: no new phrase while the game quits")
	ToneVoice.quitting = false
	desk.queue_free()
	await process_frame


## Backlog "Wordless robot interlude between shifts" (2026-12-13): the scene, pure given progress and smog.
func _test_interlude_scene() -> void:
	var cfg: Dictionary = content["shifts"].get("interlude", {})
	check(float(cfg.get("seconds", 0)) >= 20.0 and float(cfg.get("seconds", 0)) <= 30.0, "interlude: 20-30 s long (data)")
	var il := Interlude.new()
	il.setup(cfg)
	il.size = Vector2(1280, 720)
	check(il.enabled() and il.heaps_min >= 1 and il.heaps_max > il.heaps_min, "interlude: data read (heaps grow with smog)")
	il.smog = 0.0
	var clean_heaps := il.heap_count()
	il.smog = 1.0
	check(il.heap_count() > clean_heaps and il.heap_count() == il.heaps_max and clean_heaps == il.heaps_min, "interlude: more dust heaps the dirtier the air (%d -> %d)" % [clean_heaps, il.heap_count()])
	il.smog = 0.0
	var clean_sky: Color = il.scene_shapes()[0]["color"]
	var clean_ground := il.ground_colour()
	check(il.shows_seedling(), "interlude: clean air, a seedling waits where the robot stops")
	il.smog = 1.0
	check(il.scene_shapes()[0]["color"] == EndingSky.sky_colour(1.0, il.smog_col) and clean_sky == EndingSky.sky_colour(0.0, il.smog_col) and clean_sky != il.scene_shapes()[0]["color"], "interlude: the sky is the Glass's sky colour at the planet's smog")
	check(il.ground_colour() != clean_ground and not il.shows_seedling(), "interlude: smog darkens the ground and takes the seedling")
	# Sweeping: at the start every heap is whole, at the end every heap is gone, and the robot moved right.
	il.smog = 0.5
	il.progress = 0.0
	var x0 := il.robot_x()
	var whole := true
	for i in il.heap_count():
		whole = whole and is_equal_approx(il.heap_left(i), 1.0)
	il.progress = 1.0
	var swept := true
	for i in il.heap_count():
		swept = swept and il.heap_left(i) == 0.0 and il.heap_x(i) < Interlude.ROBOT_TO and il.heap_x(i) > 0.0
	check(whole and swept and il.robot_x() > x0, "interlude: the robot sweeps every heap away, left to right")
	il.progress = 0.0
	var tray_on := true
	for sh: Dictionary in il.scene_shapes():
		if String(sh["name"]) in ["tray", "wheel_l", "wheel_r"]:
			for v: Vector2 in sh["points"]:
				tray_on = tray_on and v.x >= 0.0 and v.x <= 1280.0
	check(tray_on, "interlude: the robot is whole on screen from the first frame (a quick reader sees it)")
	il.progress = 0.5
	var mid := 0
	for i in il.heap_count():
		mid += 1 if il.heap_left(i) == 0.0 else 0
	check(mid > 0 and mid < il.heap_count(), "interlude: halfway, some heaps are swept and some wait (%d of %d)" % [mid, il.heap_count()])
	# Shapes only, all on screen, the robot abstract (tray, wheels, broom; never a body or eyes).
	var names: Array[String] = []
	var on_screen := true
	for sh: Dictionary in il.scene_shapes():
		names.append(String(sh["name"]))
		for v: Vector2 in sh["points"]:
			on_screen = on_screen and v.y >= 0.0 and v.y <= 720.0
	check(names.has("tray") and names.has("wheel_l") and names.has("wheel_r") and names.has("broom_head") and names.has("broom_handle"), "interlude: the robot is a tray on two wheels with a broom")
	var abstract := true
	for n in names:
		abstract = abstract and not (n.contains("eye") or n.contains("face") or n.contains("head_") or n.contains("body") or n.contains("tread"))
	check(abstract and on_screen, "interlude: no body, face, eyes or treads; nothing drawn off the top or bottom")
	il.progress = 0.3
	check(il.scene_shapes() == il.scene_shapes(), "interlude: the scene is deterministic")
	var off := Interlude.new()
	off.setup({"seconds": 0})
	check(not off.enabled(), "interlude: seconds 0 in data turns it off")
	il.free()
	off.free()


func _test_desk_interlude() -> void:
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	var il: Interlude = desk._interlude
	desk._show_intro()
	check(il != null and not il.is_open and not il.visible, "desk interlude: not behind the intro card")
	desk._begin_cases()
	check(not il.visible, "desk interlude: not up during a shift")
	var day: int = desk.sim.day
	while desk.case_index < desk.sim.cases.size():
		var c: Dictionary = desk.sim.cases[desk.case_index]
		desk._stamp(Rules.correct_verdict(c, desk.sim.shift["rules"]))
	_last_beat(desk)  # MIGRATED (Direction B1.5c)
	check(not il.visible, "desk interlude: not behind the directive card")
	var dir := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
	desk._directive_chosen(dir["options"][0]["id"])
	# INTENT CHANGE (Panel polish 12-13 run 3, 2026-12-14; PROTECTED CHECK MIGRATION ALLOWED by the 12-14 daily panel:
	# designer + QA + code reviewer): was progress == 0.0 "the robot at the left"; the robot now opens mid-sweep at the
	# data start, still an exact comparison, and the start must be a real mid-sweep value (0 < start <= START_MAX).
	var data_start := float(Content.load_json("res://data/shifts.json")["interlude"].get("start", 0.0))
	check(il.is_open and il.visible and data_start > 0.0 and data_start <= Interlude.START_MAX and is_equal_approx(il.progress, data_start), "desk interlude: the summary card opens on the outside, the robot mid-sweep")
	check(is_equal_approx(il.smog, desk.sim.smog()), "desk interlude: the scene is the planet's smog")
	check(il.get_index() > desk._dim.get_index() and il.get_index() < desk._overlay.get_index() and il.mouse_filter == Control.MOUSE_FILTER_IGNORE, "desk interlude: over the dimmed desk, under the card, clicks go to the card")
	await process_frame
	var card := Rect2(desk._overlay.global_position, desk._overlay.size)
	var line_y: float = il.size.y * Interlude.GROUND_Y
	check(line_y > card.end.y and il.size.y - line_y >= 80.0, "desk interlude: the ground strip shows below the summary card (%.0f px)" % (il.size.y - line_y))
	var robot_below := true
	for sh: Dictionary in il.scene_shapes():
		if String(sh["name"]) in ["tray", "wheel_l", "wheel_r", "broom_head", "broom_handle", "seedling_stem", "seedling_leaf"] or String(sh["name"]).begins_with("heap_"):
			for v: Vector2 in sh["points"]:
				robot_below = robot_below and v.y > card.end.y
	check(robot_below, "desk interlude: the robot and the heaps are never hidden by the card")
	il._tween.custom_step(il.seconds + 0.1)
	check(is_equal_approx(il.progress, 1.0) and il.visible, "desk interlude: after %.0f s the robot rests, still in view" % il.seconds)
	# MIGRATED (Direction B2.2a): this is shift 2, so the evening's choice comes between the summary and the next shift.
	check(desk.handle_key(KEY_ENTER) and not il.visible, "desk interlude: Enter on the summary still leaves it at once and ends it")
	check(desk.handle_key(KEY_2) and not il.visible, "desk interlude: not behind the evening's answer")
	desk._answered_at = -9999.0  # the double-click guard, _test_desk_night
	check(desk.handle_key(KEY_ENTER) and desk.sim.day == day + 1 and not il.visible, "desk interlude: the evening and the next shift stay without the robot")
	# The tallest summary (cited stranger + Mira's lines): the card keeps its fixed size, so the strip stays clear.
	desk.sim = play(9, "approve_all", _all("comply"), true)
	desk._show_summary()
	await process_frame
	var tall := Rect2(desk._overlay.global_position, desk._overlay.size)
	check(il.visible and tall.end.y < il.size.y * Interlude.GROUND_Y, "desk interlude: the last-shift summary card (%.0f px tall) stays above the ground" % tall.size.y)
	desk._show_ending()
	check(not il.visible and not il.is_open, "desk interlude: Clock out hides it behind the ending")
	desk._show_intro()
	check(not il.visible, "desk interlude: Start over leaves it hidden")
	il.setup({"seconds": 0})
	desk._show_summary()
	check(not il.visible and not il.is_open, "desk interlude: seconds 0 in data shows the plain dimmed desk")
	desk.queue_free()
	await process_frame


## Panel polish 12-13 run 2 (b): LoungeMusic.duck() tweens the volume to DUCK_DB and back, never stopping the loop.
func _test_lounge_duck() -> void:
	check(is_equal_approx(LoungeMusic.DUCK_DB, -40.0), "lounge duck: DUCK_DB is exactly -40 dB")
	check(LoungeMusic.DUCK_RISE_S < LoungeMusic.DUCK_FALL_S and LoungeMusic.DUCK_RISE_S > 0.0, "lounge duck: the music comes back faster than it sinks")
	var lv := LoungeMusic.new(-16.0)
	root.add_child(lv)
	await process_frame
	check(not lv.ducked and is_equal_approx(lv.volume_db(), -16.0) and is_equal_approx(lv.base_db, -16.0), "lounge duck: starts at its own volume, not ducked")
	lv.bpm = 70.0
	lv.start_loop()
	lv.duck(true)
	var tw: Tween = lv._duck_tween
	check(lv.ducked and tw != null and tw.is_valid(), "lounge duck: duck(true) starts a volume tween")
	lv.duck(true)
	check(lv._duck_tween == tw, "lounge duck: a repeated duck(true) leaves the running tween alone")
	tw.custom_step(LoungeMusic.DUCK_FALL_S * 0.5)
	check(lv.volume_db() < -16.0 and lv.volume_db() > -40.0, "lounge duck: the volume sinks gradually (%.1f dB halfway)" % lv.volume_db())
	tw.custom_step(LoungeMusic.DUCK_FALL_S)
	check(is_equal_approx(lv.volume_db(), -40.0), "lounge duck: ducked to exactly -40 dB")
	check(lv.looping and lv.is_sounding() and lv.phrases == 1, "lounge duck: the loop keeps playing while ducked (never stopped)")
	lv.duck(false)
	check(not lv.ducked and lv._duck_tween != null and lv._duck_tween != tw and not tw.is_valid(), "lounge duck: duck(false) replaces the tween")
	lv._duck_tween.custom_step(LoungeMusic.DUCK_RISE_S + 0.05)
	check(is_equal_approx(lv.volume_db(), -16.0) and lv.looping and lv.phrases == 1, "lounge duck: back at its own volume, same phrase (no restart)")
	# A web stall that ends the sound restarts the loop and keeps the duck (QA 12-14).
	lv.duck(true)
	lv._duck_tween.custom_step(LoungeMusic.DUCK_FALL_S + 0.05)
	lv._pos = 0
	lv._left = -2.0
	await process_frame
	await process_frame
	check(lv.looping and lv.phrases == 2 and lv.ducked and is_equal_approx(lv.volume_db(), -40.0), "lounge duck: a stall restart keeps playing ducked")
	lv.duck(false)
	lv._duck_tween.custom_step(LoungeMusic.DUCK_RISE_S + 0.05)
	# stop() while a duck is running: the tween dies and the volume is the loop's own again.
	lv.duck(true)
	var tw2: Tween = lv._duck_tween
	tw2.custom_step(LoungeMusic.DUCK_FALL_S * 0.5)
	lv.stop()
	check(not tw2.is_valid() and lv._duck_tween == null and not lv.ducked and is_equal_approx(lv.volume_db(), -16.0) and not lv.looping, "lounge duck: stop() kills the duck tween and restores the volume")
	lv.start_loop()
	check(lv.looping and is_equal_approx(lv.volume_db(), -16.0), "lounge duck: a loop started after stop() is never silent")
	lv.stop()
	lv.queue_free()
	await process_frame
	# Outside the tree: no tween, the volume is set at once.
	var off := LoungeMusic.new(-12.0)
	off.duck(true)
	var at_once := is_equal_approx(off.volume_db(), -40.0) and off._duck_tween == null
	off.duck(false)
	check(at_once and is_equal_approx(off.volume_db(), -12.0), "lounge duck: outside the tree the volume is set at once")
	off.free()


## Panel polish 12-13 run 2 (c), code half: Interlude "start" puts the robot mid-sweep when the card opens,
## fixed (no randomness), then it sweeps on over seconds * (1 - start). data/shifts.json sets it since run 3
## (0.35; the desk check pins progress == the data start exactly).
func _test_interlude_start() -> void:
	# Run 3 (QA 12-14): at the data start, for every heap count the smog can give, at least one heap is still whole
	# (the robot is visibly mid-sweep with work ahead) and the robot has left the far left.
	var shipped := Interlude.new()
	shipped.setup(Content.load_json("res://data/shifts.json")["interlude"])
	check(is_equal_approx(shipped.start, 0.35), "interlude start: data/shifts.json sets the robot mid-sweep (0.35)")
	shipped.progress = shipped.start
	var ahead_ok := shipped.robot_x() > Interlude.ROBOT_FROM
	for n in range(shipped.heaps_min, shipped.heaps_max + 1):
		shipped.smog = 0.0 if shipped.heaps_max == shipped.heaps_min else float(n - shipped.heaps_min) / float(shipped.heaps_max - shipped.heaps_min)
		var whole := 0
		for i in shipped.heap_count():
			if shipped.heap_left(i) >= 1.0:
				whole += 1
		ahead_ok = ahead_ok and shipped.heap_count() == n and whole >= 1
	check(ahead_ok, "interlude start: at the data start at least one heap is still whole for every heap count %d..%d" % [shipped.heaps_min, shipped.heaps_max])
	# Code review 12-14: the real path. Sweep the shipped scene at 1280x720 and every smog the heaps can take; every
	# shape scene_shapes() reports is at least MIN_DRAW_AREA and triangulates (so _draw never drops what tests see).
	shipped.size = Vector2(1280, 720)
	var real_ok := true
	for sm in [0.0, 0.5, 1.0]:
		shipped.smog = sm
		for k in 1001:
			shipped.progress = k / 1000.0
			for sh: Dictionary in shipped.scene_shapes():
				var pts: PackedVector2Array = sh["points"]
				real_ok = real_ok and absf(Interlude._area(pts)) >= Interlude.MIN_DRAW_AREA and Geometry2D.triangulate_polygon(pts).size() > 0
	check(real_ok, "interlude start: every drawn shape over a full sweep is above the draw floor and triangulates")
	shipped.free()
	var sliver := PackedVector2Array([Vector2(10, 50), Vector2(10.4, 49.999), Vector2(10.8, 50)])
	check(absf(Interlude._area(sliver)) < Interlude.MIN_DRAW_AREA and is_equal_approx(absf(Interlude._area(PackedVector2Array([Vector2(0, 0), Vector2(4, 0), Vector2(4, 2)]))), 4.0), "interlude start: a near-swept heap sliver is below the draw floor; a real shape is not (no triangulation ERROR)")
	var il := Interlude.new()
	il.setup({})
	check(is_equal_approx(il.start, 0.0), "interlude start: missing in data = 0 (the left)")
	il.setup({"start": 5.0})
	var hi := il.start
	il.setup({"start": -1.0})
	check(is_equal_approx(hi, Interlude.START_MAX) and is_equal_approx(il.start, 0.0) and Interlude.START_MAX < 1.0, "interlude start: clamped to [0, START_MAX]")
	il.setup({"seconds": 20, "start": 0.4})
	root.add_child(il)
	await process_frame
	il.open(0.3)
	var first := il.progress
	check(is_equal_approx(first, 0.4) and il.robot_x() > Interlude.ROBOT_FROM, "interlude start: the card opens with the robot mid-sweep")
	var swept := 0
	for i in il.heap_count():
		if il.heap_left(i) < 1.0:
			swept += 1
	check(swept > 0 and swept < il.heap_count(), "interlude start: some heaps already swept, some still ahead (%d of %d)" % [swept, il.heap_count()])
	il._tween.custom_step(20.0 * 0.6 - 0.5)
	check(il.progress < 1.0 and il.progress > 0.9, "interlude start: still sweeping just before seconds * (1 - start)")
	il._tween.custom_step(0.6)
	check(is_equal_approx(il.progress, 1.0), "interlude start: rests after seconds * (1 - start) (same pace as from the left)")
	il.close()
	il.open(0.3)
	check(is_equal_approx(il.progress, first), "interlude start: the same start every time (no randomness)")
	il.queue_free()
	await process_frame


## Panel polish 12-13 run 2 (b), desk half: the music ducks while the robot interlude is up behind the summary.
func _test_desk_lounge_duck() -> void:
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	var lounge: LoungeMusic = desk._lounge
	var base := float(content["calibration"]["tempo"]["volume_db"])
	desk._show_intro()
	desk._begin_cases()
	check(lounge.looping and not lounge.ducked and is_equal_approx(lounge.volume_db(), base), "desk duck: full volume during a shift")
	while desk.case_index < desk.sim.cases.size():
		var c: Dictionary = desk.sim.cases[desk.case_index]
		desk._stamp(Rules.correct_verdict(c, desk.sim.shift["rules"]))
	_last_beat(desk)  # MIGRATED (Direction B1.5c)
	check(not lounge.ducked, "desk duck: not ducked behind the directive card")
	var dir := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
	desk._directive_chosen(dir["options"][0]["id"])
	check(desk._interlude.is_open and lounge.ducked and lounge.looping, "desk duck: the summary with the interlude ducks the music (still looping)")
	lounge._duck_tween.custom_step(LoungeMusic.DUCK_FALL_S + 0.05)
	check(is_equal_approx(lounge.volume_db(), LoungeMusic.DUCK_DB), "desk duck: -40 dB behind the robot")
	check(desk.handle_key(KEY_ENTER) and not lounge.ducked, "desk duck: the next shift's card brings it back")
	lounge._duck_tween.custom_step(LoungeMusic.DUCK_RISE_S + 0.05)
	check(is_equal_approx(lounge.volume_db(), base) and lounge.looping, "desk duck: back at the data volume, the loop never stopped")
	# Start over from a summary (ending, then a new run): never left ducked.
	desk._show_summary()
	check(lounge.ducked, "desk duck: ducked again behind the next summary")
	desk._show_ending()
	check(not lounge.ducked and not lounge.looping and is_equal_approx(lounge.volume_db(), base), "desk duck: Clock out stops the music and resets the volume")
	desk.sim = ShiftSim.new(content, 5)
	desk._show_intro()
	desk._begin_cases()
	check(lounge.looping and not lounge.ducked and is_equal_approx(lounge.volume_db(), base), "desk duck: Start over plays at full volume")
	desk._show_summary()
	desk._show_intro()
	check(not lounge.ducked, "desk duck: Start over straight from a summary unducks")
	desk._interlude.setup({"seconds": 0})
	desk._show_summary()
	check(not lounge.ducked, "desk duck: no interlude (seconds 0 in data) = no duck")
	lounge.stop()
	desk.queue_free()
	await process_frame


## Backlog Milestone 2 "Glass view drawn as a tiny 2D city" (pure parts).
func _test_glass_city_pure() -> void:
	var sz := Vector2(400, 220)
	check(GlassCity.city_shapes(0.0, GameSkin.SMOG, Vector2.ZERO).is_empty(), "glass city: nothing drawn at zero size")
	var shapes := GlassCity.city_shapes(0.3, GameSkin.SMOG, sz)
	var names: Array[String] = []
	for sh: Dictionary in shapes:
		names.append(String(sh["name"]))
	check(names.count("dome") == 1 and names.count("rim") == 1 and names.count("ground") == 1 and names.count("tower") == GlassCity.TOWERS.size() and GlassCity.TOWERS.size() >= 5, "glass city: a dome, its rim, a ground strip and %d towers" % GlassCity.TOWERS.size())
	check(names[0] == "dome" and names[names.size() - 1] == "ground", "glass city: dome fill first (behind the towers), ground last")
	var again := GlassCity.city_shapes(0.3, GameSkin.SMOG, sz)
	var same := again.size() == shapes.size()
	for i in mini(again.size(), shapes.size()):
		same = same and again[i]["points"] == shapes[i]["points"] and again[i]["color"] == shapes[i]["color"]
	check(same, "glass city: same smog and size, same drawing (no randomness)")
	# A tiny panel (a resize) still draws only valid polygons (the rim is left out when it would flip).
	var tiny_ok := true
	for tsz: Vector2 in [Vector2(5, 200), Vector2(200, 6), Vector2(1, 1)]:
		for sh: Dictionary in GlassCity.city_shapes(0.5, GameSkin.SMOG, tsz):
			tiny_ok = tiny_ok and _glass_city_poly_ok(sh)
	check(tiny_ok, "glass city: a tiny panel draws only valid polygons")
	# Every point inside the panel; every tower top inside the dome.
	var inside := true
	var under_dome := true
	var ground_y := sz.y * (1.0 - GlassCity.GROUND_H)
	var c := Vector2(sz.x * 0.5, ground_y)
	var r := Vector2(sz.x * GlassCity.DOME_RX, ground_y * GlassCity.DOME_RY)
	for sh: Dictionary in shapes:
		inside = inside and _glass_city_poly_ok(sh)
		for pt: Vector2 in sh["points"]:
			inside = inside and _check_soft(Rect2(Vector2.ZERO, sz).grow(0.001).has_point(pt), "glass city %s: point %s inside the panel" % [sh["name"], pt])
			if sh["name"] == "tower" and pt.y < ground_y - 0.5:
				var d := Vector2((pt.x - c.x) / (r.x - GlassCity.RIM), (pt.y - c.y) / (r.y - GlassCity.RIM))
				under_dome = under_dome and _check_soft(d.length() <= 1.0, "glass city: tower corner %s under the dome rim (%.2f)" % [pt, d.length()])
	check(inside, "glass city: every shape a drawable polygon inside the Glass panel")
	check(under_dome, "glass city: every tower stands under the dome")
	# Readable: the Glass words (ink) over any part keep contrast >= min(4.5, the bare sky's own contrast).
	var readable := true
	var parts: Array[Array] = [["dome", 0], ["rim", 0], ["ground", 0]]
	for ti in GameSkin.GLASS_TOWERS.size():
		parts.append(["tower", ti])
	for i in 11:
		var s := i / 10.0
		var sky := EndingSky.sky_colour(s, GameSkin.SMOG)
		var need := minf(4.5, _contrast(sky, GameSkin.INK))
		for pt: Array in parts:
			var col := GlassCity.shape_colour(pt[0], s, GameSkin.SMOG, pt[1])
			readable = readable and _check_soft(_contrast(col, GameSkin.INK) >= need, "glass city %s%d at smog %.1f: ink contrast %.2f >= %.2f" % [pt[0], pt[1], s, _contrast(col, GameSkin.INK), need])
	check(readable, "glass city: the words over the city never read worse than min(4.5, over the bare sky), at every smog")
	# The denied line is ink at 80% (desk _glass_denied.modulate) over the ground and tower bases.
	var denied_ok := true
	for i in 11:
		var s := i / 10.0
		var sky := EndingSky.sky_colour(s, GameSkin.SMOG)
		var need := minf(4.5, _contrast(sky.lerp(GameSkin.INK, 0.8), sky))
		for pt: Array in parts:
			if pt[0] != "ground" and pt[0] != "tower":
				continue
			var col := GlassCity.shape_colour(pt[0], s, GameSkin.SMOG, pt[1])
			denied_ok = denied_ok and _check_soft(_contrast(col.lerp(GameSkin.INK, 0.8), col) >= need, "glass city %s%d at smog %.1f: 80%% ink contrast %.2f >= %.2f" % [pt[0], pt[1], s, _contrast(col.lerp(GameSkin.INK, 0.8), col), need])
	check(denied_ok, "glass city: the 80% denied line over the ground and towers never reads worse than min(4.5, over the bare sky)")
	check(GlassCity.shape_colour("tower", 1.0, GameSkin.SMOG, 0).get_luminance() > GameSkin.SMOG.get_luminance(), "glass city: in full smog the towers sit just lighter than the haze")
	# Lerps to smog with the Planet score, and sinks into the haze.
	var t0 := GlassCity.shape_colour("tower", 0.0, GameSkin.SMOG)
	var t1 := GlassCity.shape_colour("tower", 1.0, GameSkin.SMOG)
	var dist := func(a: Color, b: Color) -> float:
		return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()
	check(dist.call(t1, GameSkin.SMOG) < dist.call(t0, GameSkin.SMOG) and dist.call(t0, t1) > 0.2, "glass city: the towers turn the smog colour as the Planet score rises")
	var stand0: float = dist.call(t0, EndingSky.sky_colour(0.0, GameSkin.SMOG))
	var stand1: float = dist.call(t1, EndingSky.sky_colour(1.0, GameSkin.SMOG))
	check(stand1 < stand0 and stand1 > 0.02, "glass city: in full smog the towers fade into the haze but stay visible (%.3f < %.3f)" % [stand1, stand0])
	var mid := GlassCity.shape_colour("tower", 0.5, GameSkin.SMOG)
	check(dist.call(mid, GameSkin.SMOG) < dist.call(t0, GameSkin.SMOG) and dist.call(mid, GameSkin.SMOG) > dist.call(t1, GameSkin.SMOG), "glass city: halfway smog, halfway colour")


func _glass_city_poly_ok(sh: Dictionary) -> bool:
	return _check_soft((sh["points"] as PackedVector2Array).size() >= 3 and Geometry2D.triangulate_polygon(sh["points"]).size() >= 3, "glass city %s: a drawable polygon" % sh["name"])


## Backlog Milestone 2 "Glass view drawn as a tiny 2D city" (on the desk).
func _test_desk_glass_city() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	var city: GlassCity = desk._glass_city
	check(city != null and city.get_parent() == desk._glass_view and city.get_index() == 0, "glass city: the Glass panel's first child (behind the words and the portrait)")
	check(city.get_index() < desk._glass_text.get_index() and city.get_index() < desk._glass_portrait.get_index() and city.get_index() < desk._glass_denied.get_index(), "glass city: drawn under the Glass line, the denied line and Mira's portrait")
	check(city.mouse_filter == Control.MOUSE_FILTER_IGNORE and city.focus_mode == Control.FOCUS_NONE, "glass city: never takes the mouse or focus")
	check(city.visible and city.size.is_equal_approx(desk._glass_view.size) and city.size.x > 100.0, "glass city: fills the Glass panel (%s)" % city.size)
	check(city.smog_col == desk.C_SMOG, "glass city: smogs toward the desk's smog colour")
	desk.sim.scores["planet"] = 0
	desk._refresh_glass("")
	check(is_zero_approx(city.smog), "glass city: clear air at planet 0")
	await process_frame
	var draws := [0]
	city.draw.connect(func() -> void: draws[0] += 1)
	desk.sim.scores["planet"] = 70
	desk._refresh_glass("")
	await process_frame
	check(draws[0] >= 1, "glass city: a Planet change redraws the city (no stale sky)")
	check(is_equal_approx(city.smog, desk.sim.smog()) and city.smog > 0.3, "glass city: follows the Planet score (smog %.2f)" % city.smog)
	var col: Color = GlassCity.city_shapes(city.smog, city.smog_col, city.size)[1]["color"]
	check(col == GlassCity.shape_colour("tower", desk.sim.smog(), desk.C_SMOG, 0) and col != GlassCity.shape_colour("tower", 0.0, desk.C_SMOG, 0), "glass city: on the desk, the towers take the Planet's smog colour")
	frame.queue_free()
	await process_frame


## Your clock (Milestone 2, 2026-12-14): before calibration clock.from_level the clerk's clock is never a
## number (only the lounge tempo and the desk lamp's flicker); from it on, the number shows by the title.
func _test_your_clock_sim() -> void:
	var c: Dictionary = content["calibration"]["clock"]
	check(String(c["from_level"]) == "years" and String(c["label"]).contains("{n}") and String(c["credits_label"]).contains("{n}"), "your clock: data shows years from level years, credits before, both labels have {n}")  # MIGRATED (Direction B1.2, 2026-12-23, logged)
	var sim := ShiftSim.new(content, 42)
	var seen_number := false
	var last_flicker := -1.0
	var flicker_rose := false
	for d in SLICE_DAYS:
		sim.start_shift()
		var at_truth := sim.calibration_at_least("truth")
		check(at_truth == (sim.calibration_id() == "truth"), "your clock: day %d at-least-truth matches the level (%s)" % [sim.day, sim.calibration_id()])
		# MIGRATED (Direction B1.2, 2026-12-23, logged): the number is always there (credits, then years with a decimal), and
		# the lamp hands over to it at "years"; both texts are still checked exactly.
		if sim.day >= 5:
			seen_number = true
			check(sim.clock_label() == String(c["label"]).replace("{n}", "%.1f" % (ceili(snappedf(float(sim.scores["clock"]) * 10.0, 0.001)) / 10.0)), "your clock: day %d shows the clock in years" % sim.day)
			check(is_zero_approx(sim.lamp_flicker()), "your clock: day %d the lamp is steady once the number shows" % sim.day)
		else:
			check(sim.clock_label() == String(c["credits_label"]).replace("{n}", str(ceili(snappedf(float(sim.scores["clock"]) * 20.0, 0.001)))) and not sim.clock_label().to_lower().contains("year"), "your clock: day %d (%s) credits, never years, before the reveal" % [sim.day, sim.calibration_id()])
			var f := sim.lamp_flicker()
			check(is_equal_approx(f, (float(ShiftSim.START_CLOCK) - float(sim.scores["clock"])) / float(ShiftSim.START_CLOCK)), "your clock: day %d lamp flicker = clock lost / start (%.2f)" % [sim.day, f])
			check(f >= last_flicker, "your clock: day %d the flicker never eases off" % sim.day)
			flicker_rose = flicker_rose or f > last_flicker and last_flicker >= 0.0
			last_flicker = f
			var before := f
			var had_clock := float(sim.scores["clock"]) > 0.0  # an empty clock (clamped at 0) cannot fall further
			if sim.peek_glass() and had_clock:
				check(sim.lamp_flicker() > before, "your clock: day %d a Glass peek makes the lamp flicker harder" % sim.day)
				last_flicker = sim.lamp_flicker()
		sim.end_shift()
	check(seen_number and flicker_rose, "your clock: the slice reaches the number, and the lamp flickers harder over the run")
	# The clock at 0 reads 0 (clamped), never negative.
	var low := ShiftSim.new(content, 42)
	while low.day < SLICE_DAYS - 1:
		low.start_shift()
		low.end_shift()
	low.start_shift()
	low.scores["clock"] = 0
	check(low.calibration_id() == "truth" and low.clock_label() == String(c["label"]).replace("{n}", "0.0"), "your clock: an empty clock reads 0 on the truth shift")
	check(content["calibration"]["levels"].any(func(l: Dictionary) -> bool: return l["id"] == c["from_level"]), "your clock: clock.from_level is a real calibration level (a typo would flicker forever)")
	# Missing block: no number, a steady lamp, never a crash.
	var bare_content := content.duplicate(true)
	(bare_content["calibration"] as Dictionary).erase("clock")
	var bare := ShiftSim.new(bare_content, 42)
	bare.start_shift()
	bare.scores["clock"] = 3
	check(bare.clock_label() == "" and is_zero_approx(bare.lamp_flicker()), "your clock: no clock block in data: no number, steady lamp")
	check(not bare.calibration_at_least("no_such_level"), "your clock: an unknown level is never reached")


## Commission and drain (Direction B1.1a): every APPROVE pays the clerk a cut of its price in years onto their
## clock, a DENY pays nothing, and each shift drains it; both amounts come from data/shifts.json scoring.
func _test_commission_sim() -> void:
	var sc: Dictionary = content["shifts"]["scoring"]
	var share := float(sc.get("commission", 0.0))
	var drain := float(sc.get("clock_drain", 0.0))
	check(share > 0.0 and share < 1.0, "commission: data has a cut above 0 and below 1 (%.2f)" % share)
	check(drain > 0.0, "commission: data has a drain per shift (%.2f)" % drain)
	var sim := ShiftSim.new(content, 42)
	check(is_equal_approx(float(sim.scores["clock"]), float(ShiftSim.START_CLOCK)) and is_zero_approx(sim.commission_earned), "commission: a run starts on START_CLOCK with nothing earned")
	# A whole approve/deny run, file by file: the clock is exactly start + cuts - drains (whatever the rule said).
	var expected := float(ShiftSim.START_CLOCK)
	var earned := 0.0
	var pays := true
	var wrong_paid := false
	var denies_free := true
	var pure := true
	var drains := true
	var i := 0
	for d in SLICE_DAYS:
		sim.start_shift()
		for c: Dictionary in sim.cases:
			if sim.is_concluded(c):
				sim.conclude(c)
				continue
			var before := float(sim.scores["clock"])
			var rng_state := sim.rng.state
			var quoted := sim.commission_for(c)
			var price := float(c["request"]["years_cost"])
			pure = pure and sim.rng.state == rng_state and float(sim.scores["clock"]) == before
			var e := sim.decide(c, "deny" if i % 3 == 2 else "approve")
			if e["verdict"] == "approve":
				pays = pays and quoted > 0.0 and absf(quoted - share * price) < 0.0051 and is_equal_approx(float(sim.scores["clock"]), before + quoted) and is_equal_approx(float(e["delta"]["clock"]), quoted)
				wrong_paid = wrong_paid or bool(e["cited"])
				expected += quoted
				earned += quoted
			else:
				denies_free = denies_free and float(sim.scores["clock"]) == before and not (e["delta"] as Dictionary).has("clock")
			i += 1
		var pre := float(sim.scores["clock"])
		sim.end_shift()
		drains = drains and is_equal_approx(float(sim.scores["clock"]), maxf(pre - drain, 0.0))
		expected -= drain
	check(pays, "commission: every APPROVE pays exactly commission x the price in years onto the clock")
	check(wrong_paid, "commission: an APPROVE the rules forbid pays too (the run had one)")
	check(denies_free, "commission: a DENY leaves the clock alone")
	check(pure, "commission: commission_for() changes nothing and draws no rng")
	check(drains, "commission: each end of shift drains clock_drain years")
	# Mira approved until she is gone: her later file is only concluded, and the clock does not move.
	var gone := ShiftSim.new(content, 42)
	var concluded := 0
	for d in SLICE_DAYS:
		gone.start_shift()
		for c: Dictionary in gone.cases:
			if gone.is_concluded(c):
				var held := float(gone.scores["clock"])
				check(is_zero_approx(gone.commission_for(c)), "commission: a gone citizen's file is worth nothing")
				gone.conclude(c)
				check(float(gone.scores["clock"]) == held, "commission: a concluded file leaves the clock alone")
				concluded += 1
			else:
				gone.decide(c, "approve")
		gone.end_shift()
	check(concluded > 0, "commission: approve-all on seed 42 does reach a concluded file")
	check(is_equal_approx(float(sim.scores["clock"]), expected) and is_equal_approx(sim.commission_earned, earned), "commission: no drift over a run (%.2f, expected %.2f)" % [float(sim.scores["clock"]), expected])
	check(is_equal_approx(sim.clock_drained(), drain * SLICE_DAYS), "commission: clock_drained() counts the drains only")
	# The same price pays the same, also when it takes a citizen's last years; a gone citizen pays nothing.
	var short_c := {"id": 1, "name": "x", "wellness": 50, "district": 1, "years_left": 0.5, "request": {"id": "x", "years_cost": 4.0, "pollution": 0, "credits": 1}}
	check(is_equal_approx(sim.commission_for(short_c), share * 4.0), "commission: a dying citizen's file pays on its price like any other")
	short_c["years_left"] = 0.0
	check(is_zero_approx(sim.commission_for(short_c)), "commission: a citizen with nothing left pays nothing")
	# The amounts are data: other numbers in, other clock out; none in = the old clock.
	var c2 := content.duplicate(true)
	c2["shifts"]["scoring"]["commission"] = 0.5
	c2["shifts"]["scoring"]["clock_drain"] = 2.5
	var tuned := ShiftSim.new(c2, 42)
	tuned.start_shift()
	var first: Dictionary = tuned.cases[0]
	var cut := 0.5 * float(first["request"]["years_cost"])
	tuned.decide(first, "approve")
	tuned.end_shift()
	check(is_equal_approx(float(tuned.scores["clock"]), ShiftSim.START_CLOCK + cut - 2.5), "commission: cut and drain follow the data")
	# Clamped at 0 (exactly, so an ending may test it), and only the clock is fractional.
	tuned.scores["clock"] = 0.3
	tuned.end_shift()
	check(float(tuned.scores["clock"]) == 0.0, "commission: the clock stops at exactly 0")
	var whole := true
	for k: String in ShiftSim.SCORE_KEYS:
		whole = whole and (k == "clock" or sim.scores[k] is int)
	check(whole, "commission: every other score stays a whole number")
	# Determinism, and the point of it all: the more a clerk approves, the longer they live.
	var same := true
	var ordered := true
	for seed_n in range(1, 21):
		var clocks := {}
		for policy: String in ["approve_all", "rules", "deny_all"]:
			var a := _clock_run(seed_n, policy)
			same = same and a == _clock_run(seed_n, policy)
			clocks[policy] = a[-1]
		ordered = ordered and clocks["deny_all"] < clocks["rules"] and clocks["rules"] < clocks["approve_all"]
	check(same, "commission: same seed and play = same clock after every shift")
	check(ordered, "commission: 20 seeds: deny-all < rules < approve-all on the clerk's own clock")
	# The lamp is the clock's meter before it is a number: a commission steadies it.
	var lamp := ShiftSim.new(content, 42)
	lamp.start_shift()
	lamp.peek_glass()
	var worn := lamp.lamp_flicker()
	lamp.decide(lamp.cases[0], "approve")
	check(worn > 0.0 and lamp.lamp_flicker() < worn, "commission: an APPROVE steadies the lamp a little")


## The clerk's clock after each shift for one policy ("approve_all", "deny_all" or "rules"), no peeks, no directives.
func _clock_run(seed_n: int, policy: String) -> Array[float]:
	var sim := ShiftSim.new(content, seed_n)
	var out: Array[float] = []
	for d in SLICE_DAYS:
		sim.start_shift()
		for c: Dictionary in sim.cases:
			if sim.is_concluded(c):
				sim.conclude(c)
				continue
			var v := "approve" if policy == "approve_all" else "deny"
			if policy == "rules":
				v = Rules.correct_verdict(c, sim.shift["rules"])
			sim.decide(c, v)
		sim.end_shift()
		out.append(float(sim.scores["clock"]))
	return out


## Start over on the real desk puts the clerk's clock back to its start, commission included.
func _test_desk_commission_reset() -> void:
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	desk._begin_cases()
	await process_frame
	desk._stamp("approve")
	await process_frame
	# B1.2d: the old run's file (text, portrait, inked mark, the copy still leaving) is off the desk on the new card.
	desk._file_portrait.visible = true
	desk._file_mark.visible = true
	check(desk.shown_file() != "" and desk._file_ghost.visible, "start over: a file on the desk and one leaving before it (the next check is not vacuous)")
	check(float(desk.sim.scores["clock"]) > float(ShiftSim.START_CLOCK) and desk.sim.commission_earned > 0.0, "commission desk: an APPROVE at the desk pays the clerk (%s)" % desk.sim.scores["clock"])
	desk._start_over()
	await process_frame
	check(float(desk.sim.scores["clock"]) == float(ShiftSim.START_CLOCK) and is_zero_approx(desk.sim.commission_earned), "commission desk: Start over resets the clock and the commission")
	check(desk._overlay.visible and desk.shown_file() == "" and not desk._file_portrait.visible and not desk._file_mark.visible and not desk._file_ghost.visible, "start over: no file from the old run behind the new intro card")
	desk._begin_cases()
	await process_frame
	check(desk.shown_file().contains(String(desk.sim.cases[0]["name"])) and not desk._file_mark.visible, "start over: the new run's first file is on the desk")
	desk.queue_free()
	await process_frame


## The Empty Desk (Direction B1.1b): the clerk's own clock at 0 ends the run, mid-shift included.
func _test_empty_desk_sim() -> void:
	var sim := ShiftSim.new(content, 42)
	sim.start_shift()
	check(not sim.clock_empty() and not sim.is_finished(), "empty desk: a fresh run is alive and not finished")
	sim.scores["clock"] = 1.01
	sim.peek_glass()
	check(not sim.clock_empty() and not sim.is_finished(), "empty desk: a hundredth of a year left is still alive (%s)" % sim.scores["clock"])
	sim.start_shift()
	sim.scores["clock"] = 1.0
	sim.peek_glass()
	check(sim.clock_empty() and sim.is_finished() and sim.day == 2, "empty desk: a look that takes the last year ends the run on shift 2")
	check(String(sim.ending()["id"]) == "empty_desk", "empty desk: a clock at 0 ends on the Empty Desk (%s)" % sim.ending()["id"])
	# What was already done for the city still counts: the broadcast and a kept promise to the robot come first.
	for row: Array in [[{"broadcast": true}, 3, "whistleblower"], [{"broadcast": true}, 0, "dead_air"], [{"vents_opened": true}, 0, "caretaker"], [{}, 9, "empty_desk"]]:
		var s := ShiftSim.new(content, 1)
		s.scores["clock"] = 0.0
		s.flags = (row[0] as Dictionary).duplicate()
		s.scores["truth"] = int(row[1])
		check(String(s.ending()["id"]) == String(row[2]), "empty desk: clock 0 with flags %s, truth %d -> %s (%s)" % [row[0], row[1], row[2], s.ending()["id"]])
	# The number rounds up: it reads 0 only when the run is over. MIGRATED (Direction B1.2, logged): one decimal now.
	var label := String(content["calibration"]["clock"]["label"])
	var last := ShiftSim.new(content, 42)
	for d in SLICE_DAYS:
		last.start_shift()
	for pair: Array in [[0.0, "0.0"], [0.01, "0.1"], [0.4, "0.4"], [1.0, "1.0"], [4.55, "4.6"]]:
		last.scores["clock"] = pair[0]
		check(last.clock_label() == label.replace("{n}", pair[1]), "empty desk: a clock of %s reads %s (%s)" % [pair[0], pair[1], last.clock_label()])
	# Only looks, directives and the drain can kill: no stamp ever empties the clock. Deny-all always dies, before the last shift;
	# following the rules or approving everyone never does.
	var stamp_kills := 0
	var deny_dead := 0
	var latest := 0
	var fed_dead := 0
	for s in 200:
		var dn := ShiftSim.new(content, s)
		while not dn.is_finished():
			dn.start_shift()
			for c: Dictionary in dn.cases:
				dn.decide(c, "deny")
				stamp_kills += 1 if dn.clock_empty() else 0
			dn.end_shift()
		deny_dead += 1 if String(dn.ending()["id"]) == "empty_desk" else 0
		latest = maxi(latest, dn.day)
		for policy: String in ["rules", "approve_all"]:
			fed_dead += 1 if play(s, policy, _all("comply"), false).clock_empty() else 0
	check(stamp_kills == 0, "empty desk: no stamp empties the clock (got %d)" % stamp_kills)
	check(deny_dead == 200 and latest < SLICE_DAYS, "empty desk: denying everyone ends at the Empty Desk before the last shift on every seed (%d of 200, latest shift %d)" % [deny_dead, latest])
	check(fed_dead == 0, "empty desk: a clerk who follows the rules or approves everyone, and never looks, survives on every seed (%d died)" % fed_dead)


## The conveyor timer (Direction B1.3a), sim only: a file left past its time approves itself.
func _test_file_timer_sim() -> void:
	var sc: Dictionary = content["shifts"]["scoring"]
	var conveyor: Dictionary = content["shifts"]["conveyor"]
	check(float(sc["commission_auto"]) == 0.0, "file timer: a file that approves itself pays the clerk nothing")
	check(conveyor["modes"] == {"normal": 1.0, "x2": 2.0, "off": 0.0}, "file timer: the relaxed setting has normal, x2 and off")
	for d in range(1, SLICE_DAYS + 1):
		check(float(Content.shift_for_day(content, d).get("file_seconds", 0.0)) >= 20.0, "file timer: shift %d gives a file at least 20 s" % d)
	# Two runs on one seed: every file approved by hand, every file left to its fuse. Same deals, dice and city; only the pay differs.
	var hand := ShiftSim.new(content, 42)
	var idle := ShiftSim.new(content, 42)
	var same_deal := true
	var same_rng := true
	var early := false
	var same_entry := true
	var free := true
	var cited := 0
	var killed := 0
	var gone := 0
	for d in SLICE_DAYS:
		hand.start_shift()
		idle.start_shift()
		same_deal = same_deal and JSON.stringify(hand.cases) == JSON.stringify(idle.cases)
		idle.scores["clock"] = 10.0  # kept alive: this run is about the citizens
		for i in hand.cases.size():
			var hc: Dictionary = hand.cases[i]
			var ic: Dictionary = idle.cases[i]
			idle.open_file(ic)
			if hand.is_concluded(hc):
				gone += 1
				early = early or idle.fuse_left() != 0.0 or idle.tick_file(9999.0)
				hand.conclude(hc)
				idle.conclude(ic)
				continue
			early = early or idle.fuse_left() != 1.0 or idle.tick_file(idle.file_seconds() - 0.5) or idle.fuse_left() <= 0.0
			var clock := float(idle.scores["clock"])
			var he := hand.decide(hc, "approve")
			same_entry = same_entry and idle.tick_file(0.5)
			var ie := idle.decide(ic, "approve", true)
			free = free and float(idle.scores["clock"]) == clock and float(ie["delta"]["clock"]) == 0.0
			cited += 1 if bool(ie["cited"]) else 0
			killed += 1 if bool(ie["killed"]) else 0
			same_entry = same_entry and bool(ie["auto"]) and not bool(he["auto"]) and _without_pay(ie) == _without_pay(he)
			idle.open_file(ic)  # already stamped: no second fuse, so no second approval
			early = early or idle.fuse_left() != 0.0 or idle.tick_file(9999.0)
		same_rng = same_rng and hand.rng.state == idle.rng.state
		hand.end_shift()
		idle.end_shift()
	check(same_deal and same_rng, "file timer: an auto-approve takes the same rng draws as a manual APPROVE")
	check(not early and gone > 0, "file timer: never before its time, never twice, never on a concluded file (%d met)" % gone)
	check(same_entry, "file timer: an auto-approve has the full consequence of an APPROVE")
	check(free and is_zero_approx(idle.commission_earned), "file timer: an auto-approve leaves the clerk's clock alone")
	check(cited > 0 and killed > 0, "file timer: it can break a rule and take a last year (%d cited, %d killed)" % [cited, killed])
	var alike := hand.named_years == idle.named_years
	for k: String in ShiftSim.SCORE_KEYS:
		alike = alike and (k == "clock" or hand.scores[k] == idle.scores[k])
	check(alike, "file timer: same compliance, conscience, planet, truth and Mira as approving by hand")
	# The relaxed setting: x2 gives twice the time, off never ends, and it may change with a file on the desk.
	var s := ShiftSim.new(content, 7)
	s.start_shift()
	var c: Dictionary = s.cases[0]
	var limit := s.file_seconds()
	s.timer_mode = "x2"
	s.open_file(c)
	check(not s.tick_file(limit) and is_equal_approx(s.fuse_left(), 0.5), "file timer: x2 is half way after the normal time")
	s.timer_mode = "off"
	check(not s.tick_file(1.0e9) and is_equal_approx(s.fuse_left(), 0.5) and s.history.is_empty(), "file timer: off never approves")
	s.timer_mode = "normal"
	check(not s.tick_file(-5.0) and is_equal_approx(s.fuse_left(), 0.5), "file timer: a negative step gives no time back")
	check(s.tick_file(limit * 0.5) and s.fuse_left() == 0.0 and s.history.is_empty() and not s.tick_file(9999.0), "file timer: back to normal, it ends on what was left, once, and leaves the stamp to the caller")
	var e := s.decide(c, "approve", true)
	check(s.auto_line(e).contains(String(c["name"])) and s.auto_line(e).contains("no pay") and s.auto_line(e).contains("Paradise takes care of the rest") and not s.auto_line(e).contains("{"), "file timer: the desk's line says there is no pay and names the citizen (%s)" % s.auto_line(e))
	# A stamp, a new shift and a dead clerk each put the fuse out; a new run starts without one.
	s.open_file(s.cases[1])
	s.tick_file(1.0)
	var by_hand := s.decide(s.cases[1], "deny")
	check(s.fuse_left() == 0.0 and not s.tick_file(9999.0) and s.history.size() == 2 and s.auto_line(by_hand) == "", "file timer: a stamp puts the fuse out")
	s.open_file(s.cases[2])
	s.tick_file(1.0)
	s.start_shift()
	check(s.fuse_left() == 0.0 and not s.tick_file(9999.0) and s.history.size() == 2, "file timer: a new shift starts with no fuse burning")
	s.open_file(s.cases[0])
	check(s.fuse_left() == 1.0 and s.file_time_left == s.file_seconds(), "file timer: each file gets the whole time of its shift")
	s.scores["clock"] = 0.0
	check(s.fuse_left() == 0.0 and not s.tick_file(9999.0) and s.history.size() == 2, "file timer: nothing is stamped at a dead clerk's desk")
	s.open_file(s.cases[0])
	check(s.fuse_left() == 0.0, "file timer: no fuse is lit at a dead clerk's desk")
	var fresh := ShiftSim.new(content, 7)
	check(fresh.fuse_left() == 0.0 and fresh.file_time_left == 0.0 and not fresh.tick_file(9999.0), "file timer: Start over has no fuse burning")
	var untimed := content.duplicate(true)
	Content.shift_for_day(untimed, 1).erase("file_seconds")
	var u := ShiftSim.new(untimed, 7)
	u.start_shift()
	u.open_file(u.cases[0])
	check(u.fuse_left() == 0.0 and not u.tick_file(9999.0), "file timer: a shift without file_seconds has no limit")


## The raw line a consent file's stamp must show, after `denied` earlier consent denials in the run (counted by the test).
func _consent_want(verdict: String, denied: int, approved := 0) -> String:
	var after: Dictionary = content["citizens"]["consent"]["after"]
	if verdict == "approve":  # MIGRATED (Direction B2.1, 2026-12-26, logged): approvals take turns too; still an exact match
		var pool: Array = [after["approve"]] + (after["approve_again"] as Array)
		return String(pool[approved % pool.size()])
	return String(after["deny_again"] if denied % 2 == 1 else after["deny"])


## Every line under a consent file's stamp, the ones that take turns included.
func _consent_after_lines() -> Array[String]:
	var out: Array[String] = []
	for v: Variant in (content["citizens"]["consent"]["after"] as Dictionary).values():
		out.append_array(v if v is Array else [v])
	return out


## A decide() entry without what the clerk was paid and who stamped it.
func _without_pay(entry: Dictionary) -> Dictionary:
	var out := entry.duplicate(true)
	out.erase("auto")
	(out["delta"] as Dictionary).erase("clock")
	return out


## Consent files (Direction B1.4): strangers who know the price and ask anyway. They are the ONLY files without exactly
## one right verdict; every other file still has one, on the desk's own terms (cited when wrong, paid in compliance).
func _test_consent() -> void:
	const SEEDS := 100
	var data: Dictionary = content["citizens"]["consent"]
	var twist := RegEx.create_from_string("(?i)\\b(years?|life|lives|lifetime|dies?|died|dying|dead|deaths?|numbers?|consent)\\b")
	for id: String in ["none", "retired", "years", "truth"]:
		var said: Array = data["lines"][id]
		check(said.size() >= 2 and said.all(func(l: String) -> bool: return l != "" and not l.contains("{")), "consent: level %s has two lines of their own" % id)
		if id in ["none", "retired"]:
			check(said.all(func(l: String) -> bool: return twist.search(l) == null), "consent: no line at %s gives the twist away" % id)
	for l: String in [data["on_file"]] + _consent_after_lines():  # MIGRATED (Direction B2.1, 2026-12-26, logged): approve_again is a list
		check(twist.search(l) == null, "consent: words shown from shift 2 on do not give the twist away (%s)" % l)
	var without := content.duplicate(true)
	for sh: Dictionary in without["shifts"]["shifts"]:
		sh.erase("consent")
	var requests_before := JSON.stringify(content["requests"])
	var dealt := 0
	var other_ok := true
	var free_ok := true
	var deal_ok := true
	var pay_ok := true
	var words_ok := true
	var few := 0
	for sd in SEEDS:
		var sim := ShiftSim.new(content, sd)
		var bare := ShiftSim.new(without, sd)
		var last_note := ""
		var denied := 0
		var approved := 0
		for d in SLICE_DAYS:
			sim.start_shift()
			bare.start_shift()
			var flagged := sim.cases.filter(func(c: Dictionary) -> bool: return c.has("consent"))
			dealt += flagged.size()
			deal_ok = deal_ok and flagged.size() <= (0 if d == 0 else 1) and sim.rng.state == bare.rng.state and sim.cases.size() == bare.cases.size()
			for i in sim.cases.size():
				var c: Dictionary = sim.cases[i]
				var b: Dictionary = bare.cases[i]
				if not c.has("consent"):
					deal_ok = deal_ok and JSON.stringify(c) == JSON.stringify(b)
					if not sim.is_concluded(c):
						# Exactly one verdict goes uncited and earns compliance_right; judged on throwaway sims.
						var right := 0
						for v: String in ["approve", "deny"]:
							var probe := ShiftSim.new(content, sd)
							probe.shift = sim.shift
							probe.day = sim.day
							var pe := probe.decide(c, v)
							right += 1 if not bool(pe["cited"]) and int(pe["delta"]["compliance"]) == 1 else 0
						other_ok = other_ok and right == 1
						sim.decide(c, Rules.correct_verdict(c, sim.shift["rules"]))
						bare.decide(b, Rules.correct_verdict(b, bare.shift["rules"]))
					else:
						sim.conclude(c)
						bare.conclude(b)
					continue
				var after := sim.years_after(c, "approve")
				few += 1 if after < ShiftSim.PROTECT_THRESHOLD_YEARS else 0
				deal_ok = deal_ok and i > 0 and not bool(c["named"]) and not c.has("cameo") and not sim.approval_kills(c) and after >= float(data["left_min"]) \
					and float(c["years_left"]) <= float(b["years_left"]) and float(c["request"]["years_cost"]) <= 2.0 \
					and Rules.broken_rules(c, sim.shift["rules"]).is_empty() and String(c["request"]["id"]) == String(b["request"]["id"]) and String(c["name"]) == String(b["name"])
				words_ok = words_ok and sim.request_note(c) in data["lines"][sim.calibration_id()] and sim.request_note(c) != last_note and sim.consent_note(c) == String(data["on_file"])
				last_note = sim.request_note(c)
				var verdict := "approve" if sd % 2 == 0 else "deny"
				var auto := sd % 4 == 0
				var was := sim.scores.duplicate()
				var e := sim.decide(c, verdict, auto)
				bare.decide(b, "approve")
				free_ok = free_ok and bool(e["consent"]) and not bool(e["cited"]) and not bool(e["spared"]) and sim.citation(e).is_empty() \
					and sim.scores["compliance"] == was["compliance"] and sim.scores["conscience"] == was["conscience"]
				var pay: float = 0.0 if verdict == "deny" or auto else sim.commission_for(c)
				pay_ok = pay_ok and is_equal_approx(float(sim.scores["clock"]) - float(was["clock"]), pay) and (int(sim.scores["planet"]) > int(was["planet"])) == (verdict == "approve") \
					and sim.consequence_line(e) == _consent_want(verdict, denied, approved).replace("{name}", String(c["name"]))
				# MIGRATED (Direction B1.6, 2026-12-26, logged): two consent denial lines take turns; still an exact match, counted here.
				denied += 1 if verdict == "deny" else 0
				approved += 1 if verdict == "approve" else 0
			sim.choose_directive("comply")
			bare.choose_directive("comply")
			sim.scores["clock"] = 10.0  # kept alive: this run is about the files
			bare.scores["clock"] = 10.0
			sim.end_shift()
			bare.end_shift()
	print("  measured: %d consent files on %d shifts (shift 2 on), %d leave under 10 years" % [dealt, SEEDS * (SLICE_DAYS - 1), few])
	check(dealt >= SEEDS * (SLICE_DAYS - 1) * 85 / 100, "consent: shift 2 on, at least 85%% of shifts deal one (%d)" % dealt)
	check(few * 3 >= dealt and few < dealt, "consent: an approval often, not always, leaves them under the threshold (%d of %d)" % [few, dealt])
	check(deal_ok, "consent: at most one, none on shift 1; never file 1, Mira, a cameo, a doomed or a rule-DENY file; the rest of the deal and the rng are untouched")
	check(other_ok, "consent: every other file has exactly one right verdict")
	check(free_ok, "consent: neither stamp is cited or moves compliance or conscience")
	check(pay_ok, "consent: only an APPROVE by hand pays; every approval costs the planet; each verdict says its own line")
	check(words_ok, "consent: their words fit the calibration level and change from shift to shift")
	check(JSON.stringify(content["requests"]) == requests_before, "consent: the content's requests are never written to")
	# A perfect shift with a consent file on it still pleases the Board, whichever stamp it got.
	for verdict: String in ["approve", "deny"]:
		var sim := ShiftSim.new(content, 7)
		sim.start_shift()
		_play_shift(sim, "", false, "comply")
		sim.start_shift()
		check(sim.cases.any(func(c: Dictionary) -> bool: return c.has("consent")), "consent: seed 7's shift 2 has one (the mood check needs it)")
		for c: Dictionary in sim.cases:
			sim.decide(c, verdict if c.has("consent") else Rules.correct_verdict(c, sim.shift["rules"]))
		check(sim.board_mood_line(int(sim.scores["compliance"]) - sim.shift_start_compliance, 0, sim.cases.size() - 1) == String(content["shifts"]["summary"]["board_mood"][0]["text"]) \
			and sim.shift_summary()[2] == String(content["shifts"]["summary"]["board_mood"][0]["text"]), "consent: a clean shift pleases the Board after a consent %s" % verdict)


## The two denial lines of consent files take turns over a run, whatever is stamped between them, and a new run starts again at the first.
func _test_consent_denied_turns() -> void:
	var after: Dictionary = content["citizens"]["consent"]["after"]
	check(String(after["deny"]) != String(after["deny_again"]), "consent: the second denial has words of its own")
	# Shift 3's card crosses out "Retired": the player must have read the word by then (simulated playtest 2026-12-25).
	var quota: Array = content["directives"]["directives"].filter(func(d: Dictionary) -> bool: return d["id"] == content["shifts"]["shifts"][1]["directive"])
	check(quota.size() == 1 and String(quota[0]["text"]).contains(String(content["calibration"]["levels"][0]["labels"]["retired"])), "words: shift 2's directive says Retired before shift 3 crosses it out")
	var plain := {"name": "Ann Doe", "years_left": 30.0, "wellness": 80, "age": 40, "district": 1, "named": false, "citizen": "", "id": "t", "request": content["requests"]["requests"][0]}
	var asked := plain.merged({"consent": true})
	for run in 2:
		var sim := ShiftSim.new(content, 7)
		sim.start_shift()
		var ok := true
		for i in 4:
			sim.decide(plain, "deny")
			sim.decide(asked, "approve")
			var e := sim.decide(asked, "deny")
			var want := String(after["deny"] if i % 2 == 0 else after["deny_again"]).replace("{name}", "Ann Doe")
			ok = ok and sim.consequence_line(e) == want and sim.consequence_line(e) == want
		check(ok, "consent: denial lines take turns, only consent denials count, and asking twice says the same (run %d)" % (run + 1))


## The three hidden tracks (Direction B2.1): the data is sound, each cause moves what it says, they stay whole and inside
## their range, they touch no score and draw no rng, and the same seed gives the same tracks.
func _test_tracks_sim() -> void:
	var data: Dictionary = content["tracks"]
	var names := ["favor", "suspicion", "trust"]
	var low := int(data["min"])
	var high := int(data["max"])
	var starts: Dictionary = data["start"]
	var keys := starts.keys()
	keys.sort()
	check(keys == names and low == 0 and high == 10, "tracks: favor, trust and suspicion, 0 to 10")
	check(starts.values().all(func(v: float) -> bool: return v >= low and v <= high and v == int(v)), "tracks: they start whole and in range")
	var changes: Array[Dictionary] = [data["citation"], data["clean_shift"], data["consent_deny"], data["quota"]["hit"], data["quota"]["missed"]]
	for d: Dictionary in content["directives"]["directives"]:
		for o: Dictionary in d["options"]:
			changes.append(o.get("tracks", {}))
			if int(o["deltas"].get("compliance", 0)) != 0:
				check(signi(int(o.get("tracks", {}).get("favor", 0))) == signi(int(o["deltas"]["compliance"])), "tracks: %s/%s moves Favor the way it moves compliance" % [d["id"], o["id"]])
	check(changes.all(func(ch: Dictionary) -> bool: return ch.keys().all(func(k: String) -> bool: return k in names and ch[k] == int(ch[k]))), "tracks: every change names a track and is whole")

	# One cause at a time, on files built for it.
	var good := {"id": "g", "name": "Ann Doe", "years_left": 30.0, "wellness": 80, "age": 40, "district": 1, "named": false, "citizen": "", "request": content["requests"]["requests"][0]}
	var asked := good.merged({"consent": true})
	var sim := ShiftSim.new(content, 7)
	sim.start_shift()
	sim.tracks["favor"] = 5
	var e := sim.decide(good, "approve")
	check(e["tracks"] == {} and sim.tracks == {"favor": 5, "trust": 0, "suspicion": 0}, "tracks: a right stamp moves nothing")
	var slip: Dictionary = content["shifts"]["citation_slip"]
	var most := int(data["citation_max"])
	for i in most + 2:
		e = sim.decide(good, "deny")
		var counts := i < most
		check(e["tracks"] == ({"favor": int(data["citation"]["favor"])} if counts else {}) and sim.citation(e)["footer"] == slip["footer_favor" if counts else "footer"], "tracks: citation %d of a shift %s, and its slip says so" % [i + 1, "costs Favor" if counts else "costs no more"])
	check(sim.tracks["favor"] == 5 + most * int(data["citation"]["favor"]), "tracks: a shift's citations cost at most %d" % most)
	sim.start_shift()
	sim.tracks["favor"] = 0
	e = sim.decide(good, "deny")
	check(e["tracks"] == {} and sim.tracks["favor"] == 0 and sim.citation(e)["footer"] == slip["footer"], "tracks: at 0 a citation takes nothing, and the slip does not claim it did")
	e = sim.decide(asked, "approve")
	check(e["tracks"] == {} and sim.decide(asked, "approve", true)["tracks"] == {}, "tracks: approving a consent file, by hand or not, moves nothing")
	e = sim.decide(asked, "deny")
	check(e["tracks"] == {"trust": 1} and sim.tracks["trust"] == 1 and not bool(e["cited"]), "tracks: denying a consent file earns Trust")
	sim.tracks["trust"] = high
	check(sim.decide(asked, "deny")["tracks"] == {} and sim.tracks["trust"] == high, "tracks: Trust stops at %d" % high)

	# A clean shift earns Favor at its end; one citation, or no file the rules cover, does not.
	for how: String in ["clean", "cited", "only consent", "empty"]:
		var s := ShiftSim.new(content, 7)
		s.start_shift()
		if how == "clean" or how == "cited":
			s.decide(good, "approve")
		if how == "cited":
			s.decide(good, "deny")
		if how == "only consent":
			s.decide(asked, "approve")
		var was := int(s.tracks["favor"])
		s.end_shift()
		check(int(s.tracks["favor"]) - was == (int(data["clean_shift"]["favor"]) if how == "clean" else 0), "tracks: a shift that is '%s' ends with the right Favor" % how)

	# Whole runs: in range, no score or rng touched, same seed = same tracks, a new sim starts afresh.
	var bare := content.duplicate(true)
	bare["tracks"] = {}
	for d: Dictionary in bare["directives"]["directives"]:
		for o: Dictionary in d["options"]:
			o.erase("tracks")
	var ok := true
	var moved := {}
	for sd in 40:
		for policy: String in ["rules", "kind", "approve_all", "deny_all"]:
			for choice: String in ["comply", "refuse", "fudge"]:
				var plan: Array = []
				plan.resize(SLICE_DAYS)
				plan.fill(choice)
				var run := play(sd, policy, plan, false)
				ok = _check_soft(run.tracks == play(sd, policy, plan, false).tracks, "tracks: seed %d %s %s twice is the same" % [sd, policy, choice]) and ok
				for k: String in names:
					ok = _check_soft(typeof(run.tracks[k]) == TYPE_INT and run.tracks[k] >= low and run.tracks[k] <= high, "tracks: %s %s in range on seed %d" % [policy, k, sd]) and ok
					if run.tracks[k] != int(starts[k]):
						moved[k] = true
				var kept := content
				content = bare
				var without := play(sd, policy, plan, false)
				content = kept
				ok = _check_soft(without.scores == run.scores and without.rng.state == run.rng.state and without.ending() == run.ending(), "tracks: no score, rng or ending moves (seed %d %s %s)" % [sd, policy, choice]) and ok
	check(ok and moved.size() == 3, "tracks: whole runs stay in range, repeat exactly and leave the old scores alone")
	var fresh := ShiftSim.new(content, 7)
	check(names.all(func(k: String) -> bool: return fresh.tracks[k] == int(starts[k])), "tracks: a new run starts from the data")


## The quota pledged on shift 2 is judged on shift 3 only, and only for a clerk who pledged it (Direction B2.1).
func _test_quota_judged() -> void:
	var q: Dictionary = content["tracks"]["quota"]
	var d := Content.directive_by_id(content, String(q["directive"]))
	check(String(d["text"]).contains("%d%%" % roundi(float(q["share"]) * 100.0)) and (d["options"] as Array).any(func(o: Dictionary) -> bool: return o["id"] == q["option"]), "quota: the share is the one the directive names, the option exists")
	var twist := RegEx.create_from_string("(?i)\\b(years?|life|lives|dies?|died|dying|dead|deaths?)\\b")
	check(twist.search(String(q["hit_line"]) + String(q["missed_line"])) == null, "quota: its lines give nothing away")
	for choice: String in ["comply", "refuse", "fudge"]:
		for verdict: String in ["approve", "deny"]:
			var sim := ShiftSim.new(content, 7)
			var ok := true
			for day in range(1, SLICE_DAYS + 1):
				sim.start_shift()
				sim.scores["clock"] = 10.0
				ok = _check_soft(sim.quota_line() == "", "quota: nothing to say before a file is stamped (shift %d)" % day) and ok
				for c: Dictionary in sim.cases:
					if sim.is_concluded(c):
						sim.conclude(c)
					else:
						sim.decide(c, verdict)
				var stamped := sim.history.filter(func(h: Dictionary) -> bool: return int(h["day"]) == sim.day and h["verdict"] != "concluded").size()
				sim.tracks["favor"] = 5
				var clean := int(content["tracks"]["clean_shift"]["favor"]) if sim.citations_on_day(day) == 0 else 0
				var pledge := int(sim.choose_directive(choice).get("tracks", {}).get("favor", 0))
				var clock := float(sim.scores["clock"])
				sim.end_shift()
				var judged: bool = day == 3 and choice == q["option"]
				var met: bool = judged and verdict == "approve"
				ok = _check_soft(sim.quota_line() == ("" if not judged else String(q["hit_line" if met else "missed_line"]).replace("{share}", str(roundi(float(q["share"]) * 100.0))).replace("{approved}", str(stamped) if met else "0").replace("{total}", str(stamped))), "quota: shift %d's line, %s, all %s: '%s'" % [day, choice, verdict, sim.quota_line()]) and ok
				ok = _check_soft(sim.tracks["favor"] == 5 + pledge + clean + (int(q["hit"]["favor"]) if met else 0), "quota: shift %d's Favor, %s, all %s" % [day, choice, verdict]) and ok
				ok = _check_soft(is_equal_approx(clock - float(sim.scores["clock"]), sim.clock_drain()), "quota: it never touches the clock") and ok
			check(ok, "quota: judged once, on shift 3, only if pledged (%s, all %s)" % [choice, verdict])
	# The edge: 9 of 10 meets 90%, 8 of 10 does not.
	for denied: int in [1, 2]:
		var sim := ShiftSim.new(content, 7)
		sim.start_shift()
		sim.start_shift()
		sim.choose_directive("comply")
		sim.start_shift()
		for i in 10:
			sim.decide(sim.cases[1], "deny" if i < denied else "approve")
		check(sim.quota_met() == (denied == 1), "quota: %d of 10 approved" % (10 - denied))


## The hidden tracks drawn as things (Direction B2.1b): every level looks different from the one before, all of it stays
## in its box, nothing broken is drawn, and Favor 0 is a bare lapel.
func _test_track_shapes() -> void:
	var names: Array = content["tracks"]["start"].keys()
	check(TrackObject.SIZES.keys().all(func(k: String) -> bool: return k in names) and TrackObject.SIZES.size() == names.size() \
		and int(content["tracks"]["max"]) == TrackObject.STEPS and TrackObject.STROKES.size() == TrackObject.STEPS, "track objects: one per track, a step for each point")
	for k: String in TrackObject.SIZES:
		var sz: Vector2 = TrackObject.SIZES[k]
		var ok := true
		var before := ""
		for step in TrackObject.STEPS * 2 + 1:  # half steps too: a change under way
			var made := TrackObject.shapes(k, sz, step / 2.0)
			for sh: Dictionary in made:
				ok = _check_soft(not Geometry2D.triangulate_polygon(sh["points"]).is_empty(), "track objects: %s %.1f %s can be drawn" % [k, step / 2.0, sh["name"]]) and ok
				for p: Vector2 in sh["points"]:
					ok = _check_soft(p.is_finite() and p.x >= -2.0 and p.y >= -2.0 and p.x <= sz.x + 2.0 and p.y <= sz.y + 2.0, "track objects: %s %.1f %s stays in its box (%s)" % [k, step / 2.0, sh["name"], p]) and ok
			if step % 2 == 0:
				ok = _check_soft(str(made) != before, "track objects: %s %d looks different from one less" % [k, step / 2]) and ok
				before = str(made)
		check(ok, "track objects: %s draws every level inside its box" % k)
	var count := func(k: String, lv: int, n: String) -> int:
		return TrackObject.shapes(k, TrackObject.SIZES[k], lv).filter(func(sh: Dictionary) -> bool: return String(sh["name"]).begins_with(n)).size()
	check(count.call("favor", 0, "pin") == 0 and count.call("favor", 0, "hole") == 10 and count.call("favor", 4, "pin") == 4 and count.call("favor", 10, "hole") == 0, "track objects: a pin for each point of Favor, a bare lapel at 0")
	check(TrackObject.shapes("trust", TrackObject.SIZES["trust"], 0.0).is_empty(), "track objects: nothing is chalked before the first Trust")
	var height := func(lv: int) -> float:
		var ys: Array = []
		for sh: Dictionary in TrackObject.shapes("suspicion", TrackObject.SIZES["suspicion"], lv):
			ys.append_array(Array(sh["points"]).map(func(p: Vector2) -> float: return p.y))
		return ys.max() - ys.min()
	check(range(1, 11).all(func(lv: int) -> bool: return height.call(lv) > height.call(lv - 1)), "track objects: the chair grows with every point of Suspicion")


## The same on the desk: each object follows its track, says so in words, covers no control, and Start over resets it.
func _test_track_objects() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.set_process(false)
	var was_large: bool = GameSettings.large_text
	var was_still: bool = GameSettings.reduced_motion
	GameSettings.reduced_motion = false
	desk.sim = ShiftSim.new(content, 7)
	desk._show_intro()
	var objects: Dictionary[String, TrackObject] = desk._track_objects
	var signs: Dictionary = content["tracks"]["signs"]
	var follows := func() -> bool:
		return objects.keys().all(func(k: String) -> bool: return objects[k].target == int(desk.sim.tracks[k]))
	check(objects.size() == 3 and follows.call() and objects["favor"].level == 1.0, "track objects (desk): a new run starts with one pin, at once")
	desk._begin_cases()
	check(desk._track_sign.text == "", "track objects (desk): nothing has changed yet, so nothing is said")
	# A real consent DENY: one chalk stroke draws itself, and the desk says so beside it.
	var asked := {}
	for sd in range(1, 40):
		desk.sim = ShiftSim.new(content, sd)
		desk.sim.day = 1
		desk._show_intro()
		if desk.sim.cases.any(func(c: Dictionary) -> bool: return c.has("consent")):
			break
	desk._begin_cases()
	while desk.case_index < desk.sim.cases.size() and asked.is_empty():
		var c: Dictionary = desk.sim.cases[desk.case_index]
		if c.has("consent"):
			asked = c
		desk._stamp("deny" if c.has("consent") else Rules.correct_verdict(c, desk.sim.shift["rules"]))
	check(not asked.is_empty() and objects["trust"].target == 1 and objects["trust"].level < 1.0 and desk._track_sign.text == String(signs["trust"]["up"]), "track objects (desk): denying someone who asked draws a chalk line, and says so (%s)" % desk._track_sign.text)
	objects["trust"]._tween.custom_step(TrackObject.MOVE_TIME + 0.1)
	check(is_equal_approx(objects["trust"].level, 1.0), "track objects (desk): the stroke is whole after its moment")
	# A mistake takes a pin at once; the slip says it, so the desk does not say it twice.
	desk.sim = ShiftSim.new(content, 7)
	desk._show_intro()
	desk._begin_cases()
	var first: Dictionary = desk.sim.cases[0]
	desk._stamp("deny" if Rules.correct_verdict(first, desk.sim.shift["rules"]) == "approve" else "approve")
	check(objects["favor"].target == 0 and desk._citation.visible and desk._track_sign.text == "" and desk._citation.get_index() > desk._track_sign.get_index(), "track objects (desk): a citation takes the pin, under its own slip")
	# What a directive and the evening changed is shown when the next files begin, not behind the cards.
	while desk.case_index < desk.sim.cases.size():
		desk._stamp(Rules.correct_verdict(desk.sim.cases[desk.case_index], desk.sim.shift["rules"]))
	_last_beat(desk)
	desk.finish_typing()
	desk._directive_chosen("comply")
	desk.sim.tracks = {"favor": 3, "trust": 2, "suspicion": 4}
	desk._show_intro()
	check(desk._track_sign.text == "" and not follows.call(), "track objects (desk): nothing moves behind the cards")
	desk._begin_cases()
	var up := "%s\n%s\n%s" % [signs["favor"]["up"], signs["trust"]["up"], signs["suspicion"]["up"]]
	check(follows.call() and desk._track_sign.text == up, "track objects (desk): all three move as the files begin, each with its line")
	desk.sim.tracks["trust"] = 3
	desk._update_track_objects()
	check(objects["trust"].target == 3 and desk._track_sign.text == "", "track objects (desk): the second time only the object moves")
	for large: bool in [false, true]:
		GameSettings.large_text = large
		desk._apply_settings()
		for lv: int in [0, 10]:
			desk._signs_said.clear()  # the fullest words
			desk.sim.tracks = {"favor": lv, "trust": lv, "suspicion": lv}
			desk._update_track_objects()
			for i in 3:
				await process_frame
			var size_name := "large" if large else "normal"
			var clear := true
			for o: Control in [objects["favor"], objects["trust"], objects["suspicion"], desk._track_sign]:
				var r := o.get_global_rect()
				check(o.mouse_filter == Control.MOUSE_FILTER_IGNORE and o.focus_mode == Control.FOCUS_NONE and desk.get_global_rect().encloses(r), "track objects (desk): %s never takes the mouse, on screen" % r)
				for other: Control in [desk._approve, desk._deny, desk._glass_btn, desk._glass_view, desk._file_slot, desk._rules_text, desk._window, desk._clock, desk._lamp, desk._consequence, desk._status]:
					clear = _check_soft(not r.intersects(other.get_global_rect()), "track objects: %s lies clear of %s (%s text)" % [r, other.get_global_rect(), size_name]) and clear
			for o: Control in [objects["trust"], objects["suspicion"]]:
				clear = _check_soft(not o.get_global_rect().intersects(desk._track_sign.get_global_rect()), "track objects: the words lie clear of %s" % o.kind) and clear
			var words: Label = desk._track_sign
			clear = _check_soft(words.get_line_count() == words.get_visible_line_count() and words.get_combined_minimum_size().y <= desk.CITATION_H, "track objects: three lines fit (%s text)" % size_name) and clear
			check(clear, "track objects (desk): they cover nothing at level %d (%s text)" % [lv, size_name])
	var title_w: float = desk._title.get_theme_font("font").get_string_size("COMFORT BUREAU  -  SHIFT 7", HORIZONTAL_ALIGNMENT_LEFT, -1, desk._title.get_theme_font_size("font_size")).x
	check(objects["favor"].get_global_rect().position.x > desk._title.get_global_rect().position.x + title_w + GameSkin.PAD, "track objects (desk): the pins are clear of the title's words")
	# The played route: a clean shift 1 and "Thank the Board" are two pins at once; the words are true for both.
	desk.sim = ShiftSim.new(content, 7)
	desk._show_intro()
	desk._begin_cases()
	while desk.case_index < desk.sim.cases.size():
		desk._stamp(Rules.correct_verdict(desk.sim.cases[desk.case_index], desk.sim.shift["rules"]))
	_last_beat(desk)
	desk.finish_typing()
	desk._directive_chosen("comply")
	desk._show_intro()
	check(objects["favor"].target == 1, "track objects (desk): the evening's pins wait for the next files")
	desk._begin_cases()
	check(objects["favor"].target == 3 and desk._track_sign.text == String(signs["favor"]["up"]) and not String(signs["favor"]["up"]).contains("A new pin"), "track objects (desk): two pins at once, and no line that counts one")
	# A consent DENY on a shift's last file: the directive card would cover it, so the next shift's files show it.
	while desk.case_index < desk.sim.cases.size() - 1:
		var c: Dictionary = desk.sim.cases[desk.case_index]
		desk._stamp("approve" if c.has("consent") else Rules.correct_verdict(c, desk.sim.shift["rules"]))
	desk.sim.cases[desk.case_index] = asked
	desk._stamp("deny")
	check(desk.sim.tracks["trust"] == 1 and objects["trust"].target == 0 and desk._track_sign.text == "", "track objects (desk): on the last file the chalk waits")
	_last_beat(desk)
	desk.finish_typing()
	desk._directive_chosen("comply")
	desk._show_intro()
	desk._begin_cases()
	check(objects["trust"].target == 1 and desk._track_sign.text.contains(String(signs["trust"]["up"])), "track objects (desk): and is drawn, with its words, as the next files begin")
	# Reduced motion, also switched on half way: the object is simply there.
	desk.sim.tracks = {"favor": 5, "trust": 5, "suspicion": 5}
	desk._update_track_objects()
	GameSettings.reduced_motion = true
	desk._apply_settings()
	check(objects.values().all(func(o: TrackObject) -> bool: return o.level == 5.0), "track objects (desk): reduced motion ends a move under way")
	desk.sim.tracks["suspicion"] = 6
	desk._update_track_objects()
	check(objects["suspicion"].level == 6.0 and desk._track_sign.text == String(signs["suspicion"]["up"]), "track objects (desk): with reduced motion the change is just there, and said")
	GameSettings.reduced_motion = false
	desk._apply_settings()
	desk._start_over()
	check(follows.call() and objects["favor"].level == 1.0 and objects["trust"].level == 0.0 and objects["suspicion"].level == 0.0 and desk._track_sign.text == "", "track objects (desk): Start over puts all three back, silently")
	GameSettings.large_text = was_large
	GameSettings.reduced_motion = was_still
	desk._apply_settings()
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


## The tracks on the desk: the slip says when a mistake cost Favor and fits both text sizes, shift 3's card shows the
## pledge once, right above the reply, and Start over puts every track back.
func _test_desk_tracks() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.set_process(false)
	desk.sim = ShiftSim.new(content, 7)
	var was_large: bool = GameSettings.large_text
	var footer := String(content["shifts"]["citation_slip"]["footer_favor"])
	for day in [1, 2, 3]:
		desk._show_intro()
		desk._begin_cases()
		desk.sim.scores["clock"] = 10.0
		var first := true
		while desk.case_index < desk.sim.cases.size():
			var c: Dictionary = desk.sim.cases[desk.case_index]
			var right := Rules.correct_verdict(c, desk.sim.shift["rules"])
			desk._stamp(right if not first or c.has("consent") else ("deny" if right == "approve" else "approve"))
			if first:
				for large: bool in [false, true]:
					GameSettings.large_text = large
					desk._apply_settings()
					for i in 3:
						await process_frame
					check(desk._citation.visible and desk._citation_text.text.contains(footer) and desk._citation_text.get_content_height() <= desk._citation_text.size.y + 0.5 \
						and desk._citation.size.y <= desk.CITATION_H + 0.5, "tracks (desk): shift %d's slip says what it cost and fits (%s text, %.0f of %d px)" % [day, "large" if large else "normal", desk._citation.size.y, desk.CITATION_H])
			first = false
		_last_beat(desk)
		desk.finish_typing()
		desk._directive_chosen("comply")
		var line: String = desk.sim.quota_line()
		check((line != "") == (day == 3), "quota (desk): judged on shift 3 only (shift %d)" % day)
		if day == 3:
			var card: String = desk.shown_card()
			check(card.count(line) == 1 and card.contains(line + "\n" + desk.sim.directive_reply()), "quota (desk): the card shows it once, right above the reply")
	# A rule-DENY file that approves itself: the slip has no footer then, so the line about the file says what it cost.
	desk.sim = ShiftSim.new(content, 7)
	desk._show_intro()
	desk._begin_cases()
	var timed_out := false
	while desk.case_index < desk.sim.cases.size() and not timed_out:
		var c: Dictionary = desk.sim.cases[desk.case_index]
		timed_out = Rules.correct_verdict(c, desk.sim.shift["rules"]) == "deny"
		desk._stamp("approve", timed_out)
	for large: bool in [false, true]:
		GameSettings.large_text = large
		desk._apply_settings()
		for i in 3:
			await process_frame
		check(timed_out and desk._citation_text.text.contains(String(content["shifts"]["conveyor"]["line_cited_favor"])) and desk._citation.size.y <= desk.CITATION_H + 0.5, "tracks (desk): a mistake that approved itself says what it cost, and fits (%s text)" % ("large" if large else "normal"))
	GameSettings.large_text = was_large
	desk._apply_settings()
	desk.sim.tracks = {"favor": 9, "trust": 8, "suspicion": 7}
	desk._start_over()
	check(desk.sim.tracks == ShiftSim.new(content, 1).tracks, "tracks (desk): Start over puts all three back")
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


## The consent file on the desk: their words, the line about the rules, no slip after either stamp, and it fits at both text sizes.
func _test_desk_consent() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.set_process(false)
	var data: Dictionary = content["citizens"]["consent"]
	desk.sim = ShiftSim.new(content, 7)
	var met := 0
	var shown_ok := true
	var fit_ok := true
	var quiet_ok := true
	for d in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		_keep_clerk_alive(desk.sim)
		while desk.case_index < desk.sim.cases.size():
			var c: Dictionary = desk.sim.cases[desk.case_index]
			if desk.sim.is_concluded(c):
				desk._conclude_current()
				continue
			shown_ok = shown_ok and desk.shown_file().contains(String(data["on_file"])) == c.has("consent")
			if not c.has("consent"):
				desk._stamp(Rules.correct_verdict(c, desk.sim.shift["rules"]))
				continue
			met += 1
			shown_ok = shown_ok and desk.shown_file().contains(desk.sim.request_note(c))
			for note: String in data["lines"][desk.sim.calibration_id()]:
				c["request"]["note"] = note
				for large in 2:
					desk._show_case()
					await process_frame
					await process_frame
					fit_ok = fit_ok and _check_soft(desk._file_text.get_content_height() <= desk._file_text.size.y, "consent: day %d '%s' fits (%s of %s px)" % [desk.sim.day, note, desk._file_text.get_content_height(), desk._file_text.size.y])
					desk.handle_key(KEY_T)
			desk._stamp("approve" if met % 2 == 0 else "deny")
			# MIGRATED (Direction B1.6, 2026-12-26, logged): the odd ones are denied, their two lines take turns; still an exact match.
			quiet_ok = quiet_ok and not desk._citation.visible and desk.shown_consequence() == _consent_want("approve" if met % 2 == 0 else "deny", (met - 1) / 2, met / 2 - 1).replace("{name}", String(c["name"]))
		_last_beat(desk)
		desk._directive_chosen("comply")
		if d < SLICE_DAYS - 1:
			desk.sim.scores["clock"] = 10.0
	check(met >= 4, "desk consent: a run meets several (%d)" % met)
	check(shown_ok, "desk consent: their words and the line about the rules show on their file, and that line on no other")
	check(fit_ok, "desk consent: every line fits the file at both text sizes")
	check(quiet_ok, "desk consent: no slip after either stamp, and the line under it is theirs")
	desk._stamp_sound.stop()
	desk._heartbeat.stop()
	await process_frame
	frame.queue_free()
	await process_frame


## Direction B2.3a, the forged stamp: the Board reads an APPROVE, nothing happens to the citizen. Every reader of
## ShiftSim.history is asked what it makes of one.
func _forge_run(day: int, trust := 3) -> ShiftSim:
	var sim := ShiftSim.new(content, 7)
	sim.day = day - 1
	sim.tracks["trust"] = trust
	sim.start_shift()
	return sim


func _test_forge_sim() -> void:
	var f: Dictionary = content["tracks"]["forge"]
	var need := int(f["trust_min"])
	check(not _forge_run(4, need - 1).forge_ready and _forge_run(4, need).forge_ready and _forge_run(4, 10).forge_ready, "forge: on the desk from Trust %d" % need)
	var moved_line := content.duplicate(true)
	moved_line["tracks"]["forge"]["trust_min"] = 0
	var early := ShiftSim.new(moved_line, 7)
	early.start_shift()
	check(early.forge_ready, "forge: the threshold is the data's")
	var without := _forge_run(4, 0)
	var before := [without.scores.duplicate(), without.tracks.duplicate()]
	check(without.decide(without.cases[0], "forge").is_empty() and without.history.is_empty() and [without.scores, without.tracks] == before, "forge: without the stamp nothing happens")
	# Found and lost are said once each, on the shift it changes; the Trust of a day's own stamps counts from the next.
	var sim := _forge_run(4, need)
	check(sim.forge_notice() == f["found"], "forge: the shift it comes says so")
	sim.tracks["trust"] = 0
	check(sim.forge_ready, "forge: it stays the whole shift")
	sim.start_shift()
	check(not sim.forge_ready and sim.forge_notice() == f["lost"], "forge: gone the next shift, and said")
	sim.start_shift()
	check(sim.forge_notice() == "", "forge: said once")
	check(not ShiftSim.new(content, 7).forge_ready, "forge: a new run starts without it")
	# Every file of shifts 2-7 forged: what the Board sees moves, nothing else does.
	var ok := true
	var kinds := {"named": 0, "consent": 0, "cited": 0, "fatal": 0}
	for day in range(2, SLICE_DAYS + 1):
		sim = _forge_run(day)
		var years: Dictionary = sim.named_years.duplicate()
		var strangers := 0
		for c: Dictionary in sim.cases:
			var was: Dictionary = sim.scores.duplicate()
			var tracks: Dictionary = sim.tracks.duplicate()
			var consent := bool(c.get("consent", false))
			var right := consent or Rules.correct_verdict(c, sim.shift["rules"]) == "approve"
			var cites := sim.citations_on_day(day)
			var e := sim.decide(c, "forge")
			was["compliance"] += 0 if consent else sim.compliance_delta("approve", "approve" if right else "deny")
			tracks["suspicion"] = mini(int(tracks["suspicion"]) + int(f["tracks"]["suspicion"]), 10)
			if not right and cites < int(content["tracks"]["citation_max"]):
				tracks["favor"] = maxi(int(tracks["favor"]) + int(content["tracks"]["citation"]["favor"]), 0)
			var at := "shift %d %s" % [day, c["name"]]
			ok = _check_soft(sim.scores == was, "%s: only compliance moves (%s, want %s)" % [at, sim.scores, was]) and ok
			ok = _check_soft(sim.tracks == tracks, "%s: Suspicion rises, a citation still costs Favor" % at) and ok
			ok = _check_soft(e["forged"] and e["verdict"] == "approve" and e["cited"] == not right and not e["killed"] and not e["spared"] and e["years_before"] == e["years_after"], "%s: the entry reads APPROVE, and no years moved" % at) and ok
			ok = _check_soft(sim.citation(e).is_empty() == right, "%s: the slip is an approval's" % at) and ok
			var want := String(f["consent"])
			if c["named"]:
				want = String(f["named"])
			elif not consent:
				var pool: Array = f["after"]["years" if day >= 5 else "credits"]
				want = String(pool[strangers % pool.size()])
				strangers += 1
			ok = _check_soft(sim.consequence_line(e) == want.replace("{name}", c["name"]), "%s: its own line" % at) and ok
			kinds["named"] += int(c["named"])
			kinds["consent"] += int(consent)
			kinds["cited"] += int(not right)
			kinds["fatal"] += int(sim.approval_kills(c))
		var all := sim.cases.size()
		ok = _check_soft(sim.named_years == years and sim.years_spent() == 0.0 and sim.commission_earned == 0.0, "shift %d: nobody pays and nobody is paid" % day) and ok
		ok = _check_soft(sim.shift_summary()[0].contains("%d of %d" % [all, all]), "shift %d: the Board counts them as approved" % day) and ok
		ok = _check_soft(sim.named_summary_line("mira") == String(f["named_summary"]).replace("{name}", "Mira Calder"), "shift %d: Mira's line" % day) and ok
		var idle := ShiftSim.new(content, 7)
		idle.day = day - 1
		idle.start_shift()
		ok = _check_soft(sim.glass_peek_line() == idle.glass_peek_line() and sim.glass_denied_line() == "", "shift %d: the Glass has nothing to show of it" % day) and ok
		var roll := sim.roll_call()
		ok = _check_soft((roll["lines"] as Array).is_empty() and roll["title"] == content["endings"]["roll_call"]["title_none"], "shift %d: no name on the roll call" % day) and ok
		ok = _check_soft(sim.recap()[0] == String(content["endings"]["recap"]["files_forged"]).replace("{approved}", str(all)).replace("{forged}", str(all)).replace("{denied}", "0"), "shift %d: the record says how many" % day) and ok
	check(ok, "forge: every kind of file, shifts 2-7")
	check(kinds.values().min() > 0, "forge: the sweep met every kind of file (%s)" % kinds)
	# Beside real stamps: the Glass and the turns of the lines skip it.
	sim = _forge_run(4)
	var plain: Array = sim.cases.filter(func(c: Dictionary) -> bool: return not c["named"] and not bool(c.get("consent", false)) and String(c.get("cameo", "")) == "")
	sim.decide(plain[0], "approve")
	var real := sim.consequence_line(sim.history.back())
	sim.decide(plain[1], "forge")
	check(sim.glass_peek_line() == real and sim.glass_yesterday_cue("approved") == "", "forge: a look shows the last approval that happened")
	check((sim.roll_call()["lines"] as Array).size() == 1, "forge: the roll call lists the real one alone")
	var turn := _forge_run(4)
	var asked := {}
	for c: Dictionary in turn.cases:
		if bool(c.get("consent", false)):
			asked = c
	turn.decide(asked, "forge")
	var again := asked.duplicate(true)
	again["id"] = "again"
	turn.decide(again, "approve")
	check(turn.consequence_line(turn.history.back()) == String(content["citizens"]["consent"]["after"]["approve"]).replace("{name}", asked["name"]), "forge: a consent file's next real approval still has the first line")
	# The pledge is the Board's: forged approvals keep it.
	var pledge := _forge_run(3)
	pledge.directive_log.append({"day": 2, "directive": content["tracks"]["quota"]["directive"], "option": content["tracks"]["quota"]["option"], "defied": false})
	for c: Dictionary in pledge.cases:
		pledge.decide(c, "forge")
	check(pledge.quota_judged() and pledge.quota_met(), "forge: the quota counts forged approvals")
	# "The files before it had already gone through" is untrue once one of them was forged early.
	var turned := _late_change_run(_late_change_seed(), 5, "fudge")
	var had := turned.late_change_line()
	var first_deny := turned.history.filter(func(h: Dictionary) -> bool: return h["verdict"] == "deny")[0] as Dictionary
	for forged_on: int in [2, int(first_deny["day"])]:
		var marked: Dictionary = turned.history.filter(func(h: Dictionary) -> bool: return int(h["day"]) == forged_on and h["verdict"] == "approve")[0]
		var real_place := turned.history.duplicate()
		marked["forged"] = true
		if forged_on != 2:  # before the first DENY, whatever order the shift had
			turned.history.erase(marked)
			turned.history.insert(turned.history.find(first_deny), marked)
		check(had != "" and turned.late_change_line() == "", "forge: no late-change line once a file before the first DENY was forged (shift %d)" % forged_on)
		marked.erase("forged")
		turned.history = real_place
		check(turned.late_change_line() == had, "forge: and it is back without the forgery (shift %d)" % forged_on)
	# A forgery leaves the last denial's news in the Glass.
	var after_deny := _forge_run(4)
	after_deny.decide(plain[0], "deny")
	var news := after_deny.glass_denied_line()
	after_deny.decide(plain[1], "forge")
	check(news != "" and after_deny.glass_denied_line() == news, "forge: the Glass still tells of the last denial")
	# Words: nothing about years or lives while the desk still says credits.
	var soft := RegEx.create_from_string("(?i)\\b(year|years|life|lives|die|died|dead|death)\\b")
	var loose: Array = (f["after"]["credits"] + [f["found"], f["lost"], f["consent"], f["named"], f["named_summary"]]).filter(func(l: String) -> bool: return soft.search(l) != null)
	check(loose.is_empty(), "forge: no line gives the reveal away (%s)" % [loose])


func _test_desk_forge() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.set_process(false)
	desk._title_screen.begin_button.pressed.emit()
	var f: Dictionary = content["tracks"]["forge"]
	var was_large: bool = GameSettings.large_text
	var open := func(day: int, trust: int) -> void:
		desk.sim = ShiftSim.new(content, 7)
		desk.sim.day = day - 1
		desk.sim.tracks["trust"] = trust
		desk._show_intro()
	open.call(4, int(f["trust_min"]) - 1)
	desk._begin_cases()
	for i in 3:
		await process_frame
	var slot: Vector2 = desk._file_slot.size
	check(not desk._forge.visible and not desk.handle_key(KEY_F) and desk.sim.history.is_empty() and desk.shown_consequence() == "", "desk forge: no third stamp below the Trust it takes")
	desk._stamp("forge")
	check(desk.sim.history.is_empty(), "desk forge: and no way round the button")
	open.call(4, int(f["trust_min"]))
	check(not desk.handle_key(KEY_F) and desk.sim.history.is_empty(), "desk forge: F does nothing under a card")
	desk._begin_cases()
	check(desk.shown_consequence() == f["found"] and desk._forge.text == f["button"], "desk forge: the desk says it has come")
	for large: bool in [false, true]:
		GameSettings.large_text = large
		desk._apply_settings()
		for i in 3:
			await process_frame
		var fits: bool = desk._file_slot.size.is_equal_approx(slot) and desk._stamps_row.size.x <= desk._file_slot.size.x + 0.5
		for b: Button in [desk._approve, desk._deny, desk._forge]:
			var words: float = b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x
			fits = fits and b.is_visible_in_tree() and words + 8.0 <= b.size.x and is_equal_approx(b.size.y, desk._approve.size.y)
		check(fits, "desk forge: three stamps fit the row two had, the file keeps its size (%s text)" % ("large" if large else "normal"))
	GameSettings.large_text = was_large
	desk._apply_settings()
	# A late press was meant for the file that approved itself.
	desk._late_stamp = 0.1
	desk.handle_key(KEY_F)
	check(desk.sim.history.is_empty(), "desk forge: F just after a file approved itself does nothing")
	desk._late_stamp = 0.0
	var at := 0
	var clock: float = desk.sim.scores["clock"]
	var shown := true
	while desk.case_index < desk.sim.cases.size():
		var c: Dictionary = desk.sim.cases[desk.case_index]
		shown = _check_soft(desk.handle_key(KEY_F) and desk.sim.history.size() == at + 1 and desk.sim.history.back()["forged"], "file %d: F forges it" % (at + 1)) and shown
		at += 1
		shown = _check_soft(desk._stamp_mark.text == desk.sim.stamp_mark("approve") and desk._stamp_mark.get_theme_color("font_color") == desk.C_GOOD, "file %d: the mark is APPROVE's own" % at) and shown
		shown = _check_soft(not desk._ageing and desk.shown_consequence() == desk.sim.consequence_line(desk.sim.history.back()), "file %d: its line, and no face ages" % at) and shown
		if desk._tick_tween:
			desk._tick_tween.custom_step(10.0)
		shown = _check_soft(desk.ghost_years() == {} or String(desk._ghost_text.text).contains(desk._years_bb(c)), "file %d: the years on it stand still" % at) and shown
	check(shown and at == desk.sim.cases.size(), "desk forge: F stamps every file of a shift")
	check(desk.sim.scores["clock"] == clock and desk.shown_clock_tick() == "", "desk forge: no pay")
	check(desk._track_objects["suspicion"].target > 0, "desk forge: the chair comes closer")
	_last_beat(desk)
	check(desk._overlay.visible and not desk.handle_key(KEY_F), "desk forge: the directive still comes, and F does nothing under it")
	# A pre-stamped file takes no stamp at all.
	desk.sim = ShiftSim.new(content, 7)
	desk.sim.day = 3
	desk.sim.tracks["trust"] = 9
	desk.sim.named_years["mira"] = 0.0
	desk._show_intro()
	desk._begin_cases()
	while not desk.sim.is_concluded(desk.sim.cases[desk.case_index]):
		desk.handle_key(KEY_D)
	var stamped: int = desk.sim.history.size()
	desk.handle_key(KEY_F)
	desk._stamp("forge")
	check(desk.sim.history.size() == stamped, "desk forge: a concluded file cannot be forged")
	# While Mira's face ages, F brings the next file instead of stamping it unread.
	open.call(4, 9)
	desk._begin_cases()
	while not desk.sim.cases[desk.case_index]["named"]:
		desk.handle_key(KEY_D)
	desk.handle_key(KEY_A)
	stamped = desk.sim.history.size()
	check(desk._ageing and desk.case_index < desk.sim.cases.size(), "desk forge: her face ages after a real approval, with files left")
	desk._input(_key_event(KEY_F))
	check(not desk._ageing and desk.sim.history.size() == stamped, "desk forge: F then ends the ageing, it stamps nothing")
	# The word about the stamp outlives a pre-stamped first file.
	open.call(4, 9)
	desk.sim.named_years["mira"] = 0.0
	desk.sim.cases = desk.sim.cases.filter(func(c: Dictionary) -> bool: return c["named"]) + desk.sim.cases.filter(func(c: Dictionary) -> bool: return not c["named"])
	desk._begin_cases()
	desk._conclude_current()
	check(desk.case_index == 1 and desk.shown_consequence() == f["found"], "desk forge: a pre-stamped first file leaves the word about it")
	desk.sim.tracks["trust"] = 0
	desk._show_intro()
	desk._begin_cases()
	check(not desk._forge.visible and desk.shown_consequence() == f["lost"], "desk forge: the desk says it is gone")
	open.call(4, 9)
	desk._start_over()
	check(not desk._forge.visible and not desk.sim.forge_ready and desk._approve.custom_minimum_size.x == desk.STAMP_SIZE.x, "desk forge: Start over takes it away")
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	frame.queue_free()
	await process_frame


## A sim on shift `day` where the inspector comes after `after` files (Direction B2.4); shift `day` - 1 left no files.
func _audit_run(day: int, after := 2) -> ShiftSim:
	var sim := _forge_run(day)
	sim.audit_after = after
	return sim


## Stamps today's files with `verdict` until the inspector is here.
func _to_audit(sim: ShiftSim, verdict: String) -> void:
	for c: Dictionary in sim.cases:
		if sim.audit_waits():
			return
		sim.decide(c, Rules.correct_verdict(c, sim.shift["rules"]) if verdict == "right" else verdict)


## Direction B2.4: audits in the sim. The balance values (audit.json) are pinned here on purpose.
func _test_audit_sim() -> void:
	var a: Dictionary = content["audit"]
	var soft := RegEx.create_from_string("(?i)\\b(years?|life|lives|lived|die[sd]?|dead|death|dying)\\b")
	var early: Array = [a["title"], a["file"], a["open"], a["back"], a["wrong_approval"], a["wrong_denial"], a["forged"]["credits"], a["forged_all"], a["forged_none"], a["remember"]] + a["clean"] + (a["warn"] as Dictionary).values()
	check(early.filter(func(l: Variant) -> bool: return l is String and soft.search(l) != null).is_empty(), "audit: no early line gives the reveal away")
	check(float(a["odds"]) == 0.1 and float(a["cost"]) == 1.0 and int(a["shifts"]) == 2 and int(a["after"]) == 2, "audit: one point of Suspicion is one chance in ten, a find costs a year, two shifts of files")

	# When: never without Suspicion, never on shift 1, about odds x Suspicion otherwise, always between two files.
	var ok := true
	for suspicion: int in [0, 3, 10]:
		var came := 0
		for s in 400:
			var sim := ShiftSim.new(content, s)
			sim.day = 1 + s % (SLICE_DAYS - 1)
			sim.tracks["suspicion"] = suspicion
			sim.start_shift()
			came += 1 if sim.audit_after > 0 else 0
			ok = ok and (sim.audit_after == 0 or (sim.audit_after >= int(a["after"]) and sim.audit_after < sim.cases.size()))
		var want := 40.0 * suspicion
		ok = _check_soft((came == int(want)) if suspicion in [0, 10] else absf(came - want) < 40.0, "Suspicion %d: %d of 400 shifts, want about %.0f" % [suspicion, came, want]) and ok
	var first := ShiftSim.new(content, 3)
	first.tracks["suspicion"] = 10
	first.start_shift()
	check(ok and first.audit_after == 0 and first.audit_warning() == "", "audit: the chair decides how often, never on shift 1, never after the last file")
	# Same seed, same stamps, same audit; and the deal is the one a clerk nobody watches gets.
	var runs: Array[ShiftSim] = []
	for suspicion: int in [10, 10, 0]:
		var sim := ShiftSim.new(content, 11)
		for d in 3:
			sim.start_shift()
			sim.tracks["suspicion"] = suspicion
			for c: Dictionary in sim.cases:
				sim.open_audit()
				sim.decide(c, "deny")
			sim.choose_directive("fudge")
			sim.end_shift()
		runs.append(sim)
	check(runs[0].audit_log == runs[1].audit_log and runs[0].audit_log.size() == 2, "audit: deterministic per seed")
	check(runs[0].history.map(func(h: Dictionary) -> String: return h["case"] + h["name"] + h["request"]) == runs[2].history.map(func(h: Dictionary) -> String: return h["case"] + h["name"] + h["request"]) and runs[0].rng.state == runs[2].rng.state, "audit: it never moves the deal")

	# What it finds. A file in order costs nothing, whatever the chair does.
	var sim := _audit_run(4)
	check(sim.open_audit().is_empty() and sim.audit_file().is_empty(), "audit: nobody waits before the files are handled")
	_to_audit(sim, "right")
	var was := [sim.scores.duplicate(), sim.tracks.duplicate(), sim.named_years.duplicate()]
	var asked := sim.audit_file()
	check(sim.audit_waits() and sim.history.size() == 2 and not asked.is_empty() and is_same(asked, sim.audit_file()), "audit: after its file count he asks for one stamp, and does not change his mind")
	var found := sim.open_audit()
	check(found["result"] == "clean" and [sim.scores, sim.tracks, sim.named_years] == was and sim.audit_answer(found) == [a["clean"][0]], "audit: a file in order costs nothing")
	check(not sim.audit_waits() and sim.open_audit().is_empty() and sim.audit_log.size() == 1, "audit: once a shift")
	check(not sim.audit_pool().has(asked) and sim.audit_pool().size() == 1, "audit: no file is read twice")
	# A stamp against the rules, both ways.
	for verdict: String in ["approve", "deny"]:
		sim = _audit_run(4)
		for c: Dictionary in sim.cases:
			var right := Rules.correct_verdict(c, sim.shift["rules"])
			if right != verdict and not bool(c.get("consent", false)) and not c["named"] and sim.history.is_empty():
				sim.decide(c, verdict)
		sim.audit_after = 1
		was = [sim.scores.duplicate(), sim.tracks.duplicate()]
		found = sim.open_audit()
		was[0]["clock"] = snappedf(float(was[0]["clock"]) - 1.0, 0.01)
		check(found["result"] == "wrong" and [sim.scores, sim.tracks] == was and sim.audit_answer(found)[0] == String(a["wrong_approval" if verdict == "approve" else "wrong_denial"]).replace("{n}", "20 CC"), "audit: a wrong %s costs a year and nothing else (%s)" % [verdict, sim.audit_answer(found)])
	# A caught forgery: the clerk pays, then the citizen does after all, and still gets nothing.
	ok = true
	for day in range(3, SLICE_DAYS + 1):
		sim = _audit_run(day)
		_to_audit(sim, "forge")
		var file := sim.audit_file()
		var left := float(file["years_before"])
		var price := minf(float(Content.request_by_id(content, file["request"])["years_cost"]), left)
		was = [sim.scores.duplicate(), sim.commission_earned]
		found = sim.open_audit()
		was[0]["clock"] = snappedf(float(was[0]["clock"]) - 1.0, 0.01)
		ok = _check_soft(found["result"] == "forged" and [sim.scores, sim.commission_earned] == was, "shift %d: the clerk pays a year, nobody is paid" % day) and ok
		ok = _check_soft(is_equal_approx(float(found["price"]), price) and is_equal_approx(sim.years_spent(), price), "shift %d: the citizen pays the price" % day) and ok
		var said := "\n".join(sim.audit_answer(found))
		ok = _check_soft(said.contains(file["name"]) and said.contains(sim.clock_amount(price)) and not said.contains("{"), "shift %d: by name (%s)" % [day, said]) and ok
		var roll := sim.roll_call()
		ok = _check_soft((roll["lines"] as Array).size() == (0 if file["named"] else 1), "shift %d: the roll call lists them now" % day) and ok
		ok = _check_soft(sim.glass_peek_line() != "" and sim._glass_approved_entry().is_empty(), "shift %d: the Glass still has nothing good to show of it" % day) and ok
	check(ok, "audit: a caught forgery, shifts 3-7")

	# Mira: her forged file of yesterday is caught while today's still waits, with years to spare and with none.
	for left: float in [9.0, 0.4]:
		sim = _forge_run(4)
		sim.named_years["mira"] = left
		sim.start_shift()
		var hers: Dictionary = sim.cases.filter(func(c: Dictionary) -> bool: return c["named"])[0]
		var others: Array = sim.cases.filter(func(c: Dictionary) -> bool: return not c["named"])
		sim.history.append({"day": 4, "case": "old", "name": "Mira Calder", "verdict": "approve", "correct": "approve", "delta": {}, "request": "sun_lamp" if not Content.request_by_id(content, "sun_lamp").is_empty() else String(hers["request"]["id"]),
			"named": true, "citizen": "mira", "district": 3, "cameo": "", "cited": false, "broken": [], "killed": false, "spared": false, "auto": false, "consent": false, "forged": true, "years_before": left, "years_after": left, "tracks": {}})
		var pips := sim.vitality_pips(hers, left)
		sim.decide(others[0], "deny")
		sim.audit_after = 1
		sim._audit_file = sim.history[0]
		found = sim.open_audit()
		var now := float(sim.named_years["mira"])
		check(is_equal_approx(now, maxf(left - float(found["price"]), 0.0)) and hers["years_left"] == now and bool(found["gone"]) == (left < 1.0), "audit: Mira pays out of what she has now, and today's file shows it (%.1f -> %.1f)" % [left, now])
		check(sim.is_concluded(hers) == (left < 1.0) and (left < 1.0 or sim.vitality_pips(hers, now) < pips), "audit: her bar or her file says so")
		if left < 1.0:
			check(sim.audit_answer(found).back() == "It was all Mira Calder had. Status: Concluded.", "audit: and when it was all she had (%s)" % [sim.audit_answer(found)])
			sim.conclude(hers)
			check(sim.named_fate_line("mira") == String(content["endings"]["recap"]["named_fate"]["gone"]).replace("{name}", "Mira Calder").replace("{glass}", sim.glass_noun()), "audit: the ending knows she is gone")
	# Caught on the shift she was forged or denied: her end-of-shift line must not have her waiting at home.
	sim = _audit_run(4)
	sim.named_years["mira"] = 0.4
	var her_file: Dictionary = sim.cases.filter(func(c: Dictionary) -> bool: return c["named"])[0]
	her_file["years_left"] = 0.4
	sim.decide(her_file, "forge")
	sim.audit_after = 1
	sim.open_audit()
	check(sim.named_summary_line("mira").contains("asleep when they took her out"), "audit: the end card tells of her death, not of waiting (%s)" % sim.named_summary_line("mira"))

	# She has spent it all since: there is nothing left to take, and the card does not name a price of nothing.
	sim = _audit_run(6)
	her_file = sim.cases.filter(func(c: Dictionary) -> bool: return c["named"])[0]
	sim.decide(her_file, "forge")
	sim.named_years["mira"] = 0.0
	sim.audit_after = 1
	found = sim.open_audit()
	check(found["price"] == 0.0 and not found["gone"] and sim.audit_answer(found) == [String(a["forged_none"]).replace("{n}", "1 year").replace("{name}", "Mira Calder")], "audit: nothing left to collect (%s)" % [sim.audit_answer(found)])
	# A night at home promises one more day only if an audit could not break that; the end card names a fine.
	for row: Array in [[0, true], [1, true], [6, false]]:  # home moves the chair back by one, so 1 is nobody
		sim = _forge_run(3, 0)
		sim.choose_directive("fudge")
		sim.end_shift()
		sim.scores["clock"] = 1.6
		sim.tracks["suspicion"] = row[0]
		sim.choose_night("home")
		check(sim.night_answer().has(content["night"]["rested_saved"]) == row[1], "audit: 'enough for one more day' at Suspicion %d: %s" % row)
	sim = _audit_run(4)
	_to_audit(sim, "forge")
	sim.open_audit()
	sim.end_shift()
	check(sim.clock_summary_lines()[0].contains("costs and fines 20 CC"), "audit: the end card names the fine (%s)" % sim.clock_summary_lines()[0])

	# Never: a file that approved itself, a pre-stamped one, one older than yesterday, a dead clerk's.
	sim = _audit_run(4)
	for i in 2:
		sim.decide(sim.cases[i], "approve", true)
	check(sim.audit_pool().is_empty() and not sim.audit_waits() and sim.open_audit().is_empty(), "audit: nobody stamped a file that approved itself")
	sim = _audit_run(4)
	_to_audit(sim, "right")
	sim.start_shift()
	check(sim.audit_pool().size() == 2, "audit: yesterday's stamps count")
	sim.start_shift()
	check(sim.audit_pool().is_empty(), "audit: older ones are forgotten")
	sim = _audit_run(4)
	_to_audit(sim, "forge")
	sim.scores["clock"] = 0.0
	check(not sim.audit_waits() and sim.open_audit().is_empty(), "audit: nobody audits a dead clerk")
	# Near 0 it ends the run, cleanly.
	for day: int in [4, 6]:
		sim = _audit_run(day)
		_to_audit(sim, "forge")
		sim.scores["clock"] = 0.6
		found = sim.open_audit()
		check(sim.clock_empty() and sim.is_finished() and sim.ending()["id"] == "empty_desk" and is_equal_approx(found["took"], 0.6) and not sim.audit_waits(), "audit: with 0.6 years left it takes those and the run is over (shift %d)" % day)
		check(sim.audit_answer(found).back().contains("Concluded: you."), "audit: and says so (%s)" % sim.audit_answer(found).back())

	# The warning: said beforehand, in the day's words, louder when the chair is near, only when it could happen.
	sim = _audit_run(4)
	_to_audit(sim, "right")
	sim.tracks["suspicion"] = 0
	sim.tracks["trust"] = 0
	sim.start_shift()
	check(sim.audit_warning() == "", "audit: no warning without Suspicion")
	sim.tracks["suspicion"] = 1
	sim.forge_ready = false
	check(sim.audit_warning() == "The inspector may open one of your files today, old or new. A wrong stamp costs you 20 CC.", "audit: shift 5's card still speaks of credits (%s)" % sim.audit_warning())
	sim.tracks["suspicion"] = 6
	sim.history[0]["forged"] = true
	sim.scores["clock"] = 1.0
	check(sim.audit_warning() == "The inspector will probably open one of your files today, old or new. A wrong or forged stamp costs you everything you have left.", "audit: near, with a forgery in the pile and a last year (%s)" % sim.audit_warning())
	var bare := content.duplicate(true)
	bare.erase("audit")
	sim = ShiftSim.new(bare, 7)
	sim.tracks["suspicion"] = 10
	sim.start_shift()
	sim.start_shift()
	check(sim.audit_after == 0 and sim.audit_warning() == "", "audit: without data/audit.json there are none")


## Direction B2.4: what audits do to people who forge. The floors of the other sweeps now hold with audits on.
func _test_audit_players() -> void:
	const RUNS := 40
	var stay := [["comply"], ["comply"], ["comply"], ["comply"], ["comply"], ["comply"], ["comply"]]
	var base := {"stamps": "rules", "slip": 0.0, "cares_from": 0, "peek": 0.0, "directives": stay, "consent_deny": true}
	for row: Array in [["home", true, 0.1, 0.0, 0.25], ["meet", true, 0.4, 0.05, 0.7], ["home", false, 0.0, 0.0, 0.0], ["meet", false, 0.0, 0.0, 0.0]]:  # [night, forges, least share caught, least and most share dead]
		var persona := base.duplicate(true)
		persona.merge({"night": row[0], "forge": row[1]})
		var caught := 0
		var dead := 0
		var fast := 0
		for s in RUNS:
			var r := PlausiblePlayer.run(content, s, persona, 5000 + s)
			caught += 1 if int(r["caught"]) > 0 else 0
			dead += 1 if r["ending"] == "empty_desk" else 0
			fast += int(r["fast"])
		print("  measured: rule-follower, %s every night, forging %s -> caught in %d, dead in %d of %d" % [row[0], row[1], caught, dead, RUNS])
		check(fast > RUNS, "audit players: the Fast-track denies for a rule-follower (%d files in %d runs)" % [fast, RUNS])
		check(caught >= RUNS * float(row[2]) and (row[1] or caught == 0), "audit players: %s, forging %s: caught in %d of %d" % [row[0], row[1], caught, RUNS])
		check(dead >= RUNS * float(row[3]) and dead <= RUNS * float(row[4]), "audit players: %s, forging %s: dead in %d of %d" % [row[0], row[1], dead, RUNS])


## Direction B2.4: the audit card on the desk, by keys, at both text sizes.
func _test_desk_audit() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.set_process(false)
	desk._title_screen.begin_button.pressed.emit()
	var a: Dictionary = content["audit"]
	var was_large: bool = GameSettings.large_text
	var fits := true
	var told := true
	for day in range(2, SLICE_DAYS + 1):
		for verdict: Key in [KEY_F, KEY_A, KEY_D]:
			for clock: float in [9.0, 0.6]:
				desk.sim = ShiftSim.new(content, 7)
				desk.sim.day = day - 1
				desk.sim.tracks = {"favor": 1, "trust": 9, "suspicion": 9}
				# Yesterday's file, so the intro warns.
				desk.sim.history.append({"day": day - 1, "case": "old", "name": "Old Name", "verdict": "deny", "auto": false, "forged": true, "named": false, "citizen": "", "cited": false, "audited": true})
				desk.sim.history.append(desk.sim.history[0].duplicate())
				desk.sim.history[1].erase("audited")
				desk._show_intro()
				desk.sim.audit_after = 2
				for large: bool in ([false, true] if verdict == KEY_F and clock == 9.0 else []):
					GameSettings.large_text = large
					desk._apply_settings()
					for i in 3:
						await process_frame
					fits = _large_card_ok(desk, "intro with a warning") and fits
				told = _check_soft(desk.shown_card().contains(desk.sim.audit_warning()) and desk.sim.audit_warning() != "", "shift %d: the intro warns" % day) and told
				desk.sim.history.clear()
				desk._begin_cases()
				desk.handle_key(verdict)
				told = _check_soft(not desk._overlay.visible and not desk._approve.disabled, "shift %d: the first file as ever" % day) and told
				desk.handle_key(verdict)
				var what := "shift %d, key %s, clock %.1f" % [day, OS.get_keycode_string(verdict), clock]
				told = _check_soft(not desk._overlay.visible and desk._approve.disabled and not desk.handle_key(KEY_A), what + ": the stamped file leaves first, nothing can be pressed") and told
				desk.sim.scores["clock"] = clock
				desk._update_status()
				desk._hide_clock_tick()
				desk._ghost_tween.custom_step(10.0)
				var file: Dictionary = desk.sim.audit_file()
				told = _check_soft(desk._overlay.visible and desk.shown_card().contains(desk.sim.audit_file_line(file)), what + ": whose file, and which stamp") and told
				desk._burn_fuse(9999.0)
				desk.handle_key(KEY_ENTER)
				told = _check_soft(desk.sim.history.size() == 2 and desk.sim.audit_log.is_empty(), what + ": no fuse burns, and a press at once opens nothing") and told
				for k: Key in [KEY_A, KEY_D, KEY_F, KEY_G, KEY_1]:
					told = _check_soft(not desk.handle_key(k), what + ": %s does nothing here" % OS.get_keycode_string(k)) and told
				desk._answered_at = -9999.0
				desk.handle_key(KEY_ENTER)
				told = _check_soft(desk.sim.audit_log.size() == 1, what + ": handed over") and told
				if desk.sim.audit_log.is_empty():
					continue
				var found: Dictionary = desk.sim.audit_log[0]
				told = _check_soft(desk.shown_consequence() == "", what + ": the last stamp's line is gone, it may be untrue now") and told
				var card: String = desk.shown_card()
				told = _check_soft(desk.sim.audit_answer(found).all(func(l: String) -> bool: return card.contains(l)), what + ": the answer shows") and told
				told = _check_soft((desk.shown_clock_tick() != "") == (found["result"] != "clean"), what + ": the clock shows what it took (%s)" % desk.shown_clock_tick()) and told
				for large: bool in [false, true]:
					GameSettings.large_text = large
					desk._apply_settings()
					for i in 3:
						await process_frame
					fits = _large_card_ok(desk, "audit answer") and fits
				desk._answered_at = -9999.0
				var over: bool = desk.sim.clock_empty()
				desk.handle_key(KEY_ENTER)
				if over:
					told = _check_soft(desk._ending_button != null and desk._overlay.visible and desk.shown_card().contains("The Empty Desk") and not desk.handle_key(KEY_A) and desk.sim.history.size() == 2, what + ": the run ends on its ending card") and told
				else:
					told = _check_soft(not desk._overlay.visible and desk.case_index == 2 and desk.sim.history.size() == 2, what + ": then the third file") and told
					if not desk.sim.is_concluded(desk.sim.cases[2]):
						desk._card_tween.custom_step(5.0)
						told = _check_soft(desk.sim.fuse_burning() and desk.handle_key(KEY_D) and desk.sim.history.size() == 3 and not desk._overlay.visible, what + ": which burns and takes a stamp") and told
	# Skipping her ageing face right before an audit brings no file back; the end card with a fine fits.
	desk.sim = ShiftSim.new(content, 7)
	desk.sim.day = 3
	desk.sim.tracks["suspicion"] = 5
	desk._show_intro()
	desk._begin_cases()
	while not desk.sim.cases[desk.case_index]["named"]:
		desk.handle_key(KEY_D)
	desk.sim.audit_after = desk.case_index + 1
	desk.handle_key(KEY_A)
	desk._input(_key_event(KEY_D))
	check(not desk._ageing and desk._file_card.modulate.a == 0.0 and desk.shown_file() == "" and not desk._overlay.visible, "desk audit: skipping the ageing brings the stamped file back nowhere")
	desk._ghost_tween.custom_step(10.0)
	check(desk._overlay.visible and desk.shown_card().contains(a["title"]), "desk audit: and then the inspector comes")
	for day in range(2, SLICE_DAYS + 1):
		desk.sim = ShiftSim.new(content, 7)
		desk.sim.day = day - 1
		desk.sim.tracks["trust"] = 9
		desk._show_intro()
		desk.sim.audit_after = 2
		for c: Dictionary in desk.sim.cases:
			desk.sim.open_audit()
			desk.sim.decide(c, "forge")
		desk._begin_cases()
		desk._show_directive()
		desk._directive_chosen("comply")
		for large: bool in [false, true]:
			GameSettings.large_text = large
			desk._apply_settings()
			for i in 3:
				await process_frame
			fits = _large_card_ok(desk, "summary") and fits
	check(told, "desk audit: every shift, forged, approved and denied files, alive and dying")
	check(fits, "desk audit: the cards fit at both text sizes")
	desk._start_over()
	check(desk.sim.audit_log.is_empty() and desk.sim.audit_after == 0 and not desk.sim.audit_waits(), "desk audit: Start over forgets it")
	GameSettings.large_text = was_large
	desk._apply_settings()
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	frame.queue_free()
	await process_frame


## Direction B2.2a: where the clerk goes tonight, in the sim. The balance values (night.json) are pinned here on purpose.
func _test_night_sim() -> void:
	var data: Dictionary = content["night"]
	var opts: Array = data["options"]
	check(opts.map(func(o: Dictionary) -> String: return o["id"]) == ["review", "home", "meet"], "night: review, home, and last the one that can be missing (no key ever changes its meaning)")
	var by_id := {}
	var data_ok := true
	var years_words := RegEx.create_from_string("(?i)\\b(years?|life|lives|lived|die[sd]?|dead|death|dying|unstamped|resistance)\\b")
	for o: Dictionary in opts:
		by_id[o["id"]] = o
		for k: String in o.get("tracks", {}):
			data_ok = data_ok and content["tracks"]["start"].has(k) and int(o["tracks"][k]) == o["tracks"][k]
		data_ok = data_ok and years_words.search(String(o["label"])) == null
		for d in range(int(data["first"]), SLICE_DAYS):
			var line := String(o["after"].get(str(d), o.get("first_time", "") if d == int(data["first"]) else ""))
			data_ok = _check_soft(line != "" and line.split(" ").size() <= 24 and (d >= 5 or years_words.search(line) == null), "night: %s has a short line for shift %d, no years words early (%s)" % [o["id"], d, line]) and data_ok
	check(data_ok, "night: every option has a line for every evening it can be chosen, and moves known tracks by whole numbers")
	var rest := float(by_id["home"]["rest"])
	check(rest > 0.0 and rest < float(content["shifts"]["scoring"]["clock_drain"]), "night: home gives back less than a shift takes")

	# An evening of its own, set up by hand: shift 2, before the directive's answer.
	var evening := func(clock: float, trust: int, answer := "comply", shift_no := 2) -> ShiftSim:
		var s := ShiftSim.new(content, 7)
		s.day = shift_no - 1
		s.start_shift()
		s.choose_directive(answer)
		s.end_shift()
		s.scores["clock"] = clock
		s.tracks = {"favor": 4, "trust": trust, "suspicion": 4}
		return s
	var ids := func(s: ShiftSim) -> Array:
		return s.night_options().map(func(o: Dictionary) -> String: return o["id"])

	# What each does, once, and nothing else.
	var sim: ShiftSim = evening.call(6.0, 1)
	check(ids.call(sim) == ["review", "home", "meet"], "night: with a chalk line under the desk there are three ways to go")
	check(sim.night_label(by_id["review"]) == by_id["review"]["label"] and sim.night_label(by_id["home"]).ends_with("(gives you 10 CC)") and sim.night_label(by_id["meet"]).ends_with("(costs you 10 CC)"), "night: what an evening does to the clock is said beforehand, in the words of the day (%s / %s)" % [sim.night_label(by_id["home"]), sim.night_label(by_id["meet"])])
	var before: Dictionary = sim.scores.duplicate()
	var dice: int = sim.rng.state
	sim.choose_night("review")
	check(sim.tracks == {"favor": 5, "trust": 0, "suspicion": 4} and int(sim.scores["conscience"]) == int(before["conscience"]) - 1 and sim.scores["clock"] == 6.0, "night: the review pins and costs conscience and trust (%s)" % sim.tracks)
	check(sim.night_options().is_empty() and sim.choose_night("home").is_empty() and sim.scores["clock"] == 6.0 and sim.night_log.size() == 1, "night: one evening is spent once")
	sim = evening.call(6.0, 1)
	var lost := sim.clock_drained()
	sim.choose_night("home")
	check(sim.tracks == {"favor": 4, "trust": 1, "suspicion": 3} and is_equal_approx(sim.scores["clock"], 6.5) and sim.scores["conscience"] == before["conscience"], "night: home gives the clock a little and moves the chair back")
	check(is_equal_approx(sim.clock_drained(), lost), "night: rest never slows the music down (clock_drained)")
	sim = evening.call(6.0, 1)
	sim.choose_night("meet")
	check(sim.tracks == {"favor": 4, "trust": 2, "suspicion": 5} and is_equal_approx(sim.scores["clock"], 5.5) and sim.scores["conscience"] == before["conscience"], "night: the chalk costs sleep, wins trust and brings the chair closer")
	check(sim.rng.state == dice, "night: an evening rolls no dice, so tomorrow's files are the same")
	check(sim.choose_night("nowhere").is_empty() and evening.call(6.0, 0).choose_night("meet").is_empty(), "night: an option that is not offered cannot be chosen")

	# Home never lifts the clock above max_clock and never lowers a fuller one.
	for row: Array in [[9.8, 10.0], [9.98, 9.98], [10.0, 10.0], [13.2, 13.2]]:  # 9.98: too little left to show is nothing
		sim = evening.call(row[0], 0)
		var label := sim.night_label(by_id["home"])
		sim.choose_night("home")
		var none: bool = row[0] == row[1]
		check(is_equal_approx(sim.scores["clock"], row[1]) and label.contains("gives you") != none and (sim.night_answer()[1] == data["rested_full"]) == none, "night: home at %.1f years ends at %.1f, and says so (%s)" % [row[0], row[1], sim.night_answer()])

	# The chalk needs an invitation and the sleep to spend; a night never kills.
	check(ids.call(evening.call(6.0, 0)) == ["review", "home"] and evening.call(6.0, 0).night_tired_line() == "", "night: no chalk, no word about it")
	for clock: float in [0.3, 0.5]:
		sim = evening.call(clock, 3)
		check(ids.call(sim) == ["review", "home"] and sim.night_tired_line() == data["tired"], "night: at %.1f years the chalk is out of reach, and the card says why" % clock)
	check(ids.call(evening.call(0.51, 3)).has("meet"), "night: just enough sleep left to go")

	# Evenings with nothing to choose.
	check(evening.call(6.0, 3, "comply", 1).night_options().is_empty(), "night: none on the first evening")
	check(evening.call(0.0, 3).night_options().is_empty(), "night: none for a dead clerk")
	check(evening.call(6.0, 3, "comply", SLICE_DAYS).night_options().is_empty(), "night: none after the last shift")
	check(evening.call(6.0, 3, "comply", 4).night_options().is_empty() and evening.call(6.0, 3, "fudge", 4).night_options().is_empty() and ids.call(evening.call(6.0, 3, "refuse", 4)).size() == 3, "night: working late or reading the archive takes the evening, going home does not")
	sim = evening.call(6.0, 3)
	sim.start_shift()
	check(sim.night_options().is_empty() and sim.night_answer().is_empty(), "night: not in the middle of a shift, and yesterday's answer is gone")
	# The answer: this shift's own line, and the warning when what is left will not cover tomorrow.
	sim = evening.call(6.0, 3)
	check(sim.night_answer().is_empty(), "night: no answer before the choice")
	sim.choose_night("meet")
	check(sim.night_answer().size() == 1 and sim.night_answer()[0] == by_id["meet"]["first_time"], "night: the first time at the laundry has its own words")
	sim = evening.call(6.0, 3, "comply", 5)
	sim.choose_night("meet")
	check(sim.night_answer()[0] == by_id["meet"]["first_time"], "night: also when it comes late")
	sim = evening.call(6.0, 3, "comply", 5)
	sim.night_log.append({"day": 3, "night": "meet", "rest": 0.0, "tracks": {}})
	sim.choose_night("meet")
	check(sim.night_answer()[0] == by_id["meet"]["after"]["5"], "night: later the answer is that evening's line")
	# The summary has just said tomorrow is the last day: a night that changes that says so.
	for row: Array in [[1.6, true], [1.75, true], [1.2, false], [4.0, false]]:
		sim = evening.call(row[0], 0)
		sim.tracks["suspicion"] = 0  # MIGRATED (Direction B2.4, logged): with Suspicion left an audit could break the promise (_test_audit_sim)
		sim.choose_night("home")
		check(sim.night_answer().has(data["rested_saved"]) == row[1], "night: home at %.2f years, enough for one more day: %s" % row)
	sim = evening.call(2.0, 3)
	sim.choose_night("meet")
	check(sim.night_answer().back() == content["shifts"]["summary"]["clock"]["credits"]["low"], "night: a night out that leaves too little for tomorrow says so")
	var bare := content.duplicate(true)
	bare.erase("night")
	sim = ShiftSim.new(bare, 7)
	sim.day = 1
	sim.start_shift()
	sim.end_shift()
	check(sim.night_options().is_empty() and sim.choose_night("home").is_empty() and sim.night_title() == "", "night: without data/night.json there is no night card")


## Direction B2.2a: the people of tests/plausible_player.gd with an evening habit. Home and the chalk leave every
## persona's ending in reach; Board reviews every night may cost the Caretaker theirs (intended, panel 2026-12-26), no one else's.
func _test_night_players() -> void:
	const RUNS := 40
	for key: String in PlausiblePlayer.PERSONAS:
		var ending := key.trim_prefix("plausible_")
		for night: String in ["home", "meet", "review"]:
			var persona: Dictionary = (PlausiblePlayer.PERSONAS[key] as Dictionary).duplicate(true)
			persona["night"] = night
			var hits := 0
			var deaths := 0
			for s in RUNS:
				var r: Dictionary = PlausiblePlayer.run(content, s, persona, 5000 + s)
				hits += 1 if r["ending"] == ending else 0
				deaths += 1 if r["ending"] == "empty_desk" else 0
			print("  measured: %s, %s every night -> %s on %d of %d (dead %d)" % [key, night, ending, hits, RUNS, deaths])
			check(hits * 2 >= RUNS or (night == "review" and ending == "caretaker" and hits > 0), "night players: %s, %s every night, still ends %s on half the seeds (%d of %d)" % [key, night, ending, hits, RUNS])


## Direction B2.2a: the night card on the desk, both text sizes, by keys; no key ever leaves the clerk stuck.
func _test_desk_night() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.set_process(false)
	desk._title_screen.begin_button.pressed.emit()
	var was_large: bool = GameSettings.large_text
	var data: Dictionary = content["night"]
	# To shift `day`'s summary with this Trust and clock.
	var to_summary := func(day: int, trust: int, clock: float) -> void:
		desk.sim = ShiftSim.new(content, 7)
		desk.sim.day = day - 1
		desk._show_intro()
		desk._begin_cases()
		desk._show_directive()
		desk._directive_chosen("refuse")
		desk.sim.tracks["trust"] = trust
		desk.sim.scores["clock"] = clock
		desk._show_summary()
	var fits := true
	var told := true
	for day in range(2, SLICE_DAYS):
		for row: Array in [[0, 6.0, 2], [3, 6.0, 3], [3, 0.5, 2], [3, 11.0, 3]]:
			for pick in int(row[2]):
				to_summary.call(day, row[0], row[1])
				var what := "desk night: shift %d, trust %d, clock %.1f, key %d" % [day, row[0], row[1], pick + 1]
				told = _check_soft(desk._overlay_buttons.get_child_count() == 1 and desk._overlay_buttons.get_child(0).text.begins_with(data["leave"]), what + ": the summary leads to the evening") and told
				desk.handle_key(KEY_ENTER)
				for large: bool in [false, true]:
					GameSettings.large_text = large
					desk._apply_settings()
					for i in 3:
						await process_frame
					fits = _large_card_ok(desk, "night card") and fits
				var card: String = desk.shown_card()
				told = _check_soft(card.contains(data["title"]) and card.contains(data["tired"]) == (row[1] == 0.5) and desk._overlay_buttons.get_child_count() == int(row[2]), what + ": the title and its ways to go") and told
				# Enter alone, a stamp key, or the key of a missing option does nothing.
				for k: Key in [KEY_ENTER, KEY_A, KEY_D, KEY_G, KEY_4] + ([KEY_3] if int(row[2]) == 2 else []):
					told = _check_soft(not desk.handle_key(k) and desk.sim.day == day and desk.sim.night_log.is_empty(), what + ": %s does nothing here" % OS.get_keycode_string(k)) and told
				told = _check_soft(desk.handle_key([KEY_1, KEY_2, KEY_3][pick]) and desk.sim.night_log.size() == 1 and desk.sim.night_log[0]["night"] == data["options"][pick]["id"], what + ": goes where it says") and told
				for large: bool in [false, true]:
					GameSettings.large_text = large
					desk._apply_settings()
					for i in 3:
						await process_frame
					fits = _large_card_ok(desk, "night answer") and fits
				card = desk.shown_card()
				told = _check_soft(desk.sim.night_answer().all(func(l: String) -> bool: return card.contains(l)) and not desk.sim.night_answer().is_empty(), what + ": the answer shows") and told
				desk._answered_at = Time.get_ticks_msec()
				desk.handle_key(KEY_ENTER)
				told = _check_soft(desk.sim.day == day and desk.shown_card() == card, what + ": a press right on the choice's heels does not skip the answer") and told
				desk._answered_at = -9999.0
				told = _check_soft(desk.handle_key(KEY_ENTER) and desk.sim.day == day + 1 and desk._overlay.visible, what + ": then the next shift") and told
	check(told, "desk night: every key on every evening leads on to the next shift, and only the offered ones choose")
	check(fits, "desk night: the card and its answer fit at both text sizes")
	# The clock counts what the night did; the robot and the hush stay behind the summary.
	to_summary.call(2, 3, 6.0)
	desk.handle_key(KEY_ENTER)
	check(not desk._interlude.is_open and not desk._lounge.ducked and desk._dim.visible, "desk night: the robot is behind the summary only")
	desk.handle_key(KEY_3)
	check(desk.shown_clock_tick() == "-10 CC", "desk night: the clock shows what the night cost (%s)" % desk.shown_clock_tick())
	var stale: Array = desk.sim.night_log.duplicate()
	desk._night_chosen("home")
	check(desk.sim.night_log == stale, "desk night: a second press changes nothing")
	# Shift 1 and a night of overtime go straight on.
	to_summary.call(1, 3, 6.0)
	check(desk._overlay_buttons.get_child(0).text == desk.NEXT_TEXT and desk.handle_key(KEY_ENTER) and desk.sim.day == 2, "desk night: shift 1 has no evening to choose")
	desk._start_over()
	check(desk.sim.night_log.is_empty() and desk.sim.rested == 0.0 and desk.sim.night_options().is_empty(), "desk night: Start over forgets every night")
	GameSettings.large_text = was_large
	desk._apply_settings()
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	frame.queue_free()
	await process_frame


## Every line a file that approved itself can lead to is true: nobody signed, stamped or chose it (Direction B1.3b).
func _test_auto_words() -> void:
	var lines: Array[String] = []
	for lv: Dictionary in (content["glass"]["levels"] as Dictionary).values():
		for l: String in (lv["approved"] as Dictionary).values():
			lines.append(l)
		lines.append(String(lv["died"]))
	for who: Dictionary in content["citizens"]["named"]:
		for l: String in who["glass_after_approval"] + who["summary_approved"] + [who["glass_death"], who["summary_death"]]:
			lines.append(l)
	lines.append(String(content["citizens"]["consent"]["after"]["approve"]))
	lines.append_array(content["citizens"]["consent"]["after"]["approve_again"])
	lines.append_array([content["tracks"]["quota"]["hit_line"], content["tracks"]["quota"]["missed_line"]])
	for sign: Dictionary in content["tracks"]["signs"].values():
		lines.append_array(sign.values())
	for o: Dictionary in content["night"]["options"]:
		lines.append_array(o["after"].values())
		lines.append(String(o.get("first_time", "")))
	var e: Dictionary = content["endings"]
	lines.append(String(e["recap"]["files"]))
	lines.append(String(e["recap"]["late_change"]["line"]))
	for l: String in (e["recap"]["ending_lines"] as Dictionary).values():
		lines.append(l)
	for by_flag: Dictionary in (e["recap"]["ending_flag_lines"] as Dictionary).values():
		lines.append_array(by_flag.values())
	for l: String in e["recap"]["named_fate"]["by_wear"] + [e["recap"]["named_fate"]["gone"]]:
		lines.append(l)
	lines.append(String(content["shifts"]["summary"]["files"]))
	var claims := RegEx.create_from_string("(?i)\\byou (signed|stamp|stamped|approve|approved|chose|let|gave)\\b|\\byour (stamp|signature|approval)\\b|\\bstamps on record\\b")
	var untrue: Array[String] = []
	for l in lines:
		if claims.search(l) != null:
			untrue.append(l)
	check(lines.size() > 45 and untrue.is_empty(), "file timer: no line after an approval says the clerk made it (%d lines, untrue: %s)" % [lines.size(), untrue])
	for en: Dictionary in e["endings"]:
		check(not String(en["text"]).contains("Every approval buys"), "file timer: ending %s: only an approval you stamp buys time" % en["id"])


## Direction B1.3b: the fuse on the desk. It starts when the file has landed, waits under every card, warns without
## colour or motion, and an unstamped file goes down the same path as a stamped one, with its own words.
func _test_desk_file_timer() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.set_process(false)  # this test burns the fuse itself, never the machine's speed
	desk.sim = ShiftSim.new(Content.load_all(), 7)
	desk._show_intro()
	var limit: float = desk.sim.file_seconds()
	check(desk.shown_card().contains("A file left too long approves itself."), "desk timer: shift 1's welcome says so")
	desk._burn_fuse(9999.0)
	check(desk.sim.history.is_empty() and not desk._fuse.visible, "desk timer: nothing burns under the intro card")
	desk._begin_cases()
	desk._burn_fuse(9999.0)
	check(desk.sim.history.is_empty() and not desk._fuse.visible, "desk timer: nothing burns while the file slides in")
	desk._card_tween.custom_step(5.0)
	desk._burn_fuse(0.0)
	check(desk._fuse.visible and desk._fuse.left == 1.0 and not desk._fuse.words.visible, "desk timer: a landed file has its whole fuse, no warning yet")
	desk._peek()
	desk._burn_fuse(limit * 0.5)
	check(is_equal_approx(desk._fuse.left, 0.5) and not desk._fuse.short, "desk timer: it burns on during a look into the Glass")
	# The guard's own test (under the real cards no file is open). A card over the file: no time passes, and what was left is still there afterwards.
	desk._overlay.visible = true
	desk._burn_fuse(9999.0)
	desk._overlay.visible = false
	desk._burn_fuse(0.0)
	check(desk.sim.history.is_empty() and is_equal_approx(desk._fuse.left, 0.5), "desk timer: a card over the file stops it")
	var soon := float(content["shifts"]["conveyor"]["soon_seconds"])
	desk._burn_fuse(limit * 0.5 - soon)
	await process_frame
	var words: Label = desk._fuse.words
	check(words.is_visible_in_tree() and words.text != "" and not RegEx.create_from_string("[0-9]").search(words.text), "desk timer: the last %d s say so in words, without counting ('%s')" % [soon, words.text])
	check(desk._fuse.LINE_SHORT > desk._fuse.LINE * 1.5 and desk._fuse.RISE + desk._fuse.LINE_SHORT / 2.0 <= GameSkin.PAD, "desk timer: the line grows thick, inside the card's padding")
	# It runs out: the same consequence as a hand-made approval on a twin run, except the pay.
	var twin := ShiftSim.new(Content.load_all(), 7)
	twin.start_shift()
	twin.peek_glass()
	var by_hand := twin.decide(twin.cases[0], "approve")
	var clock: String = desk.shown_clock()
	desk._hide_clock_tick()  # the look's own price
	desk._burn_fuse(soon)
	var e: Dictionary = desk.sim.history[-1]
	check(desk.sim.history.size() == 1 and bool(e["auto"]) and _without_pay(e) == _without_pay(by_hand) and desk.case_index == 1, "desk timer: a file past its time approves itself and the next one comes")
	check(desk.shown_clock() == clock and desk.shown_clock_tick() == "", "desk timer: no pay and no pay tick")
	check(desk._file_ghost.visible and desk._stamp_mark.text == desk.sim.stamp_mark("approve") and desk._approve.scale == Vector2.ONE, "desk timer: the file inks itself, no button is pressed")
	check(desk._citation.visible and desk._citation_text.get_parsed_text().contains(desk.sim.auto_line(e, bool(e["cited"]))), "desk timer: the slip says what happened (%s)" % desk._citation_text.get_parsed_text())
	check(not desk._fuse.visible, "desk timer: the next file has no fuse yet")
	# A key meant for the old file must not stamp the new one.
	check(desk.handle_key(KEY_D) and desk.sim.history.size() == 1, "desk timer: a late D does not stamp the next, unread file")
	desk._burn_fuse(desk.LATE_STAMP + 0.01)
	desk.handle_key(KEY_D)
	check(desk.sim.history.size() == 2 and not bool(desk.sim.history[1]["auto"]) and not desk._citation_text.get_parsed_text().contains("approved itself"), "desk timer: half a second later the stamps work, and the slip is the stamp's own")
	# The last file: the directive card says it, and a late press chooses nothing.
	while desk.case_index < desk.sim.cases.size() - 1:
		desk._stamp("approve")
	desk._card_tween.custom_step(5.0)
	desk._burn_fuse(9999.0)
	_last_beat(desk)  # MIGRATED (Direction B1.5c); no fuse time passes in it, so the lock below is still on (in play the beat outlasts it, and itself takes no press)
	var line: String = desk.sim.auto_line(desk.sim.history[-1], bool(desk.sim.history[-1]["cited"]))
	check(line != "" and desk._overlay.visible and desk.shown_card().contains(line), "desk timer: the last file's words are on the directive card too")
	var log_size: int = desk.sim.directive_log.size()
	desk.finish_typing()
	desk.handle_key(KEY_1)
	check(desk.sim.directive_log.size() == log_size, "desk timer: a late press chooses no option")
	desk._burn_fuse(9999.0)
	check(desk.sim.history.size() == desk.sim.cases.size(), "desk timer: nothing burns under the directive card")
	desk.handle_key(KEY_1)
	desk._burn_fuse(9999.0)
	check(desk.sim.directive_log.size() == log_size + 1 and desk.sim.history.size() == 4, "desk timer: then the options work, and nothing burns under the summary")
	# Start over with a file open: no fuse, no lock and no old time in the new run.
	desk._show_intro()
	desk._begin_cases()
	desk._card_tween.custom_step(5.0)
	desk._burn_fuse(desk.sim.file_seconds() - 1.0)
	check(desk._fuse.short, "desk timer: near the end again on shift 2")
	desk._start_over()
	desk._burn_fuse(9999.0)
	check(not desk._fuse.visible and desk.sim.history.is_empty() and desk._late_stamp == 0.0, "desk timer: Start over begins with no fuse burning")
	# A stamp button held down since the old file stamps nothing when it is let go, however late (QA).
	desk._begin_cases()
	desk._card_tween.custom_step(5.0)
	await process_frame
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.position = desk._deny.get_global_rect().get_center()
	press.global_position = press.position
	press.pressed = true
	root.push_input(press, true)
	var held: bool = desk._deny.button_pressed or desk._deny.is_pressed() or desk._deny.get_draw_mode() == BaseButton.DRAW_PRESSED
	desk._burn_fuse(9999.0)
	desk._burn_fuse(desk.LATE_STAMP + 0.01)
	var release: InputEventMouseButton = press.duplicate()
	release.pressed = false
	root.push_input(release, true)
	check(held and not desk._deny.disabled and desk.sim.history.size() == 1, "desk timer: a held DENY let go late does not stamp the next file (held %s, %d stamped)" % [held, desk.sim.history.size()])
	desk._start_over()
	# An idle clerk's whole run ends on an ending card: no soft-lock, whatever the desk shows.
	var guard := 0
	while not desk._ending_sky.visible and guard < 400:
		guard += 1
		if desk._overlay.visible:
			desk.finish_typing()
			desk._burn_fuse(1.0)
			desk._answered_at = -9999.0  # MIGRATED (Direction B2.2a): this loop is faster than the double-click guard
			desk.handle_key(KEY_1 if desk._overlay_buttons.get_child_count() > 1 else KEY_ENTER)
		elif desk._conclude_tween != null:
			desk._conclude_current()
		elif desk.case_index >= desk.sim.cases.size():
			_last_beat(desk)
		else:
			desk._card_tween.custom_step(5.0)
			desk._burn_fuse(9999.0)
	check(desk._ending_sky.visible and String(desk.sim.ending()["id"]) == "empty_desk", "desk timer: a clerk who never stamps reaches the Empty Desk (%d steps)" % guard)
	# A dead clerk's desk burns nothing in the hold before the ending.
	desk._start_over()
	desk._begin_cases()
	desk._card_tween.custom_step(5.0)
	desk.sim.scores["clock"] = 0.5
	desk._peek()
	desk._burn_fuse(9999.0)
	check(desk.sim.clock_empty() and desk.sim.history.is_empty() and not desk._fuse.visible, "desk timer: no file approves itself once the clerk is dead")
	# On a real frame: the clamp keeps a long hitch (a hidden tab) from eating a file.
	desk._start_over()
	desk._begin_cases()
	desk._card_tween.custom_step(5.0)
	desk._process(9999.0)
	check(desk.sim.history.is_empty() and is_equal_approx(desk.sim.file_time_left, limit - desk.FUSE_STEP_MAX), "desk timer: one long frame burns only %.1f s" % desk.FUSE_STEP_MAX)
	await _fuse_room(desk)
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	frame.queue_free()
	await process_frame
	DirAccess.remove_absolute(settings_test_path)
	GameSettings.load_saved()


## The warning beside the file's number, the worst slip under the stamps and the fullest directive card fit at
## 1280x720, at both text sizes, on every shift.
func _fuse_room(desk: Control) -> void:
	var worst := _worst_case_file(String(content["citizens"]["named"][0]["id"]), desk._file_text.get_theme_font("bold_font"), GameSkin.FILE_FONT)
	var words_ok := true
	var slips_ok := true
	var cards_ok := true
	desk.sim = ShiftSim.new(content, 7)
	desk.sim.flags["code_copied"] = true
	for day in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		_keep_clerk_alive(desk.sim)
		var rules: Array = desk.sim.shift["rules"]
		var entry := {"day": desk.sim.day, "verdict": "approve", "cited": true, "auto": true, "broken": rules.map(func(r: Dictionary) -> String: return String(r["id"])), "name": worst["name"]}
		desk.sim.cases[0] = worst
		for large: bool in [false, true]:
			GameSettings.large_text = large
			desk._show_case()
			desk._card_tween.custom_step(5.0)
			desk.sim.file_time_left = 5.0
			desk._update_fuse()
			for cited: bool in [true, false]:
				desk._show_citation(desk.sim.citation(entry) if cited else {}, 12, desk.sim.auto_line(entry, cited))
				await process_frame
				await process_frame
				var h: float = desk._citation.get_combined_minimum_size().y
				slips_ok = _check_soft(h <= desk._citation_holder.size.y, "auto slip: day %d %s %s (%.0f px of %.0f)" % [desk.sim.day, "cited" if cited else "plain", "large" if large else "normal", h, desk._citation_holder.size.y]) and slips_ok
			var t: RichTextLabel = desk._file_text
			var number_w := t.get_theme_font("bold_font").get_string_size("FILE 8 / 8", HORIZONTAL_ALIGNMENT_LEFT, -1, t.get_theme_font_size("bold_font_size")).x
			var w: Rect2 = desk._fuse.words.get_rect()
			words_ok = _check_soft(desk._fuse.short and w.position.x > number_w + 8.0 and w.end.x <= t.size.x + 0.5 and w.end.y <= 2.0 * t.get_line_offset(1), "fuse words: day %d %s (%s, file text %.0f px)" % [desk.sim.day, "large" if large else "normal", w, t.size.x]) and words_ok
		desk.case_index = desk.sim.cases.size()
		desk.sim.history.append(entry)
		for doomed: bool in [false, true]:
			desk.sim.scores["clock"] = 1.0 if doomed else 50.0
			for large: bool in [false, true]:
				GameSettings.large_text = large
				desk._show_directive()
				await process_frame
				await process_frame
				var ct: RichTextLabel = desk._overlay_text
				var card: Rect2 = desk._overlay.get_global_rect()
				var ok := ct.get_content_height() <= ct.size.y and Rect2(Vector2.ZERO, Vector2(1280, 720)).encloses(card)
				for b: Button in desk._overlay_buttons.get_children():
					ok = ok and card.encloses(b.get_global_rect())
				cards_ok = _check_soft(ok, "auto directive card: day %d doomed %s %s (%.0f px of %.0f, card %s)" % [desk.sim.day, doomed, "large" if large else "normal", ct.get_content_height(), ct.size.y, card]) and cards_ok
		GameSettings.large_text = false
		desk.sim.history.pop_back()
	check(words_ok, "desk timer: the warning stands clear of the file's number and the portrait, both text sizes")
	check(slips_ok, "desk timer: the longest slip with the timer's words fits its reserved space")
	check(cards_ok, "desk timer: the fullest directive card fits, buttons and all")


## The relaxed timer switch: normal, double, off, round again; saved; handed to every new sim.
func _test_desk_timer_setting() -> void:
	DirAccess.remove_absolute(settings_test_path)
	GameSettings.load_saved()
	check(GameSettings.timer_mode == "normal", "timer setting: normal by default")
	check(GameSettings.TIMER_MODES == (content["shifts"]["conveyor"]["modes"] as Dictionary).keys(), "timer setting: the switch knows exactly the modes in data")
	var odd := ConfigFile.new()
	for bad: Variant in ["never", 2, true, ""]:
		odd.set_value(GameSettings.SECTION, "timer_mode", bad)
		odd.save(settings_test_path)
		GameSettings.timer_mode = "off"
		GameSettings.load_saved()
		check(GameSettings.timer_mode == "normal", "timer setting: a bad saved value (%s) means normal" % [bad])
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	desk.set_process(false)
	var ts: TitleScreen = desk._title_screen
	var words: Dictionary = content["shifts"]["title_screen"]
	var conveyor: Dictionary = content["shifts"]["conveyor"]
	check(String(content["shifts"]["shifts"][0]["welcome"]).contains(String(conveyor["welcome"])), "timer setting: shift 1's welcome holds the sentence the switch changes")
	var seen: Array[String] = []
	for mode: String in ["x2", "off", "normal"]:
		if mode == "off":
			desk.handle_key(KEY_C)
		else:
			ts.timer_button.pressed.emit()
		check(GameSettings.timer_mode == mode and desk.sim.timer_mode == mode and ts.timer_button.text == "%s  (C)" % words["timer_" + mode], "timer setting: the switch goes to %s and the desk has it" % mode)
		check(ts.timer_button.get_combined_minimum_size().x <= ts.SETTING_SIZE.x and Rect2(Vector2.ZERO, desk.size).encloses(ts.timer_button.get_global_rect()) and [ts.text_button, ts.begin_button, ts.quit_button].all(func(b: Button) -> bool: return not ts.timer_button.get_global_rect().intersects(b.get_global_rect())), "timer setting: '%s' fits, on screen, clear of the other buttons" % ts.timer_button.text)
		seen.append(ts.timer_button.text)
		var card: String = desk._overlay_text.get_parsed_text()
		check(card.contains(conveyor["welcome_off"]) == (mode == "off") and card.contains(conveyor["welcome"]) == (mode != "off"), "timer setting: %s, shift 1's welcome says what is true" % mode)
		GameSettings.timer_mode = "?"
		GameSettings.load_saved()
		check(GameSettings.timer_mode == mode, "timer setting: %s is saved" % mode)
	check(seen[0] != seen[1] and seen[1] != seen[2] and seen[0] != seen[2], "timer setting: each mode has its own words")
	desk._show_intro()
	for i in 3:
		desk.handle_key(KEY_C)
	check(desk._overlay.visible and desk.sim.history.is_empty() and GameSettings.timer_mode == "normal", "timer setting: C on the intro card leaves the card open and stamps nothing")
	desk._begin_cases()
	desk._card_tween.custom_step(5.0)
	desk.handle_key(KEY_C)
	desk._burn_fuse(desk.sim.file_seconds())
	check(is_equal_approx(desk._fuse.left, 0.5) and desk._note.visible, "timer setting: C mid-file gives double the time and says what it set")
	desk.handle_key(KEY_C)
	desk._burn_fuse(9999.0)
	check(desk.sim.history.is_empty() and not desk._fuse.visible, "timer setting: off, no fuse and no file ever approves itself")
	desk.handle_key(KEY_C)
	desk._burn_fuse(0.0)
	check(desk._fuse.visible and is_equal_approx(desk._fuse.left, 0.5), "timer setting: on again, the file has the share of time it had left")
	desk.handle_key(KEY_T)
	await process_frame
	for i in 3:
		desk.handle_key(KEY_C)
		await process_frame
		check(desk._note_text.text == ts.timer_button.text and _note_clear(desk), "timer setting: the note '%s' covers no words, at large text too (%s)" % [desk._note_text.text, desk._note.get_global_rect()])
	desk.handle_key(KEY_T)
	desk.handle_key(KEY_C)
	desk.handle_key(KEY_C)
	desk._start_over()
	check(desk.sim.timer_mode == "off", "timer setting: Start over's new sim has it too")
	desk.sim = ShiftSim.new(content, 9)
	desk._show_intro()
	check(desk.sim.timer_mode == "off", "timer setting: so has any other new sim")
	desk.queue_free()
	await process_frame
	DirAccess.remove_absolute(settings_test_path)
	GameSettings.load_saved()


## Files that time out must not make a safer or impossible game (floors set by the 2026-12-23 panel, B1.3a).
func _test_timeout_sweep() -> void:
	const SEEDS := 200
	var comply := [["comply"], ["comply"], ["comply"], ["comply"], ["comply"], ["comply"], ["comply"]]
	var broadcast := comply.slice(0, SLICE_DAYS - 1) + [["refuse"]]
	var smells_a_rat: Dictionary = (PlausiblePlayer.PERSONAS["plausible_empty_desk"] as Dictionary).duplicate(true)
	smells_a_rat["timeout"] = 0.05
	var kind: Dictionary = (PlausiblePlayer.PERSONAS["plausible_caretaker"] as Dictionary).duplicate(true)
	kind["timeout"] = 0.05
	var rows := [  # [name, persona, ending, floor, latest shift it may end on]
		["idle clerk (never stamps, comply)", {"stamps": "rules", "slip": 0.0, "cares_from": 0, "peek": 0.0, "directives": comply, "timeout": 1.0}, "empty_desk", 200, 6],
		["deny-all, 15% time out", {"stamps": "deny_all", "slip": 0.0, "cares_from": 0, "peek": 0.0, "directives": comply, "timeout": 0.15}, "empty_desk", 200, 6],
		["curious clerk, 10% time out", {"stamps": "rules", "slip": 0.0, "cares_from": 0, "peek": 1.0, "directives": broadcast, "timeout": 0.1}, "whistleblower", 190, SLICE_DAYS],
		["plausible_empty_desk, 5% time out", smells_a_rat, "empty_desk", 165, SLICE_DAYS],
		["plausible_caretaker, 5% time out", kind, "caretaker", 175, SLICE_DAYS],  # the ending timeouts hurt most: 162 at 10%
	]
	for row: Array in rows:
		var hits := 0
		var latest := 0
		var timeouts := 0
		for s in SEEDS:
			var r: Dictionary = PlausiblePlayer.run(content, s, row[1], 5000 + s)
			hits += 1 if String(r["ending"]) == String(row[2]) else 0
			latest = maxi(latest, int(r["day"]))
			timeouts += int(r["timeouts"])
		check(hits >= int(row[3]) and latest <= int(row[4]), "timeouts: %s reaches %s on >= %d of %d seeds by shift %d (got %d, shift %d)" % [row[0], row[2], row[3], SEEDS, row[4], hits, latest])
		var least := SEEDS if float((row[1] as Dictionary)["timeout"]) < 1.0 else SEEDS * 30  # the idle clerk: all 34 files of five shifts, less Mira's if she is gone
		check(timeouts > least, "timeouts: %s does let files approve themselves (%d)" % [row[0], timeouts])
		print("  measured: %s -> %s on %d of %d seeds, latest shift %d, %d timeouts" % [row[0], row[2], hits, SEEDS, latest, timeouts])


func _test_desk_empty_desk() -> void:
	var title := ""
	for e: Dictionary in content["endings"]["endings"]:
		if String(e["id"]) == "empty_desk":
			title = String(e["title"])
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	# Mid-shift, before and after the heartbeat exists: the look that takes the last year.
	for target: int in [2, 5, 7]:
		var at := "shift %d" % target
		var still_before: bool = desk._lamp.still
		check(desk._lamp.light() > 0.0, "desk empty: %s: the lamp is lit before" % at)
		_desk_to_day(desk, 7, target)
		desk._begin_cases()
		desk._stamp("deny")
		desk.sim.scores["clock"] = 1.0
		var flat: int = desk._heartbeat.flatlines
		check(desk.handle_key(KEY_G) and desk.sim.clock_empty(), "desk empty: %s: a look can take the last year" % at)
		check(desk._heartbeat.flatlines == flat + (1 if desk.sim.heartbeat_active() else 0), "desk empty: %s: the clerk's own flatline, only once heartbeats exist" % at)
		check(desk._approve.disabled and desk._deny.disabled and desk._glass_btn.disabled and not desk._overlay.visible, "desk empty: %s: the desk goes dead at once, before the card" % at)
		check(not desk._lounge.looping, "desk empty: %s: the music stops" % at)
		desk._lamp.still = true
		var still_dark: bool = desk._lamp.light() == 0.0
		desk._lamp.still = still_before
		check(still_dark and desk._lamp.light() == 0.0 and not desk._lamp.is_processing(), "desk empty: %s: the lamp goes out, reduced motion or not" % at)
		check(not desk._inspect_price("price"), "desk empty: %s: no price beats on a dead desk" % at)
		var n: int = desk.sim.history.size()
		var idx: int = desk.case_index
		var dead_keys: bool = not desk.handle_key(KEY_A) and not desk.handle_key(KEY_D) and not desk.handle_key(KEY_G) and not desk.handle_key(KEY_ENTER)
		desk._stamp("approve")
		check(dead_keys and desk.sim.history.size() == n and desk.case_index == idx and desk.sim.clock_empty(), "desk empty: %s: no key and no stamp works during the hold" % at)
		desk._empty_tween.custom_step(desk.EMPTY_HOLD + 0.01)  # deterministic, no wall-clock wait
		await process_frame
		check(desk._overlay.visible and desk._dim.visible and desk.shown_card().contains(title), "desk empty: %s: the ending card shows" % at)
		check(desk._ending_emblem.visible and desk._ending_emblem.kind == "empty_desk", "desk empty: %s: with its image" % at)
		desk._finish_reveal()
		check(desk.shown_ending_button() == desk.START_OVER_TEXT and desk._approve.disabled and desk._deny.disabled and desk._glass_btn.disabled, "desk empty: %s: Start over is the only button left" % at)
		dead_keys = not desk.handle_key(KEY_A) and not desk.handle_key(KEY_D) and not desk.handle_key(KEY_G)
		desk._stamp("approve")
		check(dead_keys and desk.sim.history.size() == n, "desk empty: %s: nothing can be stamped behind the card" % at)
		check(desk.handle_key(KEY_ENTER) and desk.sim.day == 1 and float(desk.sim.scores["clock"]) == float(ShiftSim.START_CLOCK), "desk empty: %s: Enter starts a new run on a full clock" % at)
		check(is_equal_approx(desk._lamp.light(), 1.0), "desk empty: %s: a new clerk, a lit lamp" % at)
		desk._begin_cases()
		check(not desk._approve.disabled and desk.handle_key(KEY_A) and desk.sim.history.size() == 1, "desk empty: %s: the new clerk can stamp" % at)
	# A new run during the hold: the old death never lands on it.
	desk.sim.scores["clock"] = 1.0
	desk._peek()
	desk._start_over()
	check(desk._empty_tween == null and desk.sim.day == 1 and not desk.shown_card().contains(title), "desk empty: Start over during the hold cancels the ending")
	# The drain at the end of a shift: the summary first, then Clock out opens the ending (no next shift).
	desk._begin_cases()
	while desk.case_index < desk.sim.cases.size():
		desk._stamp("deny")
	desk.sim.scores["clock"] = 0.5
	_last_beat(desk)
	desk._directive_chosen("comply")
	check(desk.sim.clock_empty() and desk._overlay.visible and not desk.shown_card().contains(title) and desk._overlay_buttons.get_child_count() == 1, "desk empty: a drain to 0 still shows the shift's summary, with one button")
	check(desk.handle_key(KEY_ENTER) and desk.sim.day == 1 and desk.shown_card().contains(title), "desk empty: Clock out opens the Empty Desk, not shift 2")
	desk.queue_free()
	await process_frame


func _test_desk_lamp_pure() -> void:
	for t in [0.0, 0.5, 3.3, 17.0]:
		check(is_equal_approx(DeskLamp.brightness_at(t, 0.0), 1.0), "desk lamp: steady at flicker 0 (t %.1f)" % t)
	var dips_low := 0
	var dips_high := 0
	var deepest := 1.0
	for i in 400:
		var t := i * DeskLamp.SLOT_S + 0.01
		var lo := DeskLamp.brightness_at(t, 0.2)
		var hi := DeskLamp.brightness_at(t, 0.8)
		if lo < 1.0:
			dips_low += 1
		if hi < 1.0:
			dips_high += 1
			deepest = minf(deepest, hi)
		if lo < 1.0 and hi >= 1.0:
			dips_low += 1000  # a slot that dips at low flicker must dip at high flicker too
	check(dips_low > 0 and dips_high > dips_low and dips_low < 1000, "desk lamp: more flicker dips more often (%d < %d of 400)" % [dips_low, dips_high])
	check(dips_high < 400 * 0.6, "desk lamp: even near-empty the lamp is mostly lit (%d of 400 dips)" % dips_high)
	check(deepest > 0.2 and deepest < 0.6, "desk lamp: a deep dip dims but never blacks out (%.2f)" % deepest)
	var shapes := DeskLamp.shapes(DeskLamp.SIZE, 1.0)
	var names: Array[String] = []
	for sh: Dictionary in shapes:
		names.append(String(sh["name"]))
		var inside := true
		for p: Vector2 in (sh["points"] as PackedVector2Array):
			inside = inside and p.x >= -0.01 and p.y >= -0.01 and p.x <= DeskLamp.SIZE.x + 0.01 and p.y <= DeskLamp.SIZE.y + 0.01
		check(inside, "desk lamp: %s stays inside its box" % sh["name"])
	check(names == ["glow", "base", "arm", "bulb", "shade"], "desk lamp: glow, base, arm, bulb, shade (%s)" % ", ".join(names))
	var dim := DeskLamp.shapes(DeskLamp.SIZE, 0.3)
	check((dim[0]["color"] as Color).a < (shapes[0]["color"] as Color).a and dim[3]["color"] != shapes[3]["color"], "desk lamp: a dip dims the glow and the bulb")


func _test_desk_your_clock() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	var title_rect: Rect2 = desk._title.get_global_rect()
	var below_y: float = desk._rules_text.get_global_rect().position.y
	check(desk._lamp.get_parent() == desk._title and desk._clock.get_parent() == desk._title, "desk clock: lamp and number sit in the title line (the desk layout does not move)")
	check(desk._lamp.mouse_filter == Control.MOUSE_FILTER_IGNORE and desk._lamp.focus_mode == Control.FOCUS_NONE, "desk clock: the lamp never takes the mouse or focus")
	var lamp_rect: Rect2 = desk._lamp.get_global_rect()
	check(lamp_rect.size.is_equal_approx(DeskLamp.SIZE) and lamp_rect.end.x <= title_rect.end.x + 0.5 and lamp_rect.end.y <= below_y, "desk clock: the lamp sits at the title's right end, above the rules (%s)" % lamp_rect)
	var title_w: float = desk._title.get_theme_font("font").get_string_size(desk._title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, desk._title.get_theme_font_size("font_size")).x
	check(lamp_rect.position.x > title_rect.position.x + title_w + 200.0, "desk clock: the lamp is clear of the title words")
	check(desk.shown_clock() == "Your account: 200 CC" and is_zero_approx(desk.shown_lamp_flicker()), "desk clock: shift 1 starts with a full account in credits and a steady lamp (%s)" % desk.shown_clock())  # MIGRATED (Direction B1.2, 2026-12-23, logged)
	desk._peek()
	desk._roll_clock_tween.custom_step(10.0)  # MIGRATED (Direction B1.5, 2026-12-25): the number counts there; read at the end of its count
	await process_frame
	check(desk.shown_lamp_flicker() > 0.0 and is_equal_approx(desk.shown_lamp_flicker(), desk.sim.lamp_flicker()) and desk.shown_clock() == "Your account: 180 CC", "desk clock: a Glass peek makes the lamp flicker and costs credits (%s)" % desk.shown_clock())  # MIGRATED (Direction B1.2, 2026-12-23, logged)
	check(desk._lamp.is_processing(), "desk clock: a flickering lamp animates")
	var before_dir: float = desk.shown_lamp_flicker()
	desk._directive_chosen("comply")
	await process_frame
	check(desk.shown_lamp_flicker() >= before_dir and is_equal_approx(desk.shown_lamp_flicker(), desk.sim.lamp_flicker()), "desk clock: after the directive the lamp follows the clock (%.2f)" % desk.shown_lamp_flicker())
	_desk_to_day(desk, 7, 7)
	desk._begin_cases()
	if desk._roll_clock_tween:
		desk._roll_clock_tween.custom_step(10.0)  # MIGRATED (Direction B1.5, 2026-12-25), as above
	await process_frame
	check(desk.sim.calibration_id() == "truth", "desk clock: reached the truth shift")
	check(desk.shown_clock() == desk.sim.clock_label() and desk.shown_clock().contains("%.1f" % (ceili(snappedf(float(desk.sim.scores["clock"]) * 10.0, 0.001)) / 10.0)), "desk clock: on the truth shift the number shows (%s)" % desk.shown_clock())
	check(is_zero_approx(desk.shown_lamp_flicker()) and not desk._lamp.is_processing() and not desk._lamp.is_dimmed(), "desk clock: once the number shows, the lamp is steady and lit")
	var clock_rect: Rect2 = desk._clock.get_global_rect()
	var clock_w: float = desk._clock.get_theme_font("font").get_string_size(desk._clock.text, HORIZONTAL_ALIGNMENT_LEFT, -1, desk._clock.get_theme_font_size("font_size")).x
	check(clock_rect.end.x <= lamp_rect.position.x + 0.5 and clock_rect.end.x - clock_w > title_rect.position.x + title_w, "desk clock: the number sits between the title words and the lamp")
	check(clock_rect.end.y <= below_y, "desk clock: the number stays above the rules")
	# Start over (a new run from shift 1): the number goes, the lamp is steady again.
	desk.sim = ShiftSim.new(content, 7)
	desk._show_intro()
	await process_frame
	check(desk.shown_clock() == "Your account: 200 CC" and desk.shown_clock_tick() == "" and is_zero_approx(desk.shown_lamp_flicker()) and not desk._lamp.is_dimmed(), "desk clock: Start over fills the account and steadies the lamp")  # MIGRATED (Direction B1.2, 2026-12-23, logged)
	frame.queue_free()
	await process_frame


func _test_desk_window_pure() -> void:
	var sz := DeskWindow.SIZE
	var prev_lum := 2.0
	for i in 11:
		var sm := i / 10.0
		var sh := DeskWindow.shapes(sz, sm, GameSkin.SMOG)
		var inside := true
		for d: Dictionary in sh:
			for p: Vector2 in (d["points"] as PackedVector2Array):
				inside = inside and p.x >= -0.01 and p.y >= -0.01 and p.x <= sz.x + 0.01 and p.y <= sz.y + 0.01
		check(inside, "desk window: every shape stays inside its box (smog %.1f)" % sm)
		check(sh[0]["name"] == "sky" and sh[0]["color"] == EndingSky.sky_colour(sm, GameSkin.SMOG), "desk window: the sky is the Glass sky (smog %.1f)" % sm)
		var lum := (sh[0]["color"] as Color).get_luminance()
		check(lum <= prev_lum + 0.0001, "desk window: more smog never lightens the sky (smog %.1f)" % sm)
		prev_lum = lum
		var names: Array[String] = []
		for d: Dictionary in sh:
			names.append(String(d["name"]))
		check(names.count("frame") == 4 and names.count("mullion") == DeskWindow.PANES - 1 and names.count("roof") == DeskWindow.ROOFS.size(), "desk window: a frame, mullions and rooftops (smog %.1f)" % sm)
		check(names[names.size() - 1] == "mullion", "desk window: the frame and mullions draw on top")
		check(names.has("sun") == (sm < DeskWindow.SUN_HIDDEN_AT), "desk window: the sun shows only below SUN_HIDDEN_AT (smog %.1f)" % sm)
	var clean := DeskWindow.shapes(sz, 0.0, GameSkin.SMOG)
	var grey := DeskWindow.shapes(sz, 1.0, GameSkin.SMOG)
	check((clean[0]["color"] as Color).get_luminance() - (grey[0]["color"] as Color).get_luminance() > 0.15, "desk window: clean air and full smog look clearly different")
	# The sun sinks as smog rises.
	var sun_y := func(sm: float) -> float:
		for d: Dictionary in DeskWindow.shapes(sz, sm, GameSkin.SMOG):
			if d["name"] == "sun":
				var top := INF
				for p: Vector2 in (d["points"] as PackedVector2Array):
					top = minf(top, p.y)
				return top  # the sun's top edge
		return INF
	check(sun_y.call(0.0) < sun_y.call(0.4) and sun_y.call(0.4) < sun_y.call(0.8), "desk window: the sun sinks as the smog rises")
	var bad := ""
	for i in 101:
		for d: Dictionary in DeskWindow.shapes(sz, i / 100.0, GameSkin.SMOG):
			if Geometry2D.triangulate_polygon(d["points"]).is_empty():
				bad = "%s at smog %.2f" % [d["name"], i / 100.0]
	check(bad == "", "desk window: every shape triangulates at every smog step (no draw errors) %s" % bad)
	check(DeskWindow.shapes(Vector2(4, 4), 0.5, GameSkin.SMOG).is_empty(), "desk window: a box too small for its frame draws nothing")
	check(DeskWindow.shapes(sz, 0.37, GameSkin.SMOG) == DeskWindow.shapes(sz, 0.37, GameSkin.SMOG), "desk window: deterministic")


func _test_desk_window() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	check(desk._window.get_parent() == desk._title, "desk window: it sits in the title line (the desk layout does not move)")
	check(desk._window.mouse_filter == Control.MOUSE_FILTER_IGNORE and desk._window.focus_mode == Control.FOCUS_NONE, "desk window: it never takes the mouse or focus")
	check(desk._window.smog_col == desk.C_SMOG, "desk window: the desk's smog colour")
	check(is_equal_approx(desk.shown_window_smog(), desk.sim.smog()), "desk window: shift 1 shows the sky as the run starts")
	# Mid-shift approvals raise the planet; the window waits for the next shift.
	desk._begin_cases()
	var at_start: float = desk.shown_window_smog()
	while desk.case_index < desk.sim.cases.size():
		if desk.sim.is_concluded(desk.sim.cases[desk.case_index]):
			desk._conclude_current()
		else:
			desk._stamp("approve")
	await process_frame
	check(desk.sim.smog() > at_start, "desk window: approvals raised the smog (%.2f)" % desk.sim.smog())
	check(is_equal_approx(desk.shown_window_smog(), at_start), "desk window: never changes mid-shift")
	var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
	_last_beat(desk)
	desk._directive_chosen(d["options"][0]["id"])
	await process_frame
	check(is_equal_approx(desk.shown_window_smog(), at_start), "desk window: not on the directive either")
	var smog_now: float = desk.sim.smog()
	desk._show_intro()
	await process_frame
	check(desk.sim.day == 2 and is_equal_approx(desk.shown_window_smog(), smog_now) and desk.shown_window_smog() > at_start, "desk window: the next shift shows the darker sky (%.2f)" % desk.shown_window_smog())
	# Layout on the truth shift (widest title, clock number showing): clear of the words and the clock.
	_desk_to_day(desk, 7, 7)
	desk._begin_cases()
	await process_frame
	check(is_equal_approx(desk.shown_window_smog(), desk.sim.smog()), "desk window: shift 7 follows the sim too")
	var title_rect: Rect2 = desk._title.get_global_rect()
	var win: Rect2 = desk._window.get_global_rect()
	var below_y: float = desk._rules_text.get_global_rect().position.y
	var title_w: float = desk._title.get_theme_font("font").get_string_size(desk._title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, desk._title.get_theme_font_size("font_size")).x
	var clock_rect: Rect2 = desk._clock.get_global_rect()
	var clock_w: float = desk._clock.get_theme_font("font").get_string_size(desk._clock.text, HORIZONTAL_ALIGNMENT_LEFT, -1, desk._clock.get_theme_font_size("font_size")).x
	check(desk.shown_clock() != "" and win.size.is_equal_approx(DeskWindow.SIZE), "desk window: full size with the clock showing (%s)" % win)
	check(win.position.x > title_rect.position.x + title_w + DeskWindow.FRAME * 4.0, "desk window: clear of the title words (%s, words end %.0f)" % [win, title_rect.position.x + title_w])
	check(win.end.x < clock_rect.end.x - clock_w - DeskWindow.FRAME * 4.0, "desk window: clear of the clock number")
	var wide_clock: String = String(desk.sim.content["calibration"]["clock"]["label"]).format({"n": 999})
	var wide_w: float = desk._clock.get_theme_font("font").get_string_size(wide_clock, HORIZONTAL_ALIGNMENT_LEFT, -1, desk._clock.get_theme_font_size("font_size")).x
	check(win.end.x < clock_rect.end.x - wide_w - DeskWindow.FRAME * 4.0, "desk window: clear of even a 3-digit clock number (%s)" % wide_clock)
	check(win.position.y >= title_rect.position.y - 0.5 and win.end.y <= below_y, "desk window: inside the title line, above the rules")
	# Start over: a new run starts under a clean sky again.
	desk.sim = ShiftSim.new(content, 7)
	desk._show_intro()
	await process_frame
	check(is_equal_approx(desk.shown_window_smog(), desk.sim.smog()), "desk window: Start over resets the sky")
	frame.queue_free()
	await process_frame


## Backlog "Settings", slice 1 (sound off, reduced motion): the stored values and the drawings' still forms.
func _test_settings_pure() -> void:
	check(GameSettings.path == settings_test_path, "settings: the suite never touches the player's own file")
	DirAccess.remove_absolute(settings_test_path)
	GameSettings.muted = true
	GameSettings.reduced_motion = true
	GameSettings.load_saved()
	check(not GameSettings.muted and not GameSettings.reduced_motion, "settings: no file = sound on, full motion")
	for pair: Array in [[true, false], [false, true], [true, true], [false, false]]:
		GameSettings.muted = pair[0]
		GameSettings.reduced_motion = pair[1]
		check(GameSettings.save() == OK, "settings: saved %s" % [pair])
		GameSettings.muted = not pair[0]
		GameSettings.reduced_motion = not pair[1]
		GameSettings.load_saved()
		check(GameSettings.muted == pair[0] and GameSettings.reduced_motion == pair[1], "settings: read back %s" % [pair])
	var odd := ConfigFile.new()
	odd.set_value(GameSettings.SECTION, "muted", "yes")
	odd.set_value(GameSettings.SECTION, "reduced_motion", 1)
	odd.save(settings_test_path)
	GameSettings.load_saved()
	check(not GameSettings.muted and not GameSettings.reduced_motion, "settings: values of the wrong type mean the defaults")
	var f := FileAccess.open(settings_test_path, FileAccess.WRITE)
	f.store_string("[settings]\nmuted=true\nx=}\n")
	f.close()
	Engine.print_error_messages = false  # the parse error is expected (tools/test.sh fails on any ERROR line)
	GameSettings.load_saved()
	Engine.print_error_messages = true
	check(not GameSettings.muted, "settings: a damaged file means the defaults, not the part before the damage")
	DirAccess.remove_absolute(settings_test_path)

	var lamp := DeskLamp.new()
	root.add_child(lamp)
	lamp.flicker = 0.5
	check(lamp.is_processing(), "settings: the lamp flickers at full motion")
	lamp.still = true
	var dim := lamp.light()
	check(not lamp.is_processing() and is_equal_approx(dim, 1.0 - 0.5 * DeskLamp.DIP_DEPTH), "settings: reduced motion holds the lamp dimmed, no flicker")
	lamp.flicker = 1.0
	check(not lamp.is_processing() and lamp.light() < dim, "settings: the still lamp dims further as the clock runs down")
	lamp.flicker = 0.0
	check(is_equal_approx(lamp.light(), 1.0), "settings: an unworn clock keeps the still lamp full")
	lamp.flicker = 0.5
	lamp.still = false
	check(lamp.is_processing(), "settings: full motion brings the flicker back")
	lamp.free()

	var il := Interlude.new()
	root.add_child(il)
	il.setup({"seconds": 20, "start": 0.35})
	il.still = true
	il.open(0.5)
	check(il.is_open and il.visible and il._tween == null and is_equal_approx(il.progress, 0.35) and il.heap_count() > 0, "settings: reduced motion shows the robot's scene as a still picture")
	il.still = false
	check(il._tween != null and il._tween.is_running(), "settings: full motion lets the robot sweep on")
	il._tween.custom_step(2.0)
	var at := il.progress
	il.still = true
	check(il._tween == null and at > 0.35 and is_equal_approx(il.progress, at), "settings: switching mid-sweep stops the robot where it is")
	il.close()
	il.still = false
	check(il._tween == null, "settings: a closed scene never starts sweeping")
	il.free()


func _test_desk_settings() -> void:
	var txt: Dictionary = content["shifts"]["title_screen"]
	for k: String in ["sound_on", "sound_off", "motion_full", "motion_reduced"]:
		check(String(txt.get(k, "")) != "", "settings: data/shifts.json title_screen has %s" % k)
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	var ts: TitleScreen = desk._title_screen
	check(ts.sound_button.text == "%s  (M)" % txt["sound_on"] and ts.motion_button.text == "%s  (R)" % txt["motion_full"], "settings: the start screen shows both switches")
	check(not AudioServer.is_bus_mute(0), "settings: sound starts on")
	var screen := Rect2(Vector2.ZERO, frame.size)
	for b: Button in [ts.sound_button, ts.motion_button]:
		var r := b.get_global_rect()
		check(screen.encloses(r) and not r.intersects(ts.begin_button.get_global_rect()) and not r.intersects(ts.quit_button.get_global_rect()), "settings: '%s' is on screen, clear of Begin and Quit (%s)" % [b.text, r])
		check(b.focus_mode == Control.FOCUS_NONE, "settings: '%s' never takes Enter" % b.text)
	check(not ts.sound_button.get_global_rect().intersects(ts.motion_button.get_global_rect()), "settings: the switches do not overlap")
	ts.sound_button.pressed.emit()
	check(AudioServer.is_bus_mute(0) and ts.sound_button.text == "%s  (M)" % txt["sound_off"] and ts.is_open, "settings: the sound switch mutes and says so")
	check(desk.handle_key(KEY_M) and not AudioServer.is_bus_mute(0) and ts.sound_button.text == "%s  (M)" % txt["sound_on"], "settings: M on the start screen unmutes")
	check(desk.handle_key(KEY_R) and GameSettings.reduced_motion and ts.motion_button.text == "%s  (R)" % txt["motion_reduced"], "settings: R on the start screen reduces motion")
	var w := ts.motion_button.size.x
	check(ts.motion_button.get_combined_minimum_size().x <= w + 0.5 and screen.encloses(ts.motion_button.get_global_rect()), "settings: the longest switch text fits")

	# Reduced motion on the desk: nothing slides, slams, shakes or tilts; the sim is stamped just the same.
	ts.begin_button.pressed.emit()
	desk.sim = ShiftSim.new(Content.load_all(), 7)
	desk._show_intro()
	desk._begin_cases()
	check(desk._file_card.position == Vector2.ZERO, "settings: reduced motion fades the file in where it lies")
	await _settle()
	desk._tilt_card(true)
	desk._tilt_tween.custom_step(1.0)
	check(is_zero_approx(desk._file_card.rotation_degrees), "settings: reduced motion never tilts the file")
	var twin := ShiftSim.new(Content.load_all(), 7)
	twin.start_shift()
	twin.decide(twin.cases[0], "approve")
	desk._stamp("approve")
	check(desk.sim.history == twin.history, "settings: a stamp counts the same with reduced motion")
	check(desk._shake_tween == null and desk._stamp_mark.scale == Vector2.ONE and desk._squash_to == Vector2.ONE and desk._approve.scale == Vector2.ONE, "settings: no shake, slam, squash or button bump")
	desk._ghost_tween.custom_step(desk.SLAM_TIME + desk.GHOST_HOLD + desk.GHOST_TIME * 0.5)
	check(desk._file_ghost.visible and desk._file_ghost.position == Vector2.ZERO and desk._file_ghost.modulate.a < 1.0, "settings: the stamped file fades out without sliding")
	await _settle()
	# Back to full motion mid-shift, then reduced again mid-shake: the desk comes to rest at once.
	check(desk.handle_key(KEY_R) and not GameSettings.reduced_motion, "settings: R works mid-shift")
	desk._stamp("deny")
	desk._shake_tween.custom_step(desk.SLAM_TIME + desk.SHAKE_STEP * 1.5)
	check(desk._shake.position != Vector2.ZERO and desk._squash_to.y < 1.0, "settings: full motion shakes again")
	desk.handle_key(KEY_R)
	check(desk._shake_tween == null and desk._shake.position == Vector2.ZERO, "settings: reducing motion mid-shake stops it at rest")
	# On cards: the keys press no card button, and the drawings under them are told.
	desk._show_directive()
	await process_frame
	check(desk._sealed_room.is_visible_in_tree() and desk._sealed_room.still and not desk._sealed_room.is_processing() and desk._sealed_room.is_lit(), "settings: the sealed room's light stays on, no blink")
	var typing: bool = desk.is_typing()
	var n_dirs: int = desk._overlay_buttons.get_child_count()
	check(typing and desk.handle_key(KEY_M) and AudioServer.is_bus_mute(0) and desk.is_typing() and desk._sealed_room.visible and desk._overlay_buttons.get_child_count() == n_dirs, "settings: M on a directive only mutes")
	desk._show_summary()
	check(desk._interlude.is_open and desk._interlude._tween == null, "settings: the robot's scene stands still behind the summary")
	desk.handle_key(KEY_R)
	check(desk._interlude._tween != null and desk._sealed_room.still == false and desk._lamp.still == false, "settings: full motion reaches every drawing")
	# The ending's roll-up: R stops it where it is; with motion already reduced the list jumps to its last row.
	desk._show_ending()
	desk._finish_reveal()
	var many: Array[String] = []
	var flags := []
	for i in 60:
		many.append("Name %d" % i)
		flags.append(true)
	desk._show_roll_call({"title": "T", "lines": many, "dead": flags, "payoffs": [] as Array[String], "named": ["M"], "named_dead": [false], "fates": [""]})
	await process_frame
	await process_frame
	var bar: VScrollBar = desk._roll_text.get_v_scroll_bar()
	bar.value = 0.0
	var last: float = bar.max_value - bar.page
	check(last > 50.0, "settings: the test list overflows (%.0f px)" % last)
	desk._roll_tween.kill()
	desk._roll_up()
	desk._roll_tween.custom_step(1.0)
	var rolled: float = bar.value
	desk.handle_key(KEY_R)
	check(rolled > 0.0 and rolled < last and not desk._roll_tween.is_valid() and is_equal_approx(bar.value, rolled), "settings: R stops the ending's roll-up where it is")
	desk._roll_up()
	check(is_equal_approx(bar.value, last) and not desk._roll_tween.is_valid(), "settings: reduced motion shows the last row without scrolling")
	frame.queue_free()
	await process_frame

	# The next session opens with the saved choice (here: muted, reduced).
	GameSettings.muted = false
	GameSettings.reduced_motion = false
	AudioServer.set_bus_mute(0, false)
	var desk2: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(desk2)
	await process_frame
	check(GameSettings.muted and GameSettings.reduced_motion and AudioServer.is_bus_mute(0) and desk2._lamp.still, "settings: the next session starts with the saved choice")
	check(desk2._title_screen.sound_button.text == "%s  (M)" % txt["sound_off"] and desk2._title_screen.motion_button.text == "%s  (R)" % txt["motion_reduced"], "settings: ...and the start screen says so")
	desk2.queue_free()
	await process_frame
	# Leave the rest of the suite at the defaults.
	DirAccess.remove_absolute(settings_test_path)
	GameSettings.load_saved()
	GameSettings.apply_audio()
	check(not AudioServer.is_bus_mute(0) and not GameSettings.reduced_motion, "settings: the suite goes on at the defaults")


## Backlog "Settings", slice 2: large text. At 1280x720 every file, slip, Glass line, rules list, button and centred
## card still fits with no scrolling; T changes it at once and back; a key pressed mid-shift says what it set.
func _test_desk_large_text() -> void:
	DirAccess.remove_absolute(settings_test_path)
	GameSettings.load_saved()
	check(not GameSettings.large_text, "large text: off by default")
	GameSettings.large_text = true
	check(GameSettings.save() == OK, "large text: saved")
	GameSettings.large_text = false
	GameSettings.load_saved()
	check(GameSettings.large_text, "large text: read back")
	GameSettings.large_text = false
	GameSettings.save()
	var words: Dictionary = content["shifts"]["title_screen"]
	check(String(words.get("text_normal", "")) != "" and String(words.get("text_large", "")) != "", "large text: the switch's words are in data")

	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	var ts: TitleScreen = desk._title_screen
	check(ts.text_button.text == "%s  (T)" % words["text_normal"], "large text: the start screen shows the switch")
	var r := ts.text_button.get_global_rect()
	check(Rect2(Vector2.ZERO, frame.size).encloses(r) and not r.intersects(ts.motion_button.get_global_rect()) and not r.intersects(ts.begin_button.get_global_rect()) and not r.intersects(ts.quit_button.get_global_rect()), "large text: the switch is on screen, clear of the other buttons (%s)" % r)
	ts.text_button.pressed.emit()
	check(GameSettings.large_text and ts.text_button.text == "%s  (T)" % words["text_large"], "large text: the switch turns it on and says so")
	check(not desk._note.visible, "large text: no note on the start screen, the switch says it")

	var normal := {}  # each text's size with large text off, read from the same desk below
	var sized := {"file": desk._file_text, "rules": desk._rules_text, "slip": desk._citation_text, "card": desk._overlay_text}
	var worst := _worst_case_file(String(content["citizens"]["named"][0]["id"]), desk._file_text.get_theme_font("bold_font"), GameSkin.FILE_FONT)
	var files_ok := true
	var cards_ok := true
	var rules_ok := true
	var slips_ok := true
	var ghosts_ok := true
	var buttons_ok := true
	var real_min := 99
	var card_min := 99
	desk.sim = ShiftSim.new(content, 7)
	for day in SLICE_DAYS:
		desk._show_intro()
		await process_frame
		cards_ok = _large_card_ok(desk, "intro") and cards_ok
		card_min = mini(card_min, desk._overlay_text.get_theme_font_size("normal_font_size"))
		desk._begin_cases()
		_keep_clerk_alive(desk.sim)
		while desk.case_index < desk.sim.cases.size():
			var i: int = desk.case_index
			var real: Dictionary = desk.sim.cases[i]
			for c: Dictionary in [worst, real]:
				desk.sim.cases[i] = c
				desk._show_case()
				await process_frame
				var h: float = desk._file_text.get_content_height()
				files_ok = _check_soft(h <= desk._file_text.size.y, "large text: day %d file %d %s (%.0f px of %.0f)" % [desk.sim.day, i + 1, "worst case" if c == worst else "real", h, desk._file_text.size.y]) and files_ok
			if desk.sim.hint_for(i) == "":  # a tutorial tip fills the file: it may stay at the normal size
				real_min = mini(real_min, desk._file_text.get_theme_font_size("normal_font_size"))
			rules_ok = _check_soft(desk._rules_text.get_content_height() <= desk._rules_text.size.y and desk._rules_text.get_theme_font_size("normal_font_size") > GameSkin.LABEL_FONT, "large text: day %d rules" % desk.sim.day) and rules_ok
			var glass_btn: Button = desk._glass_btn
			buttons_ok = _check_soft(glass_btn.size.x <= desk._glass_view.size.x + 0.5 and glass_btn.get_combined_minimum_size().x <= glass_btn.size.x + 0.5 and glass_btn.get_theme_font_size("font_size") >= GameSkin.BUTTON_FONT, "large text: day %d Glass button" % desk.sim.day) and buttons_ok
			var file_size: int = desk._file_text.get_theme_font_size("normal_font_size")
			var v := Rules.correct_verdict(real, desk.sim.shift["rules"])
			var last: bool = i == desk.sim.cases.size() - 1  # stamped right: the directive card repeats a wrong one's slip
			desk._stamp(v if last else ("deny" if v == "approve" else "approve"))
			ghosts_ok = ghosts_ok and desk._ghost_text.get_theme_font_size("normal_font_size") == file_size
			await process_frame
			slips_ok = _check_soft(desk._citation.get_combined_minimum_size().y <= desk.CITATION_H, "large text: day %d slip %.0f px" % [desk.sim.day, desk._citation.get_combined_minimum_size().y]) and slips_ok
		_last_beat(desk)  # MIGRATED (Direction B1.5c)
		await process_frame
		cards_ok = _large_card_ok(desk, "directive") and cards_ok
		var d := Content.directive_by_id(desk.sim.content, String(desk.sim.shift["directive"]))
		desk._directive_chosen(d["options"][0]["id"])
		await process_frame
		cards_ok = _large_card_ok(desk, "summary") and cards_ok
	check(files_ok, "large text: the worst-case file and every real file fit their card at 1280x720")
	check(real_min > GameSkin.FILE_FONT, "large text: every real file without a tutorial tip reads larger than normal (smallest %d)" % real_min)
	check(cards_ok, "large text: every intro, directive and summary fits its card, buttons included")
	check(card_min > GameSkin.CARD_FONT, "large text: every intro card reads larger than normal (smallest %d)" % card_min)
	check(rules_ok, "large text: every shift's rules fit, larger than normal")
	check(slips_ok, "large text: every slip fits the space kept for it")
	check(buttons_ok, "large text: the Glass button never widens its column")
	check(ghosts_ok, "large text: the stamped file leaves at the size it was read at")

	# The slip at its longest (the latest shift's rules all broken), and the longest Glass lines with a denied line.
	var slip_lines: Array[String] = []
	for k in 3:
		slip_lines.append("The longest reason a slip can hold, written out in full, number %d." % k)
	desk._show_citation({"title": "Citation", "name": worst["name"], "lines": slip_lines, "footer": "Accuracy is kindness, and the Board is kind."}, 5)
	await process_frame
	check(desk._citation.get_combined_minimum_size().y <= desk.CITATION_H, "large text: a three-line slip steps down until it fits (%.0f px)" % desk._citation.get_combined_minimum_size().y)
	var glass_ok := true
	for id: String in content["glass"]["levels"]:
		var lv: Dictionary = content["glass"]["levels"][id]
		for line: Variant in lv["approved"].values() + lv["idle"]:
			for wear: float in [-1.0, 0.5]:
				desk._refresh_glass(String(line).replace("{name}", worst["name"]), wear, _longest_denied(lv).replace("{name}", worst["name"]))
				await process_frame
				var gl: Label = desk._glass_text
				var dl: Label = desk._glass_denied
				var room: float = desk._glass_view.size.y - desk.GLASS_DENIED_H
				glass_ok = _check_soft(gl.get_line_count() * gl.get_line_height() <= room and dl.get_line_count() * dl.get_line_height() <= desk.GLASS_DENIED_H and gl.get_rect().end.y <= room + 0.5 and dl.get_rect().position.y >= room - 0.5, "large text: Glass %s '%s' (%d px, %d lines, %s of %.0f; denied %d px, %s)" % [id, String(line).left(20), gl.get_theme_font_size("font_size"), gl.get_line_count(), gl.get_rect(), room, dl.get_theme_font_size("font_size"), dl.get_rect()]) and glass_ok
	check(glass_ok, "large text: every Glass line and its denied line fit the Glass")

	# T mid-shift: the same file back at its normal size, and a note that says so; the sim is untouched.
	desk.sim = ShiftSim.new(content, 7)
	desk._show_intro()
	desk._begin_cases()
	await process_frame
	desk._stamp("deny")  # past the tutorial tips, so the file is really larger
	desk._stamp("approve")
	await process_frame
	var before: Array = desk.sim.history.duplicate(true)
	var large_h: float = desk._file_text.get_content_height()
	check(desk.handle_key(KEY_T) and not GameSettings.large_text, "large text: T works mid-shift")
	await process_frame
	for k: String in sized:
		normal[k] = (sized[k] as Control).get_theme_font_size("normal_font_size")
	check(normal == {"file": 20, "rules": 16, "slip": 15, "card": 20} and desk._glass_text.get_theme_font_size("font_size") == 16 and desk._glass_denied.get_theme_font_size("font_size") == 15 and desk._glass_btn.get_theme_font_size("font_size") == 18 and desk._file_text.get_theme_font_size("italics_font_size") == 16, "large text: off puts every text back at its normal size %s" % normal)
	check(desk._file_text.get_content_height() < large_h and desk.sim.history == before and desk.case_index == 2, "large text: only the size changed (%.0f px, was %.0f)" % [desk._file_text.get_content_height(), large_h])
	check(desk._note.visible and desk._note_text.text == "%s  (T)" % words["text_normal"], "settings note: T mid-shift says what it set")
	check(desk._note.mouse_filter == Control.MOUSE_FILTER_IGNORE, "settings note: takes no click")
	check(_note_clear(desk), "settings note: covers no words on the desk (%s)" % desk._note.get_global_rect())
	desk.handle_key(KEY_M)
	check(desk._note_text.text == "%s  (M)" % words["sound_off"], "settings note: M says sound off")
	desk.handle_key(KEY_M)
	desk.handle_key(KEY_R)
	check(desk._note_text.text == "%s  (R)" % words["motion_reduced"], "settings note: R says motion reduced")
	desk.handle_key(KEY_T)
	desk.handle_key(KEY_R)
	desk.handle_key(KEY_R)  # the widest words, at large text
	check(desk._note_text.text == "%s  (R)" % words["motion_reduced"] and _note_clear(desk), "settings note: the widest words still fit between the title and the window (%s)" % desk._note.get_global_rect())
	desk.handle_key(KEY_T)
	desk.handle_key(KEY_R)
	desk._note_tween.custom_step(desk.NOTE_HOLD + desk.NOTE_FADE + 0.1)
	check(not desk._note.visible, "settings note: gone after a moment")
	# The pip legend inside the file follows the setting too.
	desk.handle_key(KEY_T)
	check(String(desk._file_text.text).contains("[font_size=%d]" % GameSkin.LEGEND_FONT_LARGE), "large text: the pip legend grows with the file")
	# The fullest ending card: its ending text and button stay at their normal sizes (smaller words grow: _test_large_text_ending).
	desk.sim = play(9, "approve_all", _all("refuse"), true)
	desk._show_ending()
	await process_frame
	await process_frame
	check(desk._overlay_text.get_theme_font_size("normal_font_size") == GameSkin.CARD_FONT and desk._ending_button.get_theme_font_size("font_size") == GameSkin.BUTTON_FONT and desk._overlay.size.y <= 720.0 - 2.0 * desk.MARGIN + 0.5, "large text: the ending card still fits")
	desk._finish_reveal()
	desk.handle_key(KEY_R)
	desk.handle_key(KEY_R)
	await process_frame
	var on_end: Rect2 = desk._note.get_global_rect()
	var note_ok: bool = desk._note.visible and desk._overlay.get_global_rect().encloses(on_end)
	for c: Control in [desk._roll_text, desk._roll_payoff, desk._roll_named, desk._overlay_text, desk._ending_button]:
		note_ok = note_ok and not on_end.intersects(c.get_global_rect())
	check(note_ok, "settings note: on the ending it covers no words and no button (%s)" % on_end)
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	await process_frame
	frame.queue_free()
	await process_frame
	DirAccess.remove_absolute(settings_test_path)
	GameSettings.load_saved()
	GameSettings.apply_audio()
	check(not GameSettings.large_text and not AudioServer.is_bus_mute(0), "large text: the suite goes on at the defaults")


## Backlog "Settings", slice 3: the ending card at large text. The smallest words grow first, nothing is ever smaller
## than at normal size, the card and its button stay on screen, no roll-call cell wraps, and T works while it is up.
func _test_large_text_ending() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk._title_screen.begin_button.pressed.emit()
	await process_frame
	var lim: float = 720.0 - 2.0 * desk.MARGIN
	var base := {"roll": 14, "payoff": 16, "named": 18, "text": 20, "small": 16, "fate": 16}
	var normal_ok := true
	var fits := true
	var grows := true
	var orderly := true
	for policy: String in ["approve_all", "rules", "kind", "empty_desk"]:
		for option: String in ["comply", "refuse", "fudge"]:
			var sim := play(9, "approve_all" if policy == "empty_desk" else policy, _all(option), true)
			if option != "comply":
				sim.flags = {"robot_has_code": true, "code_copied": true}  # both flag lines: the longest recap
			if policy == "empty_desk":  # B1.2b: the clerk's own line on top and the vents line below (a run sets one code flag)
				sim.flags = {"code_copied": true, "vents_opened": true}
				sim.scores["conscience"] = -20
				sim.scores["clock"] = 0.0
				normal_ok = _check_soft(String(sim.ending()["id"]) == "empty_desk", "ending at normal size: the Empty Desk is reached") and normal_ok
			desk.sim = sim
			GameSettings.large_text = false
			desk._show_ending()
			await process_frame
			await process_frame
			var words: String = desk._overlay_text.get_parsed_text()
			normal_ok = _check_soft(_ending_sizes(desk) == base, "ending at normal size, %s/%s: %s" % [policy, option, _ending_sizes(desk)]) and normal_ok
			GameSettings.large_text = true
			desk._apply_settings()
			await process_frame
			await process_frame
			var now := _ending_sizes(desk)
			var id := "ending at large text, %s/%s %s" % [policy, option, now]
			var floor_size: int = now["payoff"]
			fits = _check_soft(desk._overlay.get_combined_minimum_size().y <= lim and desk._overlay.size.y <= lim + 0.5 and desk._ending_button.get_global_rect().end.y <= 720.0 - desk.MARGIN + 0.5, "%s: on screen (%.0f of %.0f)" % [id, desk._overlay.get_combined_minimum_size().y, lim]) and fits
			grows = _check_soft(now["payoff"] > 16 and now["small"] > 16 and now["fate"] > 16 and now["roll"] > 14, id + ": the small words grew") and grows
			orderly = _check_soft(now["small"] == floor_size and now["fate"] == floor_size and now["named"] == maxi(18, floor_size) and now["text"] == maxi(20, floor_size) and now["roll"] <= floor_size, id + ": the smallest grow first") and orderly
			fits = _check_soft(desk._overlay_text.get_parsed_text() == words and desk._overlay_text.text.contains("[font_size=%d] [/font_size]" % desk.EMBLEM_LINE_FONT), id + ": same words, the image keeps its line") and fits
	check(normal_ok, "large text, ending: off = every size as before")
	check(fits, "large text, ending: the card and its button stay on screen, with the same words")
	check(grows, "large text, ending: roll call, payoffs, fates and recap always read larger")
	check(orderly, "large text, ending: the smallest words grow first")

	# A long list of the widest dead names: larger, still one row per line, and every row can be scrolled to.
	var widest: Array[String] = []
	var flags := []
	var font: Font = desk._roll_text.get_theme_font("normal_font")
	var who := ""
	for f: String in content["citizens"]["first_names"]:
		for l: String in content["citizens"]["last_names"]:
			if font.get_string_size("%s %s" % [f, l]).x > font.get_string_size(who).x:
				who = "%s %s" % [f, l]
	for i in 30:
		widest.append("%s of District 12 (2)  -  55.0 Years of Life taken  -  Dead" % who)
		flags.append(true)
	var rc := {"title": "T", "lines": widest, "dead": flags, "payoffs": [] as Array[String], "named": ["M"], "named_dead": [false], "fates": ["F"]}
	desk._show_roll_call(rc)
	await process_frame
	await process_frame
	var roll: RichTextLabel = desk._roll_text
	var rs: int = roll.get_theme_font_size("normal_font_size")
	var long_h := roll.get_content_height()
	var short_lines: Array[String] = []
	for i in 30:
		short_lines.append("A B")
	rc["lines"] = short_lines
	desk._show_roll_call(rc)
	desk._fit_texts()
	TextFit.set_table(roll, rs, desk.ROLL_FONT)
	check(rs > 14 and long_h == roll.get_content_height(), "large text, ending: the widest dead names never wrap (%d px font, %d px vs %d px)" % [rs, long_h, roll.get_content_height()])
	check(desk._overlay.size.y <= lim + 0.5, "large text, ending: a long list scrolls, the card does not grow")

	# T mid-reveal with the count line under a long list already shown: it stays in view.
	var bar := roll.get_v_scroll_bar()
	GameSettings.large_text = false
	desk.sim = play(9, "approve_all", _all("comply"), true)
	desk._show_ending()
	var many: Array[String] = []
	for i in 61:
		many.append("A B %d" % i)
	desk._show_roll_call({"title": "T", "lines": many, "dead": range(61).map(func(i: int) -> bool: return i < 60), "payoffs": [] as Array[String], "named": ["M"], "named_dead": [false], "fates": ["F"]})
	await process_frame
	await process_frame
	desk._reveal_others()
	desk.handle_key(KEY_T)
	for i in 3:
		await process_frame
	check(desk._reveal_skippable() and bar.max_value > bar.page and bar.value >= bar.max_value - bar.page - 1.0, "large text, ending: T mid-reveal keeps the count line in view (%.0f of %.0f)" % [bar.value, bar.max_value - bar.page])

	# A window that gets lower (same width) fits the card again.
	desk.sim = play(9, "approve_all", _all("refuse"), true)
	frame.size.y = 960.0
	desk._show_ending()
	for i in 3:
		await process_frame
	var tall := _ending_sizes(desk)
	frame.size.y = 720.0
	for i in 3:
		await process_frame
	check(tall["payoff"] > _ending_sizes(desk)["payoff"] and desk._ending_button.get_global_rect().end.y <= 720.0 - desk.MARGIN + 0.5, "large text, ending: a lower window steps the words down (%s -> %s)" % [tall, _ending_sizes(desk)])

	# T on the ending card: at once, back again, mid-reveal too; the list rolls to its new last row afterwards.
	GameSettings.large_text = false
	desk.sim = play(9, "approve_all", _all("comply"), true)
	desk._show_ending()
	await process_frame
	await process_frame
	var tw: Tween = desk._sky_tween
	var shown_before := roll.visible_characters
	desk.handle_key(KEY_T)
	await process_frame
	check(_ending_sizes(desk) != base and tw.is_valid() and tw.is_running() and desk._reveal_skippable() and shown_before >= 0 and roll.visible_characters == shown_before, "large text, ending: T mid-reveal resizes the words and the reveal goes on")
	desk._finish_reveal()
	desk._roll_tween.kill()
	desk.handle_key(KEY_T)
	check(desk._roll_tween.is_valid(), "large text, ending: T after the reveal rolls the list up again")
	await process_frame
	check(_ending_sizes(desk) == base, "large text, ending: T puts every size back (%s)" % _ending_sizes(desk))
	desk._roll_user_scrolled = true
	desk._roll_tween.kill()
	desk.handle_key(KEY_T)
	check(not desk._roll_tween.is_valid(), "large text, ending: no roll-up once the player has scrolled the list")
	await process_frame
	desk._show_intro()
	await process_frame
	await process_frame
	check(_large_card_ok(desk, "intro after an ending"), "large text, ending: the next card fits as before")
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	await process_frame
	frame.queue_free()
	await process_frame
	DirAccess.remove_absolute(settings_test_path)
	GameSettings.load_saved()
	check(not GameSettings.large_text, "large text, ending: the suite goes on at the defaults")


## Every size on the ending card; "small" and "fate" are written into the text.
func _ending_sizes(desk: Control) -> Dictionary:
	var tag := RegEx.create_from_string("\\[font_size=(\\d+)\\]")
	var in_text := tag.search_all(desk._overlay_text.text)
	var in_named := tag.search_all(desk._roll_named.text)
	return {
		"roll": desk._roll_text.get_theme_font_size("normal_font_size"), "payoff": desk._roll_payoff.get_theme_font_size("italics_font_size"),
		"named": desk._roll_named.get_theme_font_size("bold_font_size"), "text": desk._overlay_text.get_theme_font_size("normal_font_size"),
		"small": int(in_text[-1].get_string(1)), "fate": int(in_named[-1].get_string(1)) if not in_named.is_empty() else -1}


## Backlog "Directive card scrolls after a wrong LAST stamp": on every shift, at both text sizes, the directive card
## with the repeated slip shows every word without scrolling, whichever of the shift's rules the last stamp broke.
func _test_directive_card_slip() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	var slip_words: Dictionary = content["shifts"]["citation_slip"]
	var longest := String(_worst_case_file(String(content["citizens"]["named"][0]["id"]), desk._file_text.get_theme_font("bold_font"), GameSkin.FILE_FONT)["name"])
	var fits := true
	var words_ok := true
	var sizes_ok := true
	var refits_ok := true
	var tightest := 999.0
	var cards := 0
	desk.sim = ShiftSim.new(content, 7)
	desk.sim.flags["code_copied"] = true  # day 7's longest button
	for day in SLICE_DAYS:
		desk._show_intro()
		desk._begin_cases()
		_keep_clerk_alive(desk.sim)  # logged (B1.2): the doomed clerk's extra line has its own fit test
		desk.case_index = desk.sim.cases.size()
		var rules: Array = desk.sim.shift["rules"]
		var all_broken: Array = rules.map(func(r: Dictionary) -> String: return String(r["id"]))
		var d := Content.directive_by_id(content, String(desk.sim.shift["directive"]))
		for broken: Array in [[], all_broken.slice(0, 1), all_broken]:  # a wrong denial, one broken rule, every rule broken
			var entry := {"day": desk.sim.day, "verdict": "approve" if not broken.is_empty() else "deny", "cited": true, "broken": broken, "name": longest}
			desk.sim.history.append(entry)
			for large: bool in [false, true]:
				GameSettings.large_text = large
				desk._show_directive()
				await process_frame
				await process_frame
				var what := "directive card with slip: day %d, broken %s, %s" % [desk.sim.day, broken, "large" if large else "normal"]
				fits = _slip_card_ok(desk, what) and fits
				tightest = minf(tightest, desk._overlay_text.size.y - desk._overlay_text.get_content_height())
				var shown: String = desk.shown_card()
				words_ok = _check_soft(shown.contains(longest) and shown.contains(String(slip_words["title"])) and not shown.contains(String(slip_words["footer"])) and shown.contains(String(d["text"])), what + ": names the file, no footer, whole directive") and words_ok
				for line: String in desk.sim.citation(entry)["lines"]:
					words_ok = _check_soft(shown.contains(line), what + ": reason '%s'" % line) and words_ok
				cards += 1
			# T while the card is up: refitted in place, both ways.
			var fonts: Array[int] = [desk._overlay_text.get_theme_font_size("normal_font_size")]
			for k in 2:
				desk.handle_key(KEY_T)
				await process_frame
				await process_frame
				fonts.append(desk._overlay_text.get_theme_font_size("normal_font_size"))
				refits_ok = _slip_card_ok(desk, "directive card with slip: day %d, T" % desk.sim.day) and refits_ok
			# Large, normal, large again; with every rule broken the card may be too full for a larger font.
			refits_ok = _check_soft(fonts[1] == GameSkin.CARD_FONT and fonts[2] == fonts[0] and (broken.size() > 1 or fonts[0] > fonts[1]), "directive card with slip: day %d, broken %s, T changes the size %s" % [desk.sim.day, broken, fonts]) and refits_ok
			desk.sim.history.pop_back()
		GameSettings.large_text = false
		# A right last stamp after it: the usual size, no slip.
		desk._show_directive()
		await process_frame
		sizes_ok = _check_soft(desk._overlay.size.is_equal_approx(desk.OVERLAY_SIZE) and not desk.shown_card().contains(String(slip_words["title"])), "directive card without slip: day %d keeps its size (%s)" % [desk.sim.day, desk._overlay.size]) and sizes_ok
		# From the taller card to the summary: the usual size again.
		desk.sim.history.append({"day": desk.sim.day, "verdict": "approve", "cited": true, "broken": all_broken, "name": longest, "correct": "deny", "delta": {}, "named": false, "citizen": "", "district": 1, "cameo": "", "killed": false, "case": 99, "request": "", "years_before": 9.0, "years_after": 8.0})
		desk._show_directive()
		await process_frame
		desk._directive_chosen(d["options"][0]["id"])
		await process_frame
		# MIGRATED (Direction B1.2, logged): "usual" for a summary is SUMMARY_EXTRA_H taller, exactly; the next intro is not.
		sizes_ok = _check_soft(desk._overlay.size.is_equal_approx(desk.OVERLAY_SIZE + Vector2(0.0, desk.SUMMARY_EXTRA_H)), "summary after a slip card: day %d is the usual size (%s)" % [desk.sim.day, desk._overlay.size]) and sizes_ok
	check(cards == SLICE_DAYS * 6, "directive card with slip: every shift, three slips, both text sizes (%d cards)" % cards)
	check(fits, "directive card with slip: nothing scrolls, the card stays on screen with its buttons (tightest %.0f px)" % tightest)
	check(words_ok, "directive card with slip: the file, every reason and the whole directive, without the footer")
	check(refits_ok, "directive card with slip: T refits it in place")
	check(sizes_ok, "directive card with slip: only that card is taller")
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	frame.queue_free()
	await process_frame
	DirAccess.remove_absolute(settings_test_path)
	GameSettings.load_saved()
	GameSettings.apply_audio()


## Backlog "3-shift demo mode": off by default, ends after data demo.last_shift, and the card's words give nothing away.
func _test_demo_mode_pure() -> void:
	var data: Dictionary = content["shifts"]
	var demo: Dictionary = data["demo"]
	check(not DemoMode.forced and not DemoMode.enabled(), "demo: off by default")
	check(range(1, SLICE_DAYS + 1).all(func(d: int) -> bool: return not DemoMode.ends_after(data, d)), "demo off: no shift ends the game early")
	check(int(demo["last_shift"]) == 3 and (demo["lines"] as Array) == ["The Board looks forward to your next shift.", "The full game continues at shift 4."], "demo: ends after shift 3 with the agreed lines")
	DemoMode.forced = true
	check(range(1, SLICE_DAYS + 1).map(func(d: int) -> bool: return DemoMode.ends_after(data, d)) == [false, false, true, true, true, true, true], "demo on: ends after shift 3, not before")
	check(not DemoMode.ends_after({}, 3) and not DemoMode.ends_after({"demo": {"last_shift": 3}}, 3), "demo on without data or words: the full game")
	DemoMode.forced = false
	# The suite cannot run with the export feature, so pin that it is asked for, and that no preset ships it by accident.
	check(FileAccess.get_file_as_string("res://scripts/ui/demo_mode.gd").contains('return forced or OS.has_feature("demo")'), "demo: an export with the demo feature turns it on")
	var cfg := ConfigFile.new()
	check(cfg.load("res://export_presets.cfg") == OK, "demo: export_presets.cfg loads")
	for section in cfg.get_sections():
		if cfg.get_value(section, "name", "") == "Web":
			check(not String(cfg.get_value(section, "custom_features", "")).contains("demo"), "demo: the Web preset builds the full game")
	var words := (String(demo["title"]) + " " + " ".join(PackedStringArray(demo["lines"]))).to_lower()
	for bad: String in ["dead", "death", "died", "years", "http", "www", "steam", "wishlist", "$", "€", "202"]:
		check(not words.contains(bad), "demo card: its words do not contain '%s'" % bad)
	# The shifts the demo shows stay free of the reveal: no dealt deaths, labels before the years level.
	for d in range(1, int(demo["last_shift"]) + 1):
		var sh := Content.shift_for_day(content, d)
		check(int(sh.get("doomed", 0)) == 0 and ["none", "retired"].has(String(sh["calibration"])), "demo: shift %d has no dealt death and no years words" % d)


## Plays the desk by keys alone. Demo on: shift 3's summary leads to the demo card, at both text sizes, and no key
## there reaches shift 4 or an ending; Start over gives a fresh run that ends the same way. Demo off: day 7's ending.
func _test_demo_mode() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	var demo: Dictionary = content["shifts"]["demo"]
	DemoMode.forced = true
	desk.handle_key(KEY_ENTER)  # Begin on the start screen
	for verdict: Key in [KEY_A, KEY_D]:  # approve everything, then (after Start over) deny everything
		var what := "demo on (%s)" % ("approve all" if verdict == KEY_A else "deny all")
		for day in [1, 2, 3]:
			check(desk.sim.day == day and desk._overlay.visible, "%s: shift %d's intro" % [what, day])
			_play_shift_by_keys(desk, verdict)
			check(desk.shown_card().contains(desk.sim.summary_title()), "%s: shift %d's summary" % [what, day])
			var label: String = desk._overlay_buttons.get_child(0).text
			# MIGRATED (Direction B2.2a): shift 2 is the first evening with a choice; the demo's last shift has none.
			check(label == ["Next shift  (Enter)", "Leave the desk  (Enter)", "Clock out  (Enter)"][day - 1], "%s: shift %d's button is '%s'" % [what, day, label])
			_leave_by_keys(desk)
		var shown: String = desk.shown_card()
		check(shown.contains(String(demo["title"])) and (demo["lines"] as Array).all(func(l: String) -> bool: return shown.contains(l)), "%s: the demo card shows its words" % what)
		check(desk.sim.day == 3 and not desk.sim.is_finished() and desk._overlay.visible and desk._dim.visible, "%s: still shift 3" % what)
		check(not desk._roll_text.visible and not desk._roll_named.visible and not desk._ending_sky.visible and not desk._interlude.is_open, "%s: no roll call, no ending sky, no robot" % what)
		check(not desk._lounge.looping and not desk._own_heart.looping and not desk._heartbeat.is_sounding(), "%s: the demo card is silent" % what)
		check(desk._overlay_buttons.get_child_count() == 1 and desk._overlay_buttons.get_child(0).text == desk.START_OVER_TEXT, "%s: one button, Start over" % what)
		for large: bool in [false, true]:
			GameSettings.large_text = large
			desk._request_fit()
			await process_frame
			await process_frame
			check(_large_card_ok(desk, "demo card"), "%s: the demo card fits (%s text)" % [what, "large" if large else "normal"])
		GameSettings.large_text = false
		# No stamp or Glass key does anything here; a double Enter on Clock out keeps the card.
		var files: int = desk.sim.history.size()
		for k: Key in [KEY_A, KEY_D, KEY_G, KEY_1, KEY_2]:
			check(not desk.handle_key(k), "%s: key %s does nothing on the demo card" % [what, OS.get_keycode_string(k)])
		check(desk.sim.history.size() == files and desk.shown_card() == shown, "%s: the card stays" % what)
		desk._show_demo_end()  # fresh, so the next press is certainly early
		desk.handle_key(KEY_ENTER)
		check(desk.sim.day == 3 and desk.shown_card() == shown, "%s: an Enter right after the card opens is ignored" % what)
		await create_timer(desk.SKIP_ARM + 0.3).timeout  # the card counts real time, this timer frames: a margin
		desk.handle_key(KEY_ENTER)
		check(desk.sim.day == 1 and desk.sim.history.is_empty() and desk.shown_card().contains(desk.sim.shift_title()), "%s: Start over opens a fresh shift 1" % what)
	# A clerk whose clock runs out on the demo's last shift gets the demo card, not an ending (B1.1b): the ending's
	# roll call speaks in the last shift's words.
	desk.sim = ShiftSim.new(content, 7)
	desk._show_intro()
	for day in [1, 2, 3]:
		if day == 3:
			desk.sim.scores["clock"] = 1.0
		_play_shift_by_keys(desk, KEY_D)
		_leave_by_keys(desk)
	check(desk.sim.day == 3 and desk.sim.clock_empty() and desk.shown_card().contains(String(demo["title"])) and desk.shown_card().contains("your replacement") and not desk.shown_card().contains("your next shift") and not desk._roll_text.visible, "demo on: dying on shift 3 still ends on the demo card")
	desk._start_over()
	DemoMode.forced = false
	for day in range(1, SLICE_DAYS + 1):
		check(desk.sim.day == day, "demo off: shift %d is reached" % day)
		_keep_clerk_alive(desk.sim)  # no file is stamped here, so the drain would end the run before shift 7
		_play_shift_by_keys(desk, KEY_D)
		_leave_by_keys(desk)
	check(desk._ending_sky.visible and desk._roll_text.visible and desk.sim.is_finished(), "demo off: day 7 leads to the ending")
	desk._show_intro()
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	frame.queue_free()
	await process_frame


## From a shift's intro card to its summary: Enter, one stamp key per file, the directive's first answer.
func _play_shift_by_keys(desk: Control, verdict: Key) -> void:
	desk.handle_key(KEY_ENTER)
	for i in desk.sim.cases.size():
		if desk.case_index < desk.sim.cases.size():
			if desk.sim.is_concluded(desk.sim.cases[desk.case_index]):
				desk._conclude_current()
			else:
				desk.handle_key(verdict)
	_last_beat(desk)  # MIGRATED (Direction B1.5c)
	desk.handle_key(KEY_ENTER)  # shows a directive still typing in
	if desk._overlay_buttons.get_child_count() > 1:
		desk.handle_key(KEY_1)
	else:
		desk.handle_key(KEY_ENTER)


## Direction B2.2b: a note folded behind a file is a second way to the meet, for the clerk who pockets it.
func _test_note_sim() -> void:
	var data: Dictionary = content["night"]
	var note: Dictionary = data["note"]
	var meet: Dictionary = data["options"][2]
	var early := RegEx.create_from_string("(?i)\\b(years?|life|lives|lived|die[sd]?|dead|death|dying|unstamped|resistance)\\b")
	for l: String in [note["hidden"], note["taken"], data["tired_note"], meet["label_note"], meet["first_time_note"], meet["caught"]] + note["texts"]:
		check(l != "" and early.search(l) == null, "note: no years words, no names early (%s)" % l)
	check(String(note["hidden"]).ends_with("(N)") and not note["texts"].any(func(l: String) -> bool: return String(note["hidden"]).contains(l)), "note: the file says how to take it, not what it says")

	# The deal: one a shift for a clerk nobody has invited, on an ordinary file; nothing else moves.
	var plain := content.duplicate(true)
	plain["night"].erase("note")
	var deal_ok := true
	var same_ok := true
	var dealt := 0
	var near := 0
	for s in 60:
		var sim := ShiftSim.new(content, s)
		var twin := ShiftSim.new(plain, s)
		for d in range(1, SLICE_DAYS + 1):
			sim.start_shift()
			twin.start_shift()
			same_ok = same_ok and sim.cases == twin.cases and sim.rng.state == twin.rng.state and twin.note_case == ""
			var folded := sim.cases.filter(func(c: Dictionary) -> bool: return sim.note_line(c) != "")
			deal_ok = deal_ok and folded.size() <= 1 and (folded.is_empty() or (d >= int(data["first"]) and d < SLICE_DAYS))
			dealt += folded.size()
			if folded.is_empty():
				continue
			var c: Dictionary = folded[0]
			near += 1 if int(c["district"]) == int(note["district"]) else 0
			deal_ok = deal_ok and sim.cases.find(c) >= 1 and not c["named"] and not c.has("consent") and String(c.get("cameo", "")) == "" and sim.note_line(c) == note["hidden"]
	print("  measured: a folded note on %d of %d shifts with an evening, %d of them from the laundry's district" % [dealt, 60 * (SLICE_DAYS - 2), near])
	check(deal_ok and dealt == 60 * (SLICE_DAYS - 2), "note: exactly one on every shift with an evening, never file 1, Mira, a consent file or a cameo (%d)" % dealt)
	check(same_ok, "note: the files and the dice are what they are without it")

	# A shift up to its evening, with this Trust; the note's file is met with `take`.
	var evening := func(sim: ShiftSim, trust: int, take: bool, clock := 6.0) -> void:
		sim.tracks["trust"] = trust
		sim.start_shift()
		for c: Dictionary in sim.cases:
			sim.open_file(c)
			if take:
				sim.take_note(c)
			sim.decide(c, "deny" if not c.has("consent") else "approve")
		sim.choose_directive("fudge" if sim.day != 4 else "refuse")
		sim.end_shift()
		sim.scores["clock"] = clock
	var ids := func(s: ShiftSim) -> Array:
		return s.night_options().map(func(o: Dictionary) -> String: return o["id"])
	for d in range(2, SLICE_DAYS):
		for take: bool in [false, true]:
			var sim := ShiftSim.new(content, 7)
			sim.day = d - 1
			evening.call(sim, 0, take)
			check(ids.call(sim) == (["review", "home", "meet"] if take else ["review", "home"]) and sim.tracks["trust"] == 0, "note: shift %d, taken %s: the evening it opens (%s)" % [d, take, ids.call(sim)])
			sim.choose_night("home")
			sim.start_shift()
			check(sim.note_text == "" and (sim.note_case != "") == (d + 1 < SLICE_DAYS), "note: shift %d: it was good for one evening" % d)
	var sim := ShiftSim.new(content, 7)
	sim.day = 1
	evening.call(sim, 1, true)
	check(sim.note_case == "" and sim.note_text == "" and sim.night_label(meet).begins_with(meet["label"]), "note: none for a clerk who has the chalk")
	sim = ShiftSim.new(content, 7)
	sim.day = 1
	sim.start_shift()
	var holder: Dictionary = sim.cases.filter(func(c: Dictionary) -> bool: return sim.note_line(c) != "")[0]
	var before := [sim.scores.duplicate(), sim.tracks.duplicate(), sim.rng.state]
	check(sim.cases.all(func(c: Dictionary) -> bool: return is_same(c, holder) or not sim.take_note(c)) and sim.note_text == "", "note: no other file has one")
	check(sim.take_note(holder) and sim.note_line(holder).contains(note["texts"][0]) and not sim.take_note(holder) and sim.notes_taken == 1, "note: taken once, and then it can be read")
	var left := ShiftSim.new(content, 7)
	left.day = 1
	left.start_shift()
	for c: Dictionary in left.cases:
		left.decide(c, "deny")
	check(not left.cases.any(func(c: Dictionary) -> bool: return left.take_note(c)), "note: a file that has left took its note along")
	check(before == [sim.scores, sim.tracks, sim.rng.state], "note: pocketing it moves nothing")
	for k in 4:  # the next ones say something else, the last one stays
		sim.start_shift()
		holder = sim.cases.filter(func(c: Dictionary) -> bool: return sim.note_line(c) != "")[0]
		sim.take_note(holder)
		check(sim.note_text == note["texts"][mini(k + 1, note["texts"].size() - 1)], "note: number %d has its own words" % (k + 2))

	# The evening's words, and what the laundry knows of a caught forgery.
	sim = ShiftSim.new(content, 7)
	sim.day = 1
	evening.call(sim, 0, true, 0.5)
	check(ids.call(sim) == ["review", "home"] and sim.night_tired_line() == data["tired_note"], "note: too tired to go says so in its own words")
	sim.scores["clock"] = 6.0
	check(sim.night_label(meet).begins_with(meet["label_note"]) and sim.night_label(meet).ends_with("(costs you 10 CC)"), "note: the evening names the place")
	sim.choose_night("meet")
	check(sim.night_answer() == [meet["first_time_note"]] and sim.tracks["trust"] == 1, "note: the first visit follows the note, not the chalk")
	var caught := func(price: float, on_day: int, who: String) -> Dictionary:
		return {"day": on_day, "result": "forged", "took": 1.0, "price": price, "gone": false, "entry": {"name": who}}
	evening.call(sim, 1, false)
	sim.audit_log.append(caught.call(0.0, 3, "Nobody Paid"))
	sim.audit_log.append({"day": 3, "result": "wrong", "took": 1.0, "price": 0.0, "gone": false, "entry": {"name": "Wrong Stamp"}})
	sim.choose_night("meet")
	check(sim.night_answer() == [meet["after"]["3"]], "note: the laundry says nothing of a wrong stamp, or of a catch nobody paid for")
	evening.call(sim, 1, false)
	sim.audit_log.append(caught.call(1.5, 4, "Ana Vale"))
	sim.choose_night("home")
	check(not "\n".join(sim.night_answer()).contains("Ana Vale"), "note: nor does home")
	evening.call(sim, 1, false)
	sim.audit_log.append(caught.call(2.0, 5, "Dan Quill"))
	sim.choose_night("meet")
	check(sim.night_answer() == [meet["after"]["5"], String(meet["caught"]).replace("{name}", "Dan Quill").replace("{price}", sim.clock_amount(2.0))], "note: the first meet after a catch names who paid (%s)" % [sim.night_answer()])
	evening.call(sim, 1, false)
	sim.audit_log.append(caught.call(2.0, 6, "Rita Pike"))
	sim.choose_night("meet")
	check(sim.night_answer() == [meet["after"]["6"]], "note: once a run")


## Direction B2.2b: people who pocket every note and go every evening keep their ending in reach.
func _test_note_players() -> void:
	const RUNS := 40
	for key: String in PlausiblePlayer.PERSONAS:
		var persona: Dictionary = (PlausiblePlayer.PERSONAS[key] as Dictionary).duplicate(true)
		persona.merge({"night": "meet", "note": true})
		var ending := key.trim_prefix("plausible_")
		var hits := 0
		var met := 0
		var both := 0  # sides at once: Favor and Trust 3 (for balance, B2.5)
		for s in RUNS:
			var r := PlausiblePlayer.run(content, s, persona, 5000 + s)
			both += 1 if int(r["tracks"]["favor"]) >= 3 and int(r["tracks"]["trust"]) >= 3 else 0
			hits += 1 if r["ending"] == ending else 0
			met += 1 if int(r["met"]) > 0 else 0
		print("  measured: %s, every note and every meet -> %s on %d of %d, met on %d, both sides at 3 on %d" % [key, ending, hits, RUNS, met, both])
		check(hits * 2 >= RUNS and met >= RUNS * 9 / 10, "note players: %s still ends there on half the seeds, and finds the laundry (%d, %d of %d)" % [key, hits, met, RUNS])


## Direction B2.5: people who pick a side, next to everyone else. The sides lead to different places on the hidden tracks
## and to different endings, nobody's habits are impossible, and no single ending swallows the game (cap 60%).
func _test_side_players() -> void:
	const RUNS := 30
	var people: Dictionary = PlausiblePlayer.PERSONAS.duplicate()
	people.merge(PlausiblePlayer.SIDES)
	check(people.size() == PlausiblePlayer.PERSONAS.size() + PlausiblePlayer.SIDES.size(), "side players: no name is used twice")
	var all := {}
	var seen := {}  # name -> its totals
	for key: String in people:
		var t := {"endings": {}, "nights": {}, "favor": 0, "trust": 0, "unknown": 0, "under_3": 0, "dead": 0, "low": INF, "low_day": 0}
		for s in RUNS:
			var r := PlausiblePlayer.run(content, s, people[key], 5000 + s)
			var id := String(r["ending"])
			t["endings"][id] = int(t["endings"].get(id, 0)) + 1
			all[id] = int(all.get(id, 0)) + 1
			for n: String in r["nights"]:
				t["nights"][n] = int(t["nights"].get(n, 0)) + 1
			t["favor"] += int(r["tracks"]["favor"])
			t["trust"] += int(r["tracks"]["trust"])
			t["unknown"] += int(r["unknown"])
			t["under_3"] += 1 if float(r["low"]) < 3.0 else 0
			t["dead"] += 1 if id == "empty_desk" else 0
			if float(r["low"]) < float(t["low"]):
				t["low"] = r["low"]
				t["low_day"] = r["low_day"]
		seen[key] = t
		print("  measured: %s -> %s, lowest clock %.1f (shift %d), under 3 on %d, dead %d of %d" % [key, t["endings"], t["low"], t["low_day"], t["under_3"], t["dead"], RUNS])
		check(int(t["unknown"]) == 0, "side players: every directive option %s picks exists" % key)
	for id: String in all:
		check(int(all[id]) * 10 <= people.size() * RUNS * 6, "side players: %s takes at most 60%% of all runs (%d of %d)" % [id, all[id], people.size() * RUNS])
	var sides := {}  # the same cap over these four alone
	for key: String in PlausiblePlayer.SIDES:
		for id: String in seen[key]["endings"]:
			sides[id] = int(sides.get(id, 0)) + int(seen[key]["endings"][id])
	for id: String in sides:
		check(int(sides[id]) * 10 <= PlausiblePlayer.SIDES.size() * RUNS * 6, "side players: %s takes at most 60%% of the runs of people with a side (%d of %d)" % [id, sides[id], PlausiblePlayer.SIDES.size() * RUNS])
	for e: Dictionary in content["endings"]["endings"]:
		check(not bool(e.get("in_slice", false)) or all.has(e["id"]), "side players: somebody reaches %s" % e["id"])
	var board: Dictionary = seen["board_loyalist"]
	var chalk: Dictionary = seen["unstamped"]
	var both: Dictionary = seen["double_agent"]
	# Trust is not always 0: a slip on a consent file at the very end can earn a point.
	check(int(board["favor"]) >= RUNS * 7 and int(board["trust"]) * 10 <= RUNS and not board["nights"].has("meet"), "side players: the loyalist is the Board's alone (Favor %d, Trust %d in %d runs)" % [board["favor"], board["trust"], RUNS])
	for key: String in ["unstamped", "unstamped_careless"]:
		check(int(seen[key]["trust"]) >= RUNS * 5 and int(seen[key]["favor"]) <= RUNS and not seen[key]["nights"].has("review"), "side players: %s belongs to the chalk (Favor %d, Trust %d in %d runs)" % [key, seen[key]["favor"], seen[key]["trust"], RUNS])
	for id: String in board["endings"]:
		check(int(board["endings"][id]) * 2 < RUNS or int(chalk["endings"].get(id, 0)) * 2 < RUNS, "side players: the Board's clerk and the chalk's do not mostly end alike (%s)" % id)
	check(both["nights"].has("meet") and both["nights"].has("review") and int(both["favor"]) >= RUNS * 3 and int(both["trust"]) >= RUNS, "side players: the double agent keeps a foot in each (%s)" % [both["nights"]])
	check(both["endings"].size() >= 3, "side players: the double agent's last answer still decides (%s)" % [both["endings"]])
	check(int(board["dead"]) == 0 and int(chalk["under_3"]) > int(board["under_3"]), "side players: the Board's side is the safe one, the chalk's the dangerous one")
	check(PlausiblePlayer.run(content, 3, people["double_agent"], 9) == PlausiblePlayer.run(content, 3, people["double_agent"], 9), "side players: a run repeats exactly for the same seeds")


## Direction B2.2b: the note on the desk: by key and by click, at both text sizes; missing it never leaves the clerk stuck.
func _test_desk_note() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.set_process(false)
	desk._title_screen.begin_button.pressed.emit()
	var was_large: bool = GameSettings.large_text
	var note: Dictionary = content["night"]["note"]
	var told := true
	var fits := true
	for day in range(2, SLICE_DAYS):
		for how: String in ["key", "click", "miss"]:
			desk.sim = ShiftSim.new(content, 7)
			desk.sim.day = day - 1
			desk._show_intro()
			var what := "desk note: shift %d, %s" % [day, how]
			told = _check_soft(not desk.handle_key(KEY_N), what + ": N does nothing under a card") and told
			desk._begin_cases()
			while desk.case_index < desk.sim.cases.size():
				var c: Dictionary = desk.sim.cases[desk.case_index]
				if desk.sim.is_concluded(c):
					desk._conclude_current()
					continue
				var here: bool = c["id"] == desk.sim.note_case
				told = _check_soft(desk.shown_file().contains(note["hidden"]) == here, what + ": the line is on its file only (%d)" % (desk.case_index + 1)) and told
				if not here:
					told = _check_soft(not desk.handle_key(KEY_N), what + ": N does nothing on another file") and told
				elif how != "miss":
					for text: String in note["texts"]:  # each of them at both sizes, before and after
						desk.sim.note_text = ""
						desk.sim.notes_taken = note["texts"].find(text)
						for taken: bool in [false, true]:
							if taken and how == "key":
								told = _check_soft(desk.handle_key(KEY_N) and not desk.handle_key(KEY_N), what + ": N takes it, once") and told
							elif taken:
								desk._file_text.meta_clicked.emit("note")
							else:
								desk._show_case()
							told = _check_soft(desk.shown_file().contains(text) == taken and desk.shown_file().contains(note["hidden"]) != taken, what + ": hidden until it is taken") and told
							for large: bool in [false, true]:
								GameSettings.large_text = large
								desk._apply_settings()
								for i in 3:
									await process_frame
								fits = _check_soft(desk._file_text.get_content_height() <= desk._file_text.size.y, what + ": fits the file, taken %s, large %s (%.0f of %.0f px)" % [taken, large, desk._file_text.get_content_height(), desk._file_text.size.y]) and fits
				var n: int = desk.case_index
				desk._stamp("deny")
				told = _check_soft(desk.case_index == n + 1, what + ": its file takes a stamp like any other") and told
			_last_beat(desk)
			desk._directive_chosen("refuse")
			desk.sim.scores["clock"] = 6.0
			desk.sim.tracks["trust"] = 0  # a consent DENY above may have earned the chalk
			desk._show_summary()
			desk.handle_key(KEY_ENTER)
			told = _check_soft(desk._overlay_buttons.get_child_count() == (2 if how == "miss" else 3), what + ": the ways to go") and told
			for large: bool in [false, true]:
				GameSettings.large_text = large
				desk._apply_settings()
				for i in 3:
					await process_frame
				fits = _large_card_ok(desk, "night card with the place") and fits
			desk.sim.audit_log.append({"day": day, "result": "forged", "took": 1.0, "price": 5.0, "gone": false, "entry": {"name": "Mira Calder"}})
			desk.sim.scores["clock"] = 1.8  # + the warning that tomorrow is the last day: the longest answer
			told = _check_soft(desk.handle_key(KEY_2 if how == "miss" else KEY_3), what + ": every key leads on") and told
			told = _check_soft(desk.shown_card().contains("Mira Calder") == (how != "miss"), what + ": the laundry knows who paid") and told
			for large: bool in [false, true]:
				GameSettings.large_text = large
				desk._apply_settings()
				for i in 3:
					await process_frame
				fits = _large_card_ok(desk, "night answer with a caught forgery") and fits
			desk._answered_at = -9999.0
			told = _check_soft(desk.handle_key(KEY_ENTER) and desk.sim.day == day + 1, what + ": then the next shift") and told
	check(told, "desk note: found, taken by key or click, or missed, on every shift")
	check(fits, "desk note: every line fits at both text sizes")
	# Not while Mira's face still ages on the file before it; and none on the demo's last shift, which has no evening.
	var was_forced: bool = DemoMode.forced
	for day: int in [2, 3]:
		DemoMode.forced = true
		desk.sim = ShiftSim.new(content, 7)
		desk.sim.day = day - 1
		desk._show_intro()
		desk._begin_cases()
		while desk.sim.cases[desk.case_index]["id"] != desk.sim.note_case:
			desk._stamp("deny")
		desk._show_case()
		desk._ageing = true
		check(not desk.handle_key(KEY_N), "desk note: not before the file is on the desk (shift %d)" % day)
		desk._ageing = false
		check(desk.shown_file().contains(note["hidden"]) == (day == 2) and desk.handle_key(KEY_N) == (day == 2), "desk note: the demo has one on shift 2, none on its last shift (%d)" % day)
	DemoMode.forced = was_forced
	desk._start_over()
	check(desk.sim.note_text == "" and desk.sim.note_case == "" and desk.sim.notes_taken == 0, "desk note: Start over empties the pocket")
	GameSettings.large_text = was_large
	desk._apply_settings()
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	frame.queue_free()
	await process_frame


## From a shift's summary to the next card: Enter, and a night at home when there is one to choose (Direction B2.2a).
func _leave_by_keys(desk: Control) -> void:
	desk.handle_key(KEY_ENTER)
	if not desk.sim.night_options().is_empty():
		desk.handle_key(KEY_2)
		desk._answered_at = -9999.0  # the double-click guard, _test_desk_night
		desk.handle_key(KEY_ENTER)


## The directive card with a slip: every word in view, the card exactly its taller size and on screen, buttons inside.
func _slip_card_ok(desk: Control, what: String) -> bool:
	var t: RichTextLabel = desk._overlay_text
	var card: Rect2 = desk._overlay.get_global_rect()
	var ok: bool = desk._overlay.visible and t.get_content_height() <= t.size.y
	ok = ok and card.size.is_equal_approx(desk.OVERLAY_SIZE + Vector2(0.0, desk.DIRECTIVE_SLIP_H)) and Rect2(Vector2.ZERO, Vector2(1280, 720)).encloses(card)
	for b: Button in desk._overlay_buttons.get_children():
		ok = ok and card.encloses(b.get_global_rect())
	return _check_soft(ok, "%s (%d px font, %.0f px of %.0f, card %s)" % [what, t.get_theme_font_size("normal_font_size"), t.get_content_height(), t.size.y, card])


## A centred card at large text: its words need no scrolling, its buttons stay inside it, and it has not grown.
func _large_card_ok(desk: Control, what: String) -> bool:
	var t: RichTextLabel = desk._overlay_text
	# MIGRATED (Direction B1.2, 2026-12-23, logged): the summary has its own exact height (the clerk's pay and costs).
	var card: Vector2 = desk.OVERLAY_SIZE + Vector2(0.0, desk.SUMMARY_EXTRA_H if what == "summary" else 0.0)
	var ok: bool = desk._overlay.visible and t.get_content_height() <= t.size.y and desk._overlay.size.is_equal_approx(card)
	for b: Button in desk._overlay_buttons.get_children():
		ok = ok and desk._overlay.get_global_rect().encloses(b.get_global_rect())
	return _check_soft(ok, "large text: day %d %s (%d px font, %.0f px of %.0f, card %s)" % [desk.sim.day, what, t.get_theme_font_size("normal_font_size"), t.get_content_height(), t.size.y, desk._overlay.size])


## The settings note sits in the title line: right of the title's words, left of the window, above the file.
func _note_clear(desk: Control) -> bool:
	var r: Rect2 = desk._note.get_global_rect()
	var t: Label = desk._title
	var words_end: float = t.global_position.x + t.get_theme_font("font").get_string_size("COMFORT BUREAU  -  SHIFT 7", HORIZONTAL_ALIGNMENT_LEFT, -1, t.get_theme_font_size("font_size")).x
	return desk._note.visible and r.position.x > words_end and r.end.x < desk._window.get_global_rect().position.x and r.position.y >= 0.0 and r.end.y <= desk._file_slot.get_global_rect().position.y


## A sim on shift `day` begun with this much Board Favor (Direction B2.3b); nobody has left a note (Trust 1).
func _fast_run(day: int, favor := 9, s := 7) -> ShiftSim:
	var sim := ShiftSim.new(content, s)
	sim.day = day - 1
	sim.tracks["favor"] = favor
	sim.tracks["trust"] = 1
	sim.start_shift()
	return sim


## Direction B2.3b: Fast-track in the sim. Its threshold, first shift and hold (tracks.json) are pinned on purpose.
func _test_fast_sim() -> void:
	var f: Dictionary = content["tracks"]["fast"]
	check(int(f["favor_min"]) == 3 and int(f["first"]) == 3 and float(f["hold_seconds"]) == 3.0, "fast: from Favor 3, from shift 3, a file waits 3 s")
	check(not _fast_run(3, 2).fast_ready and _fast_run(3, 3).fast_ready and not _fast_run(2, 9).fast_ready and _fast_run(7, 10).fast_ready, "fast: on from its Favor and its shift, never before")
	var moved := content.duplicate(true)
	moved["tracks"]["fast"].merge({"favor_min": 0, "first": 1}, true)
	var early := ShiftSim.new(moved, 7)
	early.start_shift()
	check(early.fast_ready and not ShiftSim.new(content, 7).fast_ready, "fast: both numbers come from data; a new run starts without it")
	var words := " ".join(PackedStringArray([f["found"], f["lost"], f["rule"], f["soon"], f["line"], content["shifts"]["summary"]["files_fast"]]))
	check(RegEx.create_from_string("(?i)\\b(years?|life|lives|die[sd]?|dead|death|dying)\\b").search(words) == null, "fast: no word gives the reveal away")

	# Which files: exactly the rule-breakers nobody needs to read, and nothing at all without the perk.
	var ok := true
	var seen := {"fast": 0, "named": 0, "cameo": 0, "consent": 0, "first": 0, "note": 0}
	for s in 60:
		for day in range(3, SLICE_DAYS + 1):
			var sim := _fast_run(day, 9, s)
			var off := _fast_run(day, 2, s)
			if s % 2 == 0:  # nobody has invited this clerk: one file has a note behind it
				sim.tracks["trust"] = 0
				sim._fold_note()
			for i in sim.cases.size():
				var c: Dictionary = sim.cases[i]
				var breaks := Rules.correct_verdict(c, sim.shift["rules"]) == "deny"
				var why := "first" if i == 0 else "named" if c["named"] else "cameo" if String(c.get("cameo", "")) != "" else "consent" if c.get("consent", false) else "note" if str(c["id"]) == sim.note_case else ""
				ok = _check_soft(sim.fast_file(c) == (breaks and why == "") and not off.fast_file(off.cases[i]), "seed %d shift %d file %d (%s)" % [s, day, i + 1, why]) and ok
				if why != "" and (breaks or why == "consent"):
					seen[why] += 1
				seen["fast"] += 1 if sim.fast_file(c) else 0
	check(ok and seen.values().min() > 0, "fast: denies every other rule-breaker; never file 1, a named citizen, a cameo, a consent file or the folded note's (%s)" % seen)

	# The wait: its own length, twice that with a slow timer or none; it ends once, and never in an approval.
	for row: Array in [["normal", 3.0], ["x2", 6.0], ["off", 6.0]]:
		var sim := _fast_run(4)
		sim.timer_mode = row[0]
		var c: Dictionary = sim.cases.filter(sim.fast_file)[0]
		sim.open_file(c)
		var waits := sim.fast_open() and sim.fuse_burning() and sim.fuse_short() and sim.fuse_left() == 1.0 and not sim.tick_file(9999.0) and not sim.tick_fast(float(row[1]) - 0.1)
		check(waits and sim.tick_fast(0.2) and not sim.tick_fast(9999.0) and not sim.fuse_burning(), "fast: timer %s: a file waits %.0f s for the Board's hand" % row)
	var dead := _fast_run(4)
	dead.open_file(dead.cases.filter(dead.fast_file)[0])
	dead.scores["clock"] = 0.0
	check(not dead.tick_fast(9999.0), "fast: nothing is denied for a dead clerk")

	# What it does: a hand-made DENY in every score, track, audit and line, but no credit for a life it saved.
	var same := true
	var lives := 0
	for s in 40:
		var sim := _fast_run(6, 9, s)
		var hand := _fast_run(6, 9, s)
		for i in sim.cases.size():
			var c: Dictionary = sim.cases[i]
			if not sim.fast_file(c):
				continue
			var a := sim.decide(c, "deny", false, true)
			var b := hand.decide(hand.cases[i], "deny")
			lives += 1 if b["spared"] else 0
			same = _check_soft(a["fast"] and not a["spared"] and not a["cited"] and not b["fast"] and sim.scores == hand.scores and sim.tracks == hand.tracks, "seed %d file %d: scores and tracks" % [s, i + 1]) and same
			if not b["spared"]:
				same = _check_soft(sim.consequence_line(a) == hand.consequence_line(b), "seed %d file %d: its line" % [s, i + 1]) and same
			same = _check_soft(sim.auto_line(a).contains(String(c["name"])) and not sim.auto_line(a).contains("{") and hand.auto_line(b) == "", "seed %d file %d: the slip" % [s, i + 1]) and same
		var n := sim.history.size()
		same = _check_soft(sim.audit_pool().is_empty() and hand.audit_pool().size() == n, "seed %d: the inspector never asks the clerk for one" % s) and same
		var r: Dictionary = content["endings"]["recap"]
		if n > 0:
			same = _check_soft(sim.recap()[0].contains("denied: %d, %d by Fast-track." % [n, n]) and hand.recap()[0].contains("denied: %d." % n), "seed %d: nor does the record call it theirs (%s)" % [s, sim.recap()[0]]) and same
			sim.history[0]["verdict"] = "approve"
			sim.history[0].merge({"forged": true, "fast": false}, true)
			same = _check_soft(sim.recap()[0] == String(r["files_forged"]).replace("{approved}", "1").replace("{forged}", "1").replace("{denied}", str(n - 1) + (", %d by Fast-track" % (n - 1) if n > 1 else "")), "seed %d: beside a forgery too (%s)" % [s, sim.recap()[0]]) and same
			sim.history[0].merge({"verdict": "deny", "forged": false, "fast": true}, true)
		if n > 0:
			same = _check_soft(sim.shift_summary()[0].contains("Denied %d, %d by Fast-track" % [n, n]) and not hand.shift_summary()[0].contains("Fast-track"), "seed %d: the end card counts them" % s) and same
	check(same and lives > 0, "fast: a DENY like the clerk's own, but it never says the clerk saved someone (%d would have)" % lives)

	# The recap never says the clerk turned when the Board's hand denied first.
	var late: Dictionary = content["endings"]["recap"]["late_change"]
	for fast: bool in [false, true]:
		var sim := ShiftSim.new(content, 7)
		for d in range(1, int(late["approved_through"]) + 1):
			sim.history.append({"day": d, "verdict": "approve"})
		sim.history.append({"day": int(late["approved_through"]) + 1, "verdict": "deny", "fast": fast})
		sim.day = SLICE_DAYS
		sim.scores["planet"] = 999
		sim.flags["vents_opened"] = true
		if String(sim.ending()["id"]) == String(late["ending"]):
			check((sim.late_change_line() == "") == fast, "fast: 'your first DENY' is only ever the clerk's own (fast %s)" % fast)
		else:
			check(false, "fast: the recap check no longer reaches %s (%s)" % [late["ending"], sim.ending()["id"]])


## Direction B2.3b: Fast-track on the desk, at both text sizes, and what is left of the clerk's say.
func _test_desk_fast() -> void:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	root.add_child(frame)
	var desk: Control = load("res://scenes/main.tscn").instantiate()
	frame.add_child(desk)
	await process_frame
	desk.set_process(false)
	desk._title_screen.begin_button.pressed.emit()
	var f: Dictionary = content["tracks"]["fast"]
	var was_large: bool = GameSettings.large_text
	var open := func(day: int, favor: int) -> void:
		desk.sim = ShiftSim.new(content, 7)
		desk.sim.day = day - 1
		desk.sim.tracks["favor"] = favor
		desk.sim.tracks["trust"] = 1
		desk._show_intro()
		desk._begin_cases()
	# Stamps by hand until a fast file has landed.
	var to_fast := func() -> void:
		while desk.case_index < desk.sim.cases.size() and not desk.sim.fast_file(desk.sim.cases[desk.case_index]):
			desk._stamp("deny")
			desk._end_ageing()
		desk._card_tween.custom_step(5.0)
		desk._burn_fuse(0.0)
	open.call(3, 2)
	check(desk.shown_consequence() == "" and not desk._rules_text.get_parsed_text().contains(f["rule"]), "desk fast: nothing about it below its Favor")
	var fits := true
	for day in range(3, SLICE_DAYS + 1):
		open.call(day, 9)
		fits = _check_soft(desk.shown_consequence() == f["found"] and desk._rules_text.get_parsed_text().contains(f["rule"]), "shift %d: the desk says it is on" % day) and fits
		for step in 2:
			for large: bool in [false, true]:
				GameSettings.large_text = large
				desk._apply_settings()
				for i in 3:
					await process_frame
				var at := "shift %d, step %d, large %s" % [day, step, large]
				fits = _check_soft(desk._rules_text.get_content_height() <= desk._rules_text.size.y, at + ": rules (%.0f of %.0f px)" % [desk._rules_text.get_content_height(), desk._rules_text.size.y]) and fits
				for line: String in [f["found"], f["lost"]]:
					var px: float = desk._consequence.get_theme_font("font").get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, desk._consequence.get_theme_font_size("font_size")).x
					fits = _check_soft(px <= desk._consequence.size.x, at + ": one line (%.0f of %.0f px)" % [px, desk._consequence.size.x]) and fits
				fits = _check_soft(desk._citation_text.get_content_height() <= desk._citation_text.size.y and desk._citation.get_global_rect().end.y <= desk._citation_holder.get_global_rect().end.y + 0.5, at + ": slip (%.0f of %.0f px)" % [desk._citation_text.get_content_height(), desk._citation_text.size.y]) and fits
			if step == 0:
				to_fast.call()
				if desk.case_index >= desk.sim.cases.size():
					break
				for large: bool in [false, true]:
					GameSettings.large_text = large
					desk._apply_settings()
					desk._burn_fuse(0.0)
					await process_frame
					var w: Rect2 = Rect2(desk._fuse.words.position, desk._fuse.words.size)
					var number_w: float = desk._file_text.get_theme_font("normal_font").get_string_size(desk._file_text.get_parsed_text().get_slice("\n", 0), HORIZONTAL_ALIGNMENT_LEFT, -1, desk._file_text.get_theme_font_size("normal_font_size")).x
					fits = _check_soft(desk._fuse.words.visible and w.position.x > number_w + 8.0 and w.end.x <= desk._fuse.size.x + 0.5, "shift %d, large %s: the waiting file's words clear its number (%s, number %.0f px)" % [day, large, w, number_w]) and fits
				desk._burn_fuse(9999.0)
	GameSettings.large_text = was_large
	desk._apply_settings()
	check(fits, "desk fast: its lines fit the rules panel and the slip, both text sizes, shifts 3-7")

	desk.sim = ShiftSim.new(content, 7)
	desk.sim.day = 3
	desk.sim.tracks = {"favor": 9, "trust": 9, "suspicion": 0}
	desk._show_intro()
	desk._begin_cases()
	check(desk.shown_consequence() == content["tracks"]["forge"]["found"] and desk._rules_text.get_parsed_text().contains(f["rule"]), "desk fast: on the shift the forged stamp comes too, that line wins and the rules panel tells the rest")
	desk.sim.tracks = {"favor": 2, "trust": 9, "suspicion": 0}
	desk.sim.forge_ready = false
	desk._show_intro()
	desk._begin_cases()
	check(desk.shown_consequence() == f["lost"] and desk._forge.visible, "desk fast: but losing it is always said")
	# The Board's hand: announced on the file, stopped by a card and by the lost focus, then the one landing path.
	open.call(4, 9)
	to_fast.call()
	var at: int = desk.case_index
	var stamped: int = desk.sim.history.size()
	var who := String(desk.sim.cases[at]["name"])
	check(desk._fuse.visible and desk._fuse.words.visible and desk._fuse.words.text == f["soon"], "desk fast: the waiting file says what is coming")
	desk._overlay.visible = true
	desk._burn_fuse(9999.0)
	desk._overlay.visible = false
	desk._away = true
	desk._burn_fuse(9999.0)
	desk._away = false
	check(desk.sim.history.size() == stamped, "desk fast: it waits under a card and while the window has no focus")
	desk._burn_fuse(9999.0)
	var entry: Dictionary = desk.sim.history.back()
	check(desk.sim.history.size() == stamped + 1 and entry["fast"] and entry["verdict"] == "deny" and desk.case_index == at + 1 and desk._stamp_mark.text == desk.sim.stamp_mark("deny"), "desk fast: then the file is denied, by the stamp everybody uses")
	check(desk._citation.visible and desk._citation_text.get_parsed_text().contains(who) and desk._citation_text.get_parsed_text().contains("Rule: "), "desk fast: a slip names the citizen and the rule")
	desk.handle_key(KEY_A)
	check(desk.sim.history.size() == stamped + 1, "desk fast: a stamp key just too late does not hit the next, unread file")
	desk._burn_fuse(desk.LATE_STAMP + 0.01)
	check(desk.handle_key(KEY_D) and desk.sim.history.size() == stamped + 2, "desk fast: after a moment the stamps work again")

	# The clerk may be quicker, with any stamp.
	for key: Key in [KEY_A, KEY_D, KEY_F]:
		open.call(4, 9)
		desk.sim.forge_ready = true
		desk._forge.visible = true
		to_fast.call()
		stamped = desk.sim.history.size()
		desk._burn_fuse(1.0)
		desk.handle_key(key)
		desk._burn_fuse(9999.0)  # the next file has not landed: nothing left to deny
		entry = desk.sim.history.back()
		check(desk.sim.history.size() == stamped + 1 and not entry["fast"] and entry["cited"] == (key != KEY_D) and entry["forged"] == (key == KEY_F), "desk fast: %s beats the Board's hand" % OS.get_keycode_string(key))

	# The last file of a shift: the directive card, which covers the slip, says it too. Lost Favor takes the perk away.
	open.call(4, 9)
	to_fast.call()
	desk.sim.cases = desk.sim.cases.slice(0, desk.case_index + 1)
	desk._burn_fuse(9999.0)
	_last_beat(desk)
	check(desk._overlay.visible and desk._overlay_text.get_parsed_text().contains(desk.sim.auto_line(desk.sim.history.back())), "desk fast: the directive card repeats a last file's slip")
	desk.sim.tracks["favor"] = 2
	desk._show_intro()
	desk._begin_cases()
	check(desk.shown_consequence() == f["lost"] and not desk._rules_text.get_parsed_text().contains(f["rule"]), "desk fast: the desk says it is gone")
	open.call(4, 9)
	desk._start_over()
	check(not desk.sim.fast_ready and not desk._rules_text.get_parsed_text().contains(f["rule"]), "desk fast: Start over takes it away")

	# A clerk the Board adores who never stamps (Favor held at the top): fast files are denied, the run still ends.
	var fast := 0
	var guard := 0
	while not desk._ending_sky.visible and guard < 400:
		guard += 1
		desk.sim.tracks["favor"] = 10
		desk.sim.scores["clock"] = maxf(desk.sim.scores["clock"], 5.0)
		if desk._overlay.visible:
			desk.finish_typing()
			desk._burn_fuse(1.0)
			desk._answered_at = -9999.0
			desk.handle_key(KEY_1 if desk._overlay_buttons.get_child_count() > 1 else KEY_ENTER)
		elif desk._conclude_tween != null:
			desk._conclude_current()
		elif desk.case_index >= desk.sim.cases.size():
			_last_beat(desk)
		else:
			desk._card_tween.custom_step(5.0)
			desk._burn_fuse(9999.0)
			fast += 1 if desk.sim.history.back()["fast"] else 0
	check(desk._ending_sky.visible and desk.sim.day == SLICE_DAYS and fast > 3, "desk fast: a whole run on it reaches an ending (%d steps, %d denied)" % [guard, fast])
	await _settle()
	desk._heartbeat.stop()
	desk._stamp_sound.stop()
	frame.queue_free()
	await process_frame
