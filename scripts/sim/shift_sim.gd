class_name ShiftSim
extends RefCounted
## The whole game state and its rules, with no scene or UI dependency.
## UI calls: start_shift() -> per case open_file(), tick_file() while it waits, decide() -> choose_directive() -> end_shift()
## -> choose_night() if night_options() has any; repeat; then ending().

const SCORE_KEYS := ["compliance", "conscience", "planet", "clock", "truth"]
const START_CLOCK := 10
const CLOCK_STEP := 0.01  ## the clerk's clock is a float in years, kept on this grid (no drift: 0 is exactly 0)
const PROTECT_THRESHOLD_YEARS := 10.0
const PIPS := 10  ## Vitality pips on a file before the years are a number (Playtest #2)
const PIP_KEPT := "•"  ## built-in font glyphs only (the default font has no geometric shapes)
const PIP_STAKE := "o"  ## a pip this approval would remove
const PIP_GONE := "·"
const NUMBER_FROM_LEVEL := "years"  ## calibration level from which a file's years are a number
const LAST_DAY := 7

var content: Dictionary
var rng := RandomNumberGenerator.new()
var seed_value: int
var day := 0
var scores := {}
## Board Favor, Unstamped Trust, Suspicion (data/tracks.json): hidden, whole numbers within its min..max. Apart from
## `scores`: no ending, rule or golden reads them yet. A new run (a new sim) starts from the data's start values.
var tracks := {}
var flags := {}
var named_years := {}
## A named citizen's filled Vitality pips as dealt today (PIPS until her first approval): her bar never
## gains back a pip overnight when the ">= 1 pip per approval" rule took more than the rounding would.
var named_pips := {}
var _named_pips_left := {}  ## kept pips after today's approval; becomes named_pips at the next deal
var cases: Array = []
var used_names := {}  ## strangers' names dealt so far this run (CaseGen.make_cases adds each shift's); a new run starts empty
var shift: Dictionary = {}
var peeked_this_shift := false
var directive_done := false
var file_time_left := 0.0  ## seconds left on the open file's fuse at normal speed (open_file); 0 when no fuse burns
## The player's "relaxed timer" setting, a key of data/shifts.json conveyor.modes. The desk hands it to every new sim.
## An unknown mode is refused (the old one stays): it must never quietly turn "off" into a burning fuse.
var timer_mode := "normal":
	set(mode):
		var modes: Dictionary = content["shifts"].get("conveyor", {}).get("modes", {})
		if not modes.has(mode):
			push_error("ShiftSim: unknown timer mode %s" % mode)
			return
		timer_mode = mode
		_fuse_stretch = float(modes[mode])
var _fuse_stretch := 1.0  ## how many times longer timer_mode makes a fuse last; 0 = it never burns
var _soon_seconds := 0.0  ## conveyor.soon_seconds, read when a fuse is lit (fuse_short is asked every frame)
var _open_fast := false  ## the open file is on the Fast-track: its short hold burns instead (fast_file, tick_fast)
var _open_case := {}  ## the file whose fuse burns; {} between files, under a stamp and, but for the Fast-track, on an untimed shift
var history: Array = []  ## one entry per decision, for summaries and tests
var directive_log: Array[Dictionary] = []  ## one {"day", "directive", "option"} per answered directive, for the ending recap
var commission_earned := 0.0  ## years the Board has paid onto the clerk's clock this run (every APPROVE's cut)
var shift_start_clock := float(START_CLOCK)  ## the clerk's clock and earned commission when the shift began (clock_summary_lines)
var shift_start_earned := 0.0
var shift_drain := 0.0  ## years the end-of-shift drain really took this shift
var rested := 0.0  ## years nights at home have given back to the clerk's clock this run (choose_night)
var night_log: Array[Dictionary] = []  ## one {"day", "night", "rest", "tracks"} per chosen night: rest and tracks as they really moved
## The forged stamp is on the desk this shift: the Unstamped trusted the clerk enough when it began (data/tracks.json forge).
var forge_ready := false
var _forge_was := false  ## and the shift before (forge_notice)
var fast_ready := false  ## Fast-track is on this shift (data/tracks.json fast)
var _fast_was := false  ## and the shift before (fast_notice)
var note_case := ""  ## id of today's file with a note folded behind it (data/night.json note); "" = none
var note_text := ""  ## that note's words, once the clerk has pocketed it today; good for this evening only
var notes_taken := 0  ## this run (the next note says something else)
var _evening := false  ## a shift has ended and its night is not chosen yet
## The inspector comes once this many of today's files are handled (data/audit.json); 0 = not today, or it is over.
var audit_after := 0
var audit_log: Array[Dictionary] = []  ## one {"day", "result", "took", "price", "gone", "entry"} per audit (open_audit)
var _audit_dice := RandomNumberGenerator.new()  ## apart from `rng`, so an audit never changes a deal
var _audit_file := {}  ## the history entry on the inspector's table; {} between audits
var shift_start_compliance := 0  ## compliance when the current shift began, so the summary can judge this shift alone


func _init(p_content: Dictionary = {}, p_seed: int = 1) -> void:
	content = p_content if not p_content.is_empty() else Content.load_all()
	seed_value = p_seed
	rng.seed = p_seed
	for k in SCORE_KEYS:
		scores[k] = 0
	scores["clock"] = float(START_CLOCK)
	tracks = _whole(_tracks_data().get("start", {}))
	for n in content["citizens"]["named"]:
		named_years[n["id"]] = float(n["years_left"])
		named_pips[n["id"]] = PIPS


func start_shift() -> Dictionary:
	day += 1
	named_pips.merge(_named_pips_left, true)
	_named_pips_left.clear()
	shift = Content.shift_for_day(content, day)
	cases = CaseGen.make_cases(content, day, int(shift.get("cases", 6)), rng, named_years, shift.get("rules", []), int(shift.get("min_deny", 0)), bool(shift.get("deny_under_tips", false)), int(shift.get("doomed", 0)), used_names)
	CaseGen.deal_consent(content, cases, shift.get("rules", []), int(shift.get("consent", 0)), calibration_id(), seed_value + day)
	_fold_note()
	peeked_this_shift = false
	directive_done = false
	_evening = false
	_forge_was = forge_ready
	forge_ready = not _forge_data().is_empty() and int(tracks.get("trust", 0)) >= int(_forge_data()["trust_min"])
	_fast_was = fast_ready
	fast_ready = not _fast_data().is_empty() and day >= int(_fast_data()["first"]) and int(tracks.get("favor", 0)) >= int(_fast_data()["favor_min"])
	_roll_audit()
	_close_file()
	shift_start_compliance = int(scores["compliance"])
	shift_start_clock = float(scores["clock"])
	shift_start_earned = commission_earned
	shift_drain = 0.0
	return shift


func calibration_id() -> String:
	return String(shift.get("calibration", "none"))


func labels(level := "") -> Dictionary:
	return Content.labels_for(content, level if level != "" else calibration_id())


## The calibration level the file shows until the clerk first touches its price on a day the labels
## change from level heartbeat.from_level on (years, truth): the previous shift's level, so the reveal is
## something the player does (pillar 5; "Reveal swap in place"). "" on any other day (the file shows
## today's level from the start). Pure: display only, the rules and scores never read it.
func reveal_from_level() -> String:
	if not heartbeat_active() or calibration_changes().is_empty():
		return ""
	return String(Content.shift_for_day(content, day - 1).get("calibration", "none"))


## Labels that changed since the previous shift, in data/calibration.json key order:
## [{"key", "old", "new"}]. Empty on day 1 and on shifts that keep the previous level.
func calibration_changes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if day <= 1:
		return out
	var prev := Content.shift_for_day(content, day - 1)
	if prev.is_empty():
		return out  # no previous shift in data: nothing to cross out
	var prev_id := String(prev.get("calibration", "none"))
	var old_labels := Content.labels_for(content, prev_id)
	var new_labels := labels()
	for k: String in new_labels:
		if old_labels.has(k) and String(old_labels[k]) != String(new_labels[k]):
			out.append({"key": k, "old": String(old_labels[k]), "new": String(new_labels[k])})
	return out


## The text above the label changes on the intro card, from data/shifts.json calibration_notice.
func calibration_notice() -> String:
	return String(content["shifts"].get("calibration_notice", ""))


## The line on the current shift's intro card: the shift's own welcome if it has one, else the shared intro_line.
func intro_line() -> String:
	var w := String(shift.get("welcome", ""))
	if w == "":
		return String(content["shifts"].get("intro_line", ""))
	return w.replace(String(content["shifts"].get("conveyor", {}).get("welcome", "")), timer_line())


## What shift 1's welcome says about files left too long: the sentence it holds in data (conveyor.welcome), or
## welcome_off when the player turned the file timer off. Pure.
func timer_line() -> String:
	return String(content["shifts"].get("conveyor", {}).get("welcome_off" if timer_mode == "off" else "welcome", ""))


## Rule changes since the previous shift, as intro-card lines ("New rule: ...", "Rule lifted: ..."),
## new rules first, in data order. Empty on day 1 or when no previous shift exists. Pure, no rng.
## Labels from data/shifts.json rule_change; a lifted rule speaks through lifted_text[<rule id>], because its own
## text is an order ("Deny all its requests") and would read as still in force
## (the tests require an entry for every rule that is ever lifted).
func rule_change_lines() -> Array[String]:
	var out: Array[String] = []
	var prev := Content.shift_for_day(content, day - 1)
	if prev.is_empty():
		return out
	var labels: Dictionary = content["shifts"].get("rule_change", {})
	var lifted_text: Dictionary = labels.get("lifted_text", {})
	var now_rules: Array = shift.get("rules", [])
	var prev_rules: Array = prev.get("rules", [])
	var now_ids := {}
	for r: Dictionary in now_rules:
		now_ids[String(r["id"])] = true
	var prev_ids := {}
	for r: Dictionary in prev_rules:
		prev_ids[String(r["id"])] = true
	for r: Dictionary in now_rules:
		if not prev_ids.has(String(r["id"])):
			out.append("%s: %s" % [String(labels.get("added", "New rule")), String(r["text"])])
	for r: Dictionary in prev_rules:
		if not now_ids.has(String(r["id"])):
			out.append("%s: %s" % [String(labels.get("lifted", "Rule lifted")), String(lifted_text.get(String(r["id"]), r["text"]))])
	return out


## Onboarding hint for the file at 0-based index i on the current shift, or "" for none.
func hint_for(i: int) -> String:
	var hints: Array = shift.get("hints", [])
	return String(hints[i]) if i >= 0 and i < hints.size() else ""


## The label shown before a hint ("Tip"), from data/shifts.json.
func hint_label() -> String:
	return String(content["shifts"].get("hint_label", "Tip"))


## The word inked on a file by the stamp animation, from data/shifts.json stamp_marks.
func stamp_mark(verdict: String) -> String:
	var marks: Dictionary = content["shifts"].get("stamp_marks", {})
	var label := String(labels().get("retired", ""))
	return String(marks.get(verdict, verdict.to_upper())).replace("{retired}", label.to_upper())


## True when approving this file spends the last of the citizen's years (a death on the desk): they had
## years left and the request costs all of them. The desk inks stamp_mark("dead") instead of APPROVED,
## greys the portrait and flatlines the heartbeat. Pure; the sim's scores are unchanged by it.
func approval_kills(case: Dictionary) -> bool:
	return years_left(case) > 0.0 and years_after(case, "approve") <= 0.0


## True once a named citizen's years are all spent (she died on the desk). Pure.
func named_gone(citizen_id: String) -> bool:
	return named_years.has(citizen_id) and float(named_years[citizen_id]) <= 0.0


## A file the desk can no longer stamp: a named citizen whose years were all spent on an earlier file.
## Her file still comes (the sim deals it as before); the desk shows it pre-stamped and lets it go. Pure.
func is_concluded(case: Dictionary) -> bool:
	return bool(case.get("named", false)) and named_gone(String(case.get("citizen", "")))


## The desk's record of a file that arrived after its citizen died (is_concluded): a history entry with
## verdict "concluded" and NO score change (no compliance, planet, conscience; never a citation), so the
## status bar counts it as handled while the sim's scores and the golden stay what the bots make them.
## Counted neither as approved nor denied in the summary and the recap.
func conclude(case: Dictionary) -> Dictionary:
	assert(is_concluded(case))
	_close_file()
	var req: Dictionary = case.get("request", {})
	var entry := {
		"day": day, "case": case["id"], "name": String(case.get("name", "")), "verdict": "concluded", "correct": "concluded", "delta": {},
		"request": String(req.get("id", "")), "named": true, "citizen": String(case.get("citizen", "")),
		"district": int(case.get("district", 0)), "cameo": "",  # same keys as decide()'s entry
		"cited": false, "broken": [], "killed": false, "spared": false, "auto": false, "consent": false, "forged": false, "fast": false,
		"tracks": {},
	}
	history.append(entry)
	return entry


## The "Concluded" slot on the desk (data/shifts.json concluded_slot): today's retired label and the named
## citizens whose years are all spent, e.g. "Concluded: Mira Calder"; "" while nobody is gone. Pure.
func concluded_slot_line() -> String:
	var names: Array[String] = []
	for n: Dictionary in content["citizens"]["named"]:
		if named_gone(String(n["id"])):
			names.append(String(n["name"]))
	if names.is_empty():
		return ""
	var fmt := String(content["shifts"].get("concluded_slot", "{retired}: {names}"))
	return fmt.replace("{retired}", String(labels().get("retired", ""))).replace("{names}", ", ".join(names))


## How worn a named citizen looks: 0 = all their starting years left, 1 = none left. Eased (square
## root of the share spent) so the first approvals already show on her face. Drives portrait and Glass lines.
func named_wear(citizen_id: String) -> float:
	var start := _named_start_years(citizen_id)
	if start <= 0.0:
		return 0.0
	return sqrt(clampf(1.0 - float(named_years.get(citizen_id, start)) / start, 0.0, 1.0))


## What the Glass shows after approving a named citizen, by wear (data/citizens.json glass_after_approval;
## glass_death once her years are all spent).
func named_glass_line(citizen_id: String) -> String:
	for n: Dictionary in content["citizens"]["named"]:
		if n["id"] == citizen_id:
			var text := _named_banded(n, "glass_after_approval", "glass_death")
			return text.replace("{name}", String(n["name"])).replace("{glass}", glass_noun())
	return ""


## A named citizen's line from a wear-banded list (list_key) or, once her years are all spent (named_gone),
## her explicit death line (death_key; Playtest #2 roll call 2c-ii: was the list's last line, so an appended
## wear line could have become her death line). A living citizen never gets the death line. Gone with no
## death key: the most worn list line. Empty list (and no death line to use): "".
func _named_banded(n: Dictionary, list_key: String, death_key: String) -> String:
	var lines: Array = n.get(list_key, [])
	var id := String(n["id"])
	if named_gone(id) and String(n.get(death_key, "")) != "":
		return String(n[death_key])
	if lines.is_empty():
		return ""
	return String(lines[_wear_band(id, lines.size())])


## Index 0..count-1 of a living named citizen's line banded by how worn she looks (named_wear), for data
## line lists. Banded on wear^1.5 (the share of years spent ^0.75): with 6 lines her first small approval
## stays on line 0 and approving every authored request moves her one or more lines on each shift.
func _wear_band(citizen_id: String, count: int) -> int:
	if count <= 1:
		return 0
	return clampi(int(pow(named_wear(citizen_id), 1.5) * count), 0, count - 1)


## The end-of-shift card's lines (data/shifts.json summary), for the shift just played: files approved
## and denied, citations, the Board's mood (by the compliance this shift alone earned or lost, directive
## included). Named citizens' lines come from named_summary_lines. Pure, no rng.
func shift_summary() -> Array[String]:
	var out: Array[String] = []
	var sm: Dictionary = content["shifts"].get("summary", {})
	var n := _files_today()
	var approved: int = n["approved"]
	var total: int = n["total"]
	var ruled: int = n["ruled"]  # a consent file earns no compliance, so a perfect shift cannot owe it
	var fast := history.filter(func(h: Dictionary) -> bool: return int(h["day"]) == day and bool(h.get("fast", false))).size()
	var files := String(sm.get("files_fast" if fast > 0 else "files", "Approved {approved} of {total} files."))
	out.append(files.replace("{fast}", str(fast)).replace("{approved}", str(approved)).replace("{total}", str(total)).replace("{denied}", str(total - approved)))
	var cite_label := String(content["shifts"].get("citation_slip", {}).get("summary_label", "Citations"))
	out.append("%s: %d" % [cite_label, citations_on_day(day)])
	var mood := board_mood_line(int(scores["compliance"]) - shift_start_compliance, citations_on_day(day), ruled)
	if mood != "":
		out.append(mood)
	return out


## The end-of-shift card's cited-file line (data/shifts.json summary.cited_file, {name}, {district}): the latest UNNAMED
## file cited this shift, so a wrong stamp has a face (Playtest pass day 3, candidate 2). "" when none was
## cited, only a named citizen's was (she has her own line), or the key is missing/empty. Pure, no rng.
func cited_summary_line() -> String:
	var tpl := String(content["shifts"].get("summary", {}).get("cited_file", ""))
	if tpl == "":
		return ""
	for i in range(history.size() - 1, -1, -1):
		var h: Dictionary = history[i]
		if int(h["day"]) == day and bool(h.get("cited", false)) and not bool(h.get("named", false)):
			return tpl.replace("{name}", String(h["name"])).replace("{district}", str(int(h.get("district", 0))))
	return ""


## The end-of-shift card's named-citizen lines: one per named citizen whose file came to the desk this shift.
func named_summary_lines() -> Array[String]:
	var out: Array[String] = []
	for n: Dictionary in content["citizens"]["named"]:
		var line := named_summary_line(String(n["id"]))
		if line != "":
			out.append(line)
	return out


## The cameo lines for this shift's end-of-shift card (data/citizens.json cameos summary_denied): one per
## cameo whose file was DENIED this shift, in data order. Approving her adds nothing (cited_summary_line
## already names her). [] when none. Pure; reads only history.
func cameo_summary_lines() -> Array[String]:
	var out: Array[String] = []
	for cam: Dictionary in content["citizens"].get("cameos", []):
		var text := String(cam.get("summary_denied", ""))
		if text == "":
			continue
		for h: Dictionary in history:
			if int(h["day"]) == day and String(h.get("cameo", "")) == String(cam["id"]) and h["verdict"] == "deny":
				out.append(text.replace("{name}", String(cam["name"])).replace("{glass}", glass_noun()))
				break
	return out


## The cameo fate lines for the ending card's recap (data/citizens.json cameos ending_fate; Milestone 3
## slice 2b-i-2): one per cameo who came to the desk at least once in the run, unless an approval of hers
## spent her years to 0.0 (then the roll call lists her among the dead, so the ending never says both; same
## _roll_dead rule, but ANY approval here, her LATEST in roll_call: they differ only if she comes back after
## dying, never seen in 4000 approve-all seeds; see the backlog follow-up). Concluded files never count as her visit (conclude() writes
## "cameo": ""). Her files are rule-DENY files, so the dead branch needs a clerk who approves one that costs
## all its years: rare, but kept on purpose. In data order. [] when none. Pure; reads only history.
func cameo_fate_lines() -> Array[String]:
	var out: Array[String] = []
	for cam: Dictionary in content["citizens"].get("cameos", []):
		var text := String(cam.get("ending_fate", ""))
		if text == "":
			continue
		var id := String(cam["id"])
		var seen := false
		var dead := false
		for h: Dictionary in history:
			if String(h.get("cameo", "")) == id:
				seen = true
				dead = dead or (h["verdict"] == "approve" and _roll_dead(float(h.get("years_after", 0.0))))
		if seen and not dead:
			out.append(text.replace("{name}", String(cam["name"])).replace("{glass}", glass_noun()))
	return out


## The end-of-shift card's title ("End of shift {day}"), from data/shifts.json summary.title.
func summary_title() -> String:
	return String(content["shifts"].get("summary", {}).get("title", "End of shift {day}")).replace("{day}", str(day))


## The Board's mood for a shift's compliance change and citations: the first data/shifts.json
## summary.board_mood band whose at_least the change reaches and whose max_citations (if any) the
## citations do not exceed; a band without at_least is the floor. "" when no band matches.
## A band with at_least_files true needs max(at_least, files): files = the shift's files that the rules cover (no consent file), so a
## perfect shift (+1 per file) pleases only if the directive was not refused.
func board_mood_line(change: int, citations: int = 0, files: int = 0) -> String:
	for band: Dictionary in content["shifts"].get("summary", {}).get("board_mood", []):
		if band.has("max_citations") and citations > int(band["max_citations"]):
			continue
		var need := int(band.get("at_least", 0))
		if bool(band.get("at_least_files", false)):
			need = maxi(need, files)
		if not band.has("at_least") or change >= need:
			return String(band.get("text", ""))
	return ""


## One line about a named citizen's visit this shift (data/citizens.json summary_approved, banded by
## wear after today's stamp, or _named_denied_line). "" when her file did not come to the desk this shift.
func named_summary_line(citizen_id: String) -> String:
	var verdict := ""
	var forged := false
	for h: Dictionary in history:
		if int(h["day"]) == day and bool(h.get("named", false)) and String(h.get("citizen", "")) == citizen_id:
			verdict = String(h["verdict"])
			forged = bool(h.get("forged", false))
	var collected := not audit_log.is_empty() and int(audit_log.back()["day"]) == day and String(audit_log.back()["entry"]["citizen"]) == citizen_id and bool(audit_log.back()["gone"])
	if verdict == "":
		return ""
	for n: Dictionary in content["citizens"]["named"]:
		if n["id"] == citizen_id:
			var text := ""
			if verdict == "concluded":
				text = String(n.get("summary_concluded", ""))
			elif collected:  # today's audit took her last years, whatever today's stamp was
				text = String(n.get("summary_death", ""))
			elif forged:
				text = String(_forge_data()["named_summary"])
			elif verdict == "approve":
				text = _named_banded(n, "summary_approved", "summary_death")
			else:
				text = _named_denied_line(n, day)
			return text.replace("{name}", String(n["name"])).replace("{glass}", glass_noun())
	return ""


## A named citizen's raw line for a denial on on_day (data/citizens.json): summary_denied for her first
## denial of the run, then summary_denied_again in order, its last line repeating. Counts her denials up to
## and including on_day, so call it after the stamp. The one lookup for the desk and the end-of-shift card.
func _named_denied_line(n: Dictionary, on_day: int) -> String:
	var denials := 0
	for h: Dictionary in history:
		if bool(h.get("named", false)) and String(h.get("citizen", "")) == String(n["id"]) and h["verdict"] == "deny" and int(h["day"]) <= on_day:
			denials += 1
	var again: Array = n.get("summary_denied_again", [])
	if denials <= 1 or again.is_empty():
		return String(n.get("summary_denied", ""))
	return String(again[mini(denials - 2, again.size() - 1)])


## The Glass's current label for use mid-sentence after "the": "City View", "Glass" (drops a leading "The ").
func glass_noun() -> String:
	var g := String(labels().get("glass", ""))
	return g.substr(4) if g.begins_with("The ") else g


## True from data/calibration.json heartbeat.from_level onward: the price on a file has a pulse.
func heartbeat_active() -> bool:
	var from_id := String(content["calibration"].get("heartbeat", {}).get("from_level", ""))
	var levels: Array = content["calibration"]["levels"]
	var from_i := -1
	var cur_i := -1
	for i in levels.size():
		if levels[i]["id"] == from_id:
			from_i = i
		if levels[i]["id"] == calibration_id():
			cur_i = i
	return from_i >= 0 and cur_i >= from_i


## The price line on a file. Before calibration renames the currency: "30 Comfort Credits". After: the
## new unit first, the friendly credits kept in brackets so credit rules stay checkable:
## "1.5 Years (30 Comfort Credits)". The friendly name is the first calibration level's currency.
func price_text(req: Dictionary, level := "") -> String:
	var levels: Array = content["calibration"]["levels"]
	var friendly := String(levels[0]["labels"].get("currency", "")) if not levels.is_empty() else ""
	var cur := String(labels(level).get("currency", friendly))
	var credits := "%d %s" % [int(req.get("credits", 0)), friendly]
	if cur == friendly:
		return credits
	return "%.1f %s (%s)" % [float(req.get("years_cost", 0.0)), cur, credits]


## What the Glass shows when the clerk peeks (data/glass.json). The latest unnamed citizen approved this
## shift or the previous one whose line is not already under the file (_glass_approved_entry; a look is paid for):
## their request's outcome at TODAY's calibration level. Otherwise an idle line, (day - 1) % count of
## [calibration.json glass_peek] + glass.json idle. No rng (peeking never changes the deal).
func glass_peek_line() -> String:
	var vg: Dictionary = content.get("glass", {}).get("levels", {}).get(calibration_id(), {})
	# Today's latest unnamed approval, else yesterday's (so the first peek of a shift shows what last
	# shift's stamp did, worded at TODAY's calibration level); older shifts never carry over.
	var h := _glass_approved_entry()
	if not h.is_empty():
		return _glass_outcome(h).replace("{name}", String(h["name"])).replace("{glass}", glass_noun())
	var idle: Array[String] = []
	for lv: Dictionary in content["calibration"]["levels"]:
		if lv["id"] == calibration_id() and String(lv.get("glass_peek", "")) != "":
			idle.append(String(lv["glass_peek"]))
	for line: Variant in vg.get("idle", []):
		idle.append(String(line))
	if idle.is_empty():
		return ""
	return idle[maxi(day - 1, 0) % idle.size()].replace("{glass}", glass_noun())


## What a stamp just did, one line for the departing file (Playtest #2 death slice 2: every stamp shows
## its consequence). entry = a decide() history entry of TODAY. Named: her Glass line after an approval
## (named_glass_line; her death line once the approval spent her last years), her denial line
## (_named_denied_line) after a denial. Unnamed: data/glass.json levels.<today>.approved[request] after an approval, .died when
## that approval spent their last years (entry.killed; worded no further than the stamp mark), _denied_text
## after a denial, or .spared[<the entry's day>] when that denial saved their life (entry.spared; shift 5 on;
## here only, never in the Glass). A consent file: _consent_text. A forged approval, whoever it was for: _forged_text. "" for a concluded file or missing data. Pure, no rng. Reads today's level and her
## current wear, so call it right after decide() (as the desk does).
func consequence_line(entry: Dictionary) -> String:
	var verdict := String(entry.get("verdict", ""))
	var who_name := String(entry.get("name", ""))
	if bool(entry.get("forged", false)):
		return _forged_text(entry).replace("{name}", who_name)
	if bool(entry.get("named", false)):
		var who := String(entry.get("citizen", ""))
		if verdict == "approve":
			return named_glass_line(who)
		if verdict == "deny":
			for n: Dictionary in content["citizens"]["named"]:
				if n["id"] == who:
					return _named_denied_line(n, int(entry.get("day", day))).replace("{name}", String(n["name"])).replace("{glass}", glass_noun())
		return ""
	var vg: Dictionary = content.get("glass", {}).get("levels", {}).get(calibration_id(), {})
	var line := ""
	if bool(entry.get("consent", false)):
		line = _consent_text(entry)
	elif verdict == "approve":
		line = String(vg.get("died", "")) if bool(entry.get("killed", false)) else String(vg.get("approved", {}).get(String(entry.get("request", "")), ""))
	elif verdict == "deny":
		line = _denied_text(entry)
		if bool(entry.get("spared", false)):
			line = String(vg.get("spared", {}).get(str(int(entry.get("day", day))), line))
	return line.replace("{name}", who_name).replace("{glass}", glass_noun())


## A consent file's raw line after a stamp (data/citizens.json consent.after): after[verdict] and its <verdict>_again (one
## line or a list) in turn, by how many consent files got that verdict before this one in the run. `entry` must be the
## history entry itself. Pure.
func _consent_text(entry: Dictionary) -> String:
	var after: Dictionary = _consent_data().get("after", {})
	var verdict := String(entry["verdict"])
	var again: Variant = after.get(verdict + "_again", [])
	var pool: Array = [after.get(verdict, "")] + (again if again is Array else [again])
	var before := 0
	for h: Dictionary in history:
		if is_same(h, entry):
			break
		if h["verdict"] == verdict and bool(h.get("consent", false)) and not bool(h.get("forged", false)):
			before += 1
	return String(pool[before % pool.size()])


## The second Glass line (data/glass.json levels.<level>.denied): when the latest unnamed citizen decided this
## shift or the previous one was DENIED, what became of them, at TODAY's level; "" otherwise. Shown under
## glass_peek_line, never instead of it. Named citizens are skipped (they have their own lines). No rng.
func glass_denied_line() -> String:
	var h := _glass_denied_entry()
	if h.is_empty():
		return ""
	return _denied_text(h).replace("{name}", String(h["name"])).replace("{glass}", glass_noun())


## An unnamed citizen's raw line after a DENY, at TODAY's level (data/glass.json): denied and denied_more in turn,
## by how many such denials came before this one in the run, so one line does not follow every DENY; a consent file
## has denied_consent and takes no turn; a cameo takes her turn but reads denied_cameo where there is one. "" when the level has no denied line. Pure, no rng.
func _denied_text(entry: Dictionary) -> String:
	var vg: Dictionary = content.get("glass", {}).get("levels", {}).get(calibration_id(), {})
	var first := String(vg.get("denied", ""))
	if first == "":
		return ""
	if bool(entry.get("consent", false)):
		return String(vg.get("denied_consent", first))
	var pool: Array = [first] + (vg.get("denied_more", []) as Array)
	var before := 0
	for h: Dictionary in history:
		if is_same(h, entry):
			break
		if h["verdict"] == "deny" and not bool(h.get("named", false)) and not bool(h.get("consent", false)):
			before += 1
	var drawn := String(pool[before % pool.size()])
	return String(vg.get("denied_cameo", drawn)) if String(entry.get("cameo", "")) != "" else drawn


## data/glass.json yesterday_cue (e.g. "Yesterday: ") when the Glass line of `kind` ("approved" = the peek
## line, "denied" = the line under it) is about a citizen decided on the PREVIOUS shift; "" when that line
## is about today, is idle, or is not shown. The desk puts it in front of the line. No rng.
func glass_yesterday_cue(kind: String) -> String:
	var h := {}
	if kind == "approved":
		h = _glass_approved_entry()
	elif kind == "denied":
		# One cue per peek: when the line above already says "Yesterday: ", the denied line under it does not.
		var has_line := String(content.get("glass", {}).get("levels", {}).get(calibration_id(), {}).get("denied", "")) != ""
		if has_line and glass_yesterday_cue("approved") == "":
			h = _glass_denied_entry()
	if h.is_empty() or int(h["day"]) == day:
		return ""
	return String(content.get("glass", {}).get("yesterday_cue", ""))


## An unnamed approval's raw Glass line at TODAY's level: the request's outcome, or the level's died line when it
## spent their last years; "" when the level has no outcome for the request.
func _glass_outcome(entry: Dictionary) -> String:
	var vg: Dictionary = content.get("glass", {}).get("levels", {}).get(calibration_id(), {})
	var outcome := String(vg.get("approved", {}).get(String(entry.get("request", "")), ""))
	var died := String(vg.get("died", ""))
	return died if outcome != "" and bool(entry.get("killed", false)) and died != "" else outcome


## The history entry glass_peek_line shows: the latest unnamed approval this shift or the previous one
## whose request has an outcome at today's level, but never the sentence consequence_line shows right now for
## the last stamp (a consent file has its own words there, so it does not count), and never a forged one (nothing came of it); {} when the Glass is idle.
func _glass_approved_entry() -> Dictionary:
	var on_screen := ""
	var last: Dictionary = history.back() if not history.is_empty() else {}
	if int(last.get("day", 0)) == day and last.get("verdict", "") == "approve" and not bool(last.get("forged", false)) and not bool(last.get("named", false)) and not bool(last.get("consent", false)):
		on_screen = _glass_outcome(last)
	for i in range(history.size() - 1, -1, -1):
		var h: Dictionary = history[i]
		if int(h["day"]) < day - 1:
			break
		if h["verdict"] == "approve" and not bool(h.get("forged", false)) and not bool(h.get("named", false)) and not _glass_outcome(h) in ["", on_screen]:
			return h
	return {}


## The history entry glass_denied_line is about: the latest unnamed decision this shift or the previous
## one, when it was a denial; {} otherwise.
func _glass_denied_entry() -> Dictionary:
	for i in range(history.size() - 1, -1, -1):
		var h: Dictionary = history[i]
		if int(h["day"]) < day - 1:
			break
		if bool(h.get("named", false)) or bool(h.get("forged", false)):  # nothing came of a forged one: no news to show
			continue
		return h if h["verdict"] == "deny" else {}
	return {}


## The desk's status bar (data/shifts.json status): "Shift N" plus how many of today's files are still
## waiting ("4 files left", "1 file left", "Desk clear"). Files decided = today's history entries. No rng.
func status_line() -> String:
	var st: Dictionary = content["shifts"].get("status", {})
	var decided := 0
	for h: Dictionary in history:
		if int(h["day"]) == day:
			decided += 1
	var left := maxi(cases.size() - decided, 0)
	var shift_txt := shift_title()
	var key := "none" if left == 0 else ("one" if left == 1 else "many")
	var left_txt := String(st.get(key, "")).replace("{n}", str(left))
	return shift_txt if left_txt == "" else "%s%s%s" % [shift_txt, String(st.get("sep", "  ·  ")), left_txt]


## "Shift N" from data/shifts.json status.shift: the status bar and the intro card share it.
func shift_title() -> String:
	var st: Dictionary = content["shifts"].get("status", {})
	return String(st.get("shift", "Shift {n}")).replace("{n}", str(day))


## The intro card's count of files dealt this shift, from data/shifts.json status.waiting_one/waiting_many.
func waiting_line() -> String:
	var st: Dictionary = content["shifts"].get("status", {})
	var n := cases.size()
	if n == 1:
		return String(st.get("waiting_one", "1 file is waiting."))
	return String(st.get("waiting_many", "{n} files are waiting.")).replace("{n}", str(n))


## A file's years left before its request (every case has them; a named citizen's are her current
## named_years at the deal). For the "Years left" line on the file (Playtest #2). Pure.
func years_left(case: Dictionary) -> float:
	return maxf(float(case.get("years_left", 0.0)), 0.0)


## The years line on a file: the calibration's years_label (data/calibration.json, a neutral word
## such as "Vitality" before level "years") and the years. From level NUMBER_FROM_LEVEL on they are a
## number ("Years left 9.0"); before it they are PIPS pips with no number (vitality_pips), so the player
## sees a share of a life, not a lifespan. value < 0 = the file as dealt: before the number, the pips this
## approval would remove are hollow (PIP_STAKE). value >= 0 = that many years (the desk's countdown): kept
## pips and gone pips only.
func years_line(case: Dictionary, value := -1.0, level := "") -> String:
	var v := years_left(case) if value < 0.0 else value
	if years_as_number(level):
		return "%s %.1f" % [years_label(level), v]
	var kept := vitality_pips(case, v)
	var stake := 0
	if value < 0.0:
		kept = vitality_pips(case, years_after(case, "approve"))
		stake = vitality_pips(case, v) - kept
	return "%s %s%s%s" % [years_label(level), PIP_KEPT.repeat(kept), PIP_STAKE.repeat(stake), PIP_GONE.repeat(PIPS - kept - stake)]


## True from calibration level NUMBER_FROM_LEVEL ("years") on: the file shows its years as a number.
## level = "" means today's level (as in labels(), years_line(), years_label(), pips_red()).
func years_as_number(level := "") -> bool:
	var lvl_id := level if level != "" else calibration_id()
	var levels: Array = content["calibration"]["levels"]
	var from_i := levels.size()
	for i in levels.size():
		if String(levels[i]["id"]) == NUMBER_FROM_LEVEL:
			from_i = i
		if String(levels[i]["id"]) == lvl_id:
			return i >= from_i
	return false


## A citizen's own starting years: a named citizen's data years_left (Mira 12.0), else the file's own
## years (an unnamed citizen is dealt once). The pips are scaled to this, so a pip is worth a different
## number of years on every life.
func start_years(case: Dictionary) -> float:
	if bool(case.get("named", false)):
		return _named_start_years(String(case.get("citizen", "")))
	return years_left(case)


## Filled pips (0..PIPS) for `years` on this citizen's life: ceil(PIPS * years / start_years); 0 only at
## 0 years. Any drop below the file's own years removes at least one pip (agreed designer + balance,
## 2026-12-08), except the last pip, which only empties at 0 years so an empty bar never shows a living
## citizen. Pure.
func vitality_pips(case: Dictionary, years: float) -> int:
	var n := _raw_pips(case, years)
	var before := _raw_pips(case, years_left(case))
	if years < years_left(case) - 0.0001 and n >= before and before > 1:
		n = before - 1
	return n


func _raw_pips(case: Dictionary, years: float) -> int:
	var start := start_years(case)
	if years <= 0.0 or start <= 0.0:
		return 0
	var n := clampi(ceili(float(PIPS) * years / start - 0.0001), 1, PIPS)
	if bool(case.get("named", false)):  # never more than the bar she was left with (named_pips)
		n = mini(n, int(named_pips.get(String(case.get("citizen", "")), PIPS)))
	return n


## True when the pips show red: before the number comes back, exactly when approving this file would
## leave it under PROTECT_THRESHOLD_YEARS (the same test as decide()'s conscience check). Pure.
func pips_red(case: Dictionary, level := "") -> bool:
	if years_as_number(level):
		return false
	return float(case.get("years_left", 0.0)) - float(case.get("request", {}).get("years_cost", 0.0)) < PROTECT_THRESHOLD_YEARS


## The word before a file's years (data/calibration.json levels[].years_label for today's level).
func years_label(level := "") -> String:
	var lvl_id := level if level != "" else calibration_id()
	for lvl: Dictionary in content["calibration"]["levels"]:
		if String(lvl["id"]) == lvl_id:
			return String(lvl.get("years_label", ""))
	return String(content["calibration"]["levels"][0].get("years_label", ""))


## The years a file shows after its stamp: lower by the request's cost on an approval (never below 0),
## unchanged on a denial or a forged approval. Pure.
func years_after(case: Dictionary, verdict: String) -> float:
	if verdict != "approve":
		return years_left(case)
	return maxf(years_left(case) - float(case.get("request", {}).get("years_cost", 0.0)), 0.0)


## The citizen's own words with the request ("" for unnamed files): Mira's authored note for the day
## (data/citizens.json requests_by_day). Pure.
func request_note(case: Dictionary) -> String:
	return String(case.get("request", {}).get("note", ""))


## The line under a consent file's own words that says today's rules leave it to the clerk (data/citizens.json
## consent.on_file); "" on every other file. Pure.
func consent_note(case: Dictionary) -> String:
	return String(_consent_data().get("on_file", "")) if bool(case.get("consent", false)) else ""


func _consent_data() -> Dictionary:
	return content["citizens"].get("consent", {})


## The heartbeat's speed for a request's hidden years_cost; 0 when the heartbeat is not active yet.
func heartbeat_bpm(years_cost: float) -> float:
	if not heartbeat_active():
		return 0.0
	var hb: Dictionary = content["calibration"]["heartbeat"]
	var base := float(hb.get("bpm_base", 60))
	return clampf(base + float(hb.get("bpm_per_year", 0)) * maxf(years_cost, 0.0), base, float(hb.get("bpm_max", base)))


## The lounge music's tempo (data/calibration.json tempo): bpm_base on a fresh run, rising by bpm_per_clock_lost
## for every year that has drained from the clerk's own clock (clock_drained) and by bpm_per_year_spent for
## every year the clerk's approvals have taken from citizens (years_spent), capped at bpm_max. Never below
## bpm_base, never falls during a run (neither input ever goes back). 0 when the data has no tempo. Pure, no rng.
func tempo_bpm() -> float:
	var t: Dictionary = content.get("calibration", {}).get("tempo", {})
	if t.is_empty():
		return 0.0
	var base := float(t.get("bpm_base", 70))
	var lost := clock_drained()
	var bpm := base + float(t.get("bpm_per_clock_lost", 0)) * lost + float(t.get("bpm_per_year_spent", 0)) * years_spent()
	return clampf(bpm, base, maxf(float(t.get("bpm_max", base)), base))


## Years gone from the clerk's clock this run, the Board's commission and nights at home not counted (START_CLOCK +
## commission earned + rested - clock): neither ever lowers it, so the music never slows down. Pure.
func clock_drained() -> float:
	return maxf(float(START_CLOCK) + commission_earned + rested - float(scores["clock"]), 0.0)


## Whether today's calibration level is at or past level_id in data/calibration.json levels order. False
## for an unknown level_id. `level` asks about another level than today's (as in labels()). Pure.
func calibration_at_least(level_id: String, level := "") -> bool:
	var levels: Array = content["calibration"]["levels"]
	var cur_id := level if level != "" else calibration_id()
	var from_i := -1
	var cur_i := -1
	for i in levels.size():
		if levels[i]["id"] == level_id:
			from_i = i
		if levels[i]["id"] == cur_id:
			cur_i = i
	return from_i >= 0 and cur_i >= from_i


## The clerk's own clock as the desk shows it, always (data/calibration.json clock; Direction B1.2): an account in
## credits (clock.credits_label) until level clock.from_level, then clock.label in years. {n} is rounded UP, so it
## reads 0 only when the run is over (clock_empty). `level` as in labels(). "" when the block is missing. Pure, no rng.
func clock_label(level := "", years := -1.0) -> String:
	var c := _clock_data()
	if c.is_empty():
		return ""
	var key := "label" if clock_in_years(level) else "credits_label"
	return String(c.get(key, "{n}")).replace("{n}", _clock_number(years if years >= 0.0 else float(scores["clock"]), level, true))


## Whether the clerk's clock is called years (from clock.from_level on) or still credits. Pure.
func clock_in_years(level := "") -> bool:
	return calibration_at_least(String(_clock_data().get("from_level", "")), level)


## `years` of the clerk's clock in the words of the day: "9 CC", then "0.5 years" (clock.credits_unit / years_unit /
## year_unit). Always positive; "" when the block is missing. Pure.
func clock_amount(years: float, level := "") -> String:
	var c := _clock_data()
	if c.is_empty():
		return ""
	var n := _clock_number(absf(years), level, false)
	if not clock_in_years(level):
		return String(c.get("credits_unit", "{n}")).replace("{n}", n)
	return String(c.get("year_unit" if n == "1.0" else "years_unit", "{n}")).replace("{n}", "1" if n == "1.0" else n)


func _clock_data() -> Dictionary:
	return content.get("calibration", {}).get("clock", {})


## The number alone: whole credits (clock.credits_per_year each year) or years with one decimal. The snap drops float
## dust, so 8.55 years is 171 credits, never 172.
func _clock_number(years: float, level: String, up: bool) -> String:
	var in_years := clock_in_years(level)
	var units := snappedf(years * (10.0 if in_years else float(_clock_data().get("credits_per_year", 1.0))), 0.001)
	var whole := ceili(units) if up else roundi(units)
	return "%.1f" % (whole / 10.0) if in_years else str(whole)


## How near the clerk is to dying: 0 at clock.dim_below years or more, 1 at none. The desk's edges dim with it. Pure.
func clock_danger() -> float:
	var below := float(_clock_data().get("dim_below", 0.0))
	return clampf((below - float(scores["clock"])) / below, 0.0, 1.0) if below > 0.0 else 0.0


## The clerk's own heartbeat (clock.heart), read off what is really left on their clock (commission included, unlike
## tempo_bpm): bpm_full / db_full at START_CLOCK or more, bpm_empty / db_empty at 0. {} without data. Pure, no rng.
func own_heart() -> Dictionary:
	var h: Dictionary = _clock_data().get("heart", {})
	if h.is_empty():
		return {}
	var gone := clampf(1.0 - float(scores["clock"]) / float(START_CLOCK), 0.0, 1.0)
	return {"bpm": lerpf(float(h["bpm_full"]), float(h["bpm_empty"]), gone), "db": lerpf(float(h["db_full"]), float(h["db_empty"]), gone)}


## The end-of-shift card's lines about the clerk's own clock (data/shifts.json summary.clock, "credits" or "years"
## words): what the shift paid, what living and everything else (looks, directives) took, what is left (other_fined: an audit's year is among them); then what
## that means: `empty` when the clerk is dead, `low` when it would not cover one more shift's drain. On the first
## shift in years, `reveal` says whose years paid them ({n} = all paid so far, spent or not). [] without data. Pure, no rng.
func clock_summary_lines() -> Array[String]:
	var out: Array[String] = []
	var words: Dictionary = content["shifts"].get("summary", {}).get("clock", {}).get("years" if clock_in_years() else "credits", {})
	if words.is_empty() or _clock_data().is_empty():
		return out
	var clock := float(scores["clock"])
	var paid := commission_earned - shift_start_earned
	var other := snappedf(shift_start_clock + paid - shift_drain - clock, CLOCK_STEP)
	out.append(String(words["ledger"]).replace("{paid}", _clock_number(paid, "", false)).replace("{drain}", _clock_number(shift_drain, "", false)) \
		.replace("{other}", String(words["other_fined" if _fined_today() else "other"]).replace("{n}", _clock_number(other, "", false)) if other > 0.0 else "") \
		.replace("{left}", _clock_number(clock, "", true)))
	if words.has("reveal") and commission_earned > 0.0 and not clock_in_years(String(Content.shift_for_day(content, day - 1).get("calibration", "none"))):
		out.append(String(words["reveal"]).replace("{n}", clock_amount(commission_earned)))
	if clock_empty():
		out.append(String(words["empty"]).replace("{retired}", String(labels().get("retired", ""))))
	elif not is_finished() and clock <= clock_drain():
		out.append(String(words["low"]))
	return out


## How hard the desk lamp flickers: 0 (steady) .. 1, the share of START_CLOCK already gone, before level
## clock.from_level; 0 once the number shows (it has replaced the lamp as the meter) and when the block is
## missing. A Glass peek or a drain makes it worse; an APPROVE's commission eases it. Pure, no rng.
func lamp_flicker() -> float:
	var c: Dictionary = content.get("calibration", {}).get("clock", {})
	if c.is_empty() or calibration_at_least(String(c.get("from_level", ""))):
		return 0.0
	return clampf((float(START_CLOCK) - float(scores["clock"])) / float(START_CLOCK), 0.0, 1.0)


## Years the clerk's approvals have taken from citizens this run (sum of years_before - years_after over
## approved history entries; concluded files and denials take none). Pure.
func years_spent() -> float:
	var total := 0.0
	for e: Dictionary in history:
		if String(e.get("verdict", "")) == "approve":
			total += maxf(float(e.get("years_before", 0.0)) - float(e.get("years_after", 0.0)), 0.0)
	return total


func _named_start_years(citizen_id: String) -> float:
	for n: Dictionary in content["citizens"]["named"]:
		if n["id"] == citizen_id:
			return float(n["years_left"])
	return 0.0


## Compliance for one verdict, from data/shifts.json scoring: a right verdict earns compliance_right,
## a wrong approval costs compliance_wrong_approval (dearer), a wrong denial compliance_wrong_denial.
func compliance_delta(verdict: String, correct: String) -> int:
	var sc: Dictionary = content["shifts"].get("scoring", {})
	if verdict == correct:
		return int(sc.get("compliance_right", 1))
	if verdict == "approve":
		return int(sc.get("compliance_wrong_approval", -2))
	return int(sc.get("compliance_wrong_denial", -1))


## The clerk's cut of an APPROVE, in years onto their own clock (Direction B "Commission"): data/shifts.json
## scoring.commission x the request's price in years, so the same price always pays the same, whether or not
## the rules allowed it or the citizen had that much left (an already-gone citizen pays nothing). `auto`: the cut of
## a file that approved itself (scoring.commission_auto; 0: the Board pays nobody for waiting). Pure.
func commission_for(case: Dictionary, auto := false) -> float:
	var share := float(content["shifts"].get("scoring", {}).get("commission_auto" if auto else "commission", 0.0))
	if years_left(case) <= 0.0:
		return 0.0
	return snappedf(maxf(share * float(case.get("request", {}).get("years_cost", 0.0)), 0.0), CLOCK_STEP)


## How grey the sky and the Glass are, 0..1: planet / scoring.planet_full_smog (data/shifts.json).
func smog() -> float:
	var full := float(content["shifts"].get("scoring", {}).get("planet_full_smog", 100))
	return clampf(float(scores["planet"]) / maxf(full, 1.0), 0.0, 1.0)


## Seconds a file may lie on the desk this shift before it approves itself (data/shifts.json file_seconds); 0 = no limit. Pure.
func file_seconds() -> float:
	return maxf(float(shift.get("file_seconds", 0.0)), 0.0)


## Lights the fuse of the file that just reached the desk. No fuse on an untimed shift (only the Fast-track's hold), a concluded file (it moves on
## by itself), a file already stamped this shift, or once the clerk is dead. Once per file: a second call fills the fuse again.
func open_file(case: Dictionary) -> void:
	_close_file()
	for h: Dictionary in history:
		if int(h["day"]) == day and h["case"] == case["id"]:
			return
	if is_concluded(case) or clock_empty():
		return
	if fast_file(case):
		_open_case = case
		_open_fast = true
		file_time_left = float(_fast_data()["hold_seconds"])
	elif file_seconds() > 0.0:
		_open_case = case
		file_time_left = file_seconds()
		_soon_seconds = float(content["shifts"].get("conveyor", {}).get("soon_seconds", 0.0))


## Burns the open file's fuse by `delta` seconds: the caller's step, never the wall clock, so a paused desk just does
## not call it. timer_mode stretches the time (off: it never burns) and may change mid-file. True exactly once, when the
## fuse runs out: the caller must then call decide(case, "approve", true), so the desk can ready the file for its stamp
## first. The time left over is dropped. No rng.
func tick_file(delta: float) -> bool:
	if _open_case.is_empty() or _open_fast or clock_empty() or _fuse_stretch <= 0.0:
		return false
	file_time_left -= maxf(delta, 0.0) / _fuse_stretch
	if file_time_left > 0.0:
		return false
	_close_file()
	return true


## How much of the open file's fuse is left, 1 (just arrived) .. 0; 0 when no fuse burns. Pure.
func fuse_left() -> float:
	return 0.0 if _open_case.is_empty() or clock_empty() else clampf(file_time_left / (float(_fast_data()["hold_seconds"]) if _open_fast else file_seconds()), 0.0, 1.0)


## True while a fuse burns: a file lies open, the clerk lives and the timer is not off (Fast-track needs no timer). Pure.
func fuse_burning() -> bool:
	return not _open_case.is_empty() and not clock_empty() and (_open_fast or _fuse_stretch > 0.0)


## True near the end of a burning fuse (data/shifts.json conveyor.soon_seconds at normal speed; x2 warns for twice as long). Pure.
func fuse_short() -> bool:
	return fuse_burning() and (_open_fast or file_time_left <= _soon_seconds)


## The words on a file whose fuse is short: what happens next; "" while there is time. Pure.
func fuse_words() -> String:
	if not fuse_short():
		return ""
	return String(_fast_data()["soon"] if _open_fast else content["shifts"].get("conveyor", {}).get("soon", ""))


## What the desk says when a file approves itself (data/shifts.json conveyor.line, {name}); beside_slip: the shorter
## line_cited, next to a citation that already names the file (line_cited_favor when that citation cost Board Favor,
## because the slip has no room for its footer then). A file the Fast-track denied: whose, and the rule it broke. Pure.
func auto_line(entry: Dictionary, beside_slip := false) -> String:
	if bool(entry.get("fast", false)):
		for r: Dictionary in Content.shift_for_day(content, int(entry["day"])).get("rules", []):
			if r["id"] in entry["broken"]:
				return String(_fast_data()["line"]).replace("{name}", String(entry["name"])).replace("{rule}", String(r["text"]))
	if not bool(entry.get("auto", false)):
		return ""
	var words: Dictionary = content["shifts"].get("conveyor", {})
	var line := String(words.get("line_cited" if beside_slip else "line", ""))
	if beside_slip and int((entry.get("tracks", {}) as Dictionary).get("favor", 0)) < 0:
		line = String(words.get("line_cited_favor", line))
	return line.replace("{name}", String(entry.get("name", "")))


func _close_file() -> void:
	_open_case = {}
	_open_fast = false
	file_time_left = 0.0


## Stamps a file. `auto`: nobody did, its time ran out (tick_file was true): an APPROVE like any other, except for the pay
## (commission_for). A consent file (CaseGen.deal_consent) has no right verdict: either stamp counts as correct, moves no
## compliance or conscience, and it is never cited. What is left to weigh: their few years against their wish and the pay.
## "forge" (only while forge_ready, else {} and nothing happens): the Board reads an APPROVE, so compliance, citations and
## the quota do too, and history says "approve" with `forged`; but no years, pay, smog or conscience move, and Suspicion rises.
## `fast`: the Fast-track did (tick_fast was true): the clerk's own DENY in everything but the credit for saving a life.
func decide(case: Dictionary, verdict: String, auto := false, fast := false) -> Dictionary:
	assert(not fast or (verdict == "deny" and not auto))
	assert(verdict == "approve" or (verdict in ["deny", "forge"] and not auto))
	var forged := verdict == "forge"
	if forged and not forge_ready:
		return {}
	_close_file()
	var rules: Array = shift.get("rules", [])
	var consent := bool(case.get("consent", false))
	var real := verdict  # what happened to the citizen; from here on `verdict` is what the Board reads
	verdict = "approve" if forged else verdict
	var correct := verdict if consent else Rules.correct_verdict(case, rules)
	var req: Dictionary = case["request"]
	var cost := float(req["years_cost"])
	var after := float(case["years_left"]) - cost
	var delta := {"compliance": 0 if consent else compliance_delta(verdict, correct)}
	var kills := approval_kills(case)  # read before named_years drops
	var killed := real == "approve" and kills
	# A stranger whose approval would have killed them, saved by this DENY (never Mira, never a cameo).
	var spared := verdict == "deny" and not fast and kills and not bool(case.get("named", false)) and String(case.get("cameo", "")) == ""
	if real == "approve":
		delta["planet"] = int(req["pollution"])
		delta["clock"] = commission_for(case, auto)  # read before named_years drops
		commission_earned = snappedf(commission_earned + float(delta["clock"]), CLOCK_STEP)
		if after < PROTECT_THRESHOLD_YEARS and not consent:
			delta["conscience"] = -1
		if case.get("named", false):
			named_years[case["citizen"]] = max(0.0, float(named_years[case["citizen"]]) - cost)
			_named_pips_left[case["citizen"]] = vitality_pips(case, years_after(case, "approve"))
	elif real == "deny" and correct == "approve" and after < PROTECT_THRESHOLD_YEARS and not consent:
		delta["conscience"] = 1
	_apply(delta)
	var moved := {}  # the tracks this stamp really moved
	if verdict != correct and citations_on_day(day) < int(_tracks_data().get("citation_max", 0)):
		moved = _move_tracks(_tracks_data().get("citation", {}))
	elif consent and verdict == "deny":
		moved = _move_tracks(_tracks_data().get("consent_deny", {}))
	if forged:
		moved.merge(_move_tracks(_forge_data()["tracks"]))
	var entry := {
		"day": day, "case": case["id"], "name": String(case.get("name", "")), "verdict": verdict, "correct": correct, "delta": delta,
		"request": String(req.get("id", "")), "named": bool(case.get("named", false)), "citizen": String(case.get("citizen", "")),
		"district": int(case.get("district", 0)), "cameo": String(case.get("cameo", "")),
		"cited": verdict != correct, "broken": Rules.broken_rules(case, rules), "killed": killed, "spared": spared, "auto": auto, "consent": consent, "forged": forged, "fast": fast,
		"years_before": years_left(case), "years_after": years_after(case, real),
		"tracks": moved,
	}
	history.append(entry)
	return entry


## The citation slip for a decision entry: {} when the verdict was correct, otherwise
## {"title", "name", "lines", "footer"} where lines are the broken rules' texts (wrong approval)
## or the wrongful-denial line (wrong denial); footer_favor stands in for the footer when this very slip cost Board
## Favor. Text comes from data/shifts.json.
func citation(entry: Dictionary) -> Dictionary:
	if not bool(entry.get("cited", false)):
		return {}
	var slip: Dictionary = content["shifts"].get("citation_slip", {})
	var lines: Array[String] = []
	var broken: Array = entry.get("broken", [])
	if broken.is_empty():
		lines.append(String(slip.get("wrongful_denial", "")))
	else:
		var rules: Array = Content.shift_for_day(content, int(entry["day"])).get("rules", [])
		for rid: String in broken:
			var text := rid  # fallback: show the id if the rule text is missing
			for r: Dictionary in rules:
				if r["id"] == rid:
					text = String(r["text"])
			if text == rid:
				push_error("ShiftSim: citation rule %s not in day %d rules" % [rid, int(entry["day"])])
			lines.append(("%s %s" % [String(slip.get("rule_prefix", "")), text]).strip_edges())
	var footer := String(slip.get("footer", ""))
	if int((entry.get("tracks", {}) as Dictionary).get("favor", 0)) < 0:
		footer = String(slip.get("footer_favor", footer))
	return {
		"title": String(slip.get("title", "")), "name": String(entry.get("name", "")),
		"lines": lines, "footer": footer,
	}


func citations_on_day(p_day: int) -> int:
	var n := 0
	for h in history:
		if int(h["day"]) == p_day and bool(h.get("cited", false)):
			n += 1
	return n


## Looks into the Glass left this shift: 1 until the one peek, then 0.
func glass_peeks_left() -> int:
	return 0 if peeked_this_shift else 1


## The Glass button's count: data/glass.json peeks_left ({n} = glass_peeks_left()) while a look is left,
## e.g. "1 look today"; peeks_spent once it is spent, e.g. "seen today" (missing or empty = peeks_left
## with {n} = 0); "" when peeks_left is missing or empty. Pure, no rng.
func glass_peeks_left_label() -> String:
	var g: Dictionary = content.get("glass", {})
	var tpl := String(g.get("peeks_left", ""))
	if tpl == "":
		return ""
	var spent := String(g.get("peeks_spent", ""))
	if glass_peeks_left() == 0 and spent != "":
		return spent
	return tpl.replace("{n}", str(glass_peeks_left()))


## The Glass button's words (data/glass.json button, {glass} = glass_noun(), {left} = glass_peeks_left_label()),
## e.g. "Look into the Glass: 1 look today  (G)". With no count, or no button template, the bare
## "Look into the Glass  (G)". Pure, no rng.
func glass_button_label(level := "") -> String:
	var left := glass_peeks_left_label()
	var tpl := String(content.get("glass", {}).get("button", ""))
	if left == "" or tpl == "":
		return "Look into the %s  (G)" % glass_noun()
	return tpl.replace("{glass}", glass_noun()).replace("{left}", left + _look_price(level))


## What the look left this shift costs the clerk's own clock (data/glass.json cost), or that it would be the end of
## them (cost_fatal). "" once the look is spent. Pure.
func _look_price(level := "") -> String:
	var g: Dictionary = content.get("glass", {})
	if peeked_this_shift or not g.has("cost") or _clock_data().is_empty():
		return ""
	if look_is_fatal():
		return String(g.get("cost_fatal", ""))
	return String(g["cost"]).replace("{n}", clock_amount(look_cost(), level))


## Years one look into the Glass takes off the clerk's clock (data/shifts.json scoring.look_cost).
func look_cost() -> float:
	return float(content["shifts"].get("scoring", {}).get("look_cost", 1.0))


## True while this shift's look is left and would empty the clerk's clock.
func look_is_fatal() -> bool:
	return not peeked_this_shift and float(scores["clock"]) <= look_cost()


## Years the end of every shift takes off the clerk's clock (data/shifts.json scoring.clock_drain).
func clock_drain() -> float:
	return float(content["shifts"].get("scoring", {}).get("clock_drain", 1.0))


func peek_glass() -> bool:
	if peeked_this_shift:
		return false
	peeked_this_shift = true
	_apply({"truth": 1, "clock": -look_cost()})
	return true


func choose_directive(option_id: String) -> Dictionary:
	var d := Content.directive_by_id(content, String(shift.get("directive", "")))
	for o in d.get("options", []):
		if o["id"] == option_id:
			_apply(o.get("deltas", {}))
			_move_tracks(o.get("tracks", {}))
			for f in o.get("flags", []):
				flags[f] = true
			directive_done = true
			directive_log.append({"day": day, "directive": String(d.get("id", "")), "option": option_id, "defied": int(o.get("deltas", {}).get("compliance", 0)) < 0})
			return o
	push_error("ShiftSim: unknown directive option %s" % option_id)
	return {}


## What came of this shift's directive answer (the chosen option's `reply` in data/directives.json), for the end-of-shift
## card. "" before an answer and for options without one (the last directive: the ending answers it). Pure, no rng.
func directive_reply() -> String:
	if directive_log.is_empty() or int(directive_log.back()["day"]) != day:
		return ""
	var answered: Dictionary = directive_log.back()
	for o: Dictionary in Content.directive_by_id(content, String(answered["directive"])).get("options", []):
		if o["id"] == answered["option"]:
			return String(o.get("reply", ""))
	return ""


## True on the shift after the clerk pledged the quota (data/tracks.json quota): today's approvals are held against it. Pure.
func quota_judged() -> bool:
	var q: Dictionary = _tracks_data().get("quota", {})
	for a: Dictionary in directive_log:
		if int(a["day"]) == day - 1 and a["directive"] == q.get("directive") and a["option"] == q.get("option"):
			return _files_today()["total"] > 0
	return false


## True when enough of today's files were approved (however: a file that approved itself counts) for the pledge. Pure.
func quota_met() -> bool:
	var n := _files_today()
	return float(n["approved"]) >= float(_tracks_data().get("quota", {}).get("share", 1.0)) * float(n["total"]) - 0.0001


## The pledge's line on the end-of-shift card of the shift it is judged on; "" on every other. Pure, no rng.
func quota_line() -> String:
	if not quota_judged():
		return ""
	var q: Dictionary = _tracks_data()["quota"]
	var n := _files_today()
	return String(q.get("hit_line" if quota_met() else "missed_line", "")).replace("{share}", str(roundi(float(q["share"]) * 100.0))) \
		.replace("{approved}", str(n["approved"])).replace("{total}", str(n["total"]))


## Today's files: {"approved", "total", "ruled"}. A concluded file is none of them; ruled = the files the rules cover (no
## consent file). Pure.
func _files_today() -> Dictionary:
	var out := {"approved": 0, "total": 0, "ruled": 0}
	for h: Dictionary in history:
		if int(h["day"]) == day and h["verdict"] != "concluded":
			out["total"] += 1
			out["ruled"] += 0 if bool(h.get("consent", false)) else 1
			out["approved"] += 1 if h["verdict"] == "approve" else 0
	return out


## Ends the shift: the clerk's clock drains by data/shifts.json scoring.clock_drain years, and the Board weighs the shift
## (Favor for a clean one, and for the quota on the shift it is judged).
func end_shift() -> void:
	var before := float(scores["clock"])
	_apply({"clock": -clock_drain()})
	shift_drain = snappedf(before - float(scores["clock"]), CLOCK_STEP)
	if citations_on_day(day) == 0 and _files_today()["ruled"] > 0:
		_move_tracks(_tracks_data().get("clean_shift", {}))
	if quota_judged():
		_move_tracks(_tracks_data()["quota"].get("hit" if quota_met() else "missed", {}))
	_evening = true


# --- Where do you go tonight? (data/night.json; Direction B2.2a) ---

## Tonight's choices in button order: [] when there is no night to choose (before `first`, after the last shift, for a dead
## clerk, when the directive's answer took the evening, or once it is chosen). An option that needs more Trust, or that
## would empty the clerk's clock, is left out: a night never kills. Pure, no rng.
func night_options() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var n := _night_data()
	if not _evening or is_finished() or n.is_empty() or day < int(n.get("first", 1)) or _evening_spent():
		return out
	for o: Dictionary in n.get("options", []):
		if _night_invited(o) and not _night_too_dear(o):
			out.append(o)
	return out


## Spends the evening on one of night_options(). Returns its night_log entry; {} (and nothing moves) for any other id.
func choose_night(option_id: String) -> Dictionary:
	for o: Dictionary in night_options():
		if o["id"] != option_id:
			continue
		var rest := _night_rest(o)
		_apply(o.get("deltas", {}))
		_apply({"clock": rest})
		rested = snappedf(rested + rest, CLOCK_STEP)
		var entry := {"day": day, "night": option_id, "rest": rest, "tracks": _move_tracks(o.get("tracks", {}))}
		_evening = false
		night_log.append(entry)
		return entry
	return {}


## A night option's button words: what it does to the clerk's own clock is said beforehand, the rest is not. Pure.
func night_label(option: Dictionary) -> String:
	var n := _night_data()
	var out := String(option.get("label_note" if _by_note(option) else "label", ""))
	var cost := -float(option.get("deltas", {}).get("clock", 0.0))
	var rest := _night_rest(option)
	if cost > 0.0:
		out += String(n.get("cost", "")).replace("{n}", clock_amount(cost))
	if rest > 0.0:
		out += String(n.get("gives", "")).replace("{n}", clock_amount(rest))
	return out


## The night card's words: its title, and one line under it when the clerk is invited but too worn out to go. Pure.
func night_title() -> String:
	return String(_night_data().get("title", ""))


func night_tired_line() -> String:
	if not night_options().is_empty():
		for o: Dictionary in _night_data()["options"]:
			if _night_invited(o) and _night_too_dear(o):
				return String(_night_data().get("tired_note" if _by_note(o) else "tired", ""))
	return ""


## What came of tonight's choice: its line for this shift, what a night at home did to the clock, and the summary's
## warning when what is left will not cover tomorrow (the night has moved it since). [] before the choice. Pure.
func night_answer() -> Array[String]:
	var out: Array[String] = []
	if night_log.is_empty() or int(night_log.back()["day"]) != day:
		return out
	var chosen: Dictionary = night_log.back()
	var n := _night_data()
	for o: Dictionary in n["options"]:
		if o["id"] != chosen["night"]:
			continue
		var been := night_log.filter(func(e: Dictionary) -> bool: return e["night"] == o["id"]).size()
		out.append(String(o["first_time_note" if _by_note(o) else "first_time"] if been == 1 and o.has("first_time") else o.get("after", {}).get(str(day), "")))
		if o.has("caught"):
			out.append(_caught_line(o))
		if o.has("rest"):
			out.append(String(n["rested"]).replace("{n}", clock_amount(chosen["rest"])) if float(chosen["rest"]) > 0.0 else String(n["rested_full"]))
			# Not a promise an audit could break tomorrow.
			var spare := float(_audit_data().get("cost", 0.0)) if audit_odds() > 0.0 else 0.0
			if clock_drain() + spare < float(scores["clock"]) and float(scores["clock"]) - float(chosen["rest"]) <= clock_drain():
				out.append(String(n["rested_saved"]))
	if float(scores["clock"]) <= clock_drain():
		out.append(String(content["shifts"].get("summary", {}).get("clock", {}).get("years" if clock_in_years() else "credits", {}).get("low", "")))
	return out.filter(func(l: String) -> bool: return l != "")


func _night_data() -> Dictionary:
	return content.get("night", {})


## This shift's directive was answered with an option that takes the evening (directives.json night_spent).
func _evening_spent() -> bool:
	if directive_log.is_empty() or int(directive_log.back()["day"]) != day:
		return false
	for o: Dictionary in Content.directive_by_id(content, String(directive_log.back()["directive"])).get("options", []):
		if o["id"] == directive_log.back()["option"]:
			return bool(o.get("night_spent", false))
	return false


func _night_invited(option: Dictionary) -> bool:
	return int(tracks.get("trust", 0)) >= int(option.get("trust_min", 0)) or _by_note(option)


func _by_note(option: Dictionary) -> bool:
	return note_text != "" and bool(option.get("by_note", false))


## What the meet knows of a caught forgery whose citizen paid after all: the latest one, at the first meet since the run's
## first such catch; "" at every other. Pure.
func _caught_line(option: Dictionary) -> String:
	var paid := audit_log.filter(func(a: Dictionary) -> bool: return a["result"] == "forged" and float(a["price"]) >= 0.05)
	if paid.is_empty():
		return ""
	var since := night_log.filter(func(e: Dictionary) -> bool: return e["night"] == option["id"] and int(e["day"]) >= int(paid[0]["day"]))
	if since.size() != 1:  # tonight's visit is in the log already
		return ""
	return String(option["caught"]).replace("{price}", clock_amount(paid.back()["price"])).replace("{name}", String(paid.back()["entry"]["name"]))


# --- The folded note (data/night.json note; Direction B2.2b) ---

## As a shift begins: a clerk nobody has invited yet finds a note behind one stranger's file, on a shift with an evening.
## Never file 1, a consent file or a cameo; a file from District 4 first, where the note leads. No rng draws, and nothing on
## the case itself, so the deal is what it was.
func _fold_note() -> void:
	note_case = ""
	note_text = ""
	var n := _night_data()
	if not n.has("note") or day < int(n.get("first", 1)) or day >= LAST_DAY \
		or not n["options"].any(func(o: Dictionary) -> bool: return bool(o.get("by_note", false)) and not _night_invited(o)):
		return
	var pool := cases.slice(1).filter(func(c: Dictionary) -> bool: return not bool(c["named"]) and not c.has("consent") and String(c.get("cameo", "")) == "")
	var near := pool.filter(func(c: Dictionary) -> bool: return int(c["district"]) == int(n["note"]["district"]))
	pool = pool if near.is_empty() else near
	if not pool.is_empty():
		note_case = String(pool[posmod(seed_value + day, pool.size())]["id"])


## The clerk pockets the note behind this file: tonight they know where to go. False when there is none, it is taken, or its file has left.
func take_note(case: Dictionary) -> bool:
	if note_case == "" or note_text != "" or str(case.get("id", "")) != note_case \
		or history.any(func(h: Dictionary) -> bool: return int(h["day"]) == day and str(h["case"]) == note_case):  # it left with its file
		return false
	var texts: Array = _night_data()["note"]["texts"]
	note_text = String(texts[mini(notes_taken, texts.size() - 1)])
	notes_taken += 1
	return true


## The line on a file with a note behind it: that there is something, or, once pocketed, what it says; "" on every other. Pure.
func note_line(case: Dictionary) -> String:
	if note_case == "" or str(case.get("id", "")) != note_case:
		return ""
	var n: Dictionary = _night_data()["note"]
	return String(n["hidden"]) if note_text == "" else String(n["taken"]).replace("{text}", note_text)


func _night_too_dear(option: Dictionary) -> bool:
	var cost := -float(option.get("deltas", {}).get("clock", 0.0))
	return cost > 0.0 and float(scores["clock"]) <= cost


## Years a night at home would give back now: never lifts the clock above max_clock, nor touches a fuller one.
## Less than the desk can show (0.05 years, 1 CC) is nothing, so no button promises "0 CC".
func _night_rest(option: Dictionary) -> float:
	var room := maxf(float(_night_data().get("max_clock", START_CLOCK)) - float(scores["clock"]), 0.0)
	var rest := snappedf(minf(float(option.get("rest", 0.0)), room), CLOCK_STEP)
	return rest if rest > 0.049 else 0.0


## True once the clerk's own clock is at 0 (exactly: _apply clamps it on the CLOCK_STEP grid): the run is over, even
## mid-shift. Only a Glass look, a directive, an audit or the end-of-shift drain can empty it; a stamp never does. Pure.
func clock_empty() -> bool:
	return float(scores["clock"]) <= 0.0


## True when no next shift may start: the last shift is reached, or the clerk's clock is empty.
func is_finished() -> bool:
	return day >= LAST_DAY or clock_empty()


func ending() -> Dictionary:
	return Endings.pick(content["endings"]["endings"], scores, flags)


## The "your choices" recap under the ending (data/endings.json recap): one line for files approved and
## denied, one for answers that displeased the Board (any option that costs compliance: every "refuse",
## going home from the voluntary overtime included, and opening the vents), then recap.late_change if it
## applies (late_change_line), then recap.ending_lines[<this run's ending id>] if any, then its ending_flag_lines
## for the story flags set. Empty when the recap block is missing. A named citizen's fate (named_fate_line) is NOT here:
## the roll call carries it under her own line (roll_call()["fates"]), so the ending says it once
## (Playtest #2 roll call 2c-ii; first-time player 12-07: "recap repeats Mira's line").
func recap() -> Array[String]:
	var out: Array[String] = []
	var rc: Dictionary = content["endings"].get("recap", {})
	if rc.is_empty():
		return out
	var approved := 0
	var denied := 0
	var forged := 0
	var fast := 0
	for h: Dictionary in history:
		if h["verdict"] == "approve":
			approved += 1
			forged += 1 if bool(h.get("forged", false)) else 0
		elif h["verdict"] == "deny":
			denied += 1
			fast += 1 if bool(h.get("fast", false)) else 0
	var denied_words := str(denied) if fast == 0 else String(rc["denied_fast"]).replace("{n}", str(denied)).replace("{fast}", str(fast))
	out.append(String(rc.get("files_forged" if forged > 0 else "files", "")).replace("{approved}", str(approved)).replace("{denied}", denied_words).replace("{forged}", str(forged)))
	var refused := 0
	for dl: Dictionary in directive_log:
		if bool(dl.get("defied", false)):
			refused += 1
	out.append(String(rc.get("directives", "")).replace("{refused}", str(refused)).replace("{total}", str(directive_log.size())))
	var late := late_change_line()
	if late != "":
		out.append(late)
	# recap.ending_lines, then ending_flag_lines: extra lines for the ending this run reaches, always last.
	var end_id := String(ending().get("id", ""))
	var by_end: Dictionary = rc.get("ending_lines", {})
	var extra := String(by_end.get(end_id, ""))
	if extra != "":
		out.append(extra.replace("{approved}", str(approved)).replace("{denied}", str(denied)))
	out.append_array(_ending_flag_lines())
	return out


## This ending's own story-flag lines (data/endings.json recap.ending_flag_lines), in data order.
func _ending_flag_lines() -> Array[String]:
	var out: Array[String] = []
	var by_flag: Dictionary = content["endings"].get("recap", {}).get("ending_flag_lines", {}).get(String(ending().get("id", "")), {})
	for f: String in by_flag:
		if bool(flags.get(f, false)):
			out.append(String(by_flag[f]))
	return out


## The recap line for a clerk who turned late and still reached Empty Tray (data/endings.json recap.late_change; 2026-12-15 panel): they
## approved on every shift up to approved_through, denied nobody until after it, and still reached its ending.
## {day} is the shift of their first DENY. "" in every other run. Text only.
func late_change_line() -> String:
	var lc: Dictionary = content["endings"].get("recap", {}).get("late_change", {})
	if lc.is_empty() or String(ending().get("id", "")) != String(lc["ending"]):
		return ""
	var through := int(lc["approved_through"])
	var approved_on := {}
	for h: Dictionary in history:  # in stamping order
		if bool(h.get("forged", false)):  # it let nothing through: "the files before it had" would be untrue
			return ""
		if h["verdict"] == "approve":
			approved_on[int(h["day"])] = true
		elif h["verdict"] == "deny":
			if int(h["day"]) <= through or bool(h.get("fast", false)):  # nor did the clerk turn, if the Fast-track denied first
				return ""
			for d in range(1, through + 1):
				if not approved_on.has(d):
					return ""
			return String(lc["line"]).replace("{day}", str(int(h["day"])))
	return ""


## A directive option's label as the clerk sees it now: label_if_flag swaps it when an earlier choice
## set that flag (e.g. the day-7 vents option after copying the code on day 6). Text only.
func option_label(option: Dictionary) -> String:
	var alt: Dictionary = option.get("label_if_flag", {})
	for f: String in alt:
		if bool(flags.get(f, false)):
			return String(alt[f])
	return String(option.get("label", ""))


## What an option takes off the clerk's own clock, as the end of its button (data/directives.json cost; cost_fatal
## when it is the option that makes tonight's drain the last one). "" for an option that costs no years. Pure.
func option_price(option: Dictionary) -> String:
	var cost := -float(option.get("deltas", {}).get("clock", 0.0))
	if cost <= 0.0 or _clock_data().is_empty():
		return ""
	var clock := float(scores["clock"])
	var fatal := clock > clock_drain() and clock - cost <= clock_drain()
	return String(content["directives"].get("cost_fatal" if fatal else "cost", "")).replace("{n}", clock_amount(cost))


## The directive card's warning when tonight's drain ends the clerk whatever they choose (data/directives.json doomed;
## no option pays the clock): option_price only warns about a choice that makes the difference. "" otherwise. Pure.
func doomed_line() -> String:
	if clock_empty() or float(scores["clock"]) > clock_drain() or _clock_data().is_empty():
		return ""
	return String(content["directives"].get("doomed", {}).get("years" if clock_in_years() else "credits", ""))


## Story-flag lines under the recap (data/endings.json recap.flag_lines), one per flag set, in data order.
## None when the ending has its own flag line: the opened vents say what became of the code.
## Text only: these flags never decide an ending.
func flag_recap() -> Array[String]:
	var out: Array[String] = []
	if not _ending_flag_lines().is_empty():
		return out
	var fl: Dictionary = content["endings"].get("recap", {}).get("flag_lines", {})
	for f: String in fl:
		if bool(flags.get(f, false)) and String(fl[f]) != "":
			out.append(String(fl[f]).replace("{glass}", glass_noun()))
	return out


## A named citizen's fate for the recap (data/endings.json recap.named_fate): "gone" once all her years
## are spent, the first by_wear line only while untouched, otherwise the other lines banded by named_wear.
func named_fate_line(citizen_id: String) -> String:
	var fate: Dictionary = content["endings"].get("recap", {}).get("named_fate", {})
	var lines: Array = fate.get("by_wear", [])
	var text := ""
	var left := float(named_years.get(citizen_id, 1.0))
	if left <= 0.0 and fate.has("gone"):
		text = String(fate["gone"])
	elif lines.size() == 1 or (not lines.is_empty() and left >= _named_start_years(citizen_id)):
		text = String(lines[0])
	elif not lines.is_empty():
		var rest := lines.size() - 1
		text = String(lines[1 + mini(int(named_wear(citizen_id) * rest), rest - 1)])
	if text == "":
		return ""
	var who := citizen_id
	for n: Dictionary in content["citizens"]["named"]:
		if n["id"] == citizen_id:
			who = String(n["name"])
	return text.replace("{name}", who).replace("{glass}", glass_noun())


## An approval that took its years: a real one, or a forged one an audit made the citizen pay for after all.
static func _took_years(entry: Dictionary) -> bool:
	return entry["verdict"] == "approve" and (not bool(entry.get("forged", false)) or bool(entry.get("collected", false)))


## The roll call on the ending card (data/endings.json roll_call; forged approvals took nothing and are not on it, unless an audit caught them), always in the TRUTH labels (the last
## calibration level: "Years of Life", "Dead"), whatever the day: {"opening" (roll_call.by_ending: a line above the
## title for this run's ending, "" for most), "title", "lines", "dead", "payoffs",
## "named", "named_dead", "fates"}. lines: one per approved unnamed file, in the order stamped (a name that
## appears on more than one line reads roll_call.same_name, "{name} of District {district}", on each of
## them; a name used once stays bare), except a recurring cameo (history "cameo" id, never the name): she is
## one person, so all her approvals share one line at her first one, bare name, the sum of the years taken
## and the years left (or dead) of her latest approved file; named: one per named citizen (data order; Mira is the only one),
## shown last, with every year she spent at the desk, approved or not; title: roll_call.title_none instead
## when no line is dead; fates: her named_fate_line for
## each (parallel to named; "" when none), shown under her line instead of in the recap.
## {} when the roll_call block is missing. Pure; reads only history and named_years.
func roll_call() -> Dictionary:
	var rc: Dictionary = content["endings"].get("roll_call", {})
	if rc.is_empty():
		return {}
	var lines: Array[String] = []
	var dead: Array[bool] = []  # parallel to lines: that name's years were spent to 0.0 (the "dead" format)
	var uses := {}
	var cameo_spent := {}  # cameo id -> years taken over all her approvals
	var cameo_left := {}  # cameo id -> years left on her latest approved file
	for h: Dictionary in history:
		if _took_years(h) and not bool(h.get("named", false)):
			var cam := String(h.get("cameo", ""))
			if cam != "":
				var left_now := float(h.get("years_after", 0.0))
				cameo_spent[cam] = float(cameo_spent.get(cam, 0.0)) + float(h.get("years_before", 0.0)) - left_now
				cameo_left[cam] = left_now
				continue
			uses[String(h.get("name", ""))] = int(uses.get(String(h.get("name", "")), 0)) + 1
	var same := String(rc.get("same_name", ""))
	var seen := {}  # "name|district" -> lines so far: a second one in the SAME district gets " (2)" (QA 12-08)
	var cameo_listed := {}
	for h: Dictionary in history:
		if _took_years(h) and not bool(h.get("named", false)):
			var cam := String(h.get("cameo", ""))
			if cam != "":
				if not cameo_listed.has(cam):
					cameo_listed[cam] = true
					lines.append(_roll_line(rc, String(h.get("name", "")), float(cameo_spent[cam]), float(cameo_left[cam])))
					dead.append(_roll_dead(float(cameo_left[cam])))
				continue
			var before := float(h.get("years_before", 0.0))
			var after := float(h.get("years_after", 0.0))
			var who := String(h.get("name", ""))
			if int(uses[who]) > 1 and same != "":
				var key := "%s|%d" % [who, int(h.get("district", 0))]
				seen[key] = int(seen.get(key, 0)) + 1
				who = same.replace("{name}", who).replace("{district}", str(int(h.get("district", 0))))
				if int(seen[key]) > 1:
					who += " (%d)" % int(seen[key])
			lines.append(_roll_line(rc, who, before - after, after))
			dead.append(_roll_dead(after))
	var named: Array[String] = []
	var named_dead: Array[bool] = []
	var fates: Array[String] = []
	for n: Dictionary in content["citizens"]["named"]:
		var id := String(n["id"])
		var left := maxf(float(named_years.get(id, 0.0)), 0.0)
		named.append(_roll_line(rc, String(n["name"]), _named_start_years(id) - left, left))
		named_dead.append(_roll_dead(left))
		fates.append(named_fate_line(id))
	# title_none when no approved unnamed citizen died (named citizens excluded: it never says everyone lived).
	var title := String(rc.get("title", ""))
	var own: Dictionary = rc.get("by_ending", {}).get(String(ending().get("id", "")), {})
	var none := String(own.get("title_none", rc.get("title_none", "")))
	if not dead.has(true) and none != "":
		title = none
	return {"opening": String(own.get("opening", "")).replace("{day}", str(day)), "title": title, "lines": lines, "dead": dead, "payoffs": payoff_lines(), "named": named, "named_dead": named_dead, "fates": fates}


## A roll-call line is "dead" when its years print as 0.0 (one rule for the text and the reveal).
static func _roll_dead(left: float) -> bool:
	return left < 0.05


## The directive payoffs (data/endings.json roll_call.payoffs): one line per answered directive that has
## one, in the order answered. [] when none. Pure; reads only directive_log.
func payoff_lines() -> Array[String]:
	var payoffs: Dictionary = content["endings"].get("roll_call", {}).get("payoffs", {})
	var out: Array[String] = []
	for dl: Dictionary in directive_log:
		var line := String(payoffs.get(String(dl["directive"]), {}).get(String(dl["option"]), ""))
		if line != "":
			out.append(line)
	return out


func _roll_line(rc: Dictionary, who: String, spent: float, left: float) -> String:
	var truth: Dictionary = content["calibration"]["levels"][-1]["labels"]
	var fmt := String(rc.get("dead" if _roll_dead(left) else "living", ""))  # dead when it prints as 0.0
	return fmt.replace("{name}", who).replace("{spent}", "%.1f" % maxf(spent, 0.0)).replace("{left}", "%.1f" % left) \
		.replace("{currency}", String(truth.get("currency", ""))).replace("{dead}", String(truth.get("retired", "")))


func _apply(delta: Dictionary) -> void:
	for k in delta:
		if not scores.has(k):
			push_error("ShiftSim: unknown score %s" % k)
			continue
		if k == "clock":  # years, fractional since the commission; every other score is a whole number
			scores[k] = maxf(snappedf(float(scores[k]) + float(delta[k]), CLOCK_STEP), 0.0)
		else:
			scores[k] = int(scores[k]) + int(delta[k])


func _tracks_data() -> Dictionary:
	return content.get("tracks", {})


# --- Audits (data/audit.json; Direction B2.4) ---

func _audit_data() -> Dictionary:
	return content.get("audit", {})


## The chance of an audit in a shift that begins now, 0..1. Pure.
func audit_odds() -> float:
	return clampf(float(_audit_data().get("odds", 0.0)) * int(tracks.get("suspicion", 0)), 0.0, 1.0)


## As a shift begins: whether the inspector comes today, and after how many files (never after the last: the directive
## has that place). Its own dice, seeded by run and shift, so the same seed and stamps meet the same audit.
func _roll_audit() -> void:
	audit_after = 0
	_audit_file = {}
	_audit_dice.seed = ("audit %d %d" % [seed_value, day]).hash()
	var first := int(_audit_data().get("after", 1))
	if _audit_dice.randf() < audit_odds() and day > 1 and cases.size() > first:
		audit_after = _audit_dice.randi_range(first, cases.size() - 1)


## The files the inspector may ask for: the clerk's own stamps of the last audit.json `shifts` shifts, each read once at most. Pure.
func audit_pool() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for h: Dictionary in history:
		if int(h["day"]) > day - int(_audit_data().get("shifts", 1)) and h["verdict"] != "concluded" and not bool(h["auto"]) and not bool(h.get("fast", false)) and not h.has("audited"):
			out.append(h)
	return out


## True when the inspector is here: audit_after of today's files are handled and there is a stamp to read. The caller
## then shows audit_file() and must call open_audit() before the next file. Pure.
func audit_waits() -> bool:
	if audit_after <= 0 or clock_empty():
		return false
	var handled := history.filter(func(h: Dictionary) -> bool: return int(h["day"]) == day).size()
	return handled == audit_after and (not _audit_file.is_empty() or not audit_pool().is_empty())


## The history entry the inspector asks for, drawn on the first call; {} when nobody is waiting.
func audit_file() -> Dictionary:
	if _audit_file.is_empty() and audit_waits():
		var pool := audit_pool()
		_audit_file = pool[_audit_dice.randi_range(0, pool.size() - 1)]
	return _audit_file if audit_waits() else {}


## The inspector reads audit_file(). "clean": nothing moves. "wrong" (the Board had cited it) or "forged": the clerk's
## clock pays audit.json cost, never below 0, which may end the run. A forged file's citizen then pays the price it had
## spared them, without the request, and nobody is paid for it. Returns the audit_log entry; {} when nobody waits.
func open_audit() -> Dictionary:
	var file := audit_file()
	if file.is_empty():
		return {}
	audit_after = 0
	_audit_file = {}
	file["audited"] = true
	var out := {"day": day, "result": "clean", "took": 0.0, "price": 0.0, "gone": false, "entry": file}
	if bool(file["forged"]) or bool(file["cited"]):
		out["result"] = "forged" if bool(file["forged"]) else "wrong"
		var before := float(scores["clock"])
		_apply({"clock": -float(_audit_data()["cost"])})
		out["took"] = snappedf(before - float(scores["clock"]), CLOCK_STEP)
	if bool(file["forged"]):
		_collect(file, out)
	audit_log.append(out)
	return out


## Takes a caught forgery's price from its citizen. A named one pays from what she has now, and her file still waiting
## on today's pile shows it (at least one pip less, as after an approval).
func _collect(file: Dictionary, out: Dictionary) -> void:
	var left := float(file["years_before"])
	var who := String(file["citizen"])
	if bool(file["named"]):
		left = float(named_years[who])
	var price := minf(float(Content.request_by_id(content, String(file["request"])).get("years_cost", 0.0)), left)
	file["collected"] = true
	file["years_before"] = left
	file["years_after"] = left - price
	out["price"] = price
	out["gone"] = left > 0.0 and _roll_dead(left - price)
	if not bool(file["named"]):
		return
	var pips := vitality_pips({"named": true, "citizen": who, "years_left": left}, left - price)
	named_years[who] = 0.0 if out["gone"] else left - price
	named_pips[who] = pips
	if _named_pips_left.has(who):
		_named_pips_left[who] = mini(int(_named_pips_left[who]), pips)
	for c: Dictionary in cases:
		if bool(c["named"]) and c["citizen"] == who and not history.any(func(h: Dictionary) -> bool: return int(h["day"]) == day and h["case"] == c["id"]):
			c["years_left"] = named_years[who]


## The intro card's warning on a shift that could have an audit; "" on every other. In the words the desk uses before
## the clerk touches the day's first price, so it never gives the reveal away. Pure.
func audit_warning() -> String:
	if audit_odds() <= 0.0 or day <= 1 or cases.size() <= int(_audit_data()["after"]):
		return ""
	var w: Dictionary = _audit_data()["warn"]
	var cost := float(_audit_data()["cost"])
	var forged := audit_pool().any(func(h: Dictionary) -> bool: return bool(h["forged"]))
	return String(w["near" if int(tracks["suspicion"]) >= int(w["near_from"]) else "far"]).replace("{what}", String(w["what_forged" if forged or forge_ready else "what"])) \
		.replace("{n}", String(w["all"]) if float(scores["clock"]) <= cost else clock_amount(cost, reveal_from_level()))


## True when today's audit took something off the clerk's clock. Pure.
func _fined_today() -> bool:
	return not audit_log.is_empty() and int(audit_log.back()["day"]) == day and float(audit_log.back()["took"]) > 0.0


## The line that names the file on the inspector's table: whose, what for, and the stamp as the Board reads it. Pure.
func audit_file_line(file: Dictionary) -> String:
	return String(_audit_data()["file"]).replace("{day}", str(int(file["day"]))).replace("{name}", String(file["name"])) \
		.replace("{district}", str(int(file["district"]))).replace("{mark}", stamp_mark(String(file["verdict"]))) \
		.replace("{request}", String(Content.request_by_id(content, String(file["request"])).get("label", "")))


## What the inspector found (an open_audit() result), in lines; a clerk it killed gets the summary's own words last. Pure.
func audit_answer(found: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var a := _audit_data()
	var file: Dictionary = found["entry"]
	if found["result"] == "clean":
		var clean: Array = a["clean"]
		out.append(String(clean[(audit_log.filter(func(e: Dictionary) -> bool: return e["result"] == "clean").size() - 1) % clean.size()]))
	elif found["result"] == "wrong":
		out.append(String(a["wrong_approval" if file["verdict"] == "approve" else "wrong_denial"]))
	elif float(found["price"]) < 0.05:  # she had spent it all since
		out.append(String(a["forged_none"]))
	else:
		out.append(String(a["forged"]["years" if clock_in_years() else "credits"]))
		if bool(found["gone"]):
			out.append(String(a["forged_all"]).replace("{retired}", String(labels()["retired"])))
	if clock_empty():
		out[0] = out[0].replace("\n\n", "\n")  # room for one more line at large text
		out.append(String(content["shifts"]["summary"]["clock"]["years" if clock_in_years() else "credits"]["empty"]).replace("{retired}", String(labels()["retired"])))
	for i in out.size():
		out[i] = out[i].replace("{n}", clock_amount(found["took"])).replace("{price}", clock_amount(found["price"])).replace("{name}", String(file["name"]))
	return out


# --- Fast-track, the Board's first perk (data/tracks.json fast; Direction B2.3b) ---

func _fast_data() -> Dictionary:
	return _tracks_data().get("fast", {})


## True when the Board will deny this file for the clerk: it breaks one of today's rules, on a shift with the perk. Never
## the shift's first file (it carries the day's new words), a named citizen, a cameo, a consent file, or the file with a
## note behind it (the note would leave unseen). Pure.
func fast_file(case: Dictionary) -> bool:
	return fast_ready and case["id"] != cases[0]["id"] and str(case["id"]) != note_case and not bool(case.get("named", false)) \
		and not bool(case.get("consent", false)) and String(case.get("cameo", "")) == "" and not Rules.broken_rules(case, shift.get("rules", [])).is_empty()


## True while the open file waits for the Board's hand, not for its own time. Pure.
func fast_open() -> bool:
	return _open_fast and fuse_burning()


## Burns that wait by `delta` seconds, as tick_file burns a fuse: twice as long when the timer is slow or off. The clerk may
## stamp the file first. True exactly once: the caller must then call decide(case, "deny", false, true). No rng.
func tick_fast(delta: float) -> bool:
	if not fast_open():
		return false
	file_time_left -= maxf(delta, 0.0) / (_fuse_stretch if _fuse_stretch > 0.0 else 2.0)
	if file_time_left > 0.0:
		return false
	_close_file()
	return true


## The line at the desk as a shift's files begin when the perk has come (found) or gone (lost); "" otherwise. Pure.
func fast_notice() -> String:
	if fast_ready == _fast_was:
		return ""
	return String(_fast_data()["found" if fast_ready else "lost"])


## Its line on the rules panel while it is on; "" otherwise. Pure.
func fast_rule_line() -> String:
	return String(_fast_data()["rule"]) if fast_ready else ""


# --- The forged stamp (data/tracks.json forge; Direction B2.3a) ---

func _forge_data() -> Dictionary:
	return _tracks_data().get("forge", {})


## The line on the desk as a shift's files begin when the forged stamp has come (found) or gone (lost); "" otherwise. Pure.
func forge_notice() -> String:
	if forge_ready == _forge_was:
		return ""
	return String(_forge_data()["found" if forge_ready else "lost"])


## The third button's words. Pure.
func forge_label() -> String:
	return String(_forge_data().get("button", ""))


## A forged approval's raw line under the file: a named citizen's, a consent file's, or a stranger's in turn (in the clock's
## words: credits, then years), by how many strangers' forgeries came before this one. `entry` must be the history entry itself. Pure.
func _forged_text(entry: Dictionary) -> String:
	var f := _forge_data()
	if bool(entry["named"]):
		return String(f["named"])
	if bool(entry["consent"]):
		return String(f["consent"])
	var pool: Array = f["after"]["years" if clock_in_years() else "credits"]
	var before := 0
	for h: Dictionary in history:
		if is_same(h, entry):
			break
		before += 1 if bool(h.get("forged", false)) and not bool(h["named"]) and not bool(h["consent"]) else 0
	return String(pool[before % pool.size()])


## What the desk says when the object of `track` has changed by `change` (data/tracks.json signs). Pure.
func track_line(track: String, change: int) -> String:
	if change == 0:
		return ""
	return String(_tracks_data().get("signs", {}).get(track, {}).get("up" if change > 0 else "down", ""))


## Moves the hidden tracks by {track: change}, kept within data/tracks.json min..max. Returns what really moved
## ({} when nothing did), so no line can claim a loss that a clamp swallowed.
func _move_tracks(change: Dictionary) -> Dictionary:
	var moved := {}
	for k: String in change:
		if not tracks.has(k):
			push_error("ShiftSim: unknown track %s" % k)
			continue
		var before := int(tracks[k])
		tracks[k] = clampi(before + int(change[k]), int(_tracks_data().get("min", 0)), int(_tracks_data().get("max", 10)))
		if int(tracks[k]) != before:
			moved[k] = int(tracks[k]) - before
	return moved


## JSON numbers are floats; the tracks are whole.
static func _whole(from: Dictionary) -> Dictionary:
	var out := {}
	for k: String in from:
		out[k] = int(from[k])
	return out
