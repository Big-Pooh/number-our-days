class_name EndingSky
extends Control
## The final sky on the ending card (backlog "Ending roll call, slice 2b"): wordless. The top of the card
## takes the colour the Glass sky has at the end (sky_colour(smog), the same lerp as the Glass panel) and
## fades into the card; a sun peeks over the top edge while the air is clean and sinks into dull haze as
## the Planet score fills the sky with smog. Drawn behind the card's text, inside its content margin for
## the sun, and always faint enough that the roll call stays readable (MAX_TINT; contrast tested).
## Test hooks: smog, bleed, sky_shapes(), top_colour(), sky_colour().

const SKY_CLEAN := Color("#bfe3f0")  ## the Glass panel's clear sky (desk._refresh_glass)
const SUN_CLEAN := Color("#ffd98a")
const SUN_SMOG := Color("#8a8070")
const MAX_TINT := 0.2  ## the sky's alpha at the card's top edge: the text over it must stay readable
const FADE := 0.55  ## the sky has faded out by this fraction of the card's height
const SUN_R := 18.0  ## clean-air sun radius; it sinks below the top edge as smog rises
const SUN_FROM_RIGHT := 96.0
const SUN_HIDDEN_AT := 0.85  ## smog at which the sun is gone entirely
const ARC_STEPS := 24

var smog := 0.0
var smog_col := Color("#6f6a5e")  ## set by the desk to its C_SMOG
## How far the sky reaches past this control's rect on every side: the card's content margin minus its
## border, so it fills the whole card inside the border although the card's container insets its children.
var bleed := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)


func set_smog(s: float) -> void:
	smog = clampf(s, 0.0, 1.0)
	queue_redraw()


## The Glass sky at this much smog (0 = clear, 1 = full smog). Pure; desk._refresh_glass uses it too.
static func sky_colour(s: float, smog_col: Color) -> Color:
	return SKY_CLEAN.lerp(smog_col, clampf(s, 0.0, 1.0))


## What the card's very top looks like over a background colour: the sky at MAX_TINT. Pure.
static func top_colour(s: float, smog_col: Color, bg: Color) -> Color:
	return bg.lerp(sky_colour(s, smog_col), MAX_TINT)


## The shapes for a card of size sz: [{name, points, colors}] (one colour per point). Pure.
static func sky_shapes(s: float, smog_col: Color, sz: Vector2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if sz.x <= 0.0 or sz.y <= 0.0:
		return out
	var sky := sky_colour(s, smog_col)
	var top := Color(sky, MAX_TINT)
	var clear := Color(sky, 0.0)
	var h := sz.y * FADE
	out.append({"name": "sky", "points": PackedVector2Array([Vector2.ZERO, Vector2(sz.x, 0), Vector2(sz.x, h), Vector2(0, h)]),
		"colors": PackedColorArray([top, top, clear, clear])})
	# The sun: the lower half of a disc hanging from the top edge, rising out of view (and dimming) as the
	# smog rises; gone past SUN_HIDDEN_AT. It stays inside the top content margin, clear of the text.
	var up := 1.0 - clampf(s / SUN_HIDDEN_AT, 0.0, 1.0)
	if up > 0.0:
		var c := Vector2(sz.x - SUN_FROM_RIGHT, -SUN_R * (1.0 - up))
		var col := Color(SUN_CLEAN.lerp(SUN_SMOG, s), lerpf(0.25, 0.85, up))
		var pts := PackedVector2Array()
		for i in ARC_STEPS + 1:
			var a := PI * float(i) / ARC_STEPS
			var p := c + Vector2(cos(a), sin(a)) * SUN_R
			pts.append(Vector2(p.x, maxf(p.y, 0.0)))  # the part above the card's edge is flattened onto it
		var cols := PackedColorArray()
		cols.resize(pts.size())
		cols.fill(col)
		out.append({"name": "sun", "points": pts, "colors": cols})
	return out


func _draw() -> void:
	draw_set_transform(Vector2(-bleed, -bleed))
	for sh: Dictionary in sky_shapes(smog, smog_col, size + Vector2(bleed, bleed) * 2.0):
		draw_polygon(sh["points"], sh["colors"])
