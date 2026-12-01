extends SceneTree
## Headless test runner. Usage:
##   godot --headless --path . -s tests/run_tests.gd
## Prints "N passed, M failed" and exits non-zero on any failure.
## PROTECTED FILE: agents may add tests but must not weaken or delete existing checks
## unless a backlog item explicitly says so (see docs/AUTOMATION.md).

const GOLDEN_PATH := "res://tests/golden/replay.json"
const SLICE_DAYS := 7

var passed := 0
var failed := 0
var content: Dictionary


func _initialize() -> void:
	_run()


func _run() -> void:
	content = Content.load_all(true)
	_test_content()
	_test_rules()
	_test_sim()
	_test_endings_reachable()
	_test_golden_replay()
	await _test_boot()
	print("%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func check(cond: bool, name: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		printerr("FAIL: " + name)


# ---------- content validation ----------

func _test_content() -> void:
	for f in Content.FILES:
		check(not content.get(f, {}).is_empty(), "content loads: %s" % f)
	var req_ids := {}
	for r in content["requests"]["requests"]:
		check(not req_ids.has(r["id"]), "unique request id %s" % r["id"])
		req_ids[r["id"]] = true
		for k in ["label", "credits", "years_cost", "pollution", "gold"]:
			check(r.has(k), "request %s has %s" % [r["id"], k])
	var dir_ids := {}
	for d in content["directives"]["directives"]:
		check(not dir_ids.has(d["id"]), "unique directive id %s" % d["id"])
		dir_ids[d["id"]] = true
		check(d["options"].size() >= 2, "directive %s has choices" % d["id"])
		for o in d["options"]:
			for k in o.get("deltas", {}):
				check(k in ShiftSim.SCORE_KEYS, "directive %s/%s valid score %s" % [d["id"], o["id"], k])
	var cal_ids := {}
	for lvl in content["calibration"]["levels"]:
		cal_ids[lvl["id"]] = true
	var known_fields := ["wellness", "district", "age", "credits", "age_gold"]
	var days := []
	for s in content["shifts"]["shifts"]:
		days.append(int(s["day"]))
		check(dir_ids.has(s["directive"]), "shift %d directive exists" % int(s["day"]))
		check(cal_ids.has(s["calibration"]), "shift %d calibration exists" % int(s["day"]))
		check(int(s["cases"]) >= 1, "shift %d has cases" % int(s["day"]))
		for r in s["rules"]:
			check(r["field"] in known_fields, "rule %s uses known field" % r["id"])
	for d in range(1, SLICE_DAYS + 1):
		check(d in days, "shift for day %d exists" % d)
	var endings: Array = content["endings"]["endings"]
	check(endings.size() >= 1, "endings exist")
	check(endings[endings.size() - 1]["conditions"].is_empty(), "last ending is an unconditional fallback")
	var set_flags := {}
	for d in content["directives"]["directives"]:
		for o in d["options"]:
			for fl in o.get("flags", []):
				set_flags[fl] = true
	for e in endings:
		for cond in e["conditions"]:
			if cond.has("flag"):
				check(set_flags.has(cond["flag"]), "ending %s flag %s is set somewhere" % [e["id"], cond["flag"]])
			else:
				check(cond["score"] in ShiftSim.SCORE_KEYS, "ending %s uses valid score" % e["id"])


# ---------- rules ----------

func _test_rules() -> void:
	var req := {"credits": 90, "gold": true, "years_cost": 4.0, "pollution": 2}
	var case := {"wellness": 30, "district": 7, "age": 20, "request": req}
	check(Rules.matches(case, {"field": "wellness", "op": "<", "value": 40}), "wellness < 40 matches")
	check(Rules.matches(case, {"field": "district", "op": "==", "value": 7}), "district == 7 matches")
	check(Rules.matches(case, {"field": "credits", "op": ">", "value": 80}), "credits > 80 matches")
	check(Rules.matches(case, {"field": "age_gold", "op": "==", "value": 1}), "young + gold matches")
	check(Rules.correct_verdict(case, []) == "approve", "no rules -> approve")
	check(Rules.correct_verdict(case, [{"field": "wellness", "op": "<", "value": 40}]) == "deny", "matching rule -> deny")


# ---------- sim ----------

func _test_sim() -> void:
	var sim := ShiftSim.new(content, 7)
	sim.start_shift()
	check(sim.day == 1, "first shift is day 1")
	check(sim.cases.size() == int(Content.shift_for_day(content, 1)["cases"]), "case count matches shift data")
	var named := 0
	for c in sim.cases:
		if c["named"]:
			named += 1
	check(named == 1, "named citizen appears once per shift")
	check(sim.peek_glass(), "first peek works")
	check(not sim.peek_glass(), "second peek in a shift is refused")
	check(int(sim.scores["truth"]) == 1, "peek adds truth")
	var c0: Dictionary = sim.cases[0]
	var before := int(sim.scores["compliance"])
	var correct := Rules.correct_verdict(c0, sim.shift["rules"])
	sim.decide(c0, correct)
	check(int(sim.scores["compliance"]) == before + 1, "correct verdict raises compliance")
	var a := ShiftSim.new(content, 99)
	var b := ShiftSim.new(content, 99)
	a.start_shift()
	b.start_shift()
	check(JSON.stringify(a.cases) == JSON.stringify(b.cases), "same seed -> same cases (determinism)")


# ---------- bots ----------

func play(seed_value: int, stamp_policy: String, directive_choices: Array, peek: bool) -> ShiftSim:
	var sim := ShiftSim.new(content, seed_value)
	for d in SLICE_DAYS:
		sim.start_shift()
		if peek:
			sim.peek_glass()
		for c in sim.cases:
			var correct := Rules.correct_verdict(c, sim.shift["rules"])
			var verdict := correct
			if stamp_policy == "kind":
				var after := float(c["years_left"]) - float(c["request"]["years_cost"])
				if after < ShiftSim.PROTECT_THRESHOLD_YEARS:
					verdict = "deny"
			elif stamp_policy == "approve_all":
				verdict = "approve"
			sim.decide(c, verdict)
		sim.choose_directive(directive_choices[d])
		sim.end_shift()
	return sim


func _test_endings_reachable() -> void:
	var reached := {}
	var opts := ["comply", "refuse", "fudge"]
	var combos := 1
	for i in SLICE_DAYS:
		combos *= opts.size()
	for n in combos:
		var choices := []
		var x := n
		for i in SLICE_DAYS:
			choices.append(opts[x % opts.size()])
			x = x / opts.size()
		for policy in ["rules", "kind"]:
			for peek in [false, true]:
				var e := play(11, policy, choices, peek).ending()
				reached[e["id"]] = true
	for e in content["endings"]["endings"]:
		if bool(e.get("in_slice", false)):
			check(reached.has(e["id"]), "slice ending reachable: %s" % e["id"])


# ---------- golden replay ----------

func _golden_runs() -> Dictionary:
	var out := {}
	var comply := []
	var rebel := []
	for i in SLICE_DAYS:
		comply.append("comply")
		rebel.append("refuse")
	var plans := {
		"obedient": play(42, "rules", comply, false),
		"kind_rebel": play(42, "kind", rebel, true),
		"approve_all": play(42, "approve_all", comply, false),
	}
	for k in plans:
		var s: ShiftSim = plans[k]
		out[k] = {"scores": s.scores.duplicate(), "ending": s.ending()["id"]}
	return out


func _test_golden_replay() -> void:
	var now := _golden_runs()
	if not FileAccess.file_exists(GOLDEN_PATH):
		check(false, "golden replay file exists (run tools/update_golden.sh only when a backlog item allows it)")
		print("GOLDEN CANDIDATE: " + JSON.stringify(now))
		return
	var gold := Content.load_json(GOLDEN_PATH)
	for k in now:
		check(gold.has(k), "golden has plan %s" % k)
		if not gold.has(k):
			continue
		check(gold[k]["ending"] == now[k]["ending"], "golden ending stable for %s" % k)
		for s in ShiftSim.SCORE_KEYS:
			check(int(gold[k]["scores"][s]) == int(now[k]["scores"][s]), "golden score %s stable for %s" % [s, k])
	if failed > 0:
		print("GOLDEN CANDIDATE: " + JSON.stringify(now))


# ---------- boot smoke ----------

func _test_boot() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	check(packed != null, "main scene loads")
	if packed == null:
		return
	var desk := packed.instantiate()
	root.add_child(desk)
	for i in 30:
		await process_frame
	check(desk.get("sim") != null, "desk starts a run")
	check(int(desk.sim.day) == 1, "desk opens on shift 1")
	desk.queue_free()
	await process_frame
