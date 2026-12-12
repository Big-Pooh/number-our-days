#!/usr/bin/env bash
# Diagnostic only (backlog "Shutdown hang, part 3"; never called by tools/test.sh).
# Runs the headless suite ROUNDS x PAR times (PAR at once, to load the CPUs) and, when a run prints its
# result line but is still alive GRACE_S seconds later, records it as a HANG with every thread's name,
# state and CPU ticks (/proc), twice 2 s apart (the spinning thread is the one whose utime grows),
# plus `gdb thread apply all bt` when gdb exists, then kills it.
# Usage: GODOT=/path/to/godot tools/hang_repro.sh [ROUNDS] [PAR] [OUT_DIR]   (Linux only)
set -uo pipefail
: "${GODOT:?set GODOT to the Godot 4.7 binary}"
cd "$(dirname "$0")/.."
rounds="${1:-4}"; par="${2:-3}"; out_dir="${3:-${TMPDIR:-/tmp}/ncd-hang}"
grace="${GRACE_S:-30}"; cap="${CAP_S:-400}"
mkdir -p "$out_dir"

dump_threads() {  # $1 pid, $2 label
	for t in /proc/"$1"/task/*; do
		echo "  $2 tid $(basename "$t") comm=$(cat "$t/comm" 2>/dev/null) $(awk '{print "state="$3, "utime="$14}' "$t/stat" 2>/dev/null)"
	done
}

one() {  # $1 run id
	local out="$out_dir/run$1.txt" seen=0 i pid rc
	"$GODOT" --headless --path . -s tests/run_tests.gd </dev/null >"$out" 2>&1 &
	pid=$!
	for i in $(seq 1 "$cap"); do
		sleep 1
		if ! kill -0 "$pid" 2>/dev/null; then wait "$pid"; rc=$?; echo "run$1 exit $rc after ${i}s"; return; fi
		grep -q "passed, .* failed" "$out" && seen=$((seen + 1))
		if [ "$seen" -ge "$grace" ]; then
			echo "run$1 HANG (alive ${grace}s after its result line) pid $pid"
			dump_threads "$pid" "t0"; sleep 2; dump_threads "$pid" "t+2s"
			command -v gdb >/dev/null && gdb -p "$pid" -batch -ex "thread apply all bt 12" >"$out_dir/gdb$1.txt" 2>&1
			kill -9 "$pid"; return
		fi
	done
	kill -9 "$pid"; echo "run$1 CAP (${cap}s, no result line)"
}

for r in $(seq 1 "$rounds"); do
	for k in $(seq 1 "$par"); do one "${r}_$k" & done
	wait
done | tee "$out_dir/summary.txt"
echo "hang_repro: $(grep -c ' HANG ' "$out_dir/summary.txt") hung of $((rounds * par)) runs; outputs in $out_dir"
