class_name FileFuse
extends Control
## The fuse on the file (Direction B1.3b): a line along the file card's top edge that burns down as the conveyor waits
## (ShiftSim.fuse_left). Near its end (ShiftSim.fuse_short) it grows thick and words stand beside the file's number, so
## the warning needs neither colour nor motion; it never counts seconds. Lies over the card's content and draws up into
## its padding, so the file loses no room. Never takes the mouse. Test hooks: left, short, words.

const LINE := 6.0  ## px, while there is time
const LINE_SHORT := 11.0  ## px, near the end
const RISE := 8.0  ## px the line's centre lies above the card's content (inside GameSkin.PAD)

var left := 0.0:  ## 1 (just arrived) .. 0
	set(v):
		v = clampf(v, 0.0, 1.0)
		if roundi(v * size.x) != roundi(left * size.x):  # redrawn only when a pixel moves
			queue_redraw()
		left = v
var short := false:
	set(v):
		if v != short:
			short = v
			words.visible = v
			queue_redraw()
var words := Label.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.visible = false
	words.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	words.grow_horizontal = Control.GROW_DIRECTION_BEGIN  # its right end stays put at any text size
	GameSkin.style_fuse_words(words)
	add_child(words)
	resized.connect(queue_redraw)


## Puts the words at the right end of the file's first line, `keep_right` px clear of the edge (a portrait stands there).
func place_words(keep_right: float, said: String) -> void:
	words.text = said
	TextFit.set_size(words, "font_size", GameSkin.SLIP_FONT_LARGE if GameSettings.large_text else GameSkin.LABEL_FONT)
	words.offset_right = -keep_right
	words.offset_left = -keep_right


func _draw() -> void:
	draw_rect(Rect2(0.0, -RISE - 1.0, size.x, 2.0), GameSkin.RECAP)  # where the whole fuse lay
	var h := LINE_SHORT if short else LINE
	draw_rect(Rect2(0.0, -RISE - h / 2.0, size.x * left, h), GameSkin.CITATION if short else GameSkin.INK)
