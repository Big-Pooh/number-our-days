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

## Next slices
- Slice 2 (art pass 2b): when pips become shapes, `shown_years()` must also read the shape widget (kept /
  stake / gone counts and red) so checks 1-5 hold unchanged; the legend text ("o = ...") needs its own item.
- Later: move the remaining source-text and private-field checks onto contract functions, a few per run.

Note for slice 2b (code review): the shape widget must expose its kept / stake / gone counts and red, so
`shown_years()` can rebuild the same glyph string `sim.years_line()` returns.
