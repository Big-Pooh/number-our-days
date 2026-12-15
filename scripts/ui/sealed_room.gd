class_name SealedRoom
extends Control
## The Board's sealed room (backlog "Board directives get a sealed-room visual"): drawn behind the directive
## card's content, it turns the pastel card into a dark panel with one small light blinking at its top centre.
## The desk types the directive's text in over it (desk._show_directive). Shapes only, no assets. The card's
## own style box is never touched (the skin checks pin it): this control paints over it, border included.
## Test hooks: bleed, lit_at(), is_lit(), light_centre().

const BG := GameSkin.SEALED_BG
const EDGE := GameSkin.SEALED_EDGE
const LIGHT := GameSkin.SEALED_LIGHT
const LIGHT_R := 5.0
const LIGHT_Y := 12.0  ## the light's centre, this far below the card's outer top edge (inside the top margin)
const BLINK_PERIOD := GameSkin.SEALED_BLINK_PERIOD
const BLINK_ON := GameSkin.SEALED_BLINK_ON

## How far the room reaches past this control's rect on every side: the card's whole content margin, so it
## covers the card's pastel border too.
var bleed := 0.0
var corner := 0.0:
	set(v):
		corner = v
		_room.set_corner_radius_all(int(v))
		queue_redraw()
## Reduced motion: the light stays on instead of blinking.
var still := false:
	set(v):
		if v == still:
			return
		still = v
		_restart()
var _lit := true
var _opened_ms := 0  ## the blink counts from when the room was shown, so every directive opens with the light on
var _room := StyleBoxFlat.new()  ## built once (not per redraw)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	set_process(false)
	_room.bg_color = BG
	_room.border_color = EDGE
	_room.set_border_width_all(2)


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		_restart()


func _restart() -> void:
	set_process(is_visible_in_tree() and not still)
	_opened_ms = Time.get_ticks_msec()
	_lit = true
	queue_redraw()


## Whether the light is on t seconds into its cycle: on for BLINK_ON, then off for the rest of BLINK_PERIOD.
static func lit_at(t: float) -> bool:
	return fposmod(t, BLINK_PERIOD) < BLINK_ON


func is_lit() -> bool:
	return _lit


## The light's centre in this control's coordinates (top centre of the card, inside its top margin).
func light_centre() -> Vector2:
	return Vector2(size.x * 0.5, -bleed + LIGHT_Y)


func _process(_delta: float) -> void:
	var on := lit_at((Time.get_ticks_msec() - _opened_ms) / 1000.0)
	if on != _lit:
		_lit = on
		queue_redraw()


func _draw() -> void:
	draw_style_box(_room, Rect2(Vector2(-bleed, -bleed), size + Vector2(bleed, bleed) * 2.0))
	var c := light_centre()
	# Off, the bulb still shows as a dim dot, so the eye knows where to look for the next blink.
	draw_circle(c, LIGHT_R, LIGHT if _lit else LIGHT.darkened(0.7))
	if _lit:
		draw_circle(c, LIGHT_R * 2.2, Color(LIGHT, 0.18))
