class_name CaseGen
extends RefCounted
## Deterministic case generation. Same seed + day = same cases.


const NAMED_LAST_SLOT := 1  ## 0-based: the named citizen's file is file 1 or file 2
const PROTECT_YEARS := 10.0  ## = ShiftSim.PROTECT_THRESHOLD_YEARS (pinned by _test_unnamed_death_dealing)


## `rules` + `min_deny` (from the shift's data): if fewer than `min_deny` files should be denied,
## unnamed files are re-dealt, earliest first (so shift 1's full tip sits near the DENY), with the
## same seeded rng until enough match a rule. A re-deal draws extra numbers from the shared rng, so
## on those seeds every LATER shift deals differently too (golden plans may move if seeds change).
## The named citizen is moved to file 1 or 2 BEFORE the re-deal, so the re-dealt DENY is still the
## earliest unnamed file (file 1 or 2, under shift 1's tips). `deny_under_tips` (data) then also puts
## a DENY among files 1-2 on every seed: see _deny_under_tips (a swap, no rng draws).
## `doomed` (data: shifts[].doomed) is how many unnamed files are dealt with years in (cost-1, cost]
## (approving one kills a stranger): see _deal_doomed. Every other unnamed file is kept alive by it.
## `used_names` (ShiftSim.used_names, the run so far): names dealt to strangers on earlier shifts. No stranger
## takes one, and this shift's strangers are added to it (before the cameos, so the name a cameo covers is
## counted too). Strangers' names stay unique in the whole run (Strangers' names slice 2, 12-17 panel).
static func make_cases(content: Dictionary, day: int, count: int, rng: RandomNumberGenerator, named_years: Dictionary, rules: Array = [], min_deny: int = 0, deny_under_tips: bool = false, doomed: int = 0, used_names: Dictionary = {}) -> Array:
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
			_apply_authored_day(content, n, c, day)
		else:
			c = _random_case(content, day, i, rng)
		out.append(c)
	_pin_named_early(out, named_slot, day)
	_ensure_denials(content, day, out, rng, rules, min_deny)
	_unique_names(cit, out, used_names)
	for c: Dictionary in out:
		if not bool(c["named"]):
			used_names[String(c["name"])] = true
	if deny_under_tips and not rules.is_empty():
		_deny_under_tips(out, rules, day)
	_apply_cameos(content, out, rules)
	_deal_doomed(out, rules, doomed)
	return out


## No two strangers share a name within one shift, and none has a name the story uses (data/citizens.json
## reserved_names, e.g. the citizen in shift 3's directive). The first file with a name keeps it; a repeat or
## a reserved name steps to the next name (first_names x last_names order) that nobody on the shift has.
## Only names change, with no rng draws. Runs after the re-deals (they draw names) and before the cameos, so
## a cameo-free twin deals the same names. `used` (names from earlier shifts of the run) counts like a
## reserved name, so names do not repeat BETWEEN shifts either; roll_call.same_name stays as a safety net.
static func _unique_names(cit: Dictionary, cases: Array, used: Dictionary = {}) -> void:
	var all: Array[String] = []
	for f: String in cit["first_names"]:
		for l: String in cit["last_names"]:
			all.append("%s %s" % [f, l])
	var seen := {}  # reserved, or on an earlier file
	for n: String in cit.get("reserved_names", []):
		seen[n] = true
	for n: String in used:
		seen[n] = true
	var taken := seen.duplicate()  # + every dealt name, so a step never takes a later file's name
	for c: Dictionary in cases:
		taken[String(c["name"])] = true
	for c: Dictionary in cases:
		if bool(c["named"]):
			continue
		if seen.has(String(c["name"])):
			var at := all.find(String(c["name"]))
			for k in range(1, all.size()):
				var next := all[(at + k) % all.size()]
				if not taken.has(next):
					c["name"] = next
					taken[next] = true
					break
		seen[String(c["name"])] = true


## Recurring cameo citizens (data/citizens.json cameos; Milestone 3 "Second named citizen", slice 1):
## on a shift whose rules include the cameo's `rule`, one unnamed file the rules already DENY takes the
## cameo's name, age (pinned, never + day: 12-14 panel) and district, plus "cameo" = its id; a file whose
## request is in the cameo's `requests` is taken first (a child asks for small things), any other only when
## the shift has none (her >= 90% presence on her rule's shifts is a protected check). A file already in the
## cameo's district goes first, else the earliest such file; none -> no cameo that shift. The file keeps
## `named` false, its request, wellness and years, and must still be a DENY after the overlay (else it is
## left as dealt), so no verdict, score or golden plan moves. No rng draws. Pure. Runs BEFORE _deal_doomed
## so the pick never depends on `doomed` (the protected "no extra rng" check compares names with doomed
## erased). It skips the file a one-death _deal_doomed would pick (a dry run on a deep copy, always with
## doomed = 1, so the pick is the same with or without `doomed` in the data): a child is never the
## doomed file while shifts deal at most one (pinned by _test_cameo_child).
static func _apply_cameos(content: Dictionary, cases: Array, rules: Array) -> void:
	var rule_ids := {}
	for r: Dictionary in rules:
		rule_ids[String(r.get("id", ""))] = true
	var taken := {}
	var dry := cases.duplicate(true)
	_deal_doomed(dry, rules, 1)
	for i in dry.size():
		if not bool(dry[i]["named"]) and doomed_years(dry[i]):
			taken[i] = true
	for cam: Dictionary in content["citizens"].get("cameos", []):
		if not rule_ids.has(String(cam.get("rule", ""))):
			continue
		var small: Array = cam.get("requests", [])  # preferred: a child's small requests (empty = any)
		var pick := _cameo_pick(cases, rules, cam, taken, small)
		if pick < 0:  # none this shift: any rule-DENY file not on her `never_requests` (QA 12-14)
			pick = _cameo_pick(cases, rules, cam, taken, [], cam.get("never_requests", []))
		if pick < 0 and not small.is_empty():
			pick = _cameo_pick(cases, rules, cam, taken, [])  # still none: any rule-DENY file (keeps >= 90%)
		if pick < 0:
			continue
		var over: Dictionary = cases[pick].duplicate()
		over["name"] = String(cam["name"])
		over["age"] = int(cam["age"])  # pinned: a child does not age 9 -> 15 in one week (12-14 panel)
		over["district"] = int(cam["district"])
		over["cameo"] = String(cam["id"])
		if Rules.correct_verdict(over, rules) != "deny":
			continue
		cases[pick] = over
		taken[pick] = true


## The cameo's file: an unnamed, untaken rule-DENY file whose request is in `only` (any when empty) and not
## in `avoid`, one in
## the cameo's district first, else the earliest; -1 when none. Pure.
static func _cameo_pick(cases: Array, rules: Array, cam: Dictionary, taken: Dictionary, only: Array, avoid: Array = []) -> int:
	var pick := -1
	for i in cases.size():
		var c: Dictionary = cases[i]
		if bool(c["named"]) or taken.has(i) or Rules.correct_verdict(c, rules) != "deny":
			continue
		var req := String(c.get("request", {}).get("id", ""))
		if (not only.is_empty() and not only.has(req)) or avoid.has(req):
			continue
		if int(c["district"]) == int(cam["district"]):
			return i
		if pick < 0:
			pick = i
	return pick


## Unnamed deaths are dealt, never left to chance (balance 12-08, streamliner 12-10 P2): first every
## unnamed file whose approval would kill (years <= its request's cost) is lifted to cost + 0.5 (alive,
## still under the protect threshold, so its conscience effect is unchanged), so shifts without `doomed`
## (1-3, the demo) are death-free; then `doomed` unnamed files get years cost or cost - 0.5 (snapped like
## every file, always > 0), i.e. in (cost-1, cost]. Which file, by priority: one the rules APPROVE whose
## approval already leaves it under ShiftSim's protect threshold (the rule-following clerk meets the
## death, and every score works out exactly as before), else one the rules DENY (scores for a
## rule-following clerk unchanged), else any unnamed file (the only case that costs the rule-follower
## a conscience point; 8 of 200 seeds, pinned by _test_unnamed_death_dealing). The pick and the half-year come from the
## seeded deal itself (the unnamed files' wellness), with NO extra rng draws, so every later shift deals exactly
## as before. Runs last in make_cases, after the re-deals; years drive no rule, so no verdict changes.
static func _deal_doomed(cases: Array, rules: Array, doomed: int) -> void:
	for c: Dictionary in cases:
		if not bool(c["named"]) and doomed_years(c):
			c["years_left"] = cost_of(c) + 0.5
	var mix := 0
	for c: Dictionary in cases:
		if not bool(c["named"]):  # unnamed only: her authored wellness must not move the pick
			mix += int(c.get("wellness", 0))
	for k in doomed:
		var pools: Array = [[], [], []]  # approve + already under the threshold, deny, any
		for i in cases.size():
			var c: Dictionary = cases[i]
			if bool(c["named"]) or doomed_years(c):
				continue
			pools[2].append(i)
			if Rules.correct_verdict(c, rules) == "deny":
				pools[1].append(i)
			elif float(c["years_left"]) - cost_of(c) < PROTECT_YEARS:
				pools[0].append(i)
		for pool: Array in pools:
			if pool.is_empty():
				continue
			var c: Dictionary = cases[pool[(mix + k) % pool.size()]]
			var cost := cost_of(c)
			c["years_left"] = cost if cost <= 0.5 or floori(float(mix) / pool.size()) % 2 == 0 else cost - 0.5
			break


## Consent files (Direction B1.4): `count` strangers who know the price and ask anyway. An ordinary file is marked
## "consent" and its request carries the citizen's own words as a note; ShiftSim.decide() has no right verdict for it.
## The pick: never named, a cameo or doomed, never file 1 (it may still show yesterday's words, or a tip), only a file
## no rule touches (so its numbers never contradict "today's rules do not cover this file") and only a request of at
## most consent.max_years by someone with years enough for it; a shift without such a file (about 1 in 11) deals none. Requests are never swapped: a
## rule-follower's pay stays what it was, and the clerks who live on a hair do not die of it. Of those files, the one
## with the MOST years left; it is then dealt few (what an approval leaves: consent.left_min + 0..left_steps - 1 half
## years), so the wish weighs something. The words are for calibration `level`; `turn` (seed + day) picks the line:
## two shifts in a row never say the same. No rng draws. Runs last.
static func deal_consent(content: Dictionary, cases: Array, rules: Array, count: int, level: String, turn: int) -> void:
	var data: Dictionary = content["citizens"].get("consent", {})
	var lines: Array = data.get("lines", {}).get(level, [])
	if lines.is_empty():
		return
	for k in count:
		var pick := {}
		for i in range(1, cases.size()):
			var c: Dictionary = cases[i]
			if bool(c["named"]) or String(c.get("cameo", "")) != "" or c.has("consent") or doomed_years(c) \
				or cost_of(c) > float(data["max_years"]) or float(c["years_left"]) < cost_of(c) + float(data["left_min"]) or Rules.correct_verdict(c, rules) == "deny":
				continue
			if pick.is_empty() or float(c["years_left"]) > float(pick["years_left"]):
				pick = c
		if pick.is_empty():
			return
		pick["consent"] = true
		pick["request"] = (pick["request"] as Dictionary).duplicate()  # the content's own request must not get the note
		pick["request"]["note"] = String(lines[posmod(turn + k, lines.size())])
		var left := float(data["left_min"]) + 0.5 * posmod(int(pick["wellness"]), int(data["left_steps"]))
		pick["years_left"] = minf(float(pick["years_left"]), cost_of(pick) + left)


static func cost_of(c: Dictionary) -> float:
	return float(c.get("request", {}).get("years_cost", 0.0))


## True when the file's years are in (0, cost]: approving it spends all of them (as ShiftSim.approval_kills).
static func doomed_years(c: Dictionary) -> bool:
	var y := float(c.get("years_left", 0.0))
	return y > 0.0 and y <= cost_of(c)


## Shift 1's tips sit on files 1-2 and Mira (always APPROVE) takes one of those slots, so the tutorial
## DENY could land on file 3-4, after the tips (playtest 2026-12-05, before this fix: 127/200 seeds had it under them).
## If no file among 1-2 should be denied, the first later DENY swaps places with the first unnamed
## file among 1-2. No rng draws, so the rest of the run deals exactly as before. Ids are renumbered.
static func _deny_under_tips(cases: Array, rules: Array, day: int) -> void:
	var early := mini(NAMED_LAST_SLOT + 1, cases.size())
	var slot := -1
	for i in early:
		if Rules.correct_verdict(cases[i], rules) == "deny":
			return
		if slot < 0 and not bool(cases[i]["named"]):
			slot = i
	if slot < 0:
		return
	for j in range(early, cases.size()):
		if not bool(cases[j]["named"]) and Rules.correct_verdict(cases[j], rules) == "deny":
			var c: Dictionary = cases[slot]
			cases[slot] = cases[j]
			cases[j] = c
			for i in cases.size():
				if not bool(cases[i]["named"]):
					cases[i]["id"] = "c_d%d_%d" % [day, i]
			return


## The named citizen (Mira) is always file 1 or 2, so a first-time tester meets her early in every
## shift (playtest 2026-12-04). The rng draws are unchanged; her file moves forward to slot
## named_slot % 2 and the others keep their order. Unnamed ids are renumbered to their new position
## (c_d<day>_<index>), so they stay unique when _ensure_denials re-deals a slot.
static func _pin_named_early(cases: Array, named_slot: int, day: int) -> void:
	if named_slot <= NAMED_LAST_SLOT or named_slot >= cases.size() or not bool(cases[named_slot]["named"]):
		return
	var c: Dictionary = cases[named_slot]
	cases.remove_at(named_slot)
	cases.insert(named_slot % (NAMED_LAST_SLOT + 1), c)
	for i in cases.size():
		if not bool(cases[i]["named"]):
			cases[i]["id"] = "c_d%d_%d" % [day, i]


## A named citizen's authored visit for this day (data/citizens.json named[].requests_by_day, day 1
## first): replaces the drawn request with the authored one (plus her own words in request.note) and,
## when given, her wellness. Applied AFTER the rng draws, so every other file deals exactly as before.
static func _apply_authored_day(content: Dictionary, n: Dictionary, c: Dictionary, day: int) -> void:
	var by_day: Array = n.get("requests_by_day", [])
	if day < 1 or day > by_day.size():
		return
	var a: Dictionary = by_day[day - 1]
	var found := false
	for r: Dictionary in content["requests"]["requests"]:
		if String(r["id"]) == String(a.get("request", "")):
			var req := r.duplicate()
			req["note"] = String(a.get("note", ""))
			c["request"] = req
			found = true
			break
	if not found:
		push_error("CaseGen: unknown request id '%s' in %s requests_by_day day %d" % [a.get("request", ""), n.get("id", ""), day])
	if a.has("wellness"):
		c["wellness"] = int(a["wellness"])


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
