#!/usr/bin/env bash
# Regenerates tests/golden/replay.json from the current sim.
# ONLY run this when the backlog item you are working on explicitly allows a golden update,
# and log the reason in docs/AUTOMATION_LOG.md.
set -euo pipefail
: "${GODOT:?set GODOT to the Godot 4.7 binary}"
cd "$(dirname "$0")/.."
mv tests/golden/replay.json /tmp/replay.json.bak 2>/dev/null || true
line=$( ("$GODOT" --headless --path . -s tests/run_tests.gd 2>&1 || true) | grep '^GOLDEN CANDIDATE: ' | head -n1 | sed 's/^GOLDEN CANDIDATE: //' || true)
if [ -z "$line" ]; then echo "no golden candidate produced"; mv /tmp/replay.json.bak tests/golden/replay.json 2>/dev/null || true; exit 1; fi
echo "$line" | python3 -m json.tool > tests/golden/replay.json
echo "updated tests/golden/replay.json"
