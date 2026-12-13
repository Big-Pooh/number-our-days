class_name StampSound
extends ToneVoice
## The stamp you hear (no audio files): a low rubber-stamp thunk on every stamp, and on an approval
## the dome jingle, soft bells ringing over it: the first note (chime_hz) and, when the desk passes them,
## the rest of the jingle falling after it. Shift by shift the jingle's lowest (last) note turns from a
## bell into a heartbeat's lub-dub (heart 0..1, heart_blend()). Every approval is the same length,
## so fast stamping never stacks: a new stamp cuts the last one short. The *_samples() are pure for tests.

const THUNK_HZ := 82.0
const THUNK_OVERTONE := 2.3  ## an off-octave partial makes it read as wood and rubber, not a tone
const THUNK_DECAY := 0.035  ## seconds: short, so it reads as a hit
const THUNK_GAIN := 0.8
const OVERTONE_GAIN := 0.35
const CHIME_DELAY := 0.06  ## seconds after the thunk, so the hit lands first
const CHIME_DECAY := 0.3
const CHIME_GAIN := 0.32
const CHIME_PARTIAL_GAIN := 0.08  ## a quiet octave above for a bell edge
const JINGLE_STEP := 0.09  ## seconds between jingle notes
const JINGLE_DECAY := 0.2  ## later notes ring shorter, so every note dies away inside the approval's length
const JINGLE_GAIN := 0.24
const HEART_GAIN := 0.6  ## the lub at full heart (the dub follows at Heartbeat.DUB_GAIN of it)
const HEART_DUB_S := 0.15  ## seconds from lub to dub inside the jingle

var plays := 0  ## test hook: how many stamp sounds started
var last_verdict := ""  ## test hook
var last_chime_hz := 0.0  ## test hook: the chime asked for by the last stamp (0 = none)
var last_jingle := PackedFloat32Array()  ## test hook: the notes after the chime the last stamp rang
var last_heart := 0.0  ## test hook: how far the last stamp's low note had turned into a heartbeat


func _init(volume_db := -8.0) -> void:
	super(volume_db)


## Thunk for any verdict; approve adds the chime at `chime_hz` (0 = no chime, and then no jingle either),
## then the `jingle` notes, the last one `heart` of the way to a heartbeat. Cuts any sound still playing.
func play_stamp(verdict: String, chime_hz: float, jingle := PackedFloat32Array(), heart := 0.0) -> bool:
	stop()
	if not play_mono(jingle_samples(MIX_RATE, verdict, chime_hz, jingle, heart)):
		return false
	plays += 1
	last_verdict = verdict
	last_chime_hz = chime_hz
	var rings := verdict == "approve" and chime_hz > 0.0 and not jingle.is_empty()
	last_jingle = jingle if rings else PackedFloat32Array()
	last_heart = clampf(heart, 0.0, 1.0) if rings else 0.0
	return true


## How far the jingle's low note has turned into a heartbeat on `day`: 0 on day 1, 1 from `full_day`
## on, linear between (data/shifts.json stamp_sound.heart_full_day). full_day <= 1 = never.
static func heart_blend(day: int, full_day: int) -> float:
	if full_day <= 1:
		return 0.0
	return clampf(float(day - 1) / float(full_day - 1), 0.0, 1.0)


func _finished(pushed: int, total: int) -> void:
	SmokeTrace.say("stamp done pushed %d of %d frames" % [pushed, total])


## Mono samples in [-1, 1]: the thunk, then for "approve" (and chime_hz > 0) the chime note.
## Any verdict other than approve/deny gives no samples. The one-note jingle.
static func stamp_samples(mix_rate: float, verdict: String, chime_hz: float) -> PackedFloat32Array:
	return jingle_samples(mix_rate, verdict, chime_hz, PackedFloat32Array(), 0.0)


## stamp_samples() plus, on an approval with a chime, the `jingle` notes every JINGLE_STEP after it.
## The last jingle note is a bell at (1 - heart) and a heartbeat lub-dub (Heartbeat.LUB_HZ/DUB_HZ)
## at heart. Same length as the one-note approval whatever the notes, so one sound never outgrows another.
static func jingle_samples(mix_rate: float, verdict: String, chime_hz: float, jingle: PackedFloat32Array, heart: float) -> PackedFloat32Array:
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
		var h := clampf(heart, 0.0, 1.0)
		for k in jingle.size():
			var hz := jingle[k]
			var start := int((CHIME_DELAY + JINGLE_STEP * (k + 1)) * mix_rate)
			var bell := 1.0 - h if k == jingle.size() - 1 else 1.0
			if hz > 0.0 and bell > 0.0:
				add_tone(out, mix_rate, start, hz, JINGLE_GAIN * bell, JINGLE_DECAY)
			if k == jingle.size() - 1 and h > 0.0:
				add_tone(out, mix_rate, start, Heartbeat.LUB_HZ, HEART_GAIN * h, Heartbeat.LUB_DECAY)
				add_tone(out, mix_rate, start + int(HEART_DUB_S * mix_rate), Heartbeat.DUB_HZ, HEART_GAIN * h * Heartbeat.DUB_GAIN, Heartbeat.LUB_DECAY)
	return out
