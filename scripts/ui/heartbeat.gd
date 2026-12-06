class_name Heartbeat
extends ToneVoice
## A synthesised heartbeat (no audio files): a few "lub-dub" beats on a ToneVoice. play(bpm) is
## ignored while a heartbeat is still sounding, so hovering back and forth over a price cannot
## stack beats. beat_samples() is pure for tests.

const LUB_HZ := 52.0
const DUB_HZ := 68.0
const LUB_DECAY := 0.11  ## seconds for the thump to fade
const DUB_DELAY := 0.26  ## share of one beat period between lub and dub
const DUB_GAIN := 0.7
const FLAT_FADE_IN := 0.01  ## seconds: no click as the flatline starts
const FLAT_FADE_OUT := 0.4  ## seconds: the flatline dies away instead of stopping dead

var plays := 0  ## test hook: how many heartbeats started
var flatlines := 0  ## test hook: how many flatlines started
var _flat := false  ## the sound playing is a flatline (the next stamp must not cut it)
var last_bpm := 0.0  ## test hook


func _init(volume_db := -4.0) -> void:
	super(volume_db)


func is_beating() -> bool:
	return is_sounding()


## Starts `beats` lub-dubs at `bpm`. Returns false (and does nothing) if bpm <= 0 or one is still sounding.
func play(bpm: float, beats: int) -> bool:
	if bpm <= 0.0 or beats <= 0 or is_beating():
		return false
	if not play_mono(beat_samples(MIX_RATE, bpm, beats)):
		return false
	plays += 1
	last_bpm = bpm
	return true


## The flatline when an approval spends a citizen's last years: cuts any beat still sounding and holds
## one tone of `hz` for `seconds` (data/calibration.json heartbeat.flatline_*). False for bad values.
func flatline(hz: float, seconds: float, gain: float) -> bool:
	stop()
	if not play_mono(flatline_samples(MIX_RATE, hz, seconds, gain)):
		return false
	_flat = true
	flatlines += 1
	return true


## True while a flatline is still sounding.
func is_flatlining() -> bool:
	return _flat and is_sounding()


func stop() -> void:
	_flat = false
	super()


func _finished(pushed: int, total: int) -> void:
	SmokeTrace.say("heartbeat done pushed %d of %d frames" % [pushed, total])


## Mono samples in [-1, 1] for `beats` heartbeats at `bpm`: per beat a low thump (lub) and a
## softer, higher one (dub), each a ToneVoice.add_tone. Silence fills the rest.
static func beat_samples(mix_rate: float, bpm: float, beats: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if bpm <= 0.0 or beats <= 0:
		return out
	var period := 60.0 / bpm
	out.resize(int(period * beats * mix_rate))
	out.fill(0.0)
	for b in beats:
		add_tone(out, mix_rate, int(b * period * mix_rate), LUB_HZ, 1.0, LUB_DECAY)
		add_tone(out, mix_rate, int((b * period + period * DUB_DELAY) * mix_rate), DUB_HZ, DUB_GAIN, LUB_DECAY)
	return out


## Mono samples for the flatline: a sine at `hz`, `gain` loud, held for `seconds` with a short fade in
## (no click) and a longer fade out at the end. Empty for hz, seconds or gain <= 0. Pure.
static func flatline_samples(mix_rate: float, hz: float, seconds: float, gain: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if hz <= 0.0 or seconds <= 0.0 or gain <= 0.0:
		return out
	var n := int(seconds * mix_rate)
	out.resize(n)
	var fade_in := int(FLAT_FADE_IN * mix_rate)
	var fade_out := int(minf(FLAT_FADE_OUT, seconds * 0.5) * mix_rate)
	for i in n:
		var env := 1.0
		if i < fade_in:
			env = float(i) / maxf(fade_in, 1)
		elif i > n - fade_out:
			env = float(n - i) / maxf(fade_out, 1)
		out[i] = clampf(sin(TAU * hz * i / mix_rate) * gain * env, -1.0, 1.0)
	return out
