class_name CrtOverlay
extends CanvasLayer
## The full-screen CRT/dither pass (2D art pass slice 3): one CanvasLayer above everything the desk draws
## (title, desk, overlay card, ending sky), holding a ColorRect whose shader (crt.gdshader) re-draws the screen
## with ordered dither, faint scanlines and a vignette. Static (no TIME, no randomness), never takes the mouse,
## so every button below keeps its click area. Look tuned in GameSkin.CRT_*; GameSkin.CRT_ON false removes it.

const SHADER: Shader = preload("res://scripts/ui/crt.gdshader")

var rect: ColorRect


func _init() -> void:
	layer = GameSkin.CRT_LAYER
	name = "CrtOverlay"
	rect = ColorRect.new()
	rect.name = "CrtRect"
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.focus_mode = Control.FOCUS_NONE
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("strength", GameSkin.CRT_STRENGTH)
	mat.set_shader_parameter("levels", GameSkin.CRT_LEVELS)
	mat.set_shader_parameter("scan_dark", GameSkin.CRT_SCAN_DARK)
	mat.set_shader_parameter("scan_px", GameSkin.CRT_SCAN_PX)
	mat.set_shader_parameter("vignette", GameSkin.CRT_VIGNETTE)
	mat.set_shader_parameter("dither_px", GameSkin.CRT_DITHER_PX)
	rect.material = mat
	add_child(rect)


## The value the shader will use for `param` (tests read the look back from here).
func param(p: String) -> Variant:
	return (rect.material as ShaderMaterial).get_shader_parameter(p)
