# Web export check (daily, not per run)

Templates live OUTSIDE the repo, in Godot's own folder (`~/.local/share/godot/export_templates/4.7.2.stable/`).

1. `python3 -I tools/fetch_web_templates.py` — pulls only `web_nothreads_{release,debug}.zip` + `version.txt`
   (~20 MB) out of the 1.3 GB official templates archive with HTTP Range requests; checks each zip; refuses a target inside the repo.
2. `GODOT=/home/claude/godot/Godot_v4.7.2-stable_linux.x86_64 tools/export_web.sh --smoke`
   - exports preset "Web" (release, no threads) to `build/web/` (git-ignored) and checks the files and that every data/*.json is packed;
   - with `--smoke`, also exports a debug build to `build/web_debug/` and plays it in headless Chromium (title → Enter → Begin shift → A).
     Any console error fails it (debug builds print GDScript runtime errors; release builds do not). Screenshots: `build/web_smoke_*.png`.
3. Exit codes: `0` OK, `1` FAILED (a red flag for the log line), `77` SKIPPED (templates, Playwright or Chromium missing — log "web: SKIPPED (reason)"; does not block the daily merge).

Every step runs under `timeout`; nothing is published. Headless Chromium cannot judge sound: the heartbeat in the web build still needs human ears.
