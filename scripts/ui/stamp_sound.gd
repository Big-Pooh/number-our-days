class_name StampSound
extends ToneVoice
## The stamp you hear (no audio files): a low rubber-stamp thunk on every stamp, and on an approval
## the first note of the dome jingle, a soft bell ringing over it. A new stamp cuts the last one
## short, so fast stamping never stacks. stamp_samples() is pure for tests.

const THUNK_HZ := 82.0
const THUNK_OVERTONE := 2.3  ## an off-octave partial makes it read as wood and rubber, not a tone
const THUNK_DECAY := 0.035  ## seconds: short, so it reads as a hit
const THUNK_GAIN := 0.8
const OVERTONE_GAIN := 0.35
const CHIME_DELAY := 0.06  ## seconds after the thunk, so the hit lands first
const CHIME_DECAY := 0.3
const CHIME_GAIN := 0.32
const CHIME_PARTIAL_GAIN := 0.08  ## a quiet octave above for a bell edge

var plays := 0  ## test hook: how many stamp sounds started
var last_verdict := ""  ## test hook
var last_chime_hz := 0.0  ## test hook: the chime asked for by the last stamp (0 = none)


func _init(volume_db := -8.0) -> void:
	super(volume_db)


## Thunk for any verdict; approve adds the chime at `chime_hz` (0 = no chime). Cuts any sound still playing.
func play_stamp(verdict: String, chime_hz: float) -> bool:
	stop()
	if not play_mono(stamp_samples(MIX_RATE, verdict, chime_hz)):
		return false
	plays += 1
	last_verdict = verdict
	last_chime_hz = chime_hz
	return true


func _finished(pushed: int, total: int) -> void:
	SmokeTrace.say("stamp done pushed %d of %d frames" % [pushed, total])


## Mono samples in [-1, 1]: the thunk, then for "approve" (and chime_hz > 0) the chime note.
## Any verdict other than approve/deny gives no samples.
static func stamp_samples(mix_rate: float, verdict: String, chime_hz: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if verdict != "approve" and verdict != "deny":
		return out
	var chime := verdict == "approve" and chime_hz > 0.0
	var seconds := (CHIME_DELAY + CHIME_DECAY * 4.0) if chime else THUNK_DECAY * 4.0
	out.resize(int(seconds * mix_rate))
	out.fill(0.0)
	add_tone(out, mix_rate, 0, THUNK_HZ, THUNK_GAIN, THUNK_DECAY)
	add_tone(out, mix_rate, 0, THUNK_HZ * THUNK_OVERTONE, OVERTONE_GAIN, THUNK_DECAY)
	if chime:
		var at := int(CHIME_DELAY * mix_rate)
		add_tone(out, mix_rate, at, chime_hz, CHIME_GAIN, CHIME_DECAY)
		add_tone(out, mix_rate, at, chime_hz * 2.0, CHIME_PARTIAL_GAIN, CHIME_DECAY * 0.5)
	return out
