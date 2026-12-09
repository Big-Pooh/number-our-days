class_name EndingSky
extends Control
## The final sky on the ending card (backlog "Ending roll call, slice 2b"): wordless. The card opens on the
## sky alone, full strength, in the colour the Glass sky has at the end (sky_colour(smog), the same lerp as
## the Glass panel); then it settles to a faint tint at the top of the card and the roll call fades in over
## it (desk._show_final_sky). A sun hangs from the top edge while the air is clean and rises out of view as
## the Planet score fills the sky with smog. At rest (strength 0) the tint is faint enough that the text
## stays readable (MAX_TINT; contrast tested) and the sun stays inside the card's top margin.
## Test hooks: smog, strength, bleed, sky_shapes(), top_colour(), sky_colour().

## Palette lives in scripts/ui/skin.gd (GameSkin, "Skin layer" slice 2a). The clear sky. The desk's Glass panel uses this too (desk._refresh_glass), so both skies always agree.
const SKY_CLEAN := GameSkin.SKY_CLEAN
const SUN_CLEAN := GameSkin.SUN_CLEAN
const SUN_SMOG := GameSkin.SUN_SMOG
const MAX_TINT := 0.2  ## the sky's alpha at the card's top edge at rest: the text over it must stay readable
const FADE := 0.55  ## at rest the sky has faded out by this fraction of the card's height
const CORNER := 5.0  ## the card's inner corner radius (its corner radius minus its border): no tint on the border
const SUN_R := 18.0  ## clean-air sun radius; it rises out of view as smog rises
const SUN_FROM_RIGHT := 96.0
const SUN_HIDDEN_AT := 0.85  ## smog at which the sun is gone entirely
const ARC_STEPS := 24

var smog := 0.0
var strength := 0.0:  ## 1 = the sky alone, opaque over the whole card; 0 = the faint tint at rest
	set(v):
		strength = clampf(v, 0.0, 1.0)
		queue_redraw()
var smog_col := Color.BLACK  ## the desk MUST set this to its C_SMOG
## How far the sky reaches past this control's rect on every side: the card's content margin minus its
## border, so it fills the whole card inside the border although the card's container insets its children.
var bleed := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func set_smog(s: float) -> void:
	smog = clampf(s, 0.0, 1.0)
	queue_redraw()


## The Glass sky at this much smog (0 = clear, 1 = full smog). Pure.
static func sky_colour(s: float, smog_col_: Color) -> Color:
	return SKY_CLEAN.lerp(smog_col_, clampf(s, 0.0, 1.0))


## What the card's very top looks like at rest over a background colour: the sky at MAX_TINT. Pure.
static func top_colour(s: float, smog_col_: Color, bg: Color) -> Color:
	return bg.lerp(sky_colour(s, smog_col_), MAX_TINT)


## The shapes for a card of size sz at a strength (0 rest .. 1 the sky alone):
## [{name, points, colors}] (one colour per point). Pure.
static func sky_shapes(s: float, smog_col_: Color, sz: Vector2, str_ := 0.0) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if sz.x <= 0.0 or sz.y <= 0.0:
		return out
	var sky := sky_colour(s, smog_col_)
	var top := Color(sky, lerpf(MAX_TINT, 1.0, str_))
	var low := Color(sky, lerpf(0.0, 1.0, str_))
	var h := sz.y * lerpf(FADE, 1.0, str_)
	# A rounded rect (the card's inner corners), each point coloured by its height.
	var pts := PackedVector2Array()
	var corners: Array[Array] = [[Vector2(CORNER, CORNER), PI], [Vector2(sz.x - CORNER, CORNER), PI * 1.5],
		[Vector2(sz.x - CORNER, h - CORNER), 0.0], [Vector2(CORNER, h - CORNER), PI * 0.5]]
	for cn: Array in corners:
		for i in 7:
			var a: float = cn[1] + PI * 0.5 * i / 6.0
			pts.append(cn[0] + Vector2(cos(a), sin(a)) * CORNER)
	var cols := PackedColorArray()
	for p in pts:
		cols.append(top.lerp(low, clampf(p.y / h, 0.0, 1.0)))
	out.append({"name": "sky", "points": pts, "colors": cols})
	# The sun: the lower half of a disc hanging from the top edge, rising out of view (and dimming) as the
	# smog rises; gone past SUN_HIDDEN_AT. It stays inside the top content margin, clear of the text.
	var up := 1.0 - clampf(s / SUN_HIDDEN_AT, 0.0, 1.0)
	if up > 0.0:
		var c := Vector2(sz.x - SUN_FROM_RIGHT, -SUN_R * (1.0 - up))
		var col := Color(SUN_CLEAN.lerp(SUN_SMOG, s), lerpf(0.25, 0.85, up))
		var sun := PackedVector2Array()
		for i in ARC_STEPS + 1:
			var a := PI * float(i) / ARC_STEPS
			var p := c + Vector2(cos(a), sin(a)) * SUN_R
			sun.append(Vector2(p.x, maxf(p.y, 0.0)))  # the part above the card's edge is flattened onto it
		var sun_cols := PackedColorArray()
		sun_cols.resize(sun.size())
		sun_cols.fill(col)
		out.append({"name": "sun", "points": sun, "colors": sun_cols})
	return out


func _draw() -> void:
	draw_set_transform(Vector2(-bleed, -bleed))
	for sh: Dictionary in sky_shapes(smog, smog_col, size + Vector2(bleed, bleed) * 2.0, strength):
		draw_polygon(sh["points"], sh["colors"])
