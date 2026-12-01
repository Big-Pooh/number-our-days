class_name Rules
extends RefCounted
## Pure rule evaluation. A case matching any active DENY rule should be denied; otherwise approved.


static func field_value(case: Dictionary, field: String) -> Variant:
	match field:
		"credits":
			return case["request"]["credits"]
		"age_gold":
			return 1 if (int(case["age"]) < 25 and bool(case["request"].get("gold", false))) else 0
		_:
			return case.get(field, null)


static func matches(case: Dictionary, rule: Dictionary) -> bool:
	var v: Variant = field_value(case, rule["field"])
	if v == null:
		return false
	var target: Variant = rule["value"]
	match rule["op"]:
		"<":
			return float(v) < float(target)
		"<=":
			return float(v) <= float(target)
		">":
			return float(v) > float(target)
		">=":
			return float(v) >= float(target)
		"==":
			return float(v) == float(target)
		"!=":
			return float(v) != float(target)
	push_error("Rules: unknown op %s" % rule["op"])
	return false


static func correct_verdict(case: Dictionary, rules: Array) -> String:
	for r in rules:
		if matches(case, r):
			return "deny"
	return "approve"


static func broken_rules(case: Dictionary, rules: Array) -> Array:
	var out := []
	for r in rules:
		if matches(case, r):
			out.append(r["id"])
	return out
