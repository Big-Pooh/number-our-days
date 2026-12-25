class_name CitizenPortrait
extends Control
## A small wordless portrait of a named citizen, drawn with Polygon2D shapes (no assets).
## wear runs 0..1 (ShiftSim.named_wear): 0 = as she arrived, 1 = every year spent. Hair greys and
## thins, eyes and smile soften, the blush fades and lines appear. No numbers are ever shown.
## age_to plays the change on screen (Direction B1.5): `wear` and `dead` are true at once, `shown` and `grey` catch up.
## Test hooks: wear, shown, grey, art, portrait_shapes().

## Palette lives in scripts/ui/skin.gd (GameSkin, "Skin layer" slice 2a); these names stay.
const BACKDROP := GameSkin.PORTRAIT_BACKDROP
const JUMPER := GameSkin.PORTRAIT_JUMPER
const SKIN := GameSkin.PORTRAIT_SKIN
const SKIN_OLD := GameSkin.PORTRAIT_SKIN_OLD
const HAIR_YOUNG := GameSkin.PORTRAIT_HAIR_YOUNG
const HAIR_GREY := GameSkin.PORTRAIT_HAIR_GREY
const HAIR_WHITE := GameSkin.PORTRAIT_HAIR_WHITE
const INK := GameSkin.INK  ## on purpose: the portrait is drawn in the desk ink
const BLUSH := GameSkin.PORTRAIT_BLUSH
const ARC_STEPS := 24
## Wrinkle lines: [x offset from face centre, y, half width, appears at wear], as fractions of the face.
const LINES: Array[Array] = [
	[-0.62, -0.02, 0.12, 0.2], [0.62, -0.02, 0.12, 0.2],
	[0.0, -0.55, 0.28, 0.4], [-0.4, 0.42, 0.1, 0.55], [0.4, 0.42, 0.1, 0.55], [0.0, -0.42, 0.22, 0.75],
]

const GREY_FROM := 0.6  ## a dying face ages first and loses its colours in the last part of the time

var wear := 0.0
var shown := 0.0  ## the wear being drawn
var dead := false  ## greyed: every shape drawn in its own grey (a death on the desk)
var grey := 1.0  ## how far a dead face has lost its colours
var _age_tween: Tween
var art: Node2D
var _polys: Array[Polygon2D] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	art = Node2D.new()
	add_child(art)
	for i in portrait_shapes(0.0, Vector2(100, 120)).size():
		var p := Polygon2D.new()
		art.add_child(p)
		_polys.append(p)
	resized.connect(_layout)


func set_wear(w: float) -> void:
	_stop_ageing()
	wear = clampf(w, 0.0, 1.0)
	shown = wear
	_layout()


## The face ages from `from` to `to` over `secs`, after `delay`, and greys at the end if the citizen dies of it.
func age_to(from: float, to: float, dies: bool, secs: float, delay := 0.0) -> void:
	dead = dies
	set_wear(to)
	shown = clampf(from, 0.0, 1.0)
	grey = 0.0
	_layout()
	var start := shown
	_age_tween = create_tween()
	_age_tween.tween_interval(delay)
	_age_tween.tween_method(func(t: float) -> void:
		shown = lerpf(start, wear, smoothstep(0.0, GREY_FROM if dies else 1.0, t))
		grey = smoothstep(GREY_FROM, 1.0, t)
		_layout(), 0.0, 1.0, secs)


func is_ageing() -> bool:
	return _age_tween != null and _age_tween.is_valid() and _age_tween.is_running()


## The rest of the ageing at once.
func finish_ageing() -> void:
	set_wear(wear)


func _stop_ageing() -> void:
	if _age_tween:
		_age_tween.kill()
		_age_tween = null
	grey = 1.0


## Greys the portrait (dead) or gives it its colours back. Any later set_wear keeps the choice.
func set_dead(on: bool) -> void:
	dead = on
	set_wear(wear)


func _layout() -> void:
	var shapes := portrait_shapes(shown, size if size.x > 0.0 else custom_minimum_size)
	for i in shapes.size():
		_polys[i].polygon = shapes[i]["points"]
		_polys[i].color = shapes[i]["color"].lerp(dead_colour(shapes[i]["color"]), grey) if dead else shapes[i]["color"]


## A shape's colour on a dead portrait: its own lightness in grey, a little faded, same alpha. Pure.
static func dead_colour(c: Color) -> Color:
	var l := c.get_luminance() * 0.85 + 0.1
	return Color(l, l, l, c.a)


## The hair colour at a given wear: dark, then grey, then white.
static func hair_colour(w: float) -> Color:
	w = clampf(w, 0.0, 1.0)
	return HAIR_YOUNG.lerp(HAIR_GREY, w * 2.0) if w < 0.5 else HAIR_GREY.lerp(HAIR_WHITE, (w - 0.5) * 2.0)


## Pure geometry for a portrait of size sz at wear w, back to front. Always the same number of shapes
## (features that have not appeared yet are transparent). Each: {name, points, color}.
static func portrait_shapes(w: float, sz: Vector2) -> Array[Dictionary]:
	w = clampf(w, 0.0, 1.0)
	var out: Array[Dictionary] = []
	var c := Vector2(sz.x * 0.5, sz.y * 0.44)
	var face := Vector2(sz.x * lerpf(0.24, 0.22, w), sz.y * 0.25)
	var hair := hair_colour(w)
	var skin := SKIN.lerp(SKIN_OLD, w)
	out.append({"name": "backdrop", "points": _rect(0, 0, sz.x, sz.y), "color": BACKDROP})
	# Hair behind the head, drawn before the shoulders so it falls behind them: shoulder-length at
	# first (never under the chin, or it reads as a beard), a thin short bob later.
	var hair_back := Vector2(face.x * lerpf(1.45, 1.12, w), face.y * lerpf(1.55, 1.05, w))
	out.append({"name": "hair_back", "points": _ellipse(c + Vector2(0, face.y * lerpf(0.45, -0.1, w)), hair_back, 0.0, TAU), "color": hair})
	var shoulder_h := sz.y * lerpf(0.3, 0.25, w)
	out.append({"name": "shoulders", "points": _ellipse(Vector2(sz.x * 0.5, sz.y), Vector2(sz.x * 0.42, shoulder_h), PI, TAU), "color": JUMPER.lerp(HAIR_GREY, w * 0.4)})
	out.append({"name": "neck", "points": _rect(c.x - face.x * 0.4, c.y + face.y * 0.6, c.x + face.x * 0.4, sz.y - shoulder_h * 0.9), "color": skin.darkened(0.06)})
	out.append({"name": "face", "points": _ellipse(c, face, 0.0, TAU), "color": skin})
	# Fringe: the upper half of a slightly larger ellipse.
	out.append({"name": "fringe", "points": _ellipse(c - Vector2(0, face.y * 0.28), Vector2(face.x * 1.06, face.y * lerpf(0.8, 0.7, w)), PI, TAU), "color": hair})
	# Eyes narrow as she tires.
	var eye_r := Vector2(face.x * 0.14, face.y * lerpf(0.13, 0.05, w))
	for s: float in [-1.0, 1.0]:
		out.append({"name": "eye", "points": _ellipse(c + Vector2(s * face.x * 0.4, face.y * 0.05), eye_r, 0.0, TAU), "color": INK})
	# Blush fades away.
	var blush := BLUSH
	blush.a = lerpf(0.55, 0.0, w)
	for s: float in [-1.0, 1.0]:
		out.append({"name": "blush", "points": _ellipse(c + Vector2(s * face.x * 0.55, face.y * 0.35), Vector2(face.x * 0.18, face.y * 0.1), 0.0, TAU), "color": blush})
	# The smile flattens: a thin crescent between two lower half-ellipses.
	var mouth_c := c + Vector2(0, face.y * 0.45)
	var mouth_r := Vector2(face.x * 0.32, face.y * lerpf(0.2, 0.04, w))
	var outer := _ellipse(mouth_c, mouth_r, 0.0, PI)
	var inner := _ellipse(mouth_c - Vector2(0, face.y * 0.06), mouth_r - Vector2(face.x * 0.04, 0), 0.0, PI)
	inner.reverse()
	out.append({"name": "smile", "points": outer + inner, "color": INK.lerp(SKIN, 0.25)})
	# Lines on the face, each fading in once wear passes its threshold.
	for l: Array in LINES:
		var lc := c + Vector2(float(l[0]) * face.x, float(l[1]) * face.y)
		var hw := float(l[2]) * face.x
		var line_col := INK.lerp(skin, 0.55)
		line_col.a = clampf((w - float(l[3])) * 5.0, 0.0, 1.0)
		out.append({"name": "line", "points": _rect(lc.x - hw, lc.y - 0.6, lc.x + hw, lc.y + 0.6), "color": line_col})
	return out


static func _rect(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])


## Points on an ellipse from angle a0 to a1 (0..PI is the lower half, since y grows downward).
static func _ellipse(c: Vector2, r: Vector2, a0: float, a1: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	# A full turn would repeat its first point, which breaks triangulation: stop one step short.
	var n := ARC_STEPS if is_equal_approx(a1 - a0, TAU) else ARC_STEPS + 1
	for i in n:
		var a := lerpf(a0, a1, float(i) / ARC_STEPS)
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	return pts
