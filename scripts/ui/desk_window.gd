class_name DeskWindow
extends Control
## The window on the wall behind the desk (backlog Milestone 3 "Window behind the desk shows the sky
## darkening shift by shift"): a small framed window in the title line, between the title words and the
## clerk's clock. Wordless, drawn in code (no assets). Through it: the Glass sky colour
## (EndingSky.sky_colour, so the window, the Glass and the ending sky always agree), a sun that sinks and
## greys as smog rises, and a far row of rooftops.
## DECISION: the desk sets the smog ONLY when a shift starts (desk._show_intro), never per stamp: the window
## is the shift-by-shift sky (pillar 2, "the sky darkens"), the Glass stays the live view that costs clock.
## A clean run keeps a clean window (no dusk-by-day tint): the darkening is the consequence, not the clock.
## Test hooks: smog, smog_col, shapes(), sky_colour().

const SIZE := Vector2(156, 34)
const FRAME := 3.0  ## frame and mullion thickness in px
const PANES := 3  ## vertical panes (PANES - 1 mullions)
const SUN_R := 0.2  ## sun radius, fraction of the height
const SUN_X := 0.72  ## sun centre x, fraction of the width
const SUN_HIDDEN_AT := EndingSky.SUN_HIDDEN_AT  ## smog at which the sun has sunk below the rooftops
const ROOF_DARKEN := 0.28  ## rooftops: the sky darkened this far
## Far rooftops: [left x, right x, height] as fractions of the inner width and height.
const ROOFS: Array[Array] = [
	[0.0, 0.14, 0.22], [0.14, 0.24, 0.36], [0.24, 0.41, 0.18], [0.41, 0.5, 0.42],
	[0.5, 0.66, 0.26], [0.66, 0.78, 0.34], [0.78, 1.0, 0.2],
]
const LOWEST_ROOF := 0.18  ## the lowest ROOFS height: a fully sunk sun hides behind it
const FRAME_COL := GameSkin.RECAP

var smog := 0.0:
	set(v):
		var nv := clampf(v, 0.0, 1.0)
		if is_equal_approx(nv, smog):
			return
		smog = nv
		queue_redraw()
var smog_col := GameSkin.SMOG:  ## the desk sets its C_SMOG
	set(v):
		smog_col = v
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = SIZE
	resized.connect(queue_redraw)


## The sky through the window at this much smog: the Glass sky. Pure.
static func sky_colour(s: float, smog_col_: Color) -> Color:
	return EndingSky.sky_colour(s, smog_col_)


## The window for a box of size sz at smog s: [{name, points, color}] in draw order. Pure.
static func shapes(sz: Vector2, s: float, smog_col_: Color) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if sz.x <= FRAME * 2.0 or sz.y <= FRAME * 2.0:
		return out
	var sc := clampf(s, 0.0, 1.0)
	var inner := Rect2(Vector2(FRAME, FRAME), sz - Vector2(FRAME, FRAME) * 2.0)
	var sky := sky_colour(sc, smog_col_)
	out.append({"name": "sky", "color": sky, "points": _rect(inner)})
	# The sun sinks behind the rooftops and greys as the smog rises; gone at SUN_HIDDEN_AT.
	var sink := clampf(sc / SUN_HIDDEN_AT, 0.0, 1.0)
	if sink < 1.0:
		var r := inner.size.y * SUN_R
		var top_y := inner.position.y + r + 1.0
		var bottom_y := inner.end.y - inner.size.y * LOWEST_ROOF + r  # its top at the lowest roof line: hidden, never degenerate
		var c := Vector2(inner.position.x + inner.size.x * SUN_X, lerpf(top_y, bottom_y, sink))
		out.append({"name": "sun", "color": EndingSky.SUN_CLEAN.lerp(EndingSky.SUN_SMOG, sc), "points": _clip_circle(c, r, inner)})
	var roof := sky.darkened(ROOF_DARKEN)
	for i in ROOFS.size():
		var rf: Array = ROOFS[i]
		var h := inner.size.y * float(rf[2])
		out.append({"name": "roof", "color": roof, "points": _rect(Rect2(
			Vector2(inner.position.x + inner.size.x * float(rf[0]), inner.end.y - h),
			Vector2(inner.size.x * (float(rf[1]) - float(rf[0])), h)))})
	# The frame on top: four sides, then the mullions.
	out.append({"name": "frame", "color": FRAME_COL, "points": _rect(Rect2(0, 0, sz.x, FRAME))})
	out.append({"name": "frame", "color": FRAME_COL, "points": _rect(Rect2(0, sz.y - FRAME, sz.x, FRAME))})
	out.append({"name": "frame", "color": FRAME_COL, "points": _rect(Rect2(0, FRAME, FRAME, sz.y - FRAME * 2.0))})
	out.append({"name": "frame", "color": FRAME_COL, "points": _rect(Rect2(sz.x - FRAME, FRAME, FRAME, sz.y - FRAME * 2.0))})
	for m in range(1, PANES):
		var x := inner.position.x + inner.size.x * m / float(PANES) - FRAME / 2.0
		out.append({"name": "mullion", "color": FRAME_COL, "points": _rect(Rect2(x, FRAME, FRAME, sz.y - FRAME * 2.0))})
	return out


static func _rect(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


## A 16-point circle with every point clamped into rect (so the sun never spills past the frame).
static func _clip_circle(c: Vector2, r: float, rect: Rect2) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 16:
		var p := c + Vector2.from_angle(TAU * i / 16.0) * r
		pts.append(Vector2(clampf(p.x, rect.position.x, rect.end.x), clampf(p.y, rect.position.y, rect.end.y)))
	return pts


func _draw() -> void:
	for sh: Dictionary in shapes(size, smog, smog_col):
		draw_colored_polygon(sh["points"], sh["color"])
