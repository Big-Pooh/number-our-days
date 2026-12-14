class_name GlassCity
extends Control
## The tiny city inside the desk's Glass panel (backlog Milestone 2 "Glass view drawn as a tiny 2D city"):
## a dome arc over a row of towers on a ground strip, drawn in code (no assets). Wordless and behind the
## Glass words and Mira's portrait (the desk adds it as the panel's first child).
## In clean air the city is the title screen's pastels under a pale dome; as the Planet score fills the
## Glass sky with smog (EndingSky.sky_colour), every colour lerps to a haze just lighter than the smog, so
## the city sinks into it but never vanishes. The dark Glass words over it keep their contrast (tested:
## never below min(4.5, the bare sky's own contrast)).
## Test hooks: smog, smog_col, city_shapes(), shape_colour().

const PAPER := GameSkin.BG  ## what the shapes are lifted toward (lighter than any sky colour)
const GROUND_H := 0.1  ## ground strip, fraction of the panel height
const DOME_RX := 0.44  ## dome half-width, fraction of the panel width
const DOME_RY := 0.78  ## dome height, fraction of the space above the ground
const RIM := 3.0  ## dome rim thickness in px
const ARC_STEPS := 32
## Towers: [centre x, width, height] as fractions of the dome's width and height (all inside the dome).
const TOWERS: Array[Array] = [
	[-0.62, 0.09, 0.30], [-0.46, 0.10, 0.52], [-0.28, 0.11, 0.40], [-0.10, 0.12, 0.70],
	[0.10, 0.10, 0.48], [0.28, 0.11, 0.60], [0.46, 0.09, 0.36], [0.62, 0.08, 0.22],
]
## Clean-air colour of each part: towers take GameSkin.GLASS_TOWERS in turn (index = tower number).
const LIFT := {"dome": 0.25, "rim": 0.7}  ## dome and rim: the clean sky lifted this far toward PAPER
const HAZE_LIFT := {"dome": 0.04, "tower": 0.2, "rim": 0.16, "ground": 0.12}  ## full smog: SMOG lifted this far toward PAPER

var smog := 0.0:
	set(v):
		var nv := clampf(v, 0.0, 1.0)
		if is_equal_approx(nv, smog):
			return
		smog = nv
		queue_redraw()
var smog_col := GameSkin.SMOG


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	resized.connect(queue_redraw)


## One part's colour at this smog (index: which tower). Pure.
static func shape_colour(part: String, s: float, smog_col_: Color, index := 0) -> Color:
	var sc := clampf(s, 0.0, 1.0)
	var clean: Color
	match part:
		"tower":
			clean = GameSkin.GLASS_TOWERS[posmod(index, GameSkin.GLASS_TOWERS.size())]
		"ground":
			clean = GameSkin.GLASS_GROUND
		_:
			clean = EndingSky.sky_colour(0.0, smog_col_).lerp(PAPER, float(LIFT.get(part, 0.0)))
	var haze := smog_col_.lerp(PAPER, float(HAZE_LIFT.get(part, 0.0)))
	return clean.lerp(haze, sc)


## The city for a panel of size sz: [{name, points, color}] in draw order. Pure.
static func city_shapes(s: float, smog_col_: Color, sz: Vector2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if sz.x <= 0.0 or sz.y <= 0.0:
		return out
	var ground_y := sz.y * (1.0 - GROUND_H)
	var c := Vector2(sz.x * 0.5, ground_y)
	var r := Vector2(sz.x * DOME_RX, ground_y * DOME_RY)
	var fill := PackedVector2Array()
	for i in ARC_STEPS + 1:
		var a := PI + PI * float(i) / ARC_STEPS
		fill.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	out.append({"name": "dome", "points": fill, "color": shape_colour("dome", s, smog_col_)})
	for ti in TOWERS.size():
		var t: Array = TOWERS[ti]
		var cx: float = c.x + float(t[0]) * r.x
		var hw: float = float(t[1]) * r.x * 0.5
		var top: float = ground_y - float(t[2]) * r.y
		out.append({"name": "tower", "points": PackedVector2Array([Vector2(cx - hw, ground_y), Vector2(cx - hw, top),
			Vector2(cx + hw, top), Vector2(cx + hw, ground_y)]), "color": shape_colour("tower", s, smog_col_, ti)})
	# The rim: a thin band along the dome's edge (outer arc, then the inner arc back). Left out on a panel
	# too small for it (the inner arc would flip and the band could not be drawn).
	if r.x > RIM * 2.0 and r.y > RIM * 2.0:
		var rim := fill.duplicate()
		for i in range(ARC_STEPS, -1, -1):
			var a := PI + PI * float(i) / ARC_STEPS
			rim.append(c + Vector2(cos(a) * (r.x - RIM), sin(a) * (r.y - RIM)))
		out.append({"name": "rim", "points": rim, "color": shape_colour("rim", s, smog_col_)})
	out.append({"name": "ground", "points": PackedVector2Array([Vector2(0, ground_y), Vector2(sz.x, ground_y),
		Vector2(sz.x, sz.y), Vector2(0, sz.y)]), "color": shape_colour("ground", s, smog_col_)})
	return out


func _draw() -> void:
	for sh: Dictionary in city_shapes(smog, smog_col, size):
		draw_colored_polygon(sh["points"], sh["color"])
