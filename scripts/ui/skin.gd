class_name GameSkin
extends RefCounted
## The look of the game in one place: palette, style boxes and a Theme built in code (no theme
## resource file, no downloaded fonts). Named GameSkin because Godot has a native 3D class Skin.
## Static helpers only (no autoload). Backlog "Skin layer", slice 1: the desk's
## palette and style boxes moved here with NO visual change; the title screen, portrait and sky, the
## per-node font overrides and applying the Theme follow in slice 2, so the art pass only edits this file.

## Desk palette (values unchanged from desk.gd).
const BG := Color("#f4efe6")
const INK := Color("#2b2a33")
const ACCENT := Color("#d9708f")
const GOOD := Color("#5c9e7a")
const SMOG := Color("#6f6a5e")
const CITATION := Color("#b8323f")
const RECAP := Color("#5a5866")  ## muted ink for the ending recap
const DEAD := Color("#4a4852")  ## the stamp mark when an approval spends a citizen's last years
const CITATION_BG := Color("#fbe9e9")
const PANEL_BG := Color.WHITE

## Inner padding of a desk panel (desk.PAD reads this, so the Theme cannot drift from the desk).
const PAD := 16

## Default font sizes the desk uses for its widgets (the Theme carries them for slice 2).
const BUTTON_FONT := 18
const LABEL_FONT := 16

## Stamp button: border width and corner radius for every state.
const STAMP_BORDER := 4
const STAMP_CORNER := 6


## One flat box. margin < 0 leaves the content margins at Godot's default.
static func box(bg: Color, border: Color, border_w: int, corner: int, margin: float = -1.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(corner)
	if margin >= 0.0:
		sb.set_content_margin_all(margin)
	return sb


## The white panel every desk block sits in.
static func panel_box(pad: float) -> StyleBoxFlat:
	return box(PANEL_BG, INK, 2, 0, pad)


## The overlay card (shift intro, summary, ending).
static func overlay_box(border_w: int, corner: int, margin: float) -> StyleBoxFlat:
	return box(BG, ACCENT, border_w, corner, margin)


## The citation slip under the file.
static func citation_box(pad: float) -> StyleBoxFlat:
	return box(CITATION_BG, CITATION, 2, 4, pad)


## The "case concluded" tag in the corner: wider than tall.
static func concluded_box(pad_x: float, pad_y: float) -> StyleBoxFlat:
	var sb := box(BG.darkened(0.06), DEAD, 2, 4)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


## A rubber-stamp button tinted `col`: state name -> style box.
static func stamp_boxes(col: Color) -> Dictionary:
	var looks := {
		"normal": [Color.WHITE, col],
		"hover": [Color.WHITE.lerp(col, 0.15), col],
		"pressed": [col, col.darkened(0.2)],
		"disabled": [BG.darkened(0.04), SMOG.lightened(0.4)],
	}
	var out := {}
	for state: String in looks:
		out[state] = box(looks[state][0], looks[state][1], STAMP_BORDER, STAMP_CORNER)
	return out


## A rubber-stamp button tinted `col`: font colour name -> colour.
static func stamp_font_colors(col: Color) -> Dictionary:
	return {
		"font_color": col.darkened(0.2),
		"font_hover_color": col.darkened(0.3),
		"font_pressed_color": Color.WHITE,
		"font_disabled_color": SMOG.lightened(0.3),
	}


## The game's Theme, built in code. Not applied yet (slice 2 applies it and drops the per-node
## overrides it duplicates); built now so tests can pin it to the desk's current look.
static func build_theme() -> Theme:
	var t := Theme.new()
	t.set_color("font_color", "Label", INK)
	t.set_font_size("font_size", "Label", LABEL_FONT)
	t.set_color("default_color", "RichTextLabel", INK)
	t.set_font_size("font_size", "Button", BUTTON_FONT)
	t.set_stylebox("panel", "PanelContainer", panel_box(PAD))
	return t
