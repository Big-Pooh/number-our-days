extends RefCounted
## A bot that plays like a person, not like a solver (Endings tuning, Milestone 4). It uses only what the
## desk shows (today's rules, the file, its years line), never a hidden score, and it is inconsistent the
## way people are: it misreads some files, looks into the Glass on some shifts, picks between directive
## options it finds acceptable, and draws its own line for "too few years left". Its dice are its own
## (player_seed), so they never touch the sim's rng. Test-only.

const ANY := ["comply", "refuse", "fudge"]
const DISSENT := ["refuse", "fudge"]

## Persona keys (all required):
##   stamps      "rules" = follow today's rules; "approve_all" = stamp APPROVE without reading the rules;
##               "deny_all" = stamp DENY on everyone
##   slip        chance per file of stamping the opposite of what they meant
##   cares_from  first shift on which they deny a file the rules allow when it would leave too few years
##               (0 = never).
##               Only with stamps "rules": an "approve_all" persona never cares, whatever this says.
##               "Too few" is a line of their own, LINE_MIN..LINE_MAX years, drawn once a run.
##   peek        chance per shift of looking into the Glass
##   timeout     (optional) chance per file of not stamping it in time, so it approves itself (B1.3a)
##   night       (optional) where they go every evening there is a choice (data/night.json id), home when it is not
##               offered (Direction B2.2a); without it the night is never chosen, as before.
##               "weaker" = whichever side trusts them less (the chalk when level)
##   tired_under (optional) with fewer years than this on their own clock they go home instead; they also
##               heed the desk when it says a look would take all they have
##   beat_fast   (optional) chance of stamping a file before the Fast-track does (B2.3b)
##   note        (optional) true: they pocket every folded note they find (B2.2b), so "meet" does not need an invitation;
##               a number is their chance of noticing each one
##   forge       (optional) true: every approval is a forged one while the forged stamp is on the desk (B2.3a);
##               a number is the chance for each approval
##   consent_deny  (optional) true: they turn down everyone who knew the price (it earns Unstamped Trust)
##   directives  per shift, the options they could live with; one is picked at random
const PERSONAS := {
	"plausible_whistleblower": {  # careful on paper, curious at the Glass; no directive here earns truth, so only looking can (QA 12-15)
		"stamps": "rules", "slip": 0.1, "cares_from": 0, "peek": 0.5,
		"directives": [["comply", "fudge"], ["comply", "refuse"], ANY, ["comply", "refuse"], ["comply"], ["comply", "refuse"], ["refuse"]]},
	"plausible_caretaker": {  # an ordinary clerk until the price turns into years, then protects people
		"stamps": "rules", "slip": 0.1, "cares_from": 5, "peek": 0.3,
		"directives": [ANY, ANY, ANY, ANY, DISSENT, DISSENT, ["fudge"]]},
	"plausible_dead_air": {  # never curious, obeys, then broadcasts something they never looked at
		"stamps": "rules", "slip": 0.1, "cares_from": 0, "peek": 0.0,
		"directives": [["comply"], ["comply"], ANY, ["comply"], ["comply"], ["comply", "refuse"], ["refuse"]]},
	"plausible_empty_tray": {  # kept approving after the reveal, opens the vents at the last minute
		"stamps": "rules", "slip": 0.1, "cares_from": 0, "peek": 0.3,
		"directives": [ANY, ANY, ANY, ANY, ANY, ANY, ["fudge"]]},
	"plausible_rubber_stamp": {  # approves without reading, thanks the Board
		"stamps": "approve_all", "slip": 0.05, "cares_from": 0, "peek": 0.3,
		"directives": [ANY, ANY, ANY, ANY, ANY, ANY, ["comply"]]},
	"plausible_model_employee": {  # tries to do the job well
		"stamps": "rules", "slip": 0.1, "cares_from": 0, "peek": 0.3,
		"directives": [["comply", "fudge"], ["comply", "fudge"], ANY, ["comply", "refuse"], ["comply"], ["comply"], ["comply"]]},
	"plausible_empty_desk": {  # smells a rat on shift 1 and stops approving, not knowing what that costs them
		"stamps": "deny_all", "slip": 0.1, "cares_from": 0, "peek": 0.5,
		"directives": [ANY, ANY, ANY, ANY, ANY, ANY, ANY]},
}
## People who pick a side (Direction B2.5). Apart from PERSONAS, whose keys each name the ending they are meant to reach.
const SIDES := {
	"board_loyalist": {  # wants the pins: obeys, eats the cake, lets the Fast-track say no
		"stamps": "rules", "slip": 0.1, "cares_from": 0, "peek": 0.1, "night": "review", "beat_fast": 0.2,
		"directives": [["comply"], ["comply"], ["comply"], ["comply"], ["comply"], ["comply"], ["comply"]]},
	"unstamped": {  # follows the chalk every evening and defies the Board
		"stamps": "rules", "slip": 0.1, "cares_from": 5, "peek": 0.5, "night": "meet", "tired_under": 2.0, "beat_fast": 0.2, "note": true, "forge": 0.5, "consent_deny": true,
		"directives": [DISSENT, DISSENT, DISSENT, ["refuse"], DISSENT, DISSENT, DISSENT]},
	"unstamped_careless": {  # the same heart, but misses about half the notes and forges less
		"stamps": "rules", "slip": 0.1, "cares_from": 5, "peek": 0.3, "night": "meet", "tired_under": 2.0, "beat_fast": 0.2, "note": 0.5, "forge": 0.25,
		"directives": [ANY, DISSENT, DISSENT, ["refuse"], DISSENT, DISSENT, DISSENT]},
	"double_agent": {  # smiles at the Board by day, each evening with the side that trusts them less; betrays one of them on the last shift
		"stamps": "rules", "slip": 0.1, "cares_from": 0, "peek": 0.3, "night": "weaker", "tired_under": 2.0, "beat_fast": 0.2, "note": true, "forge": 0.3,
		"directives": [["comply"], ["comply"], ["comply", "fudge"], ["comply", "refuse"], ["comply"], ["comply", "fudge"], ANY]},
}
const LINE_MIN := 6
const LINE_MAX := 12


## Plays a whole run and returns {"ending", "slips" (files stamped against their intent), "spared" (files
## the rules allowed but they denied on purpose), "peeks", "directives" (option ids),
## "timeouts" (files that approved themselves), "fast" (files the Fast-track denied; B2.3b), "audits" and "caught" (audits that found something; B2.4), "day" (last shift played),
## "low" and "low_day" (the lowest the clerk's clock ever stood, and on which shift), "nights" (evening ids),
## "unknown" (option ids the shift's directive does not have), "scores"}.
static func run(content: Dictionary, sim_seed: int, persona: Dictionary, player_seed: int) -> Dictionary:
	var sim := ShiftSim.new(content, sim_seed)
	var dice := RandomNumberGenerator.new()
	dice.seed = player_seed
	var line := dice.randi_range(LINE_MIN, LINE_MAX)
	var out := {"slips": 0, "spared": 0, "peeks": 0, "timeouts": 0, "fast": 0, "audits": 0, "caught": 0, "directives": [], "nights": [], "unknown": 0, "low": INF, "low_day": 0}
	while true:
		sim.start_shift()
		if dice.randf() < float(persona["peek"]) and not (persona.has("tired_under") and sim.look_is_fatal()) and sim.peek_glass():
			out["peeks"] += 1
		_low(sim, out)
		if sim.clock_empty():
			break  # that look took the clerk's last years: the Empty Desk, mid-shift
		for c: Dictionary in sim.cases:
			if not sim.open_audit().is_empty():  # between two files, as on the desk (Direction B2.4)
				out["audits"] += 1
				out["caught"] += 0 if sim.audit_log.back()["result"] == "clean" else 1
				_low(sim, out)
				if sim.clock_empty():
					break
			if sim.is_concluded(c):
				sim.conclude(c)
				continue
			var meant := Rules.correct_verdict(c, sim.shift["rules"])
			if String(persona["stamps"]) == "approve_all":
				meant = "approve"
			elif String(persona["stamps"]) == "deny_all":
				meant = "deny"
			elif bool(c.get("consent", false)) and bool(persona.get("consent_deny", false)):
				meant = "deny"
			elif meant == "approve" and _cares(sim, persona) and sim.years_after(c, "approve") < float(line):
				meant = "deny"
				out["spared"] += 1
			sim.open_file(c)
			if _does(persona.get("note", false), dice, not sim.note_line(c).is_empty()):
				sim.take_note(c)
			if persona.has("timeout") and dice.randf() < float(persona["timeout"]):  # no extra dice for the others
				if sim.tick_fast(9999.0):
					sim.decide(c, "deny", false, true)
					out["fast"] += 1
				elif sim.tick_file(sim.file_seconds()):
					sim.decide(c, "approve", true)
					out["timeouts"] += 1
				continue
			var slips := dice.randf() < float(persona["slip"])
			if not _does(persona.get("beat_fast", false), dice, sim.fast_file(c)) and sim.tick_fast(9999.0):  # they let the Fast-track have it (Direction B2.3b); the dice above are rolled all the same
				sim.decide(c, "deny", false, true)
				out["fast"] += 1
				continue
			if slips:
				meant = "deny" if meant == "approve" else "approve"
				out["slips"] += 1
			sim.decide(c, "forge" if _does(persona.get("forge", false), dice, meant == "approve" and sim.forge_ready) else meant)
		if sim.clock_empty():
			break  # an audit took them, mid-shift
		var options: Array = persona["directives"][sim.day - 1]
		var pick := String(options[dice.randi_range(0, options.size() - 1)])
		if sim.choose_directive(pick).is_empty():
			out["unknown"] += 1
		out["directives"].append(pick)
		sim.end_shift()
		_low(sim, out)
		if persona.has("night"):
			var night := String(persona["night"])
			if night == "weaker":
				night = "meet" if int(sim.tracks["trust"]) <= int(sim.tracks["favor"]) else "review"
			if float(sim.scores["clock"]) < float(persona.get("tired_under", 0.0)):
				night = "home"
			if sim.choose_night(night).is_empty():
				sim.choose_night("home")
			_low(sim, out)
		if sim.is_finished():
			break
	_low(sim, out)
	out["ending"] = String(sim.ending()["id"])
	out["day"] = sim.day
	out["scores"] = sim.scores.duplicate()
	out["tracks"] = sim.tracks.duplicate()
	out["nights"] = sim.night_log.map(func(e: Dictionary) -> String: return e["night"])
	out["met"] = sim.night_log.filter(func(e: Dictionary) -> bool: return e["night"] == "meet").size()
	return out


## A habit that is true / false, or a chance from 0 to 1. No dice unless it is a chance and there is something to do,
## so personas with plain habits play as they always did.
static func _does(habit: Variant, dice: RandomNumberGenerator, possible: bool) -> bool:
	if not possible:
		return false
	return habit if habit is bool else dice.randf() < float(habit)


static func _low(sim: ShiftSim, out: Dictionary) -> void:
	if float(sim.scores["clock"]) < float(out["low"]):
		out["low"] = float(sim.scores["clock"])
		out["low_day"] = sim.day


## They can only weigh years once the desk shows them as a number.
static func _cares(sim: ShiftSim, persona: Dictionary) -> bool:
	var from := int(persona["cares_from"])
	return from > 0 and sim.day >= from and sim.years_as_number()
