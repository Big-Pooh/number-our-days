# Backlog (ordered; take the TOP unchecked item)

Rules: one item per run; split big items; never invent beyond the top 3; the daily panel's Streamliner may reorder, merge or remove items with team sign-off (see .claude/agents/streamliner.md). Mark done as `- [x]` and add one line under it: `  - <date>: <what was done>`.

## Milestone 0 — Skeleton (done in the set-up run)
- [x] Godot 4.7 project, data files, pure sim (ShiftSim, Rules, CaseGen, Endings), code-built desk UI, headless tests, golden replay, automation docs, agent team.
  - 2026-12-02: set-up run with the owner. 185 tests passing.

## Playtest by 6 Dec — TOP PRIORITY (owner goal: enjoyable for a human tester by 2026-12-06)
Goal: a first-time tester plays all 7 shifts in 25–40 minutes, understands what to do within 1 minute, feels the stamps, cares about Mira, gasps at the reveal and sees an ending that reflects their choices. Prefer feel over new systems. The Streamliner may reorder these but not drop the goal.
- [x] Shift 1 as a gentle tutorial (slice 1): 1 rule, a one-line hint on the first two files ("Check Wellness against today's rule"), a warm Board welcome. Data-driven (data/shifts.json), no new system.
  - 2026-12-02: welcome replaces the intro line on shift 1's card; "Tip:" hints on files 1-2 (shifts.json welcome/hints/intro_line/hint_label, ShiftSim.intro_line/hint_for/hint_label); tests incl. hint number == rule value and intro card fits. The "4 files" part moved to Balance pass 1: it changes the golden replay, which this item did not allow. 238 tests.
- [x] Keyboard shortcuts: A = approve, D = deny, G = Glass, Enter = continue. Add a test that the actions map to the same sim calls.
  - 2026-12-02: keys press the matching on-screen button (one code path; disabled/hidden buttons ignore keys); 1-9 / numpad pick directive options, now stacked vertically so they fit the card; key tags on buttons; buttons take no focus; Ctrl/Cmd/Alt combos and key repeat ignored; digits by physical key (AZERTY). Test plays all 7 shifts by keys and matches the sim bot. Deferred: InputMap actions for remapping (Settings item), double Enter on summary skips reading the intro, a directive id that resolves to nothing would soft-lock (pre-existing; add a content test), one manual mouse click-through of Begin/Next/Start over. 255 tests.
- [x] UI polish pass: consistent margins, larger stamp buttons with a stamp animation (tween), file card that slides in.
  - 2026-12-02: shared MARGIN/GAP/PAD constants; 240x72 rubber-stamp buttons (green/red, squash on press); stamped file stays as a ghost that takes a tilted APPROVED/DENIED mark (data/shifts.json stamp_marks) and slides away while the next file slides in. Sim stays instant (no input gating). Tests: sizes, margins, settle after rapid stamps, every file fits with the citation slip showing, Start over. Deferred: a human look at the animation timing (no rendered check yet); reduced-motion toggle belongs to Settings. 280 tests.
- [x] Start screen: title "Number Our Days", Begin, Quit. Wordless pastel dome drawn with Polygon2D shapes.
  - 2026-12-02: scripts/ui/title_screen.gd (TitleScreen): pink-to-cream sky, sun, ground, 8 pastel towers under a glass dome with a white rim, all Polygon2D (pure static dome_shapes, rebuilt on resize); text in data/shifts.json title_screen; Begin (Enter) reveals shift 1's intro card; Quit hidden on web; Start over skips the title. Fixed from review: art opaque from frame 0 (only words fade), all controls ignore clicks once closed, typed consts. Rendered check via xvfb looked right. 365 tests.
- [x] Mira's arc: her file shows a small portrait (procedural shapes) that ages with her years_left; the Glass shows her after each approval.
  - 2026-12-02: scripts/ui/citizen_portrait.gd (CitizenPortrait, pure static portrait_shapes): hair goes dark to grey to white and shortens, eyes and smile soften, blush fades, lines appear. Shown beside the text on her file (and on the stamp ghost) and in the Glass after each approval. ShiftSim.named_wear (eased: sqrt of the share of her years spent) and named_glass_line: 4 lines in data/citizens.json glass_after_approval, banded by wear, with {glass} filled from the calibration label (review catch: no "the Glass" before calibration says so). Rendered via xvfb. Deferred: SHAPE_COUNT const; content-load validation of glass_after_approval. 406 tests.
- [x] Calibration UI: when the level changes at a shift start, animate the old label crossing out and the new one typing in (Credits → Years etc.).
  - 2026-12-02: ShiftSim.calibration_changes() (pure: labels that differ from the previous shift's level) + calibration_notice (data/shifts.json). The intro card of shifts 3, 5 and 7 shows "The Board has updated some words on your desk. Nothing else has changed." then, row by row, a red line strikes through the old word and the new one types in; Enter begins at any time. Overlay card is one constant (760x440) so three rows fit. Also fixed "Look into the The Glass" / "(the The Glass is quiet)" via glass_noun(). Rendered via xvfb. Tests count change days from data. Deferred: a test for a missing previous shift (guarded in code); strike line does not follow a window resize after the animation. 412 tests.
- [x] Inspecting the price (click or hover) plays a heartbeat sound (synthesised with AudioStreamGenerator, no files) from calibration level "years" onward.
  - 2026-12-02: data/calibration.json heartbeat (from_level, bpm_base 60 + 9/year, cap 110, 3 beats); ShiftSim.heartbeat_active/heartbeat_bpm (pure); scripts/ui/heartbeat.gd (Heartbeat: lub-dub sines pushed into one long-lived AudioStreamGenerator playback, stream playback type for web, no stacking, stops on stamp/directive/new shift). From "years" the price on the file is a [url] link; hover or click plays it, dearer requests race. Tests: data, bpm per day, samples (length, no clipping, silent tail, deterministic), desk hover/click/no-stack/stop-on-stamp/next price at its own bpm. Deferred: headless exit prints "1 ObjectDB instance leaked" (AudioStreamGeneratorPlayback under the dummy audio driver; harmless, test.sh is protected so not added to its grep); volume read from cached content not sim.content; heartbeat starts with the "Years" label (designer suggests from "retired"; balance/feel call for the friction item); not yet heard in a real or web build. 423 tests.
- [x] Balance pass (merged pass 1 + 2 by the 2026-12-02 panel; all touched agents accepted). Golden update allowed; log why. Order and conditions: (a) FIRST, as its own commit, caretaker ending at `conscience >= -3` in data/endings.json (golden unchanged; balance sweep: moral play 171/200, obedient+vents 2/200). (b) Then ONE golden update for: shift 1 at 4 files (tutorial); sky scale in data as `planet_full_smog: 100` replacing the /40 in desk.gd (only approve_all ends fully grey); wrong approvals cost more compliance than right ones earn (approve_all ends with +19 today). Each knob gets its own assertion (shift-1 file count, sky scale, compliance asymmetry), and the log shows approve_all's planet and compliance before and after each change.
  - 2026-12-02: (a) own commit: caretaker at conscience >= -3, golden unchanged. (b) one golden update: shift 1 = 4 files; data/shifts.json scoring {compliance_right 1, compliance_wrong_approval -2, compliance_wrong_denial -1, planet_full_smog 100}; ShiftSim.compliance_delta/smog (desk uses smog(), no more /40). approve_all compliance 19 -> 0 and planet 93 -> 108 (only plan fully grey); obedient 59/53 -> 57/60; kind_rebel 25/34 -> 27/44; all golden endings unchanged. Assertions per knob in _test_balance_pass; rapid-stamp desk test keeps 6 shift-1 files in its own data copy (check unchanged). Deferred (QA): shift 1 with 4 files has no deny case on ~34% of seeds (Mira is always an approve) -> friction item (6); approve-all + refused directives + vents now reaches Caretaker on ~57/200 seeds (dev 2/200) -> game-balance + designer call at the next daily panel. 442 tests.
- [ ] Web export check (moved up from Milestone 4 by the 2026-12-02 panel): tools/export_web.sh (templates stored OUTSIDE the repo; document the step) and a check that a headless web export completes, no publishing. It must SKIP clearly (never hang, never silently pass) when export templates are missing, and must not run inside tools/test.sh on every run (daily only). Then listen to the heartbeat in the web build (AudioStreamGenerator with thread_support=false) and log the result.
- [ ] First-tester friction fixes (added by the 2026-12-02 panel): (1) day-6 rule "above 80 Comfort Credits" cannot be checked once prices show years — show credits next to years or restate the rule in years (re-run the golden if the rule changes; golden update allowed only for that); (2) "Comfort Units" -> "Comfort Credits" in d_rebalance; (3) the "retired" Glass line states the twist ("Nobody comes back out.") — soften, e.g. "Everyone waves goodbye. Nobody waves back."; (4) a "Tip: hold your cursor over the price" on the first file of the first heartbeat shift — replace the "only shift 1 has hints" test with a stricter data-driven one (hints on exactly shift 1 and the first heartbeat shift; fails on any other), never delete it; (5) the ending card gets a short "your choices" recap. (6) (QA, balance pass 2026-12-02) shift 1 must always deal at least one file that should be denied (e.g. data `min_deny: 1` for shift 1), tested over many seeds; golden update allowed for that.
- [ ] Glass vignettes in data/glass.json, keyed by calibration level and by recent decisions (approved X → see X's outcome). At least 3 per level.
- [ ] Shift summary shows: files approved/denied, citations, Board mood, and one line about Mira.
- [ ] The dome jingle: 4-note chime on each approval whose low end grows into a heartbeat by shift 7.
- [ ] Playtest pass: the first-time-player and senior-game-designer agents play the web build start to finish (headless Chrome screenshots per shift), list the top 5 friction points, and fix the cheapest 2. Repeat once a day until 6 Dec.
- Moved below the Playtest pass by the 2026-12-02 panel (polish a first tester won't miss; not removed):
- [ ] Board directives get a sealed-room visual: a dark panel with a single blinking light and the text typed out.
- [ ] Ending screens: each ending gets a short wordless image (shapes) plus its text and a "your choices" recap.
- [ ] Tempo music: a simple synthesised lounge loop whose BPM rises from 70 as your clock and citizens' years fall. One autoload, one variable, tests for the BPM mapping.
- [ ] Wordless robot interlude between shifts (20–30 s, skippable): a small robot sweeping the grey surface, drawn with shapes. Its scene changes with Planet.

## Milestone 1 — A shift that feels good (remaining)
- [x] Show which rule a file breaks AFTER stamping wrongly (small red citation slip, like a warning notice), and count citations in the shift summary.
  - 2026-12-01: red citation slip under the stamps names the file and the broken rule (or "no rule required a denial"); last file's citation repeats on the directive card; per-shift count in the summary. Text in data/shifts.json citation_slip. 214 tests.
- [ ] Give each file a second document: an ID card with district and age, so rules are checked by comparing two documents. Data-driven document types in data/documents.json.
- [ ] Add a discrepancy rule type (ID age ≠ file age → deny) with generator support and tests that every generated case has exactly one correct verdict.
- [ ] Shift timer: a soft clock on the desk; files left at the end are auto-denied with a compliance penalty. Tunable in data.

## Milestone 2 — The reveal (remaining)
- [ ] Glass view drawn as a tiny 2D city (Polygon2D towers, dome arc) whose colours lerp to smog with Planet.
- [ ] Your clock: show it only as the music tempo and a faint desk lamp flicker until calibration "truth", then as a number. If it hits 0, trigger a special ending stub ("The Empty Desk", in_slice false).

## Milestone 3 — World and heart (remaining)
- [ ] Unreliable interface shift: on shift 6, one rule shown on screen differs from the rule the sim enforces; the Glass reveals the real one. Add a test that this is the only shift where they differ.
- [ ] Window behind the desk shows the sky darkening shift by shift.
- [ ] Second named citizen (a child in District 7) whose fate depends on the District 7 rule.
- [ ] Narrative pass on all directive and ending text (narrative-writer agent).

## Milestone 4 — Slice complete (day 7)
- [ ] Endings tuning: each in-slice ending reachable by a plausible human strategy, not only bots. Add a bot "plausible_whistleblower" and "plausible_caretaker" to tests.
- [ ] Settings: text size, mute, reduced motion.
- [ ] 3-shift demo mode behind a feature flag "demo" (ends after shift 3 with a wishlist-style card that has no store link yet).
- [ ] Full panel playthrough notes in docs/panel/ and a list of the top 5 issues for the owner.

## Later (do not start before Milestone 4 is done)
- [ ] Unification ending (accept the Board's final offer to merge all minds).
- [ ] The Empty Desk ending (you gave away your own years).
- [ ] Secret ending (someone in the Glass has been watching you).
- [ ] Save/continue between shifts.
- [ ] Localisation scaffold (Romanian first).
- [ ] Accessibility: colour-blind safe palette check, screen-reader friendly labels.
