class_name DeskLamp
extends Control
## The small desk lamp right of the desk title (backlog Milestone 2 "Your clock"). Before calibration
## "truth" the clerk's own clock is never a number: this lamp flickers more often and deeper as the clock
## runs down (ShiftSim.lamp_flicker, 0 = steady), next to the lounge music's rising tempo. Drawn in code,
## wordless, no assets. Deterministic: the flicker pattern is a fixed hash of time slots, no rng.
## Test hooks: flicker, brightness_at(), is_dimmed(), shapes().

const SIZE := Vector2(44, 34)
const SLOT_S := 0.11  ## one flicker decision per slot
const DIP_SHARE := 0.45  ## at flicker 1, this share of slots dip
const DIP_DEPTH := 0.75  ## at flicker 1, a dip takes the light down this far
const SHADE := GameSkin.ACCENT
const BODY := GameSkin.RECAP
const BULB := GameSkin.SUN_CLEAN

var flicker := 0.0:
	set(v):
		flicker = clampf(v, 0.0, 1.0)
		_update_process()
		if out:
			_set_light(0.0)
		elif still:
			_set_light(1.0 - flicker * DIP_DEPTH)
		else:
			_set_light(brightness_at(_t, flicker))
## Reduced motion: no flicker; the light holds at the dip's depth instead, so it still dims as the clock runs down.
var still := false:
	set(v):
		still = v
		flicker = flicker  # re-runs the setter: light and processing
## The clerk's clock is empty (ShiftSim.clock_empty): no light at all, on any shift, whatever the flicker.
var out := false:
	set(v):
		out = v
		flicker = flicker  # re-runs the setter: light and processing
var _t := 0.0
var _light := 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = SIZE
	set_process(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		_update_process()


func _update_process() -> void:
	set_process(flicker > 0.0 and not still and not out and is_visible_in_tree())


## The light's brightness (0..1) t seconds in at this flicker: 1 at flicker 0; otherwise a slot dips when
## its fixed hash falls under flicker * DIP_SHARE, by flicker * DIP_DEPTH. Pure.
static func brightness_at(t: float, f: float) -> float:
	var fc := clampf(f, 0.0, 1.0)
	if fc <= 0.0:
		return 1.0
	var slot := floori(maxf(t, 0.0) / SLOT_S)
	var h := absf(fmod(sin(float(slot) * 12.9898 + 78.233) * 43758.5453, 1.0))
	return 1.0 - fc * DIP_DEPTH if h < fc * DIP_SHARE else 1.0


## Whether the light is dimmed right now.
func is_dimmed() -> bool:
	return _light < 1.0


func light() -> float:
	return _light


func _process(delta: float) -> void:
	_t += delta
	_set_light(brightness_at(_t, flicker))


func _set_light(b: float) -> void:
	if is_equal_approx(b, _light):
		return
	_light = b
	queue_redraw()


## The lamp for a box of size sz at light b: [{name, points, color}] in draw order. Pure.
static func shapes(sz: Vector2, b: float) -> Array[Dictionary]:
	var w := sz.x
	var h := sz.y
	var out: Array[Dictionary] = []
	var bulb := Vector2(w * 0.62, h * 0.5)
	# the glow under the shade: a soft cone whose alpha is the light
	out.append({"name": "glow", "color": Color(BULB, 0.45 * b), "points": PackedVector2Array([
		Vector2(w * 0.5, h * 0.46), Vector2(w * 0.76, h * 0.46), Vector2(w * 0.98, h * 0.94), Vector2(w * 0.3, h * 0.94)])})
	out.append({"name": "base", "color": BODY, "points": PackedVector2Array([
		Vector2(w * 0.04, h * 0.9), Vector2(w * 0.34, h * 0.9), Vector2(w * 0.34, h), Vector2(w * 0.04, h)])})
	out.append({"name": "arm", "color": BODY, "points": PackedVector2Array([
		Vector2(w * 0.17, h * 0.9), Vector2(w * 0.23, h * 0.9), Vector2(w * 0.5, h * 0.2), Vector2(w * 0.44, h * 0.16)])})
	out.append({"name": "bulb", "color": BULB.lerp(GameSkin.SMOG, 1.0 - b), "points": _circle(bulb, h * 0.11)})
	out.append({"name": "shade", "color": SHADE, "points": PackedVector2Array([
		Vector2(w * 0.46, h * 0.08), Vector2(w * 0.7, h * 0.08), Vector2(w * 0.84, h * 0.48), Vector2(w * 0.4, h * 0.48)])})
	return out


static func _circle(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 12:
		pts.append(c + Vector2.from_angle(TAU * i / 12.0) * r)
	return pts


func _draw() -> void:
	for s: Dictionary in shapes(size, _light):
		draw_colored_polygon(s["points"], s["color"])
