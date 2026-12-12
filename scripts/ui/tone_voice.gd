class_name ToneVoice
extends Node
## Shared synth plumbing for the game's sounds (no audio files): one AudioStreamPlayer fed by one
## long-lived AudioStreamGenerator, topped up from _process, plus add_tone(), the one decaying-sine
## envelope every sound is built from. Heartbeat and StampSound extend this; their sample builders
## stay pure static functions so tests check samples, never real playback.

const MIX_RATE := 22050.0
const MAX_LAG := 1.0  ## seconds a lagging mixer may keep a finished sound feeding
## Seconds a headless process waits before quit() after its last stop(). The audio server frees a
## stopped generator playback on its own mix thread (within ~50 ms); a process that quits sooner
## reports it as "ObjectDB instance leaked" at exit. Only an exit-timing artefact: nothing
## builds up while the game runs (measured 2026-12-05: 6 stops, quit at once -> 6 leaked; 50 ms -> 0).
## If the leak check ever flakes on a slow machine, raise this value; never remove the check.
const EXIT_SETTLE_S := 0.25
## Shutdown hang root cause (2026-12-12, part 6): a stopped generator playback stays in the audio
## server's list and is mixed once more (fade-out) on the mix thread, and it reads its generator through
## a RAW pointer. Freeing the generator in that window is a use-after-free: a garbage mix_rate made the
## resampler's step 2^63 and the mix thread looped for hours (gdb: mix_offset 0x7f7b34bee3000000), so
## quit() hung joining it. So a voice leaving the tree hands its generator to a static holding list
## that keeps it for RETIRE_MS (dozens of mix periods) before letting go. Never free a generator sooner.
## Leftovers (a), 2026-12-12: RETIRE_MS is now the MINIMUM. A generator is let go only once RETIRE_MS has
## passed AND every playback it fed is gone (its weakref is null: the audio server dropped it after the last
## mix, measured ~35 ms headless). A playback that never goes keeps its generator held (drain()'s cap still
## bounds a quit): a held generator costs a few KB, a freed one too early crashes the mix thread. A playback
## that was never tracked (track_playback found none) leaves the old timer-only rule: RETIRE_MS alone.
const RETIRE_MS := 1000
static var _retired: Array[AudioStreamGenerator] = []
static var _retired_at := PackedInt64Array()  ## Time.get_ticks_msec() when each was retired
static var _retired_playbacks: Array[Array] = []  ## per entry: WeakRefs to the playbacks that read it
## Each generator carries the WeakRefs of the playbacks it fed as this meta (track_playback), so retire(gen)
## needs no second argument and every caller (voices, the suite's mixer probe) gets the same rule.
const PLAYBACKS_META := &"tone_voice_playbacks"
## Every live voice is in this group, so the game's quit path can silence them all (quit_safely).
## prepare_quit only finds voices IN the tree: add a voice to the tree before it plays.
const GROUP := &"tone_voices"
## Set by prepare_quit(): no new sound may start while the game waits out the mix window before quit.
static var quitting := false
## Tests only: when set, quit_safely calls this instead of tree.quit() (behaviour test of the desk's quit path).
static var quit_stub := Callable()

var _player: AudioStreamPlayer
var _gen: AudioStreamGenerator
var _frames := PackedVector2Array()  ## the current sound, stereo
var _pos := 0  ## next frame of _frames to push
var _left := 0.0  ## seconds until the current sound has finished
var _played := false  ## true once this voice has started a playback (only then can the mix thread read _gen)


func _init(volume_db := -4.0) -> void:
	_gen = AudioStreamGenerator.new()
	_gen.mix_rate = MIX_RATE
	_gen.buffer_length = 0.5  ## _process tops it up each frame
	_player = AudioStreamPlayer.new()
	_player.stream = _gen
	_player.volume_db = volume_db
	# Web builds default to sample playback, where a generator stays silent.
	_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(_player)
	add_to_group(GROUP)
	set_process(false)


func is_sounding() -> bool:
	return _left > 0.0


## Starts playing `mono` (samples in [-1, 1] at MIX_RATE). Returns false for an empty buffer.
## Callers decide whether a sound still playing blocks (heartbeat) or is cut short (stamp).
func play_mono(mono: PackedFloat32Array) -> bool:
	if mono.is_empty() or quitting:
		return false
	_frames.resize(mono.size())
	for i in mono.size():
		_frames[i] = Vector2(mono[i], mono[i])
	_pos = 0
	_left = mono.size() / MIX_RATE
	# Between sounds the generator runs dry (silence); stop() ends the playback, so restart it.
	if not _player.playing:
		_player.play()
		_played = true
		track_playback(_gen, _player)
	set_process(true)
	_feed()
	return true


## Cuts the current sound short.
func stop() -> void:
	_frames = PackedVector2Array()
	_pos = 0
	_left = 0.0
	set_process(false)
	# Stopping drops the queued samples; the next play starts a fresh, empty playback.
	# (clear_buffer() refuses while the playback is active and prints an engine ERROR.)
	if _player.playing:
		_player.stop()


## Stop before leaving the tree so the audio server lets go of the generator playback.
func _exit_tree() -> void:
	stop()
	_player.stop()
	_player.stream = null
	retire(_gen)


## Call right after `player.play()` on a player whose stream is `gen`: remembers that playback (weakly) on
## the generator, dropping the ones the audio server has already freed, so retire(gen) can wait for them.
static func track_playback(gen: AudioStreamGenerator, player: AudioStreamPlayer) -> void:
	var live: Array = []
	for ref: WeakRef in gen.get_meta(PLAYBACKS_META, []):
		if ref.get_ref() != null:
			live.append(ref)
	if player.has_stream_playback():
		live.append(weakref(player.get_stream_playback()))
	gen.set_meta(PLAYBACKS_META, live)


## Keeps `gen` alive for at least RETIRE_MS after its player stopped and until every playback it fed
## (track_playback) is freed (see RETIRE_MS), then lets it go. Anyone who frees an AudioStreamGenerator
## that has played goes through here. Entries that qualify drop on each call.
static func retire(gen: AudioStreamGenerator) -> void:
	var now := Time.get_ticks_msec()
	var i := 0
	while i < _retired.size():
		if now - _retired_at[i] >= RETIRE_MS and _all_freed(_retired_playbacks[i]):
			_retired.remove_at(i)
			_retired_at.remove_at(i)
			_retired_playbacks.remove_at(i)
		else:
			i += 1
	if gen != null:
		_retired.append(gen)
		_retired_at.append(now)
		_retired_playbacks.append((gen.get_meta(PLAYBACKS_META, []) as Array).duplicate())


static func _all_freed(playbacks: Array) -> bool:
	for ref: WeakRef in playbacks:
		if ref.get_ref() != null:
			return false
	return true


## Generators still held (tests).
static func retired_count() -> int:
	return _retired.size()


## Headless processes call this before quit(): waits (cap `max_s`) until every retired generator is
## released, so none is freed by the engine's own teardown while its playback may still be mixed.
static func drain(tree: SceneTree, max_s := 3.0) -> void:
	var start := Time.get_ticks_msec()
	retire(null)
	while not _retired.is_empty() and Time.get_ticks_msec() - start < int(max_s * 1000.0):
		await tree.process_frame
		retire(null)


## The game's quit path (Quit button, window close; follow-up 2026-12-12): engine teardown frees every
## generator still held by a voice in the tree, so first stop every voice, mark its generator retired NOW
## (the voice still holds it too) and wait until RETIRE_MS has passed since the last stop. After this no
## playback the mix thread may still read is younger than RETIRE_MS when teardown frees its generator.
## No new sound starts meanwhile (play_mono refuses while `quitting`). The caller quits afterwards.
static func prepare_quit(tree: SceneTree, max_s := 3.0) -> void:
	quitting = true
	for node in tree.get_nodes_in_group(GROUP):
		var voice := node as ToneVoice
		if voice != null:
			voice.silence_for_quit()
	await drain(tree, max_s)


## Stops this voice and, if it ever played, retires its generator now (it keeps holding it too), so
## prepare_quit waits RETIRE_MS from this moment. A generator that never played has no playback to fear.
func silence_for_quit() -> void:
	stop()
	if _played:
		retire(_gen)


## prepare_quit(), then quit. Calling it again while it waits does nothing.
static func quit_safely(tree: SceneTree) -> void:
	if quitting:
		return
	await prepare_quit(tree)
	if quit_stub.is_valid():
		quit_stub.call()
	else:
		tree.quit()


func _process(delta: float) -> void:
	_feed()
	_left -= delta
	# Keep feeding past the nominal end while the mixer lags (no-thread web mixes on the main
	# thread, so a stall would otherwise cut the tail), up to MAX_LAG seconds.
	if _left <= 0.0 and (_pos >= _frames.size() or _left < -MAX_LAG):
		_finished(_pos, _frames.size())
		_left = 0.0
		_frames = PackedVector2Array()
		set_process(false)


## Called once when a sound has played out. pushed < total means the audio server never pulled
## the samples (e.g. no AudioContext). Subclasses print their own smoke trace here.
func _finished(_pushed: int, _total: int) -> void:
	pass


func _feed() -> void:
	if _pos >= _frames.size() or not _player.playing:
		return
	var pb := _player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var n := mini(pb.get_frames_available(), _frames.size() - _pos)
	if n > 0:
		pb.push_buffer(_frames.slice(_pos, _pos + n))
		_pos += n


## Mixes one tone into `out` from frame `start`: a sine at `hz` under an exponential decay of
## `decay` seconds, `gain` at its peak, lasting 4 * decay. Clamped to [-1, 1]; past the end is dropped.
static func add_tone(out: PackedFloat32Array, mix_rate: float, start: int, hz: float, gain: float, decay: float) -> void:
	var length := int(decay * 4.0 * mix_rate)
	for i in length:
		var j := start + i
		if j >= out.size():
			break
		var t := i / mix_rate
		out[j] = clampf(out[j] + gain * exp(-t / decay) * sin(TAU * hz * t), -1.0, 1.0)
