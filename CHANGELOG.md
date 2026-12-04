# Changelog

## Unreleased
- The shift intro card takes its words from the same data as the status bar ("Shift 3", "8 files are waiting."), and says "1 file is waiting." for a single file.
- The Glass marks last shift's citizens with "Yesterday: " on the first peek; the status bar counts the files left ("Shift 3 · 4 files left", "Desk clear").
- The Glass now shows what happened to people you turned away: peek after denying a citizen and a second line tells where they went ("Tomas goes home without. The number above them holds."), in the Glass's words of the day.
- The end-of-shift card now tells you how the shift went: files approved and denied, citations, how the Board feels about this shift (never "pleased" if you were cited), and, last, one line about Mira's visit that ages with her.
- Stamps now make a sound: a soft rubber-stamp thunk on every stamp, and an approval rings the first note of the dome's jingle. Fast stamping cuts the last sound short instead of piling up.
- Endings are more honest: the Caretaker ending ("the surface begins to breathe") now needs a sky that is not grey, so approving everything and opening the vents no longer earns it. Copying the robot's code on day 6 now pays off: day 7 offers to "Open the vents with the code you kept", and sending or keeping the code gets its own line in Your record.
- Shift intro cards now say what changed on the rules panel ("New rule: ...", "Rule lifted: ..."). Random citizens no longer share Mira's surname, so she is the only Calder.
- The Glass now remembers yesterday: your first peek of a shift shows what your last approval did, in today's (more honest) words. The status bar is just the shift number; the sky in the Glass tells you how the planet is. Small text rewrites; a citizen called Eva is now Elin.
- The Glass shows what your stamp did: peek after approving someone and you see them enjoy (and, later, pay for) what you granted; 3 different idle scenes per stage of the reveal.
- Tooling: the test suite now fails on any engine "ERROR:" line, not only script and parse errors (with a self-test that proves it).
- Every ending now ends with "Your record": how many files you approved and denied, how often you defied the Board, and what became of Mira.
- Shift 1 (the tutorial) now always has at least one file you should DENY, placed as early as possible; cutting a heartbeat short no longer prints engine errors (27 per test run before).
- Friction fixes: once prices turn into Years, the old Comfort Credits price stays beside them, so the "above 80 Comfort Credits" rule can still be checked; "Comfort Units" typo fixed; the Retirement Garden peek no longer spells out the twist; shift 5 tips you to hover the price and listen.
- Heartbeat no longer loses its last beat when the browser stutters; the web smoke check now plays to shift 5 and hovers and clicks a price to hear (well, count) the heartbeat.
- Tooling: a daily web export check (tools/export_web.sh --smoke) builds the browser version headless and plays its first file in headless Chromium; it skips loudly when export templates are missing. Nothing is published.
- Balance: shift 1 is a shorter tutorial (4 files); wrongly approving a file now costs the Board's favour twice what a right stamp earns; the sky only turns fully grey if you approve nearly everything; the Caretaker ending is reachable without a spotless conscience (conscience -3 or better with the vents open).
- A pulse under the price: from shift 5, hovering or clicking a file's price plays a soft synthesised heartbeat, faster for dearer requests.
- The reveal, felt: when the Board recalibrates your desk, the shift card crosses out the old words (Comfort Credits, Ambience, City View, Retired...) and types in the new ones (Years, Heartbeat, The Glass, Dead...). Fixed "Look into the The Glass".
- Mira Calder has a face: a small drawn portrait on her file that visibly ages (greying hair, fading smile) as you spend her years, and the City View shows her after each approval.
- Start screen: "Number Our Days" over a wordless pastel dome city, with Begin (Enter) and Quit.
- Desk feel: big rubber-stamp buttons, a tilted APPROVED/DENIED mark slams onto the file, which slides away as the next file slides in; consistent margins.
- Keyboard shortcuts: A approve, D deny, G look into the Glass, Enter continue, 1-3 pick a Board directive option. Buttons show their key.
- Shift 1 tutorial: a warm Board welcome on the first intro card and a short tip on the first two files.
- Citation slip: a wrong stamp shows a small red notice naming the file and the rule it broke; the shift summary counts citations.
- Project skeleton: Comfort Bureau desk, 7 shifts of rules, Board directives, the Glass, Mira Calder, Calibration labels, 3 endings (Model Employee, Whistleblower, Caretaker).
- Headless test suite (content validation, rules, sim, ending reachability, golden replay, boot smoke).
- Automation rules, backlog and agent team (including the Streamliner).
