class_name GameSkin
extends RefCounted
## The look of the game in one place: palette, style boxes and a Theme built in code (no theme
## resource file, no downloaded fonts). Named GameSkin because Godot has a native 3D class Skin.
## Static helpers only (no autoload). Backlog "Skin layer": slice 1 moved the desk's palette and style
## boxes here, slice 2a the title screen, portrait and ending-sky palettes and the title's buttons, slice 2b-i
## the desk's font sizes, its Label/RichTextLabel/Button font overrides and its feel timings, and slice 2b-ii
## applies build_theme() at the desk root (dropping the desk overrides it duplicated), all with NO visual
## change, so the art pass only edits this file.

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
## Large text (TextFit): the size each text aims for; its normal size is the one it is built with.
const FILE_FONT := 20
const FILE_FONT_LARGE := 25
const CARD_FONT := 20
const CARD_FONT_LARGE := 25
const RULES_FONT_LARGE := 20
const GLASS_FONT_LARGE := 20
const GLASS_DENIED_FONT := 15
const GLASS_DENIED_FONT_LARGE := 19
const SLIP_FONT := 15
const SLIP_FONT_LARGE := 19
const BUTTON_FONT_LARGE := 22
const LEGEND_FONT_LARGE := 18

## The live Glass button: how much INK its box carries in each state (style_glass_button).
const GLASS_BUTTON_INK: Dictionary[String, float] = {"normal": 0.75, "hover": 0.88, "pressed": 1.0, "hover_pressed": 1.0}

## Title screen (title_screen.gd keeps its names as aliases): the pastel dome and its buttons.
const TITLE_SKY_TOP := Color("#f6d6df")
const TITLE_SKY_BOTTOM := BG  ## on purpose: the title sky fades into the desk paper
const TITLE_GROUND := Color("#e6d9c6")
const TITLE_SUN := Color("#f7c9a0")
const TITLE_DOME_FILL := Color(1, 1, 1, 0.28)
const TITLE_DOME_RIM := Color(1, 1, 1, 0.75)
const TITLE_TOWERS: Array[Color] = [Color("#bfe3f0"), Color("#e7c6e8"), Color("#c9e4c5"), Color("#f1c6d3")]
const TITLE_BUTTON_FONT := 22
const TITLE_SETTING_FONT := 16  ## the small sound / motion / text switches in the start screen's corner
const TITLE_BUTTON_BORDER := 3
const TITLE_BUTTON_CORNER := 8

## Named citizen's portrait (citizen_portrait.gd keeps its names as aliases).
const PORTRAIT_BACKDROP := Color("#f1c6d3")
const PORTRAIT_JUMPER := Color("#bfe3f0")
const PORTRAIT_SKIN := Color("#f2cfb6")
const PORTRAIT_SKIN_OLD := Color("#e6d5c8")
const PORTRAIT_HAIR_YOUNG := Color("#5a3b2e")
const PORTRAIT_HAIR_GREY := Color("#a9a39a")
const PORTRAIT_HAIR_WHITE := Color("#eeeae4")
const PORTRAIT_BLUSH := Color("#e8909f")

## The final sky on the ending card and the Glass panel (ending_sky.gd keeps its names as aliases).
const SKY_CLEAN := Color("#bfe3f0")
const SUN_CLEAN := Color("#ffd98a")
const SUN_SMOG := Color("#8a8070")
## The tiny city in the Glass panel (glass_city.gd), in clean air: the title's pastel towers (not its
## sky-blue one, which would vanish into the Glass sky) on the title's ground. Smog pulls them to SMOG.
const GLASS_TOWERS: Array[Color] = [TITLE_TOWERS[1], TITLE_TOWERS[2], TITLE_TOWERS[3]]
const GLASS_GROUND := TITLE_GROUND

## The ending's wordless image (ending_emblem.gd): shapes in INK plus these accents, each >= 3:1 on the card (tested).
const EMBLEM_LEAF := Color("#3f7d5c")  ## the seedling (GOOD is too light on the card)
const EMBLEM_SUN := Color("#a86a10")  ## the sun on the broadcast screen (SUN_CLEAN is too light on the card)

## Desk font sizes (desk.gd keeps these names as aliases; slice 2b).
const RECAP_FONT := 16
const STAMP_FONT := 26
const CONSEQUENCE_FONT := 18  ## the consequence line; the largest size the 1280x720 one-line fit allows
const ROLL_FONT := 14
const NAMED_FONT := 18  ## the named citizen's line under the roll call
const CLOCK_TICK_FONT := 14  ## "+9 CC" under the clerk's clock
## The hidden tracks as objects (track_object.gd): the clerk's dark lapel and the Board's pins, the underside of the desk
## (chalked in BG), the inspector's chair.
const LAPEL := Color("#3b4358")
const LAPEL_COLLAR := Color("#57617c")
const PINHOLE := Color("#8a90a3")
const PIN := SUN_CLEAN
const DESK_WOOD := Color("#57463b")
const CHAIR := RECAP
const CHAIR_SEAT := CITATION
const EDGE_DIM := 0.3  ## how dark the desk's edges get as the clerk's clock reaches 0 (edge_dim.gd)
const PIP_PX := 12  ## a Vitality pip shape's size on the file (art pass slice 2b; the 20 px text's "•" is ~7 px)

## Feel timings (seconds) and motion. The sim is updated instantly; these only animate what you see.
## desk.gd keeps these names as aliases (slice 2b); the art pass tunes them here.
const SLAM_TIME := 0.12
const SLAM_SCALE := 1.8  ## the stamp mark's size as it starts to land (shrunk for words that would overflow the file)
const GHOST_HOLD := 0.08  ## the mark springs back from its squash over this hold
const SQUASH := Vector2(1.15, 0.85)
const SHAKE_OFFSETS: Array[Vector2] = [Vector2(7, -4), Vector2(-6, 3), Vector2(4, 2), Vector2(-2, -1), Vector2.ZERO]
const SHAKE_STEP := 0.035
const SHAKE_DEAD := 1.6  ## a stamp that spends a citizen's last years lands harder
const SHAKE_PER_YEAR := 0.1  ## ...and every year it moved adds this much, up to
const SHAKE_LIVING := 1.5  ## this, always less than a death
const PAUSE_PER_YEAR := 0.04  ## hit-pause: the landed mark holds, squashed and still, this long per year it moved, up to
const PAUSE_MAX := 0.2  ## this; a death always takes it all
const AGE_TIME := 1.0  ## a named citizen's face ages on the approved file, and in the Glass, over this long
const CLOCK_ROLL := 0.6  ## the clerk's clock counts to its new number over this long
const GHOST_TIME := 0.3
const LAST_BEAT := 0.3  ## the desk stays empty this long after a shift's last file, so its pay is seen before the directive
const SLIDE_TIME := 0.25
const TILT_DEG := 0.8  ## small: the corners move ~5 px (6 on a 1680 wide window), inside FILE_CLIP_REACH; the file card leans this far while the mouse is over it (art pass slice 2a)
const TILT_TIME := 0.12
const FILE_CLIP_REACH := 8.0  ## px the file area shows past its slot: more than the tilt's corners, less than the desk's 16 px gap (enough up to ~2100 px wide)
const LEGEND_FONT := 14  ## the one-line pip legend after the pips (what "o" means)
const CONCLUDE_HOLD := 2.5  ## a pre-stamped file (her years already spent) rests on the desk this long, then moves on
const RECAL_START := 0.5
const RECAL_STRIKE := 0.4
const RECAL_TYPE_PER_CHAR := 0.06
const RECAL_ROW_GAP := 0.35
const ROLL_SCROLL_DELAY := 2.0  ## a long roll call rolls up by itself like end credits, after this pause
const SKY_FADE_IN := 1.0  ## the ending card opens on its sky alone: it fades in over this many seconds,
const SKY_HOLD := 1.5  ## holds alone this long,
const SKY_SETTLE := 1.0  ## then settles to its faint tint while the words fade in over this long
const ROLL_SCROLL_PER_PX := 0.04  ## seconds per pixel of overflow (~1 s per row)
const REVEAL_DEAD_STEP := 0.8  ## seconds per dead name,
const REVEAL_DEAD_BUDGET := 12.0  ## shared out when there are many dead names
const REVEAL_OTHERS_HOLD := 1.0
const REVEAL_FADE := 0.8
const REVEAL_SILENCE := 2.0  ## after Mira, before the ending title
const REVEAL_MAX := 30.0
const REVEAL_BPM := 72.0  ## the soft beat under each dead name (one lub-dub, ~0.8 s)
const SKIP_ARM := 0.4  ## a press this soon after the ending card opens is ignored (a double Enter/click on Clock out)

## The Board's sealed room behind the directive card (scripts/ui/sealed_room.gd): a dark panel, one blinking
## light, the directive typed out. Ink contrast on SEALED_BG is tested (>= 7:1, citation >= 4.5:1).
const SEALED_BG := Color("#17161d")
const SEALED_EDGE := Color("#3b3946")
const SEALED_INK := Color("#dcd8e4")
const SEALED_CITATION := Color("#f08a93")  ## the citation slip's red, lifted so it reads on the dark room
const SEALED_LIGHT := Color("#e5484d")
const SEALED_BLINK_PERIOD := 1.4
const SEALED_BLINK_ON := 0.35
const SEALED_TYPE_PER_CHAR := 0.012  ## the directive types in at this many seconds per character,
const SEALED_TYPE_MAX := 2.0  ## never longer than this (a click, a tap or Enter finishes it at once)

## Full-screen CRT/dither pass (2D art pass slice 3, scripts/ui/crt_overlay.gd + crt.gdshader). Static: no
## motion, no noise. Kept faint so the 14 px roll call and the legend stay readable at 1280x720.
const CRT_ON := true
const CRT_LAYER := 100  ## above every CanvasItem the desk and title screen draw
const CRT_STRENGTH := 1.0  ## 0 = screen unchanged
const CRT_LEVELS := 24.0  ## colour steps per channel before the ordered dither
const CRT_SCAN_DARK := 0.06  ## every other row this much darker
const CRT_SCAN_PX := 2.0
const CRT_VIGNETTE := 0.18
const CRT_DITHER_PX := 1.0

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


## The slip under the stamps: red for a citation, plain when it only says a file approved itself.
static func style_slip(p: PanelContainer, red: bool) -> void:
	p.add_theme_stylebox_override("panel", citation_box(PAD * 0.75) if red else panel_box(PAD * 0.75))


## The words by a file's fuse near its end: red ink on the file's own white, so they stay readable over it.
static func style_fuse_words(l: Label) -> void:
	l.add_theme_color_override("font_color", CITATION)
	l.add_theme_font_size_override("font_size", LABEL_FONT)


## The citation slip under the file.
static func citation_box(pad: float) -> StyleBoxFlat:
	return box(CITATION_BG, CITATION, 2, 4, pad)


## The "case concluded" tag in the title line: wider than tall.
static func concluded_box(pad_x: float, pad_y: float) -> StyleBoxFlat:
	var sb := box(BG.darkened(0.06), DEAD, 2, 4)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


## A rubber-stamp button tinted `col`: state name -> style box.
static func stamp_boxes(col: Color) -> Dictionary[String, StyleBoxFlat]:
	var looks := {
		"normal": [Color.WHITE, col],
		"hover": [Color.WHITE.lerp(col, 0.15), col],
		"pressed": [col, col.darkened(0.2)],
		"disabled": [BG.darkened(0.04), SMOG.lightened(0.4)],
	}
	var out: Dictionary[String, StyleBoxFlat] = {}
	for state: String in looks:
		out[state] = box(looks[state][0], looks[state][1], STAMP_BORDER, STAMP_CORNER)
	return out


## A rubber-stamp button tinted `col`: font colour name -> colour.
static func stamp_font_colors(col: Color) -> Dictionary[String, Color]:
	var out: Dictionary[String, Color] = {
		"font_color": col.darkened(0.2),
		"font_hover_color": col.darkened(0.3),
		"font_pressed_color": Color.WHITE,
		"font_disabled_color": SMOG.lightened(0.3),
	}
	return out


## A title-screen button (Begin is primary, Quit is not): state name -> style box.
static func title_button_boxes(primary: bool) -> Dictionary[String, StyleBoxFlat]:
	var base := ACCENT if primary else Color.WHITE
	var looks := {
		"normal": base,
		"hover": base.lightened(0.12) if primary else Color.WHITE.lerp(ACCENT, 0.12),
		"pressed": base.darkened(0.15),
	}
	var out: Dictionary[String, StyleBoxFlat] = {}
	for state: String in looks:
		out[state] = box(looks[state], ACCENT, TITLE_BUTTON_BORDER, TITLE_BUTTON_CORNER)
	return out


## A title-screen button's text colour in every state.
static func title_button_font(primary: bool) -> Color:
	return Color.WHITE if primary else INK


## The settings note's box (desk._build_note): the concluded slot's small grey tag.
static func style_note(p: PanelContainer) -> void:
	p.add_theme_stylebox_override("panel", concluded_box(PAD * 0.75, 4))


## A desk Label's font size and ink (desk._label calls this; slice 2b moved the per-node overrides here).
static func style_label(l: Label, size: int) -> void:
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", INK)


## A desk RichTextLabel's normal + bold font size and ink (desk._rich calls this).
static func style_rich(r: RichTextLabel, size: int) -> void:
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size)
	r.add_theme_color_override("default_color", INK)


## Re-inks a rich label that style_rich already styled (the directive card's sealed room swaps its ink).
static func set_rich_ink(r: RichTextLabel, ink: Color) -> void:
	r.add_theme_color_override("default_color", ink)


## A desk Button's default font size (desk._button calls this; a stamp button then sets STAMP_FONT).
static func style_button(b: Button) -> void:
	b.add_theme_font_size_override("font_size", BUTTON_FONT)


## The Glass button. Spent or locked: the engine's pale box stays, its words turn ink (the engine's were about
## 1.4:1). Live: the engine's words stay, its see-through boxes get more ink, darker when hovered and darkest when
## pressed, so every state reads >= 4.5:1 (tested; before: 3.8 live, 3.4 hovered) and looks switched on.
static func style_glass_button(b: Button) -> void:
	b.add_theme_color_override("font_disabled_color", INK)
	for state: String in GLASS_BUTTON_INK:
		# hover_pressed has no engine box (the engine draws pressed instead), so it starts from pressed.
		var look := b.get_theme_stylebox("pressed" if state == "hover_pressed" else state).duplicate() as StyleBoxFlat
		look.bg_color = Color(INK, GLASS_BUTTON_INK[state])
		b.add_theme_stylebox_override(state, look)


## The Glass button's words while a look would be the clerk's last (warn): the dark room's red, readable on its ink box.
static func warn_glass_button(b: Button, warn: bool) -> void:
	for key: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		if warn:
			b.add_theme_color_override(key, SEALED_CITATION)
		else:
			b.remove_theme_color_override(key)


## The ink of the clerk's clock and of the "+9 CC" under it.
static func ink_clock(l: Label, ink: Color) -> void:
	l.add_theme_color_override("font_color", ink)


## The game's Theme, built in code and applied at the desk root (desk._build_ui). The desk's plain panels take
## their box from it. style_label/style_rich/style_button still set ink and size per node, so a widget built
## before it joins the tree (and anything outside the desk) looks the same. The desk panels SHARE the Theme's
## panel box: to animate one panel's box, give it its own override first (never mutate the shared box).
static func build_theme() -> Theme:
	var t := Theme.new()
	t.set_color("font_color", "Label", INK)
	t.set_font_size("font_size", "Label", LABEL_FONT)
	t.set_color("default_color", "RichTextLabel", INK)
	t.set_font_size("font_size", "Button", BUTTON_FONT)
	t.set_stylebox("panel", "PanelContainer", panel_box(PAD))
	return t
