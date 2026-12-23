class_name EdgeDim
extends Control
## The desk's edges close in as the clerk's clock runs out (Direction B1.2; ShiftSim.clock_danger): four dark bands,
## darkest at the screen's border, nothing at `strength` 0. Drawn in code, still (no motion switch needed), never takes
## the mouse. It lies over the desk and under every card.

const DEPTH := 60.0  ## px the darkness reaches in from the border (shallow: the red clock number must keep 4.5:1, tested)

var strength := 0.0:
	set(v):
		strength = clampf(v, 0.0, 1.0)
		visible = strength > 0.0
		queue_redraw()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	visible = false


func _draw() -> void:
	var dark := Color(GameSkin.SEALED_BG, GameSkin.EDGE_DIM * strength)
	var none := Color(dark, 0.0)
	var o := [Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)]
	var i := [Vector2(DEPTH, DEPTH), Vector2(size.x - DEPTH, DEPTH), size - Vector2(DEPTH, DEPTH), Vector2(DEPTH, size.y - DEPTH)]
	for k in 4:
		var n := (k + 1) % 4
		draw_polygon(PackedVector2Array([o[k], o[n], i[n], i[k]]), PackedColorArray([dark, dark, none, none]))
