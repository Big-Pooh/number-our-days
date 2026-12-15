class_name Interlude
extends Control
## The wordless interlude between shifts (backlog "Wordless robot interlude between shifts"): while the
## end-of-shift card is up, the dimmed desk behind it gives way to the outside of the dome, where a small
## robot rolls in along the bottom of the screen and sweeps the grey surface, then rests. Shapes only, no
## words, no assets. Its scene changes with Planet: the sky is the Glass's own sky colour at sim.smog()
## (EndingSky.sky_colour), the ground darkens with it, the robot finds more dust heaps the dirtier the air,
## and with clean air a seedling waits where it stops.
## DECISION (2026-12-13): it plays BEHIND the summary card, not as its own screen, so it costs no key press
## and Enter on the summary still starts the next shift at once (a protected keyboard check pins that, and
## playtest #1 found shifts 2-4 slow already). "Skippable" = Next shift at any time ends it.
## The robot is the game's own robot: a tray on two wheels, here with a broom. Keep it abstract (same rule as
## the ending emblem): never a body, a face or eyes, never treads.
## Timings in data/shifts.json "interlude"; seconds <= 0 turns it off. Progress is a 0..1 property a Tween
## drives, so tests can set it. Test hooks: is_open, progress, smog, heap_count(), heap_x(), heap_left(),
## robot_x(), shows_seedling(), scene_shapes().

const GROUND_Y := 0.86  ## the horizon, as a fraction of the height: below the centred summary card
const ROBOT_FROM := 0.04  ## the robot starts on screen at the left (a quick reader still sees it, code review 12-13)...
const ROBOT_TO := 0.82  ## ...and stops here, right of the last heap (the seedling sits just beyond it)
const SEEDLING_X := 0.9
const SEEDLING_BELOW := 0.35  ## smog under this: a seedling stands on the ground
const GROUND_CLEAN := Color("#a7a196")
const DUST := Color("#4a463e")
const INK := GameSkin.INK
const LEAF := GameSkin.EMBLEM_LEAF
const BROOM_SWINGS := 1.5  ## broom strokes per second
const MIN_DRAW_AREA := 0.25  ## px²: shapes smaller than this are not drawn (seen with start 0.35: a near-swept heap)
const START_MAX := 0.9  ## data "start" is clamped to this, so the robot always has some way left to sweep

var is_open := false
var seconds := 22.0
var start := 0.0  ## where the robot is when the card opens (0 = far left, data "start"; Panel polish 12-13 (c))
var heaps_min := 2
var heaps_max := 8
var smog := 0.0
var smog_col := GameSkin.SMOG
var progress := 0.0:
	set(v):
		progress = clampf(v, 0.0, 1.0)
		queue_redraw()
## Reduced motion: the scene is a still picture at `start` (same sky, heaps and robot); set while open, it stops there.
var still := false:
	set(v):
		if v == still:
			return
		still = v
		if is_open:
			_sweep()
var _tween: Tween


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE  # the card over it takes the clicks
	visible = false


## Reads data/shifts.json "interlude" (missing keys keep the defaults).
func setup(cfg: Dictionary) -> void:
	seconds = float(cfg.get("seconds", seconds))
	heaps_min = maxi(0, int(cfg.get("heaps_min", heaps_min)))
	heaps_max = maxi(heaps_min, int(cfg.get("heaps_max", heaps_max)))
	start = clampf(float(cfg.get("start", start)), 0.0, START_MAX)


## seconds <= 0 in data = no interlude at all.
func enabled() -> bool:
	return seconds > 0.0


## Starts the scene at `start` (fixed, no randomness) at this smog and sweeps on to the end over the rest of
## `seconds` (seconds * (1 - start)), the same pace as from the left; does nothing when data turned it off.
func open(s: float) -> void:
	if not enabled():
		return
	smog = clampf(s, 0.0, 1.0)
	progress = start
	is_open = true
	visible = true
	_sweep()


## Sweeps on from where the robot is to the end, at the scene's pace; stands where it is while `still`.
func _sweep() -> void:
	if _tween:
		_tween.kill()
		_tween = null
	if still or progress >= 1.0:
		return
	_tween = create_tween()
	_tween.tween_property(self, "progress", 1.0, seconds * (1.0 - progress))  # then the robot rests by the seedling (or the dust)


func close() -> void:
	if _tween:
		_tween.kill()
		_tween = null
	is_open = false
	visible = false


# ---------- The scene (pure helpers, unit space 0..1) ----------

func heap_count() -> int:
	return heaps_min + roundi(smog * (heaps_max - heaps_min))


## Heaps sit evenly between 0.08 and 0.74 (all left of where the robot stops).
func heap_x(i: int) -> float:
	var n := heap_count()
	return 0.08 + 0.66 * (float(i) + 0.5) / float(maxi(n, 1))


func robot_x() -> float:
	return lerpf(ROBOT_FROM, ROBOT_TO, progress)


## How much of heap i is left (1 = untouched, 0 = swept): it goes as the broom, trailing the robot, passes it.
func heap_left(i: int) -> float:
	var broom := robot_x() - 0.06
	return clampf((heap_x(i) + 0.02 - broom) / 0.04, 0.0, 1.0)


func shows_seedling() -> bool:
	return smog < SEEDLING_BELOW


func ground_colour() -> Color:
	return GROUND_CLEAN.lerp(DUST, smog * 0.6)


## Everything drawn, as {name, points (pixels), color}. Pure given size, progress and smog.
func scene_shapes() -> Array[Dictionary]:
	var w := size.x
	var h := size.y
	var gy := h * GROUND_Y
	var out: Array[Dictionary] = []
	out.append({"name": "sky", "points": _rect(0, 0, w, gy), "color": EndingSky.sky_colour(smog, smog_col)})
	out.append({"name": "ground", "points": _rect(0, gy, w, h), "color": ground_colour()})
	var u := minf(w, h) * 0.06  # the robot's scale
	for i in heap_count():
		var left := heap_left(i)
		if left <= 0.0:
			continue
		var hx := heap_x(i) * w
		var hw := u * 1.1 * left
		var hh := u * 0.5 * left
		if hw * hh < MIN_DRAW_AREA:
			continue  # all but swept: a sliver the renderer cannot triangulate
		out.append({"name": "heap_%d" % i, "points": PackedVector2Array([Vector2(hx - hw, gy + u * 0.9), Vector2(hx, gy + u * 0.9 - hh), Vector2(hx + hw, gy + u * 0.9)]), "color": DUST})
	if shows_seedling():
		var sx := SEEDLING_X * w
		var base := gy + u * 0.9
		out.append({"name": "seedling_stem", "points": _rect(sx - u * 0.06, base - u * 0.7, sx + u * 0.06, base), "color": LEAF})
		out.append({"name": "seedling_leaf", "points": PackedVector2Array([Vector2(sx, base - u * 0.6), Vector2(sx + u * 0.45, base - u * 0.95), Vector2(sx + u * 0.1, base - u * 0.45)]), "color": LEAF})
	# The robot: tray on two wheels (bottom of the wheels on the sweep line), broom trailing behind on the left.
	var rx := robot_x() * w
	var line := gy + u * 0.9
	var swing := sin(progress * seconds * TAU * BROOM_SWINGS) * u * 0.25
	var foot := Vector2(rx - u * 1.3 + swing, line)
	var grip := Vector2(rx - u * 0.5, line - u * 1.1)
	var dir := (foot - grip).normalized()
	var nrm := Vector2(-dir.y, dir.x) * u * 0.07
	out.append({"name": "broom_handle", "points": PackedVector2Array([grip - nrm, grip + nrm, foot + nrm, foot - nrm]), "color": INK})
	out.append({"name": "broom_head", "points": _rect(foot.x - u * 0.35, line - u * 0.18, foot.x + u * 0.35, line), "color": INK})
	out.append({"name": "tray", "points": PackedVector2Array([Vector2(rx - u * 0.8, line - u * 1.2), Vector2(rx + u * 0.8, line - u * 1.2), Vector2(rx + u * 0.56, line - u * 0.6), Vector2(rx - u * 0.56, line - u * 0.6)]), "color": INK})
	out.append({"name": "wheel_l", "points": _disc(rx - u * 0.36, line - u * 0.28, u * 0.28), "color": INK})
	out.append({"name": "wheel_r", "points": _disc(rx + u * 0.36, line - u * 0.28, u * 0.28), "color": INK})
	return out


func _draw() -> void:
	for s: Dictionary in scene_shapes():
		if absf(_area(s["points"])) < MIN_DRAW_AREA:
			continue  # backstop (scene_shapes already drops near-swept heaps): a sliver cannot be triangulated (engine ERROR)
		draw_colored_polygon(s["points"], s["color"])


## Signed area of a polygon (shoelace), for the MIN_DRAW_AREA skip in _draw.
static func _area(pts: PackedVector2Array) -> float:
	var a := 0.0
	for i in pts.size():
		var p := pts[i]
		var q := pts[(i + 1) % pts.size()]
		a += p.x * q.y - q.x * p.y
	return a * 0.5


static func _rect(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])


static func _disc(cx: float, cy: float, r: float, steps := 16) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in steps:
		var a := TAU * i / steps
		out.append(Vector2(cx + cos(a) * r, cy + sin(a) * r))
	return out
