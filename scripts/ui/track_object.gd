class_name TrackObject
extends Control
## One hidden track (ShiftSim.tracks) as a thing on the desk (Direction B2.1b), never a number or a bar:
## "favor" = the Board's pins on the clerk's lapel, "trust" = a flower someone chalks under the desk's edge, stroke by
## stroke, "suspicion" = the inspector's chair, nearer each time. Drawn in code, no assets, never takes the mouse.
## Test hooks: target, level, shapes().

const STEPS := 10  ## data/tracks.json max: ten pins, ten strokes (tested)
const SIZES: Dictionary[String, Vector2] = {"favor": Vector2(130, 36), "trust": Vector2(112, 128), "suspicion": Vector2(132, 136)}
const MOVE_TIME := 0.7  ## a change draws itself over this long
const CHALK_W := 3.5
## The flower in the order it is chalked, in shares of the board: stem, two leaves, the heart, six petals.
## Plain arrays: a const Array[PackedVector2Array] reads back as NaN points here (Godot 4.7.2).
const STROKES := [
	[Vector2(0.5, 0.94), Vector2(0.47, 0.76), Vector2(0.5, 0.56)],
	[Vector2(0.48, 0.8), Vector2(0.3, 0.76), Vector2(0.22, 0.64)],
	[Vector2(0.48, 0.74), Vector2(0.66, 0.7), Vector2(0.76, 0.58)],
	[Vector2(0.5, 0.42), Vector2(0.57, 0.36), Vector2(0.5, 0.3), Vector2(0.43, 0.36), Vector2(0.5, 0.42)],
	[Vector2(0.45, 0.29), Vector2(0.4, 0.13), Vector2(0.5, 0.08), Vector2(0.55, 0.27)],
	[Vector2(0.57, 0.29), Vector2(0.7, 0.13), Vector2(0.79, 0.22), Vector2(0.61, 0.34)],
	[Vector2(0.61, 0.38), Vector2(0.8, 0.38), Vector2(0.78, 0.5), Vector2(0.58, 0.43)],
	[Vector2(0.55, 0.45), Vector2(0.62, 0.57), Vector2(0.52, 0.55)],
	[Vector2(0.44, 0.43), Vector2(0.3, 0.55), Vector2(0.21, 0.46), Vector2(0.39, 0.39)],
	[Vector2(0.39, 0.35), Vector2(0.2, 0.29), Vector2(0.27, 0.17), Vector2(0.42, 0.29)],
]

var kind := ""
var target := 0  ## the track's value this object shows, or is moving to
var level := 0.0:
	set(v):
		level = v
		queue_redraw()
var _tween: Tween


func _init(k: String) -> void:
	kind = k
	custom_minimum_size = SIZES[k]
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE


## Shows the track at `to`; `moving` draws the change (never with reduced motion).
func show_track(to: int, moving: bool) -> void:
	if to == target and moving:
		return
	target = to
	if _tween:
		_tween.kill()
		_tween = null
	if not moving or GameSettings.reduced_motion:
		level = to
		return
	_tween = create_tween()
	_tween.tween_property(self, "level", float(to), MOVE_TIME)


## Reduced motion switched on while a change draws itself: it is simply there.
func settle() -> void:
	show_track(target, false)


func _draw() -> void:
	for s: Dictionary in shapes(kind, size, level):
		draw_colored_polygon(s["points"], s["color"])


## What is drawn for this level (fractions = a change under way): [{name, points, color}] in draw order. Pure.
static func shapes(k: String, sz: Vector2, lv: float) -> Array[Dictionary]:
	match k:
		"favor":
			return _pins(sz, lv)
		"trust":
			return _chalk(sz, lv)
		_:
			return _chair(sz, lv)


## Shirt, tie and a dark lapel with pinholes; each point of Favor fills one with a pin.
static func _pins(sz: Vector2, lv: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var part := func(n: String, col: Color, pts: Array) -> void:
		out.append({"name": n, "color": col, "points": PackedVector2Array(pts.map(func(p: Vector2) -> Vector2: return p * sz))})
	part.call("coat", GameSkin.LAPEL, [Vector2(0.1, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0.1, 1)])
	part.call("shirt", GameSkin.PANEL_BG, [Vector2(0, 0), Vector2(0.2, 0), Vector2(0.1, 1), Vector2(0, 1)])
	part.call("tie", GameSkin.ACCENT, [Vector2(0.01, 0), Vector2(0.07, 0), Vector2(0.055, 0.28), Vector2(0.08, 1), Vector2(0, 1), Vector2(0.025, 0.28)])
	part.call("collar", GameSkin.LAPEL_COLLAR, [Vector2(0.2, 0), Vector2(0.3, 0), Vector2(0.28, 0.34), Vector2(0.2, 0.42), Vector2(0.27, 0.52), Vector2(0.13, 1), Vector2(0.1, 1)])
	for i in STEPS:
		var at := Vector2(sz.x * (0.38 + 0.135 * (i % 5)), sz.y * (0.28 if i < 5 else 0.73))
		var there := clampf(lv - i, 0.0, 1.0)
		if there <= 0.0:
			out.append({"name": "hole", "color": GameSkin.PINHOLE, "points": _round(at, 1.5, 6)})
			continue
		# a pin comes down onto the cloth, and leaves the same way
		out.append({"name": "pin", "color": Color(GameSkin.PIN, there), "points": _round(at, sz.y * (0.17 + 0.12 * (1.0 - there)), [12, 4, 6][i % 3])})
	return out


## The dark underside of the desk's edge, only once something is chalked on it.
static func _chalk(sz: Vector2, lv: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if lv <= 0.0:
		return out
	out.append({"name": "wood", "color": Color(GameSkin.DESK_WOOD, minf(lv, 1.0)), "points": PackedVector2Array([Vector2.ZERO, Vector2(sz.x, 0), sz, Vector2(0, sz.y)])})
	for i in mini(ceili(lv), STEPS):
		var pts: Array = STROKES[i]
		var left := clampf(lv - i, 0.0, 1.0) * (pts.size() - 1)  # segments of this stroke drawn so far
		for j in pts.size() - 1:
			if left <= 0.0:
				break
			var a: Vector2 = pts[j] * sz
			var b := a.lerp(pts[j + 1] * sz, minf(left, 1.0))
			left -= 1.0
			if a.distance_to(b) < 0.5:
				continue
			var along := (b - a).normalized() * CHALK_W / 2.0
			var side := along.orthogonal()
			out.append({"name": "stroke%d" % i, "color": GameSkin.BG, "points": PackedVector2Array([a - along + side, b + along + side, b + along - side, a - along - side])})
	return out


## An empty chair: far off and small at 0, right at the desk and large at 10.
static func _chair(sz: Vector2, lv: float) -> Array[Dictionary]:
	var near := clampf(lv / STEPS, 0.0, 1.0)
	var h := sz.y * lerpf(0.26, 0.97, near)
	var w := h * 0.6
	var o := Vector2(lerpf(sz.x - w * 1.3, sz.x * 0.5 - w * 0.5, near), sz.y * lerpf(0.5, 0.985, near) - h)  # its top left corner
	var out: Array[Dictionary] = []
	var part := func(n: String, col: Color, pts: Array) -> void:
		out.append({"name": n, "color": col, "points": PackedVector2Array(pts.map(func(p: Vector2) -> Vector2: return o + p * Vector2(w, h)))})
	part.call("shadow", Color(GameSkin.INK, 0.12), [Vector2(-0.1, 0.94), Vector2(1.0, 0.94), Vector2(1.1, 1.0), Vector2(0.0, 1.0)])
	for x: float in [0.12, 0.8]:  # back legs, up into the back's posts
		part.call("post", GameSkin.CHAIR, [Vector2(x, 0.0), Vector2(x + 0.08, 0.0), Vector2(x + 0.08, 0.93), Vector2(x, 0.93)])
	part.call("back", GameSkin.CHAIR, [Vector2(0.12, 0.04), Vector2(0.88, 0.04), Vector2(0.88, 0.36), Vector2(0.12, 0.36)])
	part.call("seat", GameSkin.CHAIR_SEAT, [Vector2(0.12, 0.52), Vector2(0.88, 0.52), Vector2(1.0, 0.66), Vector2(0.0, 0.66)])
	for x: float in [0.0, 0.91]:
		part.call("leg", GameSkin.CHAIR, [Vector2(x, 0.66), Vector2(x + 0.09, 0.66), Vector2(x + 0.09, 1.0), Vector2(x, 1.0)])
	return out


static func _round(c: Vector2, r: float, corners: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in corners:
		pts.append(c + Vector2.from_angle(TAU * i / corners - PI / 2.0) * r)
	return pts
