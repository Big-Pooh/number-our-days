class_name PipShapes
## Vitality pips drawn as shapes (2D art pass slice 2b). The sim still speaks in glyphs (ShiftSim.PIP_KEPT /
## PIP_STAKE / PIP_GONE, pinned by the golden and sim tests); the desk swaps each glyph for an inline [img] of
## a shape drawn here in code (no asset files): a filled disc (kept), a ring (what this approval takes) and a
## small dot (gone). Each shape is a white Image registered in the resource cache under a virtual res:// path,
## so a RichTextLabel [img] tag can show it, tinted by the tag's color. to_glyphs() undoes to_bb() exactly, so
## the desk's test contract (shown_years / ghost_years) still reads the same glyph line the sim returns.

const DRAW_PX := 24  ## each shape is drawn at twice its display size, then scaled down, for a smooth edge
const PATH := {
	ShiftSim.PIP_KEPT: "res://__pip_shapes/kept.res",
	ShiftSim.PIP_STAKE: "res://__pip_shapes/stake.res",
	ShiftSim.PIP_GONE: "res://__pip_shapes/gone.res",
}
## Radius and ring stroke as fractions of DRAW_PX (stroke 0 = filled). The gone dot is small, like the "·" it replaces.
const SHAPE := {
	ShiftSim.PIP_KEPT: [0.36, 0.0],
	ShiftSim.PIP_STAKE: [0.36, 0.1],
	ShiftSim.PIP_GONE: [0.14, 0.0],
}

static var _textures := {}


## Draws and registers the three shapes once per run (idempotent; returns the textures by glyph).
static func ensure() -> Dictionary:
	if _textures.size() == PATH.size():
		return _textures
	for g: String in PATH:
		var tex := ImageTexture.create_from_image(draw_shape(float(SHAPE[g][0]), float(SHAPE[g][1])))
		tex.take_over_path(String(PATH[g]))
		_textures[g] = tex
	return _textures


## A white anti-aliased disc (stroke 0) or ring on a transparent DRAW_PX square.
static func draw_shape(radius: float, stroke: float) -> Image:
	var img := Image.create(DRAW_PX, DRAW_PX, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	var r := radius * DRAW_PX
	var inner := r - stroke * DRAW_PX
	var mid := DRAW_PX * 0.5
	for y in DRAW_PX:
		for x in DRAW_PX:
			var d := Vector2(x + 0.5 - mid, y + 0.5 - mid).length()
			var a := clampf(r - d + 0.5, 0.0, 1.0)
			if stroke > 0.0:
				a = minf(a, clampf(d - inner + 0.5, 0.0, 1.0))
			if a > 0.0:
				var c := Color.WHITE
				c.a = a
				img.set_pixel(x, y, c)
	return img


## The [img] tag that shows one pip glyph as its shape, tinted `tint`. Falls back to the glyph itself if the
## shape is not in the resource cache (so a pip can never silently vanish).
static func tag(glyph: String, tint: Color) -> String:
	ensure()
	if not ResourceLoader.has_cached(String(PATH[glyph])):
		return glyph
	return "[img width=%d height=%d color=#%s]%s[/img]" % [GameSkin.PIP_PX, GameSkin.PIP_PX, tint.to_html(false), PATH[glyph]]


## An escaped years line with its pips swapped for shapes. Only the last word is touched, and only when it is
## all pip glyphs: PIP_STAKE is the letter "o", so a label ("Years of Life left 3.0") must never become rings.
static func to_bb(escaped_line: String, tint: Color) -> String:
	var at := escaped_line.rfind(" ") + 1
	var run := escaped_line.substr(at)
	if run == "":
		return escaped_line
	var out := ""
	for ch in run:
		if not PATH.has(ch):
			return escaped_line
		out += tag(ch, tint)
	return escaped_line.substr(0, at) + out


static var _undo := {}


## Undoes to_bb: every pip [img] tag (any size or tint) back to its glyph; other text unchanged.
static func to_glyphs(bb: String) -> String:
	if _undo.is_empty():
		for g: String in PATH:
			_undo[g] = RegEx.create_from_string("\\[img[^\\]]*\\]" + String(PATH[g]).replace(".", "\\.") + "\\[/img\\]")
	var out := bb
	for g: String in PATH:
		out = (_undo[g] as RegEx).sub(out, g, true)
	return out
