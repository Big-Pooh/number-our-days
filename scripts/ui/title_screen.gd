class_name TitleScreen
extends Control
## The start screen: the game's name, Begin, Quit, and a wordless pastel dome drawn with Polygon2D.
## Built in code. Text comes from data/shifts.json "title_screen". It only emits signals; the desk
## decides what Begin and Quit do. Test hooks: is_open, begin_button, quit_button, title_label, art.

signal begin_pressed
signal quit_pressed

const C_INK := Color("#2b2a33")
const C_ACCENT := Color("#d9708f")
const FADE_IN := 0.6
const FADE_OUT := 0.35

## The dome scene, as fractions of the screen. Towers: [centre x, width, height] (inside the dome).
const HORIZON := 0.8
const DOME_CENTRE_X := 0.5
const DOME_RADIUS := Vector2(0.3, 0.42)
const TOWERS: Array[Array] = [
	[0.30, 0.040, 0.16], [0.35, 0.045, 0.27], [0.41, 0.050, 0.21], [0.47, 0.055, 0.34],
	[0.53, 0.045, 0.25], [0.59, 0.050, 0.30], [0.65, 0.040, 0.18], [0.70, 0.035, 0.11],
]
const TOWER_COLOURS: Array[Color] = [Color("#bfe3f0"), Color("#e7c6e8"), Color("#c9e4c5"), Color("#f1c6d3")]
const SKY_TOP := Color("#f6d6df")
const SKY_BOTTOM := Color("#f4efe6")
const GROUND := Color("#e6d9c6")
const SUN := Color("#f7c9a0")
const DOME_FILL := Color(1, 1, 1, 0.28)
const DOME_RIM := Color(1, 1, 1, 0.75)
const ARC_STEPS := 48

var is_open := true
var begin_button: Button
var quit_button: Button
var title_label: Label
var art: Node2D
var _row: HBoxContainer
var _polys: Array[Polygon2D] = []
var _tween: Tween


## text: the "title_screen" dict from data/shifts.json. can_quit: false on the web (no window to close).
func setup(text: Dictionary, can_quit: bool) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	art = Node2D.new()
	add_child(art)
	for i in dome_shapes(Vector2(1280, 720)).size():
		var p := Polygon2D.new()
		art.add_child(p)
		_polys.append(p)

	title_label = Label.new()
	title_label.text = String(text.get("name", "Number Our Days"))
	title_label.add_theme_font_size_override("font_size", 60)
	title_label.add_theme_color_override("font_color", C_INK)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title_label.offset_top = 48
	add_child(title_label)

	var row := HBoxContainer.new()
	_row = row
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	row.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	row.offset_top = -100
	row.offset_bottom = -36
	add_child(row)
	begin_button = _button("%s  (Enter)" % String(text.get("begin", "Begin")), true)
	begin_button.pressed.connect(func(): begin_pressed.emit())
	row.add_child(begin_button)
	quit_button = _button(String(text.get("quit", "Quit")), false)
	quit_button.pressed.connect(func(): quit_pressed.emit())
	quit_button.visible = can_quit
	row.add_child(quit_button)

	_layout_art()
	resized.connect(_layout_art)
	# The art covers the desk from frame 0; only the words fade in.
	title_label.modulate.a = 0.0
	row.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(title_label, "modulate:a", 1.0, FADE_IN)
	_tween.parallel().tween_property(row, "modulate:a", 1.0, FADE_IN)


## Fades out and stops taking input at once (the desk underneath is live immediately).
func close() -> void:
	if not is_open:
		return
	is_open = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	begin_button.disabled = true
	quit_button.disabled = true
	for c: Control in [_row, begin_button, quit_button, title_label]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 0.0, FADE_OUT)
	_tween.tween_callback(func(): visible = false)


## Pure geometry: the wordless dome scene for a screen of size sz, back to front.
## Each entry: {name, points: PackedVector2Array, color: Color, vertex_colors (optional)}.
static func dome_shapes(sz: Vector2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var hy := sz.y * HORIZON
	out.append({"name": "sky", "points": _rect(0, 0, sz.x, hy), "color": SKY_TOP,
		"vertex_colors": PackedColorArray([SKY_TOP, SKY_TOP, SKY_BOTTOM, SKY_BOTTOM])})
	out.append({"name": "sun", "points": _ellipse(Vector2(sz.x * 0.78, sz.y * 0.24), Vector2.ONE * sz.y * 0.06, 0.0, TAU), "color": SUN})
	out.append({"name": "ground", "points": _rect(0, hy, sz.x, sz.y), "color": GROUND})
	var centre := Vector2(sz.x * DOME_CENTRE_X, hy)
	var r := Vector2(sz.x * DOME_RADIUS.x, sz.y * DOME_RADIUS.y)
	out.append({"name": "dome", "points": _ellipse(centre, r, PI, TAU), "color": DOME_FILL})
	for i in TOWERS.size():
		var t: Array = TOWERS[i]
		var w: float = sz.x * float(t[1])
		var h: float = sz.y * float(t[2])
		var x: float = sz.x * float(t[0]) - w / 2.0
		out.append({"name": "tower", "points": _rect(x, hy - h, x + w, hy), "color": TOWER_COLOURS[i % TOWER_COLOURS.size()]})
	# The rim: a thin band between two half-ellipses.
	var outer := _ellipse(centre, r, PI, TAU)
	var inner := _ellipse(centre, r - Vector2.ONE * maxf(sz.y * 0.008, 3.0), PI, TAU)
	inner.reverse()
	out.append({"name": "rim", "points": outer + inner, "color": DOME_RIM})
	return out


func _layout_art() -> void:
	var shapes := dome_shapes(size if size.x > 0.0 else Vector2(1280, 720))
	for i in shapes.size():
		var s: Dictionary = shapes[i]
		_polys[i].polygon = s["points"]
		_polys[i].color = s["color"]
		_polys[i].vertex_colors = s.get("vertex_colors", PackedColorArray())


static func _rect(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])


## Points on an ellipse from angle a0 to a1 (PI..TAU is the upper half, since y grows downward).
static func _ellipse(c: Vector2, r: Vector2, a0: float, a1: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in ARC_STEPS + 1:
		var a := lerpf(a0, a1, float(i) / ARC_STEPS)
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	return pts


func _button(text: String, primary: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(200, 56)
	b.add_theme_font_size_override("font_size", 22)
	b.focus_mode = Control.FOCUS_NONE
	for state: String in ["normal", "hover", "pressed"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = C_ACCENT if primary else Color.WHITE
		if state == "hover":
			sb.bg_color = sb.bg_color.lightened(0.12) if primary else Color.WHITE.lerp(C_ACCENT, 0.12)
		elif state == "pressed":
			sb.bg_color = sb.bg_color.darkened(0.15)
		sb.border_color = C_ACCENT
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(8)
		b.add_theme_stylebox_override(state, sb)
	var fc := Color.WHITE if primary else C_INK
	for k: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, fc)
	return b
