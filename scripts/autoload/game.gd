extends Node
## Holds the current run. UI reads and drives it; all rules live in ShiftSim.

var sim: ShiftSim


func new_run(seed_value: int = 0) -> ShiftSim:
	if seed_value == 0:
		seed_value = int(Time.get_unix_time_from_system()) % 1000000 + 1
	sim = ShiftSim.new(Content.load_all(), seed_value)
	return sim
