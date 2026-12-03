#!/usr/bin/env bash
# Runs the full check suite headless. Usage: GODOT=/path/to/godot tools/test.sh
set -euo pipefail
: "${GODOT:?set GODOT to the Godot 4.7 binary}"
cd "$(dirname "$0")/.."
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
# Parse check: every script must load without errors; engine "ERROR:" lines anywhere fail the run too.
# So tests must not trigger push_error paths in-process: check return values, or run them in a child
# Godot that captures its own output (see _test_heartbeat_restart). Never loosen this grep.
out=$("$GODOT" --headless --path . -s tests/run_tests.gd 2>&1) || { echo "$out"; exit 1; }
echo "$out" | grep -E "SCRIPT ERROR|Parse Error|^ERROR:" && { echo "$out"; exit 1; }
echo "$out" | tail -n 3
