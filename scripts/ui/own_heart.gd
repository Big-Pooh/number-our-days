class_name OwnHeart
extends LoungeMusic
## The clerk's own heartbeat (Direction B1.2): one lub-dub after another under the whole run, quicker and louder as
## their clock runs down (ShiftSim.own_heart via follow()). The loop is LoungeMusic's, one beat per round, so a new
## tempo is heard within a beat. It falls silent while the citizen's heartbeat sounds (a price, a flatline): two hearts
## at once cannot be told apart. DECISION: it goes on under the robot interlude, where the lounge music sinks: the one
## exception to "Outside the dome: silence" (Direction B: "a heartbeat you hear all the time").

const FADE_OUT := 0.02  ## seconds: a quick beat cuts the dub's tail, so its end is faded (no click)
const HUSH_DB := -80.0

static var _beats: Dictionary[int, PackedVector2Array] = {}  ## snapped bpm -> one beat (a run uses ~40 tempos at most)
var _citizen: Heartbeat
var _last_traced := 0


func _init(citizen: Heartbeat) -> void:
	super()
	_citizen = citizen


## Takes the tempo and volume for the clock as it is now ({} = no data: silence).
func follow(heart: Dictionary) -> void:
	bpm = float(heart.get("bpm", 0.0))
	base_db = float(heart.get("db", HUSH_DB))
	_player.volume_db = _level()


func _level() -> float:
	return HUSH_DB if _citizen.is_sounding() else base_db


func _process(delta: float) -> void:
	_player.volume_db = _level()
	super(delta)


func _build(whole_bpm: int) -> PackedVector2Array:
	if not _beats.has(whole_bpm):
		_beats[whole_bpm] = beat_frames(whole_bpm)
	return _beats[whole_bpm]


func _queued(whole_bpm: int) -> void:
	if whole_bpm != _last_traced:
		_last_traced = whole_bpm
		SmokeTrace.say("own heart bpm %d" % whole_bpm)


## One beat at whole_bpm as stereo frames, its end faded to nothing. Empty for whole_bpm <= 0. Pure.
static func beat_frames(whole_bpm: int) -> PackedVector2Array:
	var mono := Heartbeat.beat_samples(MIX_RATE, whole_bpm, 1)
	var out := PackedVector2Array()
	out.resize(mono.size())
	var fade := FADE_OUT * MIX_RATE
	for i in mono.size():
		var v := mono[i] * minf((mono.size() - 1 - i) / fade, 1.0)
		out[i] = Vector2(v, v)
	return out
