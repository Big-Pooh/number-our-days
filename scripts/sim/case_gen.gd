class_name CaseGen
extends RefCounted
## Deterministic case generation. Same seed + day = same cases.


## `rules` + `min_deny` (from the shift's data): if fewer than `min_deny` files should be denied,
## unnamed files are re-dealt, earliest first (so shift 1's full tip sits near the DENY), with the
## same seeded rng until enough match a rule. A re-deal draws extra numbers from the shared rng, so
## on those seeds every LATER shift deals differently too (golden plans may move if seeds change).
const NAMED_LAST_SLOT := 1  ## 0-based: the named citizen's file is file 1 or file 2


static func make_cases(content: Dictionary, day: int, count: int, rng: RandomNumberGenerator, named_years: Dictionary, rules: Array = [], min_deny: int = 0) -> Array:
	var cit: Dictionary = content["citizens"]
	var out := []
	var named_slot := rng.randi_range(0, max(0, count - 1))
	for i in count:
		var c := {}
		if i == named_slot and not cit["named"].is_empty():
			var n: Dictionary = cit["named"][0]
			c = {
				"id": "%s_d%d" % [n["id"], day],
				"citizen": n["id"],
				"name": n["name"],
				"age": int(n["age"]) + day - 1,
				"district": int(n["district"]),
				"wellness": rng.randi_range(45, 90),
				"years_left": float(named_years.get(n["id"], n["years_left"])),
				"named": true,
			}
			c["request"] = _random_request(content, rng)
		else:
			c = _random_case(content, day, i, rng)
		out.append(c)
	_ensure_denials(content, day, out, rng, rules, min_deny)
	_pin_named_early(out, named_slot)
	return out


## The named citizen (Mira) is always file 1 or 2, so a first-time tester meets her early in every
## shift (playtest 2026-12-04). The deal itself is unchanged (same rng draws, same files, same
## re-deals); only her file moves forward, to slot named_slot % 2, and the others keep their order.
static func _pin_named_early(cases: Array, named_slot: int) -> void:
	if named_slot <= NAMED_LAST_SLOT or named_slot >= cases.size() or not bool(cases[named_slot]["named"]):
		return
	var c: Dictionary = cases[named_slot]
	cases.remove_at(named_slot)
	cases.insert(named_slot % (NAMED_LAST_SLOT + 1), c)


static func _random_request(content: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var reqs: Array = content["requests"]["requests"]
	return reqs[rng.randi_range(0, reqs.size() - 1)]


static func _random_case(content: Dictionary, day: int, i: int, rng: RandomNumberGenerator) -> Dictionary:
	var cit: Dictionary = content["citizens"]
	var first: String = cit["first_names"][rng.randi_range(0, cit["first_names"].size() - 1)]
	var last: String = cit["last_names"][rng.randi_range(0, cit["last_names"].size() - 1)]
	var c := {
		"id": "c_d%d_%d" % [day, i],
		"citizen": "",
		"name": "%s %s" % [first, last],
		"age": rng.randi_range(18, 78),
		"district": int(cit["districts"][rng.randi_range(0, cit["districts"].size() - 1)]),
		"wellness": rng.randi_range(15, 100),
		"years_left": snappedf(rng.randf_range(3.0, 55.0), 0.5),
		"named": false,
	}
	c["request"] = _random_request(content, rng)
	return c


const REDEAL_TRIES := 64  ## per forced denial; P(no deny) for the shift-1 rule is ~(0.71)^64


static func _ensure_denials(content: Dictionary, day: int, cases: Array, rng: RandomNumberGenerator, rules: Array, min_deny: int) -> void:
	if min_deny <= 0 or rules.is_empty():
		return
	var denies := 0
	var open: Array[int] = []  ## unnamed files that would be approved
	for i in cases.size():
		if Rules.correct_verdict(cases[i], rules) == "deny":
			denies += 1
		elif not bool(cases[i]["named"]):
			open.append(i)
	while denies < min_deny and not open.is_empty():
		var i: int = open.pop_front()
		for t in REDEAL_TRIES:
			var c := _random_case(content, day, i, rng)
			if Rules.correct_verdict(c, rules) == "deny":
				cases[i] = c
				denies += 1
				break
