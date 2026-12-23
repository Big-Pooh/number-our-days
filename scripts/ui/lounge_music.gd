class_name LoungeMusic
extends ToneVoice
## The lounge loop under every shift (Tempo music item, 2026-12-13): a synthesised two-bar phrase (no audio
## files) of a soft bass, two swung electric-piano chords and a rim tick per beat, played over and over.
## The one variable is `bpm`: the desk sets it from ShiftSim.tempo_bpm() (70 on a fresh run, rising as the
## clerk's clock and the citizens' years fall); the loop picks it up at its next phrase, so it never jumps
## mid-bar. A desk node like the heartbeat, not an autoload (project.godot is protected; the desk owns every
## sound). phrase_samples() is pure for tests. The loop plays at BPM_STEP steps and keeps CACHE_MAX phrases built.
## Known (QA 12-13, cosmetic): the seam fold puts a phrase's own tail on its start, so the first phrase after a
## start or a tempo change opens with a faint chord tail that was never struck.

const BEATS := 8  ## two bars of 4/4
const MIN_BPM := 30
const MAX_BPM := 240
const SWING := 0.66  ## the chord stabs land on the swung "and" of beats 2 and 4
const BPM_STEP := 2  ## the loop plays at whole multiples of this (fewer phrases to build: web hitch, cache size)
const CACHE_MAX := 3  ## phrases kept built (the one playing, the last one, the next one)
const DUCK_DB := -40.0  ## volume while the robot interlude is up (Panel polish 12-13 run 2): nearly gone, never stopped
const DUCK_FALL_S := 1.2  ## the music sinks slowly as the outside opens...
const DUCK_RISE_S := 0.3  ## ...and comes back audibly faster at the next shift (designer: the dome's music returns)
const STABS: Array[int] = [1, 3]  ## beats (0-based) whose swung "and" gets a chord
const TAIL_S := 1.2  ## seconds a note may ring past the phrase end; folded back onto its start (seamless loop)
const BASS_GAIN := 0.3
const BASS_DECAY := 0.3
const KEY_GAIN := 0.09
const KEY_DECAY := 0.22
const TICK_HZ := 2400.0
const TICK_GAIN := 0.03
const TICK_DECAY := 0.015
## Bar 1: Dm9 without its root over D then A; bar 2: G13 shell over G then D. The bass sits near 100 Hz,
## well above the heartbeat's lub (Heartbeat.LUB_HZ 52 Hz), so the music never reads as a pulse.
const BASS_HZ: Array[float] = [146.83, 110.0, 98.0, 146.83]  ## beats 1 and 3 of each bar
const CHORDS := [
	[174.61, 220.0, 261.63, 329.63],
	[174.61, 246.94, 329.63],
]

var bpm := 0.0  ## the one variable: the desk sets it; the next phrase plays at it
var looping := false
var phrases := 0  ## test hook: phrases queued
var phrase_bpm := 0  ## test hook: the whole BPM of the phrase last queued
var ducked := false  ## true while duck(true) holds the volume down
var base_db := -16.0  ## the volume the loop plays at when not ducked (from data, set in _init)
var _duck_tween: Tween
static var _cache: Dictionary[int, PackedVector2Array] = {}  ## snapped bpm -> frames, at most CACHE_MAX


func _init(volume_db := -16.0) -> void:
	super(volume_db)
	base_db = volume_db


## Ducks the loop to DUCK_DB (on) or brings it back to base_db (off) with a short volume tween. It never stops
## or starts the loop: the phrase keeps its place, so the music is simply there again (DESIGN "Outside the dome:
## silence"). Repeating the same call does nothing. Outside the tree the volume is set at once.
func duck(on: bool) -> void:
	if on == ducked:
		return
	ducked = on
	_kill_duck()
	var to := DUCK_DB if on else base_db
	if not is_inside_tree():
		_player.volume_db = to
		return
	_duck_tween = create_tween()
	_duck_tween.tween_property(_player, "volume_db", to, DUCK_FALL_S if on else DUCK_RISE_S)


## The player's volume right now (test hook).
func volume_db() -> float:
	return _player.volume_db


func _kill_duck() -> void:
	if _duck_tween:
		_duck_tween.kill()
		_duck_tween = null


## Starts the loop at the current `bpm` (does nothing if it already runs). False when it cannot start
## (bpm out of range, or the game is quitting).
func start_loop() -> bool:
	if looping:
		return true
	if quitting:
		return false
	looping = true
	if not _queue_phrase():
		looping = false
	return looping


## Ends the loop at once (ending card, quit). stop() does the same, so ToneVoice's quit path ends it too.
## It also kills a running duck and puts the volume back to base_db, so a later start_loop() is never silent.
func stop() -> void:
	looping = false
	_kill_duck()
	ducked = false
	super()
	_player.volume_db = base_db  # after the stop, so no last chunk jumps from DUCK_DB to full volume (QA 12-14)


func _process(delta: float) -> void:
	# Every frame of the phrase is in the generator (half a second ahead): queue the next one now, seamless.
	if looping and _pos >= _frames.size():
		if quitting or not _queue_phrase():
			looping = false
	super(delta)
	# ToneVoice ends a sound the mixer stopped pulling for MAX_LAG (web tab hidden, long stall): start afresh
	# rather than leave `looping` set on a dead voice, which would keep the run silent (QA + code review 12-13).
	if looping and not is_processing():
		_left = 0.0
		if quitting or not _queue_phrase():
			looping = false


func _queue_phrase() -> bool:
	var b := snap_bpm(bpm)
	var frames := _build(b)
	if frames.is_empty():
		return false
	_frames = frames
	_pos = 0
	_left = maxf(_left, 0.0) + frames.size() / MIX_RATE
	if not _player.playing:
		_player.play()
		_played = true
		track_playback(_gen, _player)
	set_process(true)
	_feed()
	phrases += 1
	phrase_bpm = b
	_queued(b)
	return true


## What one round of the loop plays, and its smoke trace: OwnHeart loops a heartbeat instead.
func _build(whole_bpm: int) -> PackedVector2Array:
	return phrase_frames(whole_bpm)


func _queued(whole_bpm: int) -> void:
	SmokeTrace.say("lounge phrase bpm %d" % whole_bpm)


## `p_bpm` rounded to the nearest multiple of BPM_STEP (the tempo the loop actually plays). Pure.
static func snap_bpm(p_bpm: float) -> int:
	return BPM_STEP * roundi(p_bpm / BPM_STEP)


## The phrase at `whole_bpm` as stereo frames, built once per BPM. Empty out of [MIN_BPM, MAX_BPM].
static func phrase_frames(whole_bpm: int) -> PackedVector2Array:
	if _cache.has(whole_bpm):
		return _cache[whole_bpm]
	var mono := phrase_samples(MIX_RATE, whole_bpm)
	var frames := PackedVector2Array()
	frames.resize(mono.size())
	for i in mono.size():
		frames[i] = Vector2(mono[i], mono[i])
	if not frames.is_empty():
		while _cache.size() >= CACHE_MAX:
			_cache.erase(_cache.keys()[0])  # oldest first (insertion order)
		_cache[whole_bpm] = frames
	return frames


## Phrase length in frames at `p_bpm`: BEATS beats. 0 out of [MIN_BPM, MAX_BPM]. Pure.
static func phrase_length(mix_rate: float, p_bpm: float) -> int:
	if p_bpm < MIN_BPM or p_bpm > MAX_BPM:
		return 0
	return roundi(BEATS * 60.0 / p_bpm * mix_rate)


## Mono samples in [-1, 1] for one phrase at `p_bpm`, exactly phrase_length() long. A note that rings past
## the end is folded back onto the start, so the phrase repeated back to back has no seam. Empty out of range.
## Pure and deterministic (no randomness).
static func phrase_samples(mix_rate: float, p_bpm: float) -> PackedFloat32Array:
	var n := phrase_length(mix_rate, p_bpm)
	var out := PackedFloat32Array()
	if n <= 0:
		return out
	var tail := int(TAIL_S * mix_rate)
	var buf := PackedFloat32Array()
	buf.resize(n + tail)
	buf.fill(0.0)
	var beat := 60.0 / p_bpm
	for b in BEATS:
		add_tone(buf, mix_rate, int(b * beat * mix_rate), TICK_HZ, TICK_GAIN, TICK_DECAY)
	for bar in 2:
		var bar_at := bar * 4 * beat
		add_tone(buf, mix_rate, int(bar_at * mix_rate), BASS_HZ[bar * 2], BASS_GAIN, BASS_DECAY)
		add_tone(buf, mix_rate, int((bar_at + 2 * beat) * mix_rate), BASS_HZ[bar * 2 + 1], BASS_GAIN, BASS_DECAY)
		for stab in STABS:
			var at := int((bar_at + (stab + SWING) * beat) * mix_rate)
			for hz in CHORDS[bar]:
				add_tone(buf, mix_rate, at, hz, KEY_GAIN, KEY_DECAY)
	out = buf.slice(0, n)
	for i in tail:
		out[i % n] = clampf(out[i % n] + buf[n + i], -1.0, 1.0)
	return out
