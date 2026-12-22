# Web export check (daily, not per run)

Templates live OUTSIDE the repo, in Godot's own folder (`~/.local/share/godot/export_templates/4.7.2.stable/`).

1. `python3 -I tools/fetch_web_templates.py` — pulls only `web_nothreads_{release,debug}.zip` + `version.txt`
   (~20 MB) out of the 1.3 GB official templates archive with HTTP Range requests; checks each zip; refuses a target inside the repo.
2. `GODOT=/home/claude/godot/Godot_v4.7.2-stable_linux.x86_64 tools/export_web.sh --smoke`
   - exports preset "Web" (release, no threads) to `build/web/` (git-ignored) and checks the files and that every data/*.json is packed;
   - with `--smoke`, also exports a debug build to `build/web_debug/` and plays it in headless Chromium (title → Enter → Begin shift → A),
     then key-plays (A / 1 / Enter) to the first shift whose prices beat (calibration "years", shift 5) and hovers, then clicks,
     the price: each must start a heartbeat that plays to the end. The canvas has no DOM, so debug WEB builds print
     `[smoke] ...` console lines (scripts/ui/smoke_trace.gd; silent in release builds and in tools/test.sh) that the script reads.
     Before that it clicks the three settings switches, reloads the page (they must be kept) and turns them off with M / R / T;
     it compares the drawn city, and wall window on shift 1 and shift 5, checks that the lamp flickers after the first Glass look, and presses T on the ending card.
     Any console error fails it (debug builds print GDScript runtime errors; release builds do not). Screenshots: `build/web_smoke_*.png`.
     The OK line reports frames pushed into the generator; fewer than all is a WARNING (headless audio may lag), not a failure.
3. Exit codes: `0` OK, `1` FAILED (a red flag for the log line), `77` SKIPPED (templates, Playwright or Chromium missing — log "web: SKIPPED (reason)"; does not block the daily merge).

Every step runs under `timeout`; nothing is published. Headless Chromium cannot judge sound: the heartbeat in the web build still needs human ears.

## In the daily run
Run steps 1–2 before the dev→main merge and put `web: OK`, `web: FAILED (<line>)` or `web: SKIPPED (<reason>)` in that run's
AUTOMATION_LOG.md line, plus the heartbeat note from the OK line. FAILED is a red flag (say so in the log line); SKIPPED does
not block the merge. Always add: "heartbeat still needs human ears".
