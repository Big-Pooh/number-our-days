class_name Content
extends RefCounted
## Loads and caches the JSON content in res://data. Pure data access, no scene dependencies.

const FILES := ["requests", "citizens", "shifts", "directives", "endings", "calibration", "glass", "tracks", "night", "audit"]

static var _cache: Dictionary = {}


static func load_all(force: bool = false) -> Dictionary:
	if not force and not _cache.is_empty():
		return _cache
	var out := {}
	for f in FILES:
		out[f] = load_json("res://data/%s.json" % f)
	_cache = out
	return out


static func load_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Content: cannot open %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Content: %s is not a JSON object" % path)
		return {}
	return parsed


static func request_by_id(content: Dictionary, id: String) -> Dictionary:
	for r in content["requests"]["requests"]:
		if r["id"] == id:
			return r
	return {}


static func directive_by_id(content: Dictionary, id: String) -> Dictionary:
	for d in content["directives"]["directives"]:
		if d["id"] == id:
			return d
	return {}


static func shift_for_day(content: Dictionary, day: int) -> Dictionary:
	for s in content["shifts"]["shifts"]:
		if int(s["day"]) == day:
			return s
	return {}


static func labels_for(content: Dictionary, calibration_id: String) -> Dictionary:
	for lvl in content["calibration"]["levels"]:
		if lvl["id"] == calibration_id:
			return lvl["labels"]
	return content["calibration"]["levels"][0]["labels"]
