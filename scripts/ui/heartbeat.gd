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

var plays := 0  ## test hook: how many heartbeats started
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
