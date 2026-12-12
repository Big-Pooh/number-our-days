#!/usr/bin/env bash
# Diagnostic only (backlog "Shutdown hang", parts 3-5; never called by tools/test.sh).
# Runs the headless suite ROUNDS x PAR times (PAR at once, to load the CPUs) and, when a run prints its
# result line but is still alive GRACE_S seconds later, records it as a HANG with every thread's name,
# state and CPU ticks (/proc), twice 2 s apart (the spinning thread is the one whose utime grows),
# plus `gdb thread apply all bt` when gdb exists, then kills it. Every SAMPLE_S seconds (default 5) it also
# appends each thread's utime to run<id>.threads.txt, so a hang shows WHEN its spinner started (part 5).
# Usage: GODOT=/path/to/godot tools/hang_repro.sh [ROUNDS] [PAR] [OUT_DIR]   (Linux only)
set -uo pipefail
shopt -s nullglob  # a thread or run that exits mid-sample drops out instead of logging a literal "*"
: "${GODOT:?set GODOT to the Godot 4.7 binary}"
cd "$(dirname "$0")/.." || exit 1
rounds="${1:-4}"; par="${2:-3}"; out_dir="${3:-${TMPDIR:-/tmp}/ncd-hang}"
grace="${GRACE_S:-30}"; cap="${CAP_S:-400}"; sample="${SAMPLE_S:-5}"
[ "$sample" -ge 1 ] 2>/dev/null || { echo "hang_repro: SAMPLE_S must be >= 1"; exit 2; }
mkdir -p "$out_dir" || exit 1
rm -f "$out_dir"/run*.txt "$out_dir"/run*.threads.txt "$out_dir"/gdb*.txt "$out_dir"/pids "$out_dir"/summary.txt  # no stale results
# Background jobs of a script ignore SIGINT: on INT/TERM kill every suite Godot this script started (only pids
# still running tests/run_tests.gd, so a reused pid is never hit). Known gap (QA 12-12): TERM waits for the
# current round's pipeline to finish.
kill_ours() { local p; for p in $(cat "$out_dir/pids" 2>/dev/null); do grep -qa run_tests.gd "/proc/$p/cmdline" 2>/dev/null && kill -9 "$p"; done; }
trap 'kill_ours; pkill -9 -P $$ 2>/dev/null; exit 130' INT TERM

dump_threads() {  # $1 pid, $2 label
	for t in /proc/"$1"/task/*; do
		# strip "pid (comm) " first: a thread name with a space would shift the awk fields
		echo "  $2 tid $(basename "$t") comm=$(cat "$t/comm" 2>/dev/null) $(sed 's/^.*) //' "$t/stat" 2>/dev/null | awk '{print "state="$1, "utime="$12}')"
	done
}

one() {  # $1 run id
	local out="$out_dir/run$1.txt" seen=0 i pid rc t0=$SECONDS
	"$GODOT" --headless --path . -s tests/run_tests.gd </dev/null >"$out" 2>&1 &
	pid=$!
	echo "$pid" >>"$out_dir/pids"
	for i in $(seq 1 "$cap"); do
		sleep 1
		if ! kill -0 "$pid" 2>/dev/null; then wait "$pid"; rc=$?; echo "run$1 exit $rc after ${i}s"; return; fi
		grep -q "passed, .* failed" "$out" && seen=$((seen + 1))
		# one line per sample: wall seconds since launch ($SECONDS, not loop passes, which run long under load),
		# then tid:utime for every thread in numeric tid (= creation) order
		[ $((i % sample)) -eq 0 ] && echo "$((SECONDS - t0))s $(for t in /proc/"$pid"/task/*; do printf '%s:%s\n' "$(basename "$t")" "$(sed 's/^.*) //' "$t/stat" 2>/dev/null | awk '{print $12}')"; done | sort -n | tr '\n' ' ')" >>"$out_dir/run$1.threads.txt"
		if [ "$seen" -ge "$grace" ]; then
			echo "run$1 HANG (alive ${grace}s after its result line) pid $pid"
			dump_threads "$pid" "t0"; sleep 2; dump_threads "$pid" "t+2s"
			if command -v gdb >/dev/null; then
				gdb -p "$pid" -batch -ex "thread apply all bt 12" >"$out_dir/gdb$1.txt" 2>&1 \
					|| echo "  gdb failed (ptrace_scope?): see $out_dir/gdb$1.txt"
			fi
			kill -9 "$pid"; return
		fi
	done
	kill -9 "$pid"; echo "run$1 CAP (${cap}s; result line seen for ${seen}s)"
}

for r in $(seq 1 "$rounds"); do
	for k in $(seq 1 "$par"); do one "${r}_$k" & done
	wait
done | tee "$out_dir/summary.txt"
echo "hang_repro: $(grep -c ' HANG ' "$out_dir/summary.txt") hung, $(grep -c ' CAP ' "$out_dir/summary.txt") hit the cap, of $((rounds * par)) runs; outputs in $out_dir"
