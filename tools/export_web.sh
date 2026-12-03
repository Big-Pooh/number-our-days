#!/usr/bin/env bash
# Headless Web export check. NOT part of tools/test.sh (run it in the daily run only).
# Usage: GODOT=/path/to/godot tools/export_web.sh [--smoke]
#   Exports preset "Web" (export_presets.cfg) to build/web/ (git-ignored) and checks the output.
#   --smoke also exports a debug build to build/web_debug/ and plays its first file in headless
#   Chromium (tools/web_smoke.py); any console error fails it.
# Exit codes: 0 = OK, 1 = FAILED, 77 = SKIPPED (export templates or Playwright missing).
# Templates live OUTSIDE the repo; get them with: python3 -I tools/fetch_web_templates.py
# Never publishes anything.
set -uo pipefail
: "${GODOT:?set GODOT to the Godot 4.7 binary}"
cd "$(dirname "$0")/.."

ver=$(timeout 60 "$GODOT" --version 2>/dev/null | head -n 1 | cut -d. -f1-4)   # e.g. 4.7.2.stable
if ! [[ "$ver" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?\.[a-z]+$ ]]; then
	echo "FAILED: '$GODOT --version' did not give a Godot version (got '$ver')"
	exit 1
fi
tdir="${GODOT_TEMPLATES:-${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates}/$ver"
for t in web_nothreads_release.zip web_nothreads_debug.zip; do
	if [ ! -s "$tdir/$t" ]; then
		echo "SKIP: web export template $t not found in $tdir"
		echo "SKIP: fetch it (outside the repo) with: python3 -I tools/fetch_web_templates.py"
		exit 77
	fi
done

rm -rf build/web && mkdir -p build/web
timeout 300 "$GODOT" --headless --path . --import >/dev/null 2>&1
if [ $? -eq 124 ]; then echo "FAILED: import timed out after 300 s"; exit 1; fi
log=$(timeout 300 "$GODOT" --headless --path . --export-release "Web" build/web/index.html 2>&1)
rc=$?
if [ $rc -eq 124 ]; then echo "FAILED: web export timed out after 300 s"; exit 1; fi
if [ $rc -ne 0 ]; then echo "$log" | tail -n 20; echo "FAILED: web export exited $rc"; exit 1; fi
if echo "$log" | grep -E "ERROR|SCRIPT ERROR|Parse Error" >/dev/null; then
	echo "$log" | grep -E "ERROR|SCRIPT ERROR|Parse Error" | head -n 20
	echo "FAILED: web export printed errors"
	exit 1
fi
for f in index.html index.js index.wasm index.pck index.audio.worklet.js; do
	if [ ! -s "build/web/$f" ]; then echo "FAILED: build/web/$f missing or empty"; exit 1; fi
done
for d in calibration citizens directives endings glass requests shifts; do
	if ! echo "$log" | grep -q "res://data/$d.json"; then echo "FAILED: data/$d.json not packed"; exit 1; fi
done
echo "WEB EXPORT OK: build/web ($(du -sh build/web | cut -f1))"

if [ "${1:-}" = "--smoke" ]; then
	if ! python3 -c "import playwright" 2>/dev/null; then
		echo "SKIP: smoke check needs Python Playwright (not installed here)"
		exit 77
	fi
	# The smoke check runs a DEBUG export: release templates do not print GDScript runtime errors.
	rm -rf build/web_debug && mkdir -p build/web_debug
	timeout 300 "$GODOT" --headless --path . --export-debug "Web" build/web_debug/index.html >/dev/null 2>&1
	rc=$?
	if [ $rc -ne 0 ] || [ ! -s build/web_debug/index.wasm ]; then echo "FAILED: debug web export (exit $rc)"; exit 1; fi
	timeout 180 python3 -I tools/web_smoke.py build/web_debug
	rc=$?
	if [ $rc -eq 124 ]; then echo "FAILED: web smoke check timed out"; exit 1; fi
	exit $rc
fi
exit 0
