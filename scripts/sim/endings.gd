class_name Endings
extends RefCounted
## Picks the ending from final scores and flags. First ending whose conditions all hold wins.


static func condition_holds(cond: Dictionary, scores: Dictionary, flags: Dictionary) -> bool:
	if cond.has("flag"):
		return bool(flags.get(cond["flag"], false))
	var v := float(scores.get(cond["score"], 0))
	var t := float(cond["value"])
	match cond["op"]:
		">=":
			return v >= t
		">":
			return v > t
		"<=":
			return v <= t
		"<":
			return v < t
		"==":
			return v == t
	return false


static func pick(endings: Array, scores: Dictionary, flags: Dictionary) -> Dictionary:
	for e in endings:
		var ok := true
		for cond in e["conditions"]:
			if not condition_holds(cond, scores, flags):
				ok = false
				break
		if ok:
			return e
	return endings[endings.size() - 1]
