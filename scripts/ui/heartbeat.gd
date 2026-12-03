class_name Heartbeat
extends Node
## A synthesised heartbeat (no audio files): a few "lub-dub" beats pushed into an
## AudioStreamGenerator. play(bpm) is ignored while a heartbeat is still sounding, so hovering
## back and forth over a price cannot stack beats. beat_samples() is pure for tests.

const MIX_RATE := 22050.0
const LUB_HZ := 52.0
const DUB_HZ := 68.0
const LUB_DECAY := 0.11  ## seconds for the thump to fade
const DUB_DELAY := 0.26  ## share of one beat period between lub and dub
const DUB_GAIN := 0.7
const MAX_LAG := 1.0  ## seconds a lagging mixer may keep a finished heartbeat feeding

var plays := 0  ## test hook: how many heartbeats started
var last_bpm := 0.0  ## test hook
var _player: AudioStreamPlayer
var _gen: AudioStreamGenerator
var _frames := PackedVector2Array()  ## the current heartbeat, stereo
var _pos := 0  ## next frame of _frames to push
var _left := 0.0  ## seconds until the current heartbeat has finished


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
	set_process(false)


func is_beating() -> bool:
	return _left > 0.0


## Starts `beats` lub-dubs at `bpm`. Returns false (and does nothing) if bpm <= 0 or one is still sounding.
func play(bpm: float, beats: int) -> bool:
	if bpm <= 0.0 or beats <= 0 or is_beating():
		return false
	var mono := beat_samples(MIX_RATE, bpm, beats)
	_frames.resize(mono.size())
	for i in mono.size():
		_frames[i] = Vector2(mono[i], mono[i])
	_pos = 0
	_left = mono.size() / MIX_RATE
	plays += 1
	last_bpm = bpm
	# Between heartbeats the generator runs dry (silence); stop() ends the playback, so restart it.
	if not _player.playing:
		_player.play()
	set_process(true)
	_feed()
	return true


## Cuts the current heartbeat short (a new file, an overlay, a new run).
func stop() -> void:
	_frames = PackedVector2Array()
	_pos = 0
	_left = 0.0
	set_process(false)
	# Stopping drops the queued samples; the next play() starts a fresh, empty playback.
	# (clear_buffer() refuses while the playback is active and prints an engine ERROR.)
	if _player.playing:
		_player.stop()


## Stop before leaving the tree so the audio server lets go of the generator playback.
func _exit_tree() -> void:
	stop()
	_player.stop()
	_player.stream = null


func _process(delta: float) -> void:
	_feed()
	_left -= delta
	# Keep feeding past the nominal end while the mixer lags (no-thread web mixes on the main
	# thread, so a stall would otherwise cut the last beat), up to MAX_LAG seconds.
	if _left <= 0.0 and (_pos >= _frames.size() or _left < -MAX_LAG):
		# pushed < total means the audio server never pulled the samples (e.g. no AudioContext).
		SmokeTrace.say("heartbeat done pushed %d of %d frames" % [_pos, _frames.size()])
		_left = 0.0
		_frames = PackedVector2Array()
		set_process(false)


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


## Mono samples in [-1, 1] for `beats` heartbeats at `bpm`: per beat a low thump (lub) and a
## softer, higher one (dub), each a sine under a fast exponential decay. Silence fills the rest.
static func beat_samples(mix_rate: float, bpm: float, beats: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if bpm <= 0.0 or beats <= 0:
		return out
	var period := 60.0 / bpm
	out.resize(int(period * beats * mix_rate))
	out.fill(0.0)
	var thump := int(LUB_DECAY * 4.0 * mix_rate)
	for b in beats:
		for part in 2:
			var start := int((b * period + (period * DUB_DELAY if part == 1 else 0.0)) * mix_rate)
			var hz := DUB_HZ if part == 1 else LUB_HZ
			var gain := DUB_GAIN if part == 1 else 1.0
			for i in thump:
				var j := start + i
				if j >= out.size():
					break
				var t := i / mix_rate
				out[j] = clampf(out[j] + gain * exp(-t / LUB_DECAY) * sin(TAU * hz * t), -1.0, 1.0)
	return out
