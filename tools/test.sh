#!/usr/bin/env bash
# Runs the full check suite headless. Usage: GODOT=/path/to/godot tools/test.sh
# Each Godot step is announced on stderr ("test.sh: import", "test.sh: suite"), reads no stdin, and runs
# under `timeout` (or `gtimeout`) when one exists, so a hang names its step and ends instead of blocking.
# TEST_SH_TIMEOUT (seconds, default 600) is for the self-test's fakes; a timeout always FAILS the run.
set -euo pipefail
: "${GODOT:?set GODOT to the Godot 4.7 binary}"
cd "$(dirname "$0")/.."
limit="${TEST_SH_TIMEOUT:-600}"
tmo=()
if command -v timeout >/dev/null 2>&1; then tmo=(timeout -k 10 "$limit")
elif command -v gtimeout >/dev/null 2>&1; then tmo=(gtimeout -k 10 "$limit")
fi  # stock macOS has neither: run without a limit, as before (the ${tmo[@]+...} form keeps bash 3.2 + set -u happy).
# No --foreground: Godot gets its own process group so a timeout also kills child Godots (Ctrl-C at a
# terminal may then not reach it; unattended runs are unaffected).
echo "test.sh: import" >&2
rc=0
${tmo[@]+"${tmo[@]}"} "$GODOT" --headless --path . --import </dev/null >/dev/null 2>&1 || rc=$?
# Import errors are tolerated (the suite catches broken scripts); a timeout is not.
if [ "$rc" -eq 124 ] || [ "$rc" -eq 137 ]; then echo "test.sh: import TIMED OUT or killed (limit ${limit} s, exit $rc)"; exit 1; fi
# Parse check: every script must load without errors; engine "ERROR:" lines anywhere fail the run too.
# So tests must not trigger push_error paths in-process: check return values, or run them in a child
# Godot that captures its own output (see _test_heartbeat_restart). Never loosen this grep.
echo "test.sh: suite" >&2
rc=0
out=$(${tmo[@]+"${tmo[@]}"} "$GODOT" --headless --path . -s tests/run_tests.gd </dev/null 2>&1) || rc=$?
if [ "$rc" -eq 124 ] || [ "$rc" -eq 137 ]; then echo "$out"; echo "test.sh: suite TIMED OUT or killed (limit ${limit} s, exit $rc)"; exit 1; fi
[ "$rc" -eq 0 ] || { echo "$out"; exit 1; }
echo "$out" | grep -E "SCRIPT ERROR|Parse Error|^ERROR:" && { echo "$out"; exit 1; }
echo "$out" | tail -n 3
