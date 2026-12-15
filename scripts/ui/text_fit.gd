class_name TextFit
extends RefCounted
## Large text (backlog "Settings", slice 2; GameSettings.large_text). Every text has its normal size and a large
## one. At normal size the text keeps exactly its normal size. At large size it takes the biggest size, from large
## down to normal, that still fits its room, so a long card reads a little smaller instead of being cut or scrolled.
## Static and stateless: the desk calls these after a text or its room changed (desk._fit_texts).

const ITALICS := 16  ## the engine's default italics size, which the desk's rich texts use at normal size


## Sizes a rich text for `room` px of height (its own width is already laid out). Returns the size used.
static func rich(r: RichTextLabel, normal: int, large: int, room: float) -> int:
	var s := large if GameSettings.large_text else normal
	set_rich(r, s, normal)
	while s > normal and r.get_content_height() > room:
		s -= 1
		set_rich(r, s, normal)
	return s


## Sizes a wrapping label for `room` px of height. Measured beside the label: a label that tried on a size too
## big would keep the height it grew to.
static func label(l: Label, normal: int, large: int, room: float) -> int:
	var s := large if GameSettings.large_text else normal
	while s > normal and _label_height(l, s) > room:
		s -= 1
	set_size(l, "font_size", s)
	return s


static func _label_height(l: Label, s: int) -> float:
	var font := l.get_theme_font("font")
	var p := TextParagraph.new()
	p.width = l.size.x
	p.add_string(l.text, font, s)
	var gap := l.get_theme_constant("line_spacing")
	return p.get_line_count() * (ceilf(font.get_height(s)) + gap) - gap


## Sizes a card's buttons, all alike, so that the widest is at most `width` px.
static func buttons(bs: Array, normal: int, large: int, width: float) -> int:
	var s := large if GameSettings.large_text else normal
	while true:
		var widest := 0.0
		for b: Button in bs:
			set_size(b, "font_size", s)
			widest = maxf(widest, b.get_combined_minimum_size().x)
		if s <= normal or widest <= width:
			break
		s -= 1
	return s


## Normal, bold and italics together: italics grow by as much as the rest.
static func set_rich(r: RichTextLabel, s: int, normal: int) -> void:
	set_size(r, "normal_font_size", s)
	set_size(r, "bold_font_size", s)
	set_size(r, "italics_font_size", ITALICS + s - normal)


## Gives `to` the sizes `from` has now (the stamped ghost leaves looking like the file it copies).
static func copy_rich(from: RichTextLabel, to: RichTextLabel) -> void:
	for key: String in ["normal_font_size", "bold_font_size", "italics_font_size"]:
		set_size(to, key, from.get_theme_font_size(key))


static func set_size(c: Control, key: String, s: int) -> void:
	if c.get_theme_font_size(key) != s:  # an unchanged size costs no new layout
		c.add_theme_font_size_override(key, s)
