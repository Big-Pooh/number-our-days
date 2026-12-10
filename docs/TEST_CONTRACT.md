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
| `shown_status()` | the status bar's text. |
| `shown_consequence()` | the consequence line right of the status bar ("" when none). |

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

## Next slices
- (done 2026-12-10) Art pass 2b: `shown_years()` reads the pip shapes back, checks 1-5 unchanged.
- Later: move the remaining private-field checks onto contract functions, a few per run. Biggest left: `_overlay_text.text` (20 uses), `_roll_text.visible` (14), `_ending_button.text` (13), `_glass_text.text` (9). Raw `_file_text.text` reads still to move: run_tests.gd ~919, ~2533, ~4080, ~4132, ~6096. KEEP RAW on purpose (they check the `[url=price]` markup itself): ~1337, ~4520, ~4674. Source-text checks (code structure, e.g. counts of overrides) are about code, not display, and stay.

Note for slice 2b (code review): the shape widget must expose its kept / stake / gone counts and red, so
`shown_years()` can rebuild the same glyph string `sim.years_line()` returns.
