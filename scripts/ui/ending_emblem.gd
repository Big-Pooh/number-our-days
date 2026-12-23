class_name EndingEmblem
extends Control
## The ending's wordless image (backlog "Ending screens: each ending gets a short wordless image (shapes)
## plus its text"): a small drawing in the blank line between the ending's title and its text. Which drawing
## is data (data/endings.json "emblem" per ending); the drawings are shapes in code, no assets.
## The desk adds this as a full-rect child of its ending text label and sets `kind`; the emblem reads the
## label's line layout when it draws, so it always sits in the blank line under the title, centred.
## Test hooks: kind, KINDS, emblem_shapes(), emblem_rect().

## Every drawing the data may name. Order is irrelevant; each must differ from the others.
const KINDS: Array[String] = ["seedling", "screen_sun", "screen_static", "empty_tray", "stamp", "chair", "empty_desk"]
const MAX_SIDE := 40.0  ## never taller than this, even if the blank line is
const INK := GameSkin.INK
const LEAF := GameSkin.EMBLEM_LEAF
const SUN := GameSkin.EMBLEM_SUN
const STATIC := GameSkin.RECAP
const MARK := GameSkin.CITATION

var kind := "":
	set(v):
		kind = v
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and visible:
		queue_redraw()


## Every bar is at least 0.1 of the box (QA 12-13: thinner parts vanish at ~30 px on web).
## A unit-square rect (0..1) as a closed polygon. Pure.
static func _rect(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])


## A unit-square disc as a polygon. Pure.
static func _disc(cx: float, cy: float, r: float, steps := 16) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in steps:
		var a := TAU * i / steps
		out.append(Vector2(cx + cos(a) * r, cy + sin(a) * r))
	return out


## The robot's tray on two wheels. Keep it abstract (code reviewer 12-13): never add a robot body or eyes.
## The robot's tray on two wheels (the Caretaker brings a seedling in it; the Empty Tray brings nothing).
static func _tray() -> Array[Dictionary]:
	return [
		{"name": "tray", "points": PackedVector2Array([Vector2(0.1, 0.62), Vector2(0.9, 0.62), Vector2(0.78, 0.8), Vector2(0.22, 0.8)]), "color": INK},
		{"name": "wheel_l", "points": _disc(0.32, 0.88, 0.07), "color": INK},
		{"name": "wheel_r", "points": _disc(0.68, 0.88, 0.07), "color": INK},
	]


## A screen on a stand (both broadcast endings); what it shows is the difference.
static func _screen() -> Array[Dictionary]:
	var out: Array[Dictionary] = [
		{"name": "frame_top", "points": _rect(0.1, 0.1, 0.9, 0.2), "color": INK},
		{"name": "frame_bottom", "points": _rect(0.1, 0.62, 0.9, 0.72), "color": INK},
		{"name": "frame_left", "points": _rect(0.1, 0.1, 0.2, 0.72), "color": INK},
		{"name": "frame_right", "points": _rect(0.8, 0.1, 0.9, 0.72), "color": INK},
		{"name": "stand", "points": _rect(0.45, 0.72, 0.55, 0.82), "color": INK},
		{"name": "base", "points": _rect(0.28, 0.82, 0.72, 0.92), "color": INK},
	]
	return out


## The drawing for one kind, in a unit square (0..1 on both axes): [{name, points, color}]. Unknown kind:
## no shapes (the desk then hides the emblem). Pure.
static func unit_shapes(k: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match k:
		"seedling":  # Caretaker: the robot rolls in with a seedling in its tray
			out.append_array(_tray())
			out.append({"name": "stem", "points": _rect(0.45, 0.3, 0.55, 0.62), "color": LEAF})
			out.append({"name": "leaf_l", "points": PackedVector2Array([Vector2(0.5, 0.42), Vector2(0.3, 0.22), Vector2(0.2, 0.32)]), "color": LEAF})
			out.append({"name": "leaf_r", "points": PackedVector2Array([Vector2(0.5, 0.36), Vector2(0.8, 0.12), Vector2(0.72, 0.28)]), "color": LEAF})
		"empty_tray":  # Empty Tray: the same tray, nothing in it
			out.append_array(_tray())
		"screen_sun":  # Whistleblower: every screen shows what the Glass shows
			out.append_array(_screen())
			out.append({"name": "sun", "points": _disc(0.5, 0.41, 0.14), "color": SUN})
		"screen_static":  # Dead Air: the same screen, and nobody can read it
			out.append_array(_screen())
			out.append({"name": "noise_1", "points": _rect(0.24, 0.24, 0.6, 0.32), "color": STATIC})
			out.append({"name": "noise_2", "points": _rect(0.4, 0.37, 0.76, 0.45), "color": STATIC})
			out.append({"name": "noise_3", "points": _rect(0.24, 0.5, 0.52, 0.58), "color": STATIC})
		"stamp":  # Rubber Stamp: a new stamp with one word on it
			out.append({"name": "knob", "points": _disc(0.5, 0.2, 0.11), "color": INK})
			out.append({"name": "neck", "points": _rect(0.44, 0.28, 0.56, 0.52), "color": INK})
			out.append({"name": "block", "points": _rect(0.22, 0.52, 0.78, 0.68), "color": INK})
			out.append({"name": "mark", "points": _rect(0.18, 0.8, 0.82, 0.9), "color": MARK})
		"chair":  # Model Employee: a seat on the Board
			out.append({"name": "back", "points": _rect(0.26, 0.1, 0.36, 0.58), "color": INK})
			out.append({"name": "seat", "points": _rect(0.26, 0.5, 0.74, 0.6), "color": INK})
			out.append({"name": "leg_back", "points": _rect(0.26, 0.6, 0.36, 0.9), "color": INK})
			out.append({"name": "leg_front", "points": _rect(0.64, 0.6, 0.74, 0.9), "color": INK})
		"empty_desk":  # The Empty Desk: a desk, its lamp dark, nobody behind it
			out.append({"name": "top", "points": _rect(0.06, 0.52, 0.94, 0.62), "color": INK})
			out.append({"name": "leg_left", "points": _rect(0.12, 0.62, 0.22, 0.92), "color": INK})
			out.append({"name": "leg_right", "points": _rect(0.78, 0.62, 0.88, 0.92), "color": INK})
			out.append({"name": "lamp_arm", "points": _rect(0.66, 0.24, 0.76, 0.52), "color": INK})
			out.append({"name": "lamp_shade", "points": PackedVector2Array([Vector2(0.62, 0.1), Vector2(0.8, 0.1), Vector2(0.92, 0.28), Vector2(0.5, 0.28)]), "color": STATIC})
	return out


## The drawing for one kind placed in a box (the unit square scaled to the box). Pure.
static func emblem_shapes(k: String, box: Rect2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for sh: Dictionary in unit_shapes(k):
		var pts := PackedVector2Array()
		for p: Vector2 in sh["points"]:
			pts.append(box.position + p * box.size)
		out.append({"name": sh["name"], "points": pts, "color": sh["color"]})
	return out


## Where the emblem sits in this control (= its label's) coordinates: a square as tall as the label's blank
## second paragraph (title, blank line, text; get_line_offset counts paragraphs, which here are one line each), capped at MAX_SIDE, centred on it. Empty rect when the label has no
## such line yet (not laid out, or not a title + blank line + text).
func emblem_rect() -> Rect2:
	var p := get_parent() as RichTextLabel
	if p == null or p.get_line_count() < 3 or size.x <= 0.0:
		return Rect2()
	var top := float(p.get_line_offset(1))
	var h := float(p.get_line_offset(2)) - top
	if h <= 0.0:
		return Rect2()
	var side := minf(h, MAX_SIDE)
	return Rect2(Vector2((size.x - side) / 2.0, top + (h - side) / 2.0), Vector2(side, side))


func _draw() -> void:
	var box := emblem_rect()
	if box.size.x <= 0.0:
		return
	for sh: Dictionary in emblem_shapes(kind, box):
		draw_colored_polygon(sh["points"], sh["color"])
