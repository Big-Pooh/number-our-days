class_name CaseGen
extends RefCounted
## Deterministic case generation. Same seed + day = same cases.


static func make_cases(content: Dictionary, day: int, count: int, rng: RandomNumberGenerator, named_years: Dictionary) -> Array:
	var cit: Dictionary = content["citizens"]
	var reqs: Array = content["requests"]["requests"]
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
		else:
			var first: String = cit["first_names"][rng.randi_range(0, cit["first_names"].size() - 1)]
			var last: String = cit["last_names"][rng.randi_range(0, cit["last_names"].size() - 1)]
			c = {
				"id": "c_d%d_%d" % [day, i],
				"citizen": "",
				"name": "%s %s" % [first, last],
				"age": rng.randi_range(18, 78),
				"district": int(cit["districts"][rng.randi_range(0, cit["districts"].size() - 1)]),
				"wellness": rng.randi_range(15, 100),
				"years_left": snappedf(rng.randf_range(3.0, 55.0), 0.5),
				"named": false,
			}
		c["request"] = reqs[rng.randi_range(0, reqs.size() - 1)]
		out.append(c)
	return out
