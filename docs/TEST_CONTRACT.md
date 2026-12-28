# Test contract (desk)

Why: many protected checks in tests/run_tests.gd read the desk's widget text and private fields directly,
so a purely visual change (e.g. Vitality pips drawn as shapes) breaks them. The contract gives tests a small,
stable, read-only view of what the desk SHOWS. A visual change keeps the contract answers true; it does not
edit the checks.

## Rules
- Contract functions read the displayed widgets, never the sim (otherwise a check would stop proving the
  player sees it). Each is pinned by `_test_desk_contract` with planted text.
- Frozen names: every `desk.<name>` the tests use must exist on the desk (`_test_desk_contract` scans
  run_tests.gd). Renaming one means updating every check that uses it in the same commit, logged.
- Migrating a protected check onto the contract is allowed only by a backlog item that says so; each moved
  check carries an `INTENT CHANGE (Test contract ...)` comment and must be equal or stricter.

## API (scripts/ui/desk.gd, section "Test contract")
| Function | Returns |
|---|---|
| `shown_years()` | `{"line": String, "red": bool}`: the current file's years line as plain text (escapes undone, no BBCode) and whether it is in citation red; `line` is "" when none is shown. |
| `ghost_years()` | the same for the departing (ghost) file, i.e. after an approval's count-down. |
| `shown_file()` | the current file as the player reads it: `get_parsed_text()` (tags stripped, escapes undone; pip shapes are images and are not in it). |
| `shown_clock()` | the clerk's own clock beside the lamp ("Your account: 200 CC", later "Your own years: 8.0"); "" when hidden. |
| `shown_clock_tick()` | what just moved it, under the number ("+9 CC"); "" when nothing shows. |
| `shown_status()` | the status bar's text. |
| `shown_consequence()` | the consequence line right of the status bar ("" when none). |
| `shown_glass()` | the Glass label's text (peek line or quiet line), also before any peek. |
| `shown_glass_denied()` | the denied line under the Glass peek line; "" when it is hidden. |
| `shown_card()` | the overlay card's text (intro, directive, summary or ending card): `get_parsed_text()` (tags stripped, escapes undone), whether or not the overlay is up (like the raw reads it replaced). The roll call and Mira's ending line are separate widgets. |
| `shown_ending_button()` | the ending card's button label (`SKIP_TEXT` during the names reveal, else `START_OVER_TEXT`); "" when there is no ending button, it was taken off the button row (a later card cleared it, same frame included), or it or its row is hidden. Ignores `_overlay.visible`, like `shown_card()`. |
| `shown_roll_call()` | the ending card's roll call list (title, dead names, the living count line): `get_parsed_text()`, the whole list also mid-reveal (`visible_characters` is timing, not content); "" when the list is hidden. Ignores `_overlay.visible`. |
| `shown_roll_named()` | the named citizen's line (and fate) under the roll call, parsed; "" when hidden. |

## Migrated checks (slice 1, 2026-12-10)
All in tests/run_tests.gd; intent kept, each now exact equality (was `contains`):
1. `_test_desk_vitality_pips`: "red files show their pips in citation red, others do not" -> `shown_years()`.
2. `_test_desk_vitality_pips`: "an approved file's pips tick down ... keeping the red" -> `ghost_years()`.
3. `_test_desk_visible_years`: "every file on every shift shows its years line" -> `shown_years()`.
4. `_test_desk_visible_years`: "an approved file's years tick down" / "a denied file keeps its years" -> `ghost_years()`.
5. `_test_desk_visible_years`: "two fast approvals end on the second file's counted-down years" -> `ghost_years()` (name checks unchanged).
6. `_test_desk_pip_legend` (added 12-10, not protected): the Price line is found after the "Wellness" row instead of after the glyph text.

## Slice 2 (art pass 2b, 2026-12-10)
Pips are inline [img] shapes (scripts/ui/pip_shapes.gd); `_years_shown_in` maps each pip tag back to its glyph (`PipShapes.to_glyphs`), so checks 1-5 are unchanged. A round trip can hide a rendering bug (an 'o' in a label turned into a ring would read back as 'o'), so `_test_desk_pip_shapes` also checks the raw BBCode.

## Contract slice 2: migrated checks (2026-12-10 18:16Z)
Each carries an `INTENT CHANGE (Test contract slice 2 ...)` comment; same needle, same comparison:
7-9. `_test_desk_tutorial` (run_tests.gd ~763-768): "file 1/2 shows its tutorial hint", "file 3 has no hint" -> `shown_file()`.
10-12. the per-day price check: "the file shows the price in <currency>", "file 1 shows the price tip", "file 2 has no tip" -> `shown_file()`.
13-17. consequence line: "no consequence line before the first stamp", "Mira approved: her line in the Glass, not repeated in the status bar" (consequence half), "stamp N: consequence shown", "a new shift clears the consequence line", "a stamp shows its consequence line" -> `shown_consequence()`.
18-21. status bar: "shift 1 starts with N files left", "desk clear after the last stamp", "Start over shows Shift 1 ...", "status bar shares the title" -> `shown_status()`.
Why not weaker: the file needles hold no BBCode, so a raw-text match is also a displayed-text match; the displayed text additionally rejects a needle hidden inside a tag (e.g. `[url=...]`), so negative checks ("has no hint") got stricter. Status and consequence are Labels: the contract returns the same string.

## Contract slice 3: migrated checks (2026-12-11 03:16Z)
Each carries an `INTENT CHANGE (Test contract slice 3 ...)` comment; same needle, same comparison:
22. "next file is ready at once (sim is not delayed)" -> `shown_file()`, plus a guard that the name holds no "[" (so the displayed match can never be looser than the raw one).
23-31. Glass line -> `shown_glass()`: "Glass text after approving her comes from data", "next shift: the Glass is quiet again", "day N: Glass button and quiet text read naturally" (Glass half), "day N: peeking shows the level's Glass line", "Mira approved: her line in the Glass..." (Glass half), "desk glass denial: the peek line is unchanged", "desk glass: G after approving X shows their outcome", "desk glass: shift 2's first peek reads cue + yesterday's outcome", "desk glass: the idle peek line above it has no cue".
32-33. denied line -> `shown_glass_denied()`: "desk glass denial: G after denying X shows their denied line", "desk glass: shift 2's first G shows the cued denied line" (the `visible` half stays as it was).
34. years UI named-file note -> `shown_file().contains(note)` (was the raw text against the note escaped to `[lb]`; same text as the player reads it, and a note inside a tag no longer passes). The escape that the old needle implied is now pinned on its own in `_test_bb_escape_everywhere` (a BB_MARK in every request note).
Why not weaker: the Glass widgets are Labels, so the contract returns the same string; `shown_glass_denied()` adds "" when hidden (stricter). Layout checks on `_glass_text` (rects, offsets, fit) stay on the widget: they are about geometry, not text.

## Contract slice 4: migrated checks (2026-12-11 06:16Z)
Each carries an `INTENT CHANGE (Test contract slice 4 ...)` comment; same needle, same comparison, now through `shown_card()`:
35-36. directive card: "last file's citation is repeated on the directive card", summary: "shift summary counts citations".
37. "shift 1 intro card shows the Board welcome".
38. "Enter shows the ending".
39. "shift 1 intro card waits under the start screen" (non-empty: displayed text non-empty implies raw non-empty, stricter).
40-41. "every ending card shows its text and the 'your choices' recap" (title, recap title, recap lines) and "every ending card shows the story-flag recap line".
42-43. intro cards: "day N card shows '<rule change>'" and "shared intro line shown unless it is a recalibration day with rule changes" (the negative half is stricter: a needle hidden in a tag no longer counts as shown).
44. "every shift summary shows its title, counts, citations, the Board's mood..." (title + count lines; the Mira-in-italics half stays RAW).
45. "after Start over, shift 1's summary shows day-1 counts and a pleased Board".
46. "concluded UI: a concluded file last in the shift does not hide the last stamp's citation on the directive card".
Why not weaker: every needle is data text that the desk wraps in markup but never splits (all data passes through `_bb_escape` whole), so a raw match is a displayed match. KEEP RAW on purpose: the three "a held / Ctrl Enter does not press" equality checks (raw equality is stricter than displayed equality for "nothing changed"), the desk-intro checks around ~3309-3328 (they check `[b]` and the `[lb]` escape; a displayed-text check "[1] file waits." was ADDED next to the escape one), and the summary's `[i]` italics half. Geometry checks on `_overlay_text` (content height, rects, modulate) stay on the widget.

## Contract slice 5: migrated checks (2026-12-11 09:16Z)
Each carries an `INTENT CHANGE (Test contract slice 5 ...)` comment; same comparison, now through `shown_ending_button()`:
47-50. reveal (`_test_desk_ending_reveal` area, run_tests.gd ~5496-5534): "while the sky is alone the button already says Skip", "skippable once the sky has settled, and the button says Skip", "after the skip the roll-up is still pending, the button says Start over", "done at N s, the button says Start over".
51-55. sky alone (~5712-5753): "the button is shown and says Skip from the first frame", "an Enter right as the card opens is ignored", "after the skip the button ... says Start over", "a click skips too ...", "after the full reveal the button ... says Start over".
56-57. card words (~5876-5881): the 0-dead card shows Start over after the full reveal / after a skip.
58-59. ending card (~5958-5963): the first press skips the reveal (before: Skip, after: Start over).
Why not weaker: same `==` against the same constants; the helper additionally needs the button to be on the row and visible (stricter for the six sites that did not already assert `_ending_button.visible`). 6 contract pins in `_test_desk_contract` (no button, Skip, hidden button, hidden row, Start over, cleared by a later card in the same frame).
KEEP RAW on purpose: the `_roll_text.visible_characters` reads (reveal timing/mechanics, not displayed text) and the roll call `visible` checks for now (a `shown_roll_call()` is a possible next slice).

## Contract slice 6: migrated checks (2026-12-11 12:16Z)
Each carries an `INTENT CHANGE (Test contract slice 6 ...)` comment; same needle, same comparison, now through `shown_roll_call()` / `shown_roll_named()`:
60. "ending: roll call shown": was `_roll_text.visible and _roll_named.visible`, now both contract reads non-empty (visible AND holding text: stricter). The list read right under it (`parsed`) is now `shown_roll_call()`, so the checks built on it read displayed text: title + every dead name + no living name + the others line, "roll call names shown literally (escaped)", Mira not in the list.
61. "ending: Mira's line on its own, after the list" -> `shown_roll_named()`.
62. "all-dead roll call lists: <line>" (+ its summary check) -> `shown_roll_call()`.
63. "ending: nobody approved -> no table, Mira keeps her years": Mira half -> `shown_roll_named()`; the `[table` half stays RAW (markup).
64. "card words: the 0-dead card shows the no-stranger title" -> `shown_roll_call()`.
Why not weaker: same parsed text as before whenever the widget is visible, "" when hidden, so every positive check got stricter; the negative checks on the list ("does not name the living", Mira not in the list) are each AND-ed with a positive needle (or `parsed != ""`) in the same check, so none can pass on an empty string.
KEEP RAW on purpose: "Start over: no roll call on the intro card" and "a summary after an ending card ... no roll call" (they assert hidden AND/OR empty; `shown_roll_call() == ""` means hidden OR empty, which would be weaker); the reveal test's `parsed` (~5480, compared at ~5498: it is compared with `visible_characters` / `get_total_character_count()`, reveal mechanics); every `visible_characters`, geometry, scroll and `[table` markup check; "ending polish: nobody dead" (calls `_show_roll_call` directly and checks `[table`).
7 contract pins in `_test_desk_contract` (no ending card, whole list mid-reveal, named line, planted named line with an escape, planted text with an escape, hidden widgets with text, a later card in the same frame).
With this slice the movable private-field reads are done; the Test contract item closes.

## Direction B1.1b: migrated checks (2026-12-23)
Allowed by "Direction B: protected checks that pin the old loop may be migrated"; intent kept, none looser:
- Your clock: the lamp-flicker formula, `had_clock` and the shown number read the float clock (was `int(clock)`; the number is now rounded up, exact equality kept).
- Tempo: "one point of the clock gone" is now `clock_drain` years from data (was a literal 1).
- Honest fallbacks: the pinned ending order gains `empty_desk` after `dead_air`. Endings reachable: + the "deny_all" policy, same rule.
- Bots (`play`, `_play_from`, `_sweep_run`, `_late_change_run`, plausible_player) stop when the clerk dies, like the desk; every floor unchanged.
- `_keep_clerk_alive` winds the clock back in layout/wording tests that deny or skip through the week (desk travel helper, spared, worst-case fit, Mira's note, pip legend, large text, demo off): those tests need shift 7, not a living budget.
- Golden: clock values only (approve_all 30.55, kind_rebel 4.55, obedient 15.25).

## Direction B1.2: migrated checks (2026-12-23)
Allowed by "Direction B: protected checks that pin the old loop may be migrated"; each carries a MIGRATED comment. The old checks pinned "no number before truth"; the clock is now always on the desk (credits, then years from level "years"):
- Your clock (sim + desk), Empty Desk rounding, concluded place: the hidden/whole-number pins became exact texts in credits (days 1-4) and in years with one decimal (days 5-7), plus "never the word year before the reveal". The lamp hands over at "years" (was "truth"), same rule.
- Glass button: the exact text now includes the look's price (-20 CC / -1 year); still one bracket group.
- Summary card: exactly SUMMARY_EXTRA_H (72 px) taller than the other cards (two size checks); it must still fit without scrolling.
- Payoff d_overtime.comply: new exact words, and the check now also pins the -2 years they claim (the old line said overtime was paid, while the option takes two years from the clerk).
- Directive card with slip: the clerk is kept alive in that test (`_keep_clerk_alive`); the taller card of a doomed clerk has its own fit check in `_test_desk_clock_live`.
- "years tick down": waits one more frame before the same exact comparison (failed once in four runs: SceneTree timers fire before tweens, so a slow frame left the tick one step behind).
No golden change.

## Direction B1.2d: migrated checks (2026-12-24)
Allowed by the backlog item (text checks that pin the reworded lines) and the Direction B rule; intent kept, none looser:
- Rule change lines: a lifted rule is compared (still `==`) with its own words in rule_change.lifted_text; added: never the old order text, never the word "Deny". Day 5's third line is now an exact match (was `begins_with`).
- Payoff d_overtime.comply: new exact words without a number; the -2 of the option is still pinned.
- Recap directives line: same `==`; only the check's message changed. Added: it never says "defied".
New: the reveal line pins the paid amount; no old file behind any intro card (shifts 1-7 and Start over).
No golden change.

## Direction B1.3b: migrated checks (2026-12-24)
Allowed by the backlog item ("words that are untrue for an unstamped approval") and the Direction B rule. A file can now approve itself, so the Empty Tray recap line counts approvals, not stamps:
- Three checks (late change line, Empty Tray line verbatim, its 0 and 1 forms): "Stamps on record" -> "Approvals on record"; same `==` / `begins_with`, none looser. Each carries a MIGRATED comment.
New: `_test_auto_words` scans every line a self-approved file can reach for "you signed / your stamp ..."; `_test_desk_file_timer` burns the fuse by hand (the desk's `_process` off).
No golden change.

## Direction B1.4: migrated checks (2026-12-25)
Allowed by the backlog item and the Direction B rule: a consent file (case key "consent") is the only file without exactly one right verdict. Each carries a MIGRATED comment:
- Consequence lines, spared lines: a consent file's expected line is its own (citizens.json consent.after); still exact.
- Every file wrong: every file the rules cover is cited (exact count).
- Unnamed files have no note: now "a note exactly on the consent files".
- Red pips: on a consent file red is compared with the threshold itself, and its approval must cost no conscience.
- Doomed dealing: its on/off comparison runs without consent files on both sides (which file is the consent file depends on the doomed one; with them the obedient clerk's scores matched on 172 of 200, floor 188). Added: the ending is the same on the shipped data on 200 of 200.
- Sealed room: a fixed seed and shift 1 (was shift 2 of a clock-made seed, whose last file may be a consent file).
New: `_test_consent` (every other file has exactly one right verdict; no extra rng; words per level), `_test_desk_consent`.
Golden (allowed): compliance -6 on all three plans (one consent file on each of six shifts earns none); kind_rebel also denies more of them, so clock 4.55 -> 2.15 and planet lower. Endings unchanged.

## Direction B1.5: migrated checks (2026-12-25)
Under the owner's Direction B rule (checks that pin the old loop may be migrated, intent kept). Each carries a MIGRATED comment; none compares less than before:
- The clock number now counts for 0.6 s: checks that read it end the count first (`_roll_clock_tween.custom_step`), then compare as before (`==`). Added: right after the stamp it still shows the old number.
- Mira's stamped file: "keeps her pre-stamp face" reads `shown` (the drawn wear) as the stamp comes down; `wear` is already the sim's.
- Her years tick down over her ageing (SLAM_TIME + AGE_TIME), and her file leaves AGE_TIME later: two waits are longer on her file only.
- Shake strength: the source check now names the years-scaled strength, plus SHAKE_LIVING < SHAKE_DEAD. The behaviour is tested in `_test_desk_slam`.
- The pay tick's place is measured at rest (it rises 6 px; a fast first frame failed the old check, on dev too).
New: `_test_desk_slam`, `_test_desk_away`. No golden change.

## Direction B1.5c: migrated checks (2026-12-25)
Under the owner's Direction B rule; none compares less than before:
- The directive card comes after the last stamped file has left, not in the same frame. Checks that read the card (or what is behind it) first call `_last_beat(desk)`, which runs the desk's own tween to its end; the comparisons are unchanged. The keyboard run adds: no card, and 1 and Enter do nothing, before it.
- "The directive card silences the heartbeat": a flatline still sounding from that shift is played out first (the card now lets it end); a heartbeat must still be silent.
New: `_test_desk_last_beat`. No golden change.

## Direction B1.2b: migrated checks (2026-12-25)
Allowed by the Direction B rule; intent kept, none looser (code reviewer and QA agree):
- Denied lines (consequence sweep, spared, Glass denials, carry-over): one line per level became five in turn on shifts 1-4, so the expected line comes from `_denied_want`, which counts the run's earlier denials itself; still an exact match. Consent files and Nell have their own exact line.
- Fit checks (the longest Glass line with a denied line, three tests; the stamp line's width): now use every or the longest denied line.
New: `_test_denied_lines_vary`, `_test_clerk_death_words`; the large-text ending test also covers the fullest Empty Desk card; `_test_auto_words` scans its vents line.
No golden change.

## Direction B1.6: migrated checks (2026-12-26)
Under the owner's Direction B rule; intent kept, none looser:
- A consent file's denial has two lines in turn (consent.after deny, deny_again): the consequence sweep, spared, `_test_consent` and `_test_desk_consent` take the expected line from `_consent_want`, which counts the run's earlier consent denials itself; still an exact match.
New: `_test_consent_denied_turns` (also: shift 2's directive says "Retired" before shift 3 crosses it out). No golden change.

## Direction B1.7: added checks (2026-12-26)
Nothing migrated. New: `_test_directive_replies_sim`, `_test_desk_directive_replies`. No golden change.

## Direction B2.1a: migrated checks (2026-12-26)
Under the owner's Direction B rule; intent kept, none looser:
- A consent file's approval has three lines in turn (consent.after approve, approve_again): the consequence sweep, `_test_consent` and `_test_desk_consent` take the expected line from `_consent_want`, which now also counts earlier consent approvals; still an exact match. approve_again is a list, so two word checks read `_consent_after_lines`.
New: `_test_tracks_sim` (also: no score, rng or ending moves), `_test_quota_judged`, `_test_desk_tracks`; `_test_auto_words` scans the new lines. No golden change.

## Direction B2.1b: added checks (2026-12-26)
Nothing migrated. New: `_test_track_shapes`, `_test_track_objects`; `_test_auto_words` scans the signs too. No golden change.

## Direction B2.2a: migrated checks (2026-12-27)
Under the owner's Direction B rule; intent kept, none looser:
- From shift 2 the summary leads to the night card, so Enter alone no longer opens the next shift: the keyboard run (also checks that Enter picks nothing and counts 4 evenings; its bot spends them at home too), `_test_demo_mode` (shift 2's button is "Leave the desk"; new helper `_leave_by_keys`), `_test_desk_interlude`.
- The answer's button ignores a press in its first SKIP_ARM seconds; tests that press at once, the never-stamping clerk's loop included, reset `desk._answered_at`. The guard itself is tested in `_test_desk_night`.
New: `_test_night_sim`, `_test_night_players` (7 personas x 3 habits x 40 seeds), `_test_desk_night`; `_test_auto_words` scans the night lines. No golden change.

## Direction B2.2c: migrated checks (2026-12-27)
The item allows it; intent kept, none looser. A paid look never repeats the sentence standing under the file, so right after a stranger's approval it shows the approval before it (today's or yesterday's) or an idle line:
- `_test_glass_vignettes`: the expected line is counted by the test from its own list of approvals; still an exact match after every stamp. Added: never equal to the consequence line.
- Unnamed deaths: the died line shows in the Glass after the next stamp, not at once (both checked).
- The "Yesterday: " cue: stays while today's only approval stands under the file; checked after every stamp against the test's own count of approvals.
- Desk: `_test_desk_glass_vignette` and `_test_desk_glass_yesterday` stamp one more file before reading today's outcome, and check that a look at once does not repeat.
No golden change.

## Direction B2.3a: added checks (2026-12-27)
Nothing migrated. New: `_test_forge_sim` (what every reader of the history makes of a forged file, shifts 2-7), `_test_desk_forge`; `_test_desk_consequence` measures the forged lines too. No golden change.

## Direction B2.4: migrated check (2026-12-27)
- `_test_night_sim`: "That is enough for one more day" is checked at Suspicion 0 (it was 4), because with Suspicion left an audit could break that promise. `_test_audit_sim` checks when it is said and when not. None looser.
- `tests/plausible_player.gd` now goes through audits like the desk, so every persona floor holds with them; the floors are unchanged. The golden bots and `play()` do not call audits (their own sim call, like the night).
New: `_test_audit_sim`, `_test_audit_players`, `_test_desk_audit`. No golden change.

## Direction B2.2b: added checks (2026-12-28)
Nothing migrated. New: `_test_note_sim` (the deal and the dice are equal to a twin's without notes), `_test_note_players` (7 personas, every note and every meet, 40 seeds), `_test_desk_note`. `tests/plausible_player.gd` has an optional `note` habit. No golden change.

## Direction B2.3b: added checks (2026-12-28)
Nothing migrated. New: `_test_fast_sim`, `_test_desk_fast`; `_test_audit_players` also checks that Fast-track fires. `tests/plausible_player.gd` lets Fast-track have its files, as the desk does; the personas' dice are rolled as before and the floors are unchanged. No golden change.

## Direction B2.5: added checks (2026-12-28)
Nothing migrated. New: `_test_side_players` (all 11 personas, 30 seeds: the 60% cap over everyone and over the four sides alone, every in-slice ending reached). `tests/plausible_player.gd` has a separate table SIDES; `note` and `forge` may also be a chance, which rolls dice only for those four, so the seven old personas play as before and their floors are unchanged. No golden change.

## Direction B2.6a: migrated waits (2026-12-28)
No check removed, no wanted value changed; only how tests wait.
- `_test_desk_visible_years`, `_test_desk_vitality_pips`: the first file of each kind (denied, approved, in pips and in numbers; one ageing; the first red and first plain) still runs on the clock. The rest step the count-down and the ghost by exactly the old wait (`_tick_by`), then one frame. New check: every kind did run on the clock.
- Mutations caught: a count 1.6 times too long; a paused count on number files.
- 15 `_settle()` calls right before a desk is freed are gone: no check followed them, and a voice leaving the tree already hands over its generator. What is lost: a script error in a late callback of those desks.
- `_test_desk_file_outline`: two frames instead of two settles; the slide-in was already stepped to its end.

## Next slices
- (done 2026-12-10) Art pass 2b: `shown_years()` reads the pip shapes back, checks 1-5 unchanged.
- Later: move the remaining private-field checks onto contract functions, a few per run. Roll call done in slice 6 (the rest of the `_roll_text` reads are reveal mechanics/geometry/markup and stay raw). `_ending_button.text` done in slice 5. (`_glass_text.text` and the movable raw `_file_text.text` reads done in slice 3, the movable `_overlay_text.text` reads in slice 4; ~4223 and ~6267 stay raw: they check the pip [img]/colour BBCode itself.) KEEP RAW on purpose (they check the `[url=price]` markup itself): ~1343, ~4663, ~4817 (2026-12-11 numbering). Source-text checks (code structure, e.g. counts of overrides) are about code, not display, and stay.

Note for slice 2b (code review): the shape widget must expose its kept / stake / gone counts and red, so
`shown_years()` can rebuild the same glyph string `sim.years_line()` returns.
