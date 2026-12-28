# Daily build log (newest day on top)

Written by the first build-loop run after 18:00 Europe/Bucharest, which merges a green `dev` into `main` (owner override 2026-12-02: no reviews, no PRs).

## 2026-12-28 — merged dev → main (3975 checks passing; no game change since the last automatic web playthrough this morning)

### A note, a favour, and an honest "not yet"
- Something is folded behind one of the files. Press N before you stamp and you know where to go that evening.
- Fast-track, the Board's first favour: from shift 3, most files that break a rule deny themselves after a few seconds, in your name. You can still stamp first.
- Tonight's step only made the automatic tests faster (187 to about 135 seconds), so later steps have room.
- Sound has still not been judged by ears.

### Panel summary (full notes: docs/panel/2026-12-28.md)
- SIMULATED playtests (two computer-played runs, not a human verdict): the reveal, Mira and the people who ask knowing the price all land. But "I was never made to choose between them", and shift 4 bored both. So the gate for milestone B2 was not passed.
- Decided for you: fix that first, in four small steps, then test again before new features.
- Next: the two sides notice each other. An evening at the laundry costs you some of the Board's favour, and both let you know.
- One unexplained hiccup: some sound clean-up tests failed once in a test copy and could not be made to fail again. It is being watched.

## 2026-12-27 — merged dev → main (3839 checks passing; web version played automatically to an ending, no errors)

### You choose a side in the evening, and it can catch up with you
- "Where do you go tonight?" After most shifts: the Board's review (there is cake), home, or wherever the chalk leads.
- If the people behind the chalk trust you, you find a third stamp under your desk. It prints APPROVED, takes no years and pays you nothing, but the citizen never gets what they asked for.
- New tonight: audits. The closer the inspector's chair, the likelier you are asked for a file you stamped. A wrong or forged one costs you a year of your own life on the spot, and a forged citizen pays after all.
- A paid look into the city no longer repeats a line you have just read.
- Sound has still not been judged by ears.

### Panel summary (full notes: docs/panel/2026-12-27.md)
- SIMULATED playtest (one computer-played run, not a human verdict): "the forgery catch is the best moment in the game", but no inspector came before shift 5, so the warning felt like a bluff. Shifts 1 and part of 6 were bored.
- Decided for you: audits come twice as often as first estimated, because at the lower odds a forger was hardly ever caught.
- Weak spot: the Board's side is still safe and dull. The next gate checks it.
- Next: the place of the secret meeting, hidden in a file, so more players find the other side.

## 2026-12-26 — merged dev → main (3599 checks passing; web version played automatically to an ending, no errors)

### Two sides start keeping score of you
- The Board now answers every reply you give it, in one line on the end-of-shift card.
- Three things are counted in secret: the Board's favour, the other side's trust, and how closely you are watched.
- New tonight, you see them on the desk, never as numbers: pins on your lapel, a flower somebody chalks under your desk line by line, and the inspector's chair coming closer. Nothing depends on them yet; that starts with the next steps.
- Clearer words: a file no rule decides says "Today's rules accept either stamp."
- Sound has still not been judged by ears.

### Panel summary (full notes: docs/panel/2026-12-26.md)
- SIMULATED playtest (one computer-played run last night, not a human verdict): the stamp now has stakes, but barely. Shift 2 was mostly bored, 3 uneasy, 4 tense, 5 gripped. That passed the gate for milestone B1.
- Tonight's panel looked at stills only. All agents: ship. The chalk flower was the favourite.
- Decided for you: the forged stamp and the audits that can catch it come before the Board's first perk; the hidden clue to the secret meet comes after both.
- Next: "Where do you go tonight?", a choice after each shift: the Board's review, the secret meet, or home.

## 2026-12-25 — merged dev → main (3435 checks passing; web version played automatically to an ending, no errors)

### The stamp lands, and someone asks you to say yes
- From shift 2, most shifts bring one citizen who knows the price and asks anyway. No rule covers them; neither stamp is right.
- An approval now lands with weight: the more years it takes, the harder it hits, Mira's face ages on her file, and your account counts instead of jumping. The last stamp of a shift is no longer hidden by the Board's directive.
- New tonight: if your own clock runs out, the ending says so first, in its biggest words: "You died at your desk, on shift N." People you turn down no longer all go home "humming anyway".
- The planned change to the clock numbers was dropped: every setting tried broke a safeguard, for a gain a player would not notice.
- Sound has still not been judged by ears.

### Panel summary (full notes: docs/panel/2026-12-25.md)
- SIMULATED playtest (one computer-played run, not a human verdict): shift 2 bored, 3 confused, 4 moved and tense, 5 tense. Death was seen coming, and "already stamped" hit.
- Still weak: saying no to someone who asked knowingly costs you only words, and those files are hard to tell from ordinary ones.
- Decided for you: in the next milestone such a "no" will earn the resistance's trust; a night at home will never make you safe.
- Next: the B1.6 gate, a simulated run that judges whether the stamp now has stakes.

## 2026-12-24 — merged dev → main (3294 checks passing; web version played automatically to an ending, no errors)

### Files no longer wait for you (B1.3, the conveyor timer, complete)
- A fuse burns along the top of each file: 60 seconds on shift 1, 33 to 45 later. Near the end it warns you in words. When it runs out, the file approves itself: the citizen pays, you get nothing.
- New tonight: "File timer: on / slow / off" on the start screen, or key C at any time. Slow gives twice the time, off removes the timer.
- Clearer, truer words: lifted rules say what is allowed again, two lines that could be untrue are fixed, and every shift opens over an empty desk.
- Sound has still not been judged by ears.

### Panel summary (full notes: docs/panel/2026-12-24.md)
- No simulated playtest today; the panel read code and data only. All agents: ship.
- Tension is up, because hesitating is now a decision. Still weak: the stamp is mostly a rule lookup, and nobody has yet judged whether the timer thrills.
- Decided for you: the fuse will pause when the game window loses focus (built with B1.5). The re-tune target set yesterday was impossible (it would kill a clerk who denies everyone on shift 3), so the next run measures first and the re-tune follows from the numbers.
- Next: B1.4, citizens who know the price and ask anyway, so that neither stamp is simply right.

## 2026-12-23 — merged dev → main (3183 checks passing; web version played automatically to an ending, no errors)

### Your own life is on the desk now (first half of milestone B1)
- Every APPROVE pays the clerk a cut of the citizen's years; a DENY pays nothing; every evening takes some. At 0 the run ends, even mid-shift, with a new ending, The Empty Desk.
- The clock is on the desk: "Your account: 200 CC" until shift 5 shows it was years all along. Prices, warnings and an end-of-shift ledger say what each choice costs you.
- New tonight: you hear your own heart, faster and louder as your clock runs down; each change ticks under the number ("+9 CC"); the desk's edges darken below 3 years.
- Sound has not been judged by ears: the check only shows that the heartbeat starts in the browser.

### Panel summary (full notes: docs/panel/2026-12-23.md)
- SIMULATED playtest (one computer-played run, not a human verdict): shift 2 bored, 3 moved, 4 tense, 5 tensest; death was seen coming and felt fair.
- Still weak: the stamp itself is mostly a rule lookup, and shifts 2-4 repeat themselves. The timer (files that approve themselves) is the next big step.
- Decided for you: a file that times out will pay the clerk nothing; one re-tune after the timer exists; the gate playtest now runs through shift 5.
- Next: a short fix run (two lines that can be untrue, two small screen bugs, one unclear directive), then the timer.

### B1.1b: The Empty Desk, 200 seeds per row (clock start 10, drain 1.75 a shift, cut 0.3; simulated bots, not people)
| Clerk | Ends as (of 200) | Final clock min / median / max |
|---|---|---|
| Obedient (rules) | Model Employee 200 | 9.8 / 17.8 / 26.4 |
| Curious (looks every shift, broadcasts) | Whistleblower 200 | 2.9 / 10.8 / 19.4 |
| Quiet dissenter | Whistleblower 200 | 7.9 / 15.8 / 24.4 |
| Kind from shift 5, vents | Caretaker 186, Empty Tray 14 | 5.2 / 13.5 / 22.9 |
| Denies half, looks every shift | Empty Desk 146, Model Employee 54 | 0 / 0 / 4.7 |
| Denies everyone | Empty Desk 200 (by shift 6) | 0 / 0 / 0 |
| Approves everyone | Model Employee 134, Rubber Stamp 66 | 23.2 / 30.6 / 38.5 |

Personas that play like people, reaching their own ending: whistleblower 183, caretaker 193, dead_air 200, empty_tray 148, rubber_stamp 123, model_employee 200, empty_desk 179.

## 2026-12-22 — same game as the 12-18 build (all 3034 checks pass)

- Still asking: which shift first felt like a chore?

### Changelog (since the 12-21 merge)
- Nothing in the game changed. Docs only: 7 health-check log lines, today's panel notes, a shorter daily entry while we wait for your playtest.

### Panel summary
- Panel: all ship, game text unchanged, nothing to fix (full notes: docs/panel/2026-12-22.md) (short day 1/3).

## 2026-12-21 — merged dev → main (3034 tests passing; web smoke OK today)

### For the owner (playtest #2)
- Nothing was built today, on purpose: every open item still waits for your playtest #2 verdict. The game is the same as at the 12-18 merge.
- The web version was exported and played automatically from title to ending today, without errors. The last such check (12-17) was before the final 12-17/18 changes; the 12-19 and 12-20 entries said "no code change since 12-17", which was wrong. Sound still needs your ears.
- One question for when you play (it replaces the earlier one about shifts 2-4): which shift first felt like a chore?
- Still standing: while the hold lasts, the loop could run once a day instead of about 8 times (only you can change the schedule).

### Changelog (since the 12-20 merge)
- Nothing a tester will notice. Docs only: 7 health-check log lines and today's panel notes.

### Panel summary (2026-12-21; full notes docs/panel/2026-12-21.md)
- All agents: ship, keep the hold. The designer checked whether save/continue or accessibility could be built meanwhile: no, both would change the build you are about to test.
- Balance: endings as on 12-17, not re-run (lowest Rubber Stamp, 119 of 200 simulated runs).
- Narrative: read all the game's text again; nothing to fix.
- Streamliner: focus is good, no proposals.

## 2026-12-20 — merged dev → main (3034 tests passing; web smoke not re-run: no code change since 12-17)

### For the owner (playtest #2)
- Nothing was built today, on purpose: every open item still waits for your playtest #2 verdict. The game is the same as at the 12-18 merge.
- The panel's question for you is unchanged: did shifts 2-4 feel long or repetitive?
- Still standing from yesterday: while the hold lasts, the loop could run once a day instead of about 7 times (only you can change the schedule).
- New: idle runs will now write a short log line (about 200 characters, was about 1.5 KB) so your daily brief is easier to scan; any failure, red flag or merge still gets a full line.

### Changelog (since the 12-19 merge)
- Nothing a tester will notice. Docs only: 7 health-check log lines, today's panel notes, the short idle-line rule in the backlog.

### Panel summary (2026-12-20; full notes docs/panel/2026-12-20.md)
- First-time player, balance, narrative: ship. Designer: keep the hold; merge not needed (docs only). GTM: nothing to flag.
- Balance: endings as on 12-17 (lowest Rubber Stamp, 119 of 200 simulated runs).
- Streamliner: P1 (short idle log lines) accepted by the code reviewer and QA with two additions (owner check kept in the line; full line on any failure, red flag or merge).

## 2026-12-19 — merged dev → main (3034 tests passing; web smoke not re-run: no code change since 12-17)

### For the owner (playtest #2)
- Nothing was built today, on purpose: every open item waits for your playtest #2 verdict. The game is the same as yesterday's merge.
- When you play, the panel most wants to know one thing: did shifts 2-4 feel long or repetitive?
- Suggestion for you (the runs cannot change their own schedule): while the hold lasts, the build loop could run once a day instead of about 7 times; the idle runs only re-check that the tests still pass.
- Still yours: clerk stake (and the "Empty Desk" ending), backlog reorganisation, Rubber Stamp "denied 0" rule, the held stamp-check ideas, the unreliable-interface shift, the Web Demo preset.

### Changelog (since the 12-18 merge)
- Nothing a tester will notice. Docs only: 7 health-check log lines and today's panel notes.

### Panel summary (2026-12-19; full notes docs/panel/2026-12-19.md)
- First-time player, balance, narrative, GTM: ship. Designer: keep the hold; the merge is not needed (it carries docs only).
- Balance: endings as on 12-17 (lowest Rubber Stamp, 119 of 200 simulated runs).
- Streamliner: P1 (fewer idle runs: a note to you, above) accepted; P2 (skip today's merge) not applied, because your standing rule says merge a green dev once a day.

## 2026-12-18 — merged dev → main (3034 tests passing; web smoke not re-run today: last OK 12-17)

### For the owner (playtest #2)
- READY for playtest #2, and the panel's advice is the same as yesterday: play it now. Nothing more will be built until you do; every open item is waiting for your verdict.
- Worth watching when you play: do shifts 2-4 feel repetitive? The panel's first guess at a fix (once you confirm it) is a louder entrance for each shift's new rule, and maybe fewer files on shifts 2-3.
- Today's runs: one built the faster test suite and one made names unique in the whole run; the four runs between 09:16Z and 15:16Z built nothing (queue held on you).
- Still yours: clerk stake (and with it the "Empty Desk" ending), backlog reorganisation, Rubber Stamp "denied 0" rule, the held stamp-check ideas, the unreliable-interface shift, the Web Demo preset.

### Changelog (what a tester will notice, since the 12-17 merge)
- The button under the Glass no longer looks switched off while you can still use it.
- On shift 1 Mira's file no longer says "(returning)"; from shift 2 it does. One true-view Glass line no longer gives a wrong age.
- No stranger's name comes back in the same run.
- Not visible: the test suite is faster (123 s, was 150 s); a data note and the backlog were tidied.

### Panel summary (2026-12-18; full notes docs/panel/2026-12-18.md)
- All agents: ship. No number, ending or golden change.
- First-time player: yesterday's two confusions are gone (judged from code). Biggest remaining risk: boredom in shifts 2-4 (a guess until you play).
- Balance: endings as yesterday (lowest Rubber Stamp, 119 of 200 simulated runs).
- Streamliner: 3 proposals, all accepted: the clock-0 ending stub folded into "The Empty Desk ending" (later, not built); two doc fixes (done today); shifts 2-4 boredom first in line for the reorganisation after your verdict.

## 2026-12-17 — merged dev → main (2964 tests passing; web smoke OK today)

### For the owner (playtest #2)
- Still READY for playtest #2 (no rule or number changes; golden unchanged). It is now the real next step: the panel has four small items left and then advises to stop inventing work until you have played.
- Worth watching when you play: do shifts 2-4 feel repetitive, and does saying DENY to save someone feel like it mattered now?
- Queued next, in order: readable words on the live Glass button; Mira's "(returning)" only from shift 2; no stranger's name twice in a whole run; a faster test suite.
- The afternoon runs (12:16Z, 15:16Z) built nothing: everything open waited for this panel or for you. That is solved for about four runs.
- Still yours: clerk stake, backlog reorganisation, Rubber Stamp "denied 0" rule, the held stamp-check ideas, the unreliable-interface shift.

### Changelog (what a tester will notice, since the 12-16 merge)
- Denying Mira again and again gets new words each time, and three lines that could be untrue are reworded.
- From shift 5, a DENY that saved a stranger's last years says so under the stamp.
- The Glass button is easy to read once used; the words in the Glass keep a margin.
- Two strangers in one shift never share a name.
- The file keeps its whole outline when it leans under the mouse.

### Panel summary (2026-12-17; full notes docs/panel/2026-12-17.md)
- All seven agents: ship. All open panel questions decided, none objected.
- First-time player: the live Glass button looks switched off, and "(returning)" on day one confuses. Both queued.
- Balance: each of the six simulated player types still reaches its ending (Rubber Stamp lowest, 119 of 200).
- Streamliner: 3 proposals, all accepted; the web demo export waits for your verdict.

## 2026-12-16 — merged dev → main (2869 tests passing; web smoke OK at 09:16Z, not re-run since)

### For the owner (playtest #2)
- Still READY for playtest #2 (no rule or number changes; golden unchanged). The top 5 issues are in the entry below; number 1 (Mira's tag over your clock) is fixed in this merge.
- Worth watching when you play: do shifts 2-4 feel repetitive, and does saying DENY to save someone feel like it mattered?
- Queued next, in order: new words when you deny Mira again and again; a line when your DENY saved a stranger (from shift 5); the pale Glass button and the file's broken outline; no two strangers with the same name.
- Decided by the panel: turning kind late stays as it is (Caretaker on 36% of simulated runs if you turn kind on shift 5 and obey, 90% if you defy). Mira's portrait on the ending card waits for your verdict.
- Still yours: clerk stake, backlog reorganisation, Rubber Stamp "denied 0" rule, the held stamp-check ideas, the unreliable-interface shift.

### Changelog (what a tester will notice, since the 12-15 merge)
- Once Mira is gone, her tag sits between the window and your clock and covers nothing.
- If you only turned kind late and still end in Empty Tray, your record says on which shift your first DENY came.
- The Board's directive card no longer needs scrolling after a wrong last stamp.
- The ending's two columns of names have a clear gap. Two ending lines that could be untrue are reworded (Nell Lark, refusing the quota).
- Not visible in the normal game: a 3-shift demo mode, off by default; the browser check covers settings and the drawn scenery.

### Panel summary (2026-12-16; full notes docs/panel/2026-12-16.md)
- Designer, first-time player, balance, narrative, GTM: ship. The pale Glass button reads as broken (fix queued).
- Code reviewer: approve. QA: fix first on the tag's test and spacing; both fixed before the merge.
- Streamliner: button and outline fixes merged into one item, the saved-stranger line kept to shifts 5-7, all panel questions closed; every touched agent accepted.

## 2026-12-16 — panel playthrough (written 15:16Z; the day's merge entry goes above this one)

### Top 5 issues for the owner (full notes docs/panel/2026-12-16.md)
1. Bug: once Mira is gone, her tag covers the lamp and, on shift 7, "Your own years: n". Fix queued first.
2. Saving people gets no answer: deny Mira four times and you read the same sentence 8 times. New lines queued.
3. Strangers share names: every simulated run brings a name back as another person. Fix queued.
4. The ending is still a page of small text; the verdict sits fifth and Mira has no face there. Panel question.
5. Shifts 2-4 repeat the "Wellness below 40" check. You froze it, so nothing is proposed; watch it in playtest #2.

Best moments: "Comfort Credits" struck out for "Years", and Mira's file arriving already stamped DEAD. Judged from recordings of simulated players, without sound: your own playtest #2 still decides.

## 2026-12-15 — merged dev → main (2704 tests passing; web smoke not re-run today: last OK 12-11, now a backlog item)

### For the owner (playtest #2)
- Still READY for playtest #2 (no rule or number changes; golden unchanged).
- New on the start screen, bottom right: sound (M), motion (R), text size (T). Pick what suits you before you play.
- Known, queued next: the directive card needs scrolling if your last stamp of a shift was wrong; on the ending card two dead names in one row can run together and read as one person.
- CORRECTED 21:16Z: this entry first said that approving everyone for four shifts and then turning kind "nearly always" ends in Empty Tray. That was wrong (the test player behind the number never turned kind). Really: Caretaker on 36% of runs if you otherwise obey the Board, 90% if you defy it. The panel will decide again with these numbers. The one line explaining a late turn is built (on `dev`, in `main` with tomorrow's merge).
- Still yours: clerk stake, backlog reorganisation, Rubber Stamp "denied 0" rule (approve-all + comply still earns the Board seat on ~2 of 3 runs), the held stamp-check ideas.

### Changelog (what a tester will notice, since the 12-14 merge)
- Nell Lark stays 9, asks for small things first, and has her own line when you deny her, a fate line in the ending, and one roll-call entry.
- Mira's ending lines now match the years shown above them; denying her everything says what it cost her. The quota line is clearer.
- Sound off, reduced motion and large text, remembered between sessions; a short note says what a key just set.
- Large text covers the files, rules, slips, Glass, cards and (today) the ending card. A very full ending card grows only a little.

### Panel summary (2026-12-15; full notes docs/panel/2026-12-15.md)
- Designer: ship; directive card first, then a web smoke with screenshots.
- First-time player: fix the roll-call gap; delight in "37 still counting down" and Iris turning twenty; shifts 2-4 still repeat.
- Balance: no number risk. Narrative: tone ships; Nell's "grew up" line can be untrue, new line queued.
- GTM: nothing new to clip; demo flag contents agreed. Code reviewer + QA: no must-fix.
- Streamliner: Nell's spent-years follow-up dropped (all agree); three more merges or cuts are PENDING sign-off.

## 2026-12-14 — merged dev → main (2501 tests passing; web smoke not re-run today: last OK 12-11; the designer asks for one with screenshots of the new drawn layers, proposed as a backlog item)

### For the owner (playtest #2)
- Still READY for playtest #2 (no rule or number changes today; golden unchanged). New questions for you: did you notice the lamp at the top right flicker, and what did you think it meant? Did you see the window behind the desk get darker? Did you meet a child, Nell Lark, and did she feel like one person?
- Known, queued next: Nell ages 9 -> 11 between her two shifts and can ask for adult items (fix queued: pin her age, small requests, her own lines); if approved twice she shows twice on the roll call (merge allowed today, queued after). The lamp and window are small and may go unnoticed.
- Panel flags for your call: Nell Lark is a child whose wrongful approval is cited (she never dies; the panel keeps it that way and keeps her out of every trailer and store image). The clerk's-clock "Empty Desk" ending stays HELD with the clerk stake (docs/CLERK_STAKE.md).
- Still yours: clerk stake, backlog reorganisation, Rubber Stamp "denied 0" rule, and the held stamp-check ideas.

### Changelog (what a tester will notice, since the 12-13 merge)
- Days 5 and 7: the changed words on file 1 type in instead of jumping (no more one-frame glitch).
- The music ducks while the robot sweeps outside between shifts, and comes back at the next shift; the spent City View button reads "seen today".
- The City View shows a tiny drawn city.
- A desk lamp at the top right flickers as your own clock runs down; from the truth shift it holds steady with "Your own years: n".
- A window behind the desk shows the sky darkening shift by shift.
- Nell Lark, a child from District 7, brings a file on the District 7 rule shifts (2 and 4); the rule says deny.
- Between shifts the robot is already mid-sweep when the end-of-shift card opens.

### Panel summary (2026-12-14; full notes docs/panel/2026-12-14.md)
- Designer: ship; run a web smoke with screenshots; Nell is filler until she has lines; HOLD the clock-0 ending.
- First-time player: ship; Nell "(2)" reads as two girls, her age jump looks like a bug; lamp and window too small, lamp flicker reads as a glitch.
- Balance: no number risk; a hard clock-0 trigger would break the golden and Whistleblower floors: only ever as a data ending row.
- Narrative: ship; two lines for Nell (deny summary, ending fate), never kill the child on screen, pin age 9.
- GTM: ship; clip the window and the Glass city from shifts 1-3; Nell, the steady lamp and the type-in are do-not-show; asks for the demo flag sooner.
- Code reviewer + QA: signed the protected-check migrations for the interlude start (done this run) and the Nell roll-call merge (conditions in the backlog item).
- Streamliner: P1 re-slice Nell's slice 2b (age + lines first, roll-call merge second, her own years track to Later); P2 fold "Your clock slice 2" into the held Empty Desk ending; P3 a web smoke item. P1's roll-call allowance is fully accepted; the rest is marked PENDING in the backlog.

## 2026-12-13 — merged dev → main (2247 tests passing; web smoke not re-run today: today's changes are UI/audio drawn and synthesised in code; the deferred tempo-music browser-hitch check is still open)

### For the owner (playtest #2)
- Still READY for playtest #2 (the panel's 12-12 call stands); today's build adds mood, no rule changes. Please also note: did you notice the robot sweeping outside behind the end-of-shift card, and what was it doing? Can you hear the music speed up?
- Known, queued next: on days 5/7 file 1's words jump to today's words in one frame when you move onto it (may look like a glitch; a type-in is next run); the music keeps playing behind the outside scene (a duck is queued); the spent City View button reads "looked today" (-> "seen today").
- Held for your verdict (panel, all accept): the Milestone 1 ideas that would change the stamp check (ID card, discrepancy rule, shift timer), and the "one shift where the interface lies" (first candidate for the backlog reorganisation).
- Still yours: clerk stake (docs/CLERK_STAKE.md), backlog reorganisation, Rubber Stamp "denied 0" rule.

### Changelog (what a tester will notice, since the 12-12 merge)
- Days 5 and 7: file 1 shows yesterday's words until you touch it, then today's (a stamp never lands under yesterday's words).
- City View button: "Look into the City View: 1 look today  (G)"; the citation line names district: "Cited: {name}, District {district}."
- Every approval rings a falling four-note chime whose low note turns into a heartbeat by shift 7.
- Board directives arrive on a dark sealed-room card with one blinking red light, typing out (Enter or a click shows it at once).
- Each ending has a small wordless picture under its title.
- A quiet synthesised lounge loop plays under every shift, quickening from 70 BPM as your clock and citizens' years are spent; silent for the ending.
- Between shifts, behind the end-of-shift card: outside the dome a small robot (a tray on two wheels with a broom) sweeps dust heaps; more heaps and a darker sky the dirtier the air, a seedling in clean air.

### Panel summary (2026-12-13; full notes docs/panel/2026-12-13.md)
- Designer: ship; duck the music under the interlude; status bar hidden under the summary is fine.
- First-time player: the reveal swap jump reads as a bug (type it in); the robot is easy to miss (start it mid-sweep); shifts 2-4 still repeat.
- Balance: no risk; tempo medians deny-all ~87, obedient ~97, approve-all ~104 (subtle gap); heaps 2-8 spread well; keep numbers for playtest #2.
- Narrative: ship; "looked today" -> "seen today"; robot IP holds (never a cube, boot or pot, never pick up the seedling).
- GTM: sealed-room card and robot sweep are clippable; reveal swap, late heartbeat and ending images are do-not-show; trailers from shifts 1-3 only.
- Streamliner: P1 hold rule-check-changing Milestone 1 items; P2 "Panel polish 12-13" (two runs); P3 interface-lies shift waits for the reorganisation. ALL ACCEPTED by touched agents (conditions in the items).

## 2026-12-12 — merged dev → main (2056 tests passing; web: last smoke OK on 12-11 00:16Z (copy run); not re-run since: later changes are tests, audio shutdown and a display-only sim helper; no 12-11 daily merge: that day's evening runs hit the shutdown hang, now fixed)

### For the owner (playtest #2)
- READY: the panel says hand it to you now. Everything the 12-10 panel asked for before playtest #2 is on `main`: from shift 4 one stranger per shift whose approval kills them (shifts 1-3 death-free), the copy fixes, and the end-of-shift card names your latest cited stranger. Build it as in docs/WEB_EXPORT.md.
- What to watch: does a stranger's death on shifts 4-7 feel like your own cost (or does "CONCLUDED" read as paperwork); do you notice it at all if you skip the City View; is Mira's death felt; do shifts 2-4 drag; please stopwatch one shift (target ~5 min, never timed by a human).
- Known: two files in one shift can share a generated name, so "On your record: X." can be ambiguous (a fix is queued).
- Your call, flagged: the panel wrote into the "Reveal swap in place" item an allowance to migrate 3 protected checks (intent change: file 1 on days 5/7 shows yesterday's words until first touched, never stamped under them), with the code reviewer's and QA's conditions. Runs will act on it from the next run; if you object, strike the allowance from docs/BACKLOG.md.
- Still yours after playtest #2: clerk stake (docs/CLERK_STAKE.md), backlog reorganisation, Rubber Stamp "denied 0" rule.

### Changelog (what a tester will notice, since the 12-10 merge)
- From shift 4, one stranger per shift has exactly as many years as the request costs: approving them kills them; the desk and the City View show it.
- Clearer words: price note "(ring) = Vitality this costs them"; Empty Tray "Stamps on record: N. Plus one."; Dead Air ends "By lunch, the music is back."; Mira's day-2 note "Same desk as last time. Good."
- The end-of-shift card names your latest cited stranger; the City View button shows looks left ("(1 left)").
- Quitting (button or window close) stops every sound and waits ~1 s; the game can no longer hang on exit.
- Under the hood: the test suite's random exit hang is root-caused (a sound generator freed while the audio thread still mixed it) and fixed; the test contract is complete (more checks read what the desk shows); groundwork for the reveal swap.

### Panel summary (2026-12-12; full notes docs/panel/2026-12-12.md)
- Designer: ready for playtest #2; don't wait for the reveal swap; next: reveal swap desk half, then the dome jingle.
- First-time player: hand it over; "CONCLUDED" reads as paperwork; "(1 left)" makes me hoard the look -> "1 look today".
- Balance: no risk; ~2 deaths per rule-following run is enough; add none before the verdict.
- Narrative: ship; "Cited: {name}, District {district}."; fix doubled brackets on the City View button.
- GTM: ship; demo stays death-free; reveal swap is the most clippable missing moment (streamer-only).
- Streamliner: P1 unblock the reveal swap (allowance + conditions in the item); P2 one data-only "Glass button and citation copy" item; P3 hide-window-on-quit to Later. ALL ACCEPTED by touched agents (code reviewer + QA with conditions, written into the item).

## 2026-12-10 — merged dev → main (1941 tests passing; web: OK at 15:3xZ on the CRT slice, not re-run since: this run changed tests/docs only)

### For the owner (playtest #2)
- Not quite ready yet, by panel call: today made the stamp feel good (drawn pips that drain on the stamp, CRT look), but strangers still almost never die (~0.3 per approve-all run). The panel moved one change AHEAD of your playtest: from shift 4, one stranger per shift whose approval kills them (sim/data only, the stamp rule-check is untouched, shifts 1-3 stay death-free). Then one small text run (legend wording, "1 files" fix, Dead Air, Mira's day-1 note). Expect both in the next ~2 runs.
- Still yours to decide after playtest #2: clerk stake (docs/CLERK_STAKE.md), backlog reorganisation, and whether approve-all + comply may keep the Board seat (balance now suggests a "denied 0 files -> Rubber Stamp" rule instead of a compliance threshold).
- Dropped: the optional screen-shake retune (the panel finds the stamp feel good now).

### Changelog (what a tester will notice, since the 12-09 merge)
- Vitality pips are drawn shapes (dot kept, ring = what approving takes, small dot gone) that drain the moment the stamp lands; a note on the Price line shows the ring: "(ring) = what approving takes".
- The file card leans slightly under the mouse.
- A faint, static old-monitor look over the whole screen (scanlines, dither, darker corners).
- Ending card: shorter Dead Air and Rubber Stamp texts; "No stranger died at your desk." when no stranger died; Empty Tray adds a recap line.
- Under the hood: a read-only "test contract" on the desk (docs/TEST_CONTRACT.md); 20 protected checks moved onto it (logged as INTENT CHANGE, never weaker), so visual changes no longer break them.

### Panel summary (2026-12-10; full notes docs/panel/2026-12-10.md)
- Designer: polish up, verdict barely moved; drop shake; deal stranger deaths before playtest #2.
- First-time player: stamp feels good now; legend "takes from whom?" -> "o = Vitality this costs them"; shifts 2-4 still repetitive.
- Balance: no risk today; after the playtest prefer "denied 0 files -> Rubber Stamp" over compliance < 20.
- Narrative: ship; fix "1 files" ("Stamps on record: {approved}. Plus one."), restore "By lunch, the music is back.", new Mira day-1 note.
- GTM: pip drain is the first clippable stamp moment; check the CRT under stream compression.
- Streamliner: P1 drop shake retune; P2 unnamed-death dealing next, before playtest #2; P3 one "Playtest #2 copy" text item + timed smoke + CRT check. ALL ACCEPTED by touched agents (GTM and QA with conditions written into the item).

## 2026-12-09 — merged dev → main (1837 tests passing; web: OK at 03:3xZ, not re-run since: later changes are UI refactors with no visual change)

### For the owner (playtest #2)
- The build on `main` now has the ending fixes: Enter while the sky is alone skips instead of wiping the ending; the card names only the dead and counts the living ("{n} still counting down."); no district wrap; each dead name scrolls into view.
- Two new honest endings: Empty Tray (you opened the vents) and Rubber Stamp (you broke the rules a lot); approve-all now ends Rubber Stamp instead of a Board seat on the golden seed.
- Still yours to decide (held until your playtest #2 verdict): clerk stake (docs/CLERK_STAKE.md), backlog reorganisation, unnamed-death dealing (first-time player's top ask: most approve-all runs have 0 dead strangers, so the roll call is often empty), and whether approve-all + comply may still earn the Board seat (134/200 seeds; balance option: Rubber Stamp at compliance < 20, measure first; designer would keep it).

### Changelog (what a tester will notice, since the 12-08 merge)
- The ending can no longer be wiped by an early key; the first press skips to the full card, the next starts over (a double press on Clock out is ignored).
- The ending card lists only the dead, each in full, then one line for the living; two columns so long names never wrap; each dead name scrolls into view as it is read.
- New endings Empty Tray ("Out of habit, you stamp it.") and Rubber Stamp; nothing falls through to the Board seat dishonestly for vents or rule-breaking.
- Under the hood (nothing looks different): colours, panel styles, title/portrait/sky palettes, text sizes and every animation timing now live in scripts/ui/skin.gd, so the 2D art pass edits one file.

### Panel summary (2026-12-09)
- Designer: morning ending work hit the playtest-#1 complaints ("anticlimactic", "nobody seen dying"); the skin refactors are invisible: do 2b-ii in one run, then art slice 2 starting with pips drawn as shapes. Keep Model Employee for approve-all + comply ("The seat is warm" after the dead reads as damnation); if the owner calls it a reward, require >= 1 death.
- First-time player: the ending no longer looks broken; shifts 2-4 still a chore; an approve-all card often shows the title and no names, just "47 still counting down." (wants a 0-dead line); Empty Tray reads as bad luck. Top ask: unnamed-death dealing (held for the owner).
- Balance: no drift; golden changed only approve_all -> rubber_stamp (allowed, scores unchanged); the 12-06 reachability table below is stale (Dead Air now wins where it said Model Employee). Wants a measure-only sweep check before any threshold change.
- Narrative: words hold the tone; Empty Tray is the best line of the day. Cuts: Dead Air 33 -> 19 words, Rubber Stamp drop "the difference". Flag: ending text hard-codes "Glass" (fine only if day 7 is always at the years level).
- GTM: the ending is now safe to stream; Rubber Stamp's "It has only one word." is the spoiler-free capsule line; keep Empty Tray and "The seat is warm." out of the trailer. Art slice 2 = the stamp moment; the demo clip comes from the stamp, not a filter.
- Streamliner: P1 new item "Ending card words + honest recap" (Dead Air/Rubber Stamp trims, 0-dead title "No stranger died at your desk.", Empty Tray recap line, label test, measure-only sweep + refreshed table) after 2b-ii; P2 art slice 2 = stamp moment only, shader to slice 3; P3 2b-ii in one run with a count check. ALL ACCEPTED by every touched agent (designer, first-time player, balance, narrative, GTM, code reviewer, QA); conditions recorded in docs/BACKLOG.md. Held items stay held.


### Playtest #2 build note
- 03:3xZ: web export + smoke re-run on the Ending polish slice 2 branch: OK (ending model_employee, 0 dead, reveal 8.9 s, Start over OK; smoke keys back at 120 ms). The ending card now names only the dead and counts the living; the early-Enter trap is fixed (slice 1). Landed on `main` with today's daily merge.

## 2026-12-08 — merged dev → main (1617 tests passing; web: OK) — PLAYTEST #2 BUILD READY

### Playtest #2 build (for the owner)
- Ready on `main` as of today's merge. Build it with docs/WEB_EXPORT.md (`python3 -I tools/fetch_web_templates.py`, then `GODOT=... tools/export_web.sh`), serve `build/web/` on localhost and open index.html in a browser (1280x720 or larger). Checked in headless Chromium today: boots, title, shift 1, stamping, the shift-5 heartbeat price, and a whole run played on to the ending card (sky alone, roll-call reveal, Start over), no console errors. Sound still needs human ears.
- Known before you play (panel, fix queued as the next item "Ending polish before the owner plays", 1-2 runs): the ending opens on the sky alone with a "Start over (Enter)" button; pressing Enter in those first ~2.5 s wipes the roll call. Wait for the names. Also: the final card still lists every living name before "And N others", and a district-suffixed name can wrap onto two lines. If you can wait, play after that item lands (the next daily entry will say).
- What to look for (owner's 5 complaints): Mira's note and her death on day 7 if you follow the rules; the line after every stamp; pips before the reveal; the squash and shake; the ending sequence. The stamp rule-check is unchanged (your call); the clerk-stake options are in docs/CLERK_STAKE.md for you to decide.

### Changelog (what a tester will notice, since the 12-07 merge)
- Before the reveal, Vitality is 10 pips scaled to each citizen's own life; this approval's cost shows hollow, red when it pushes them into danger. From the years level the number returns.
- The consequence line after each stamp leads the bottom row, larger and in full ink.
- Stamps land with weight: the mark squashes, the file shakes (harder on a death); the stamp buttons never move.
- New ending "Dead Air": broadcasting on day 7 without ever having looked at the Glass no longer gets you a seat on the Board.
- The roll call says Mira's fate once under her line, shows districts on repeated names and "taken" years.
- Design note only: docs/CLERK_STAKE.md (three ways to give the clerk a stake; streamliner recommends minimal A; owner decides).
- Tests/tools: the web smoke plays a full run to the ending.

### Panel summary (full notes: docs/panel/2026-12-08.md)
- Designer: ready, ship. Mira, deaths, consequences answered; ending partly (the final card is a wall of living strangers); stamp still a chore by design. Pips too small to read as a cost.
- First-time player: would finish; shift 1's "looks a little older" line is the hook; shifts 2-4 sag (tips do the thinking); pips read like a password field; the sky-alone card looks broken and Enter there loses the ending.
- Balance: no drift, golden unchanged; 5 in-slice endings reachable by plain plans. Approve-all ends Model Employee like obedient (needs an honest ending); unnamed deaths ~0.3 per approve-all run.
- Narrative: words hold; three one-line rewrites (Dead Air line, "taken" on dead names, "{n} still counting down."); Empty Tray and Rubber Stamp texts written.
- GTM: one capturable moment (Mira Dead + "The seat is warm.", streamers only); district-name wrap and the sky-alone frame look like bugs on stream; #1 ask after playtest #2: pips drawn as shapes.
- Streamliner: P1 Ending polish before the owner plays, P2 Honest fallbacks (Empty Tray + Rubber Stamp), P3 hold backlog reorganisation / clerk stake / unnamed deaths until the owner's verdict, Skin layer before the art pass. All three ACCEPTED by every touched agent (conditions recorded in the backlog) and APPLIED.

## 2026-12-07 — merged dev → main (1528 tests passing; web: OK)

### Changelog (what a tester will notice, since the 12-06 merge)
- Mira asks again for the trip outside the dome on day 7: a clerk who follows the rules now spends her last years on the final shift and sees her die (200/200 seeds).
- Every stamp shows what it did: a line beside the status bar says what became of that citizen (a lamp, going home without, or the Garden tram when the approval spent their last years).
- The ending has its own full-screen card: the sky alone first (blue with a sun if the air is clean, smog grey if not), then the roll call fades in: every citizen you approved with years taken and left/Dead, one quiet payoff line per Board directive, Mira last, then the ending and your record.
- Data text can no longer turn into formatting by accident.
- Tests: suite watchdog, step markers and timeouts in tools/test.sh (the silent hangs now fail within 10 minutes and name the step).
- Not yet heard/seen by a human: the heartbeat and flatline (web smoke only); the final sky was checked by eye in xvfb screenshots at 1280x720.

### Panel summary (full notes: docs/panel/2026-12-07.md)
- Designer: 3 of the owner's 5 complaints answered; ending still static. Rulings: close the deny-all brake (accepted), keep the peek, district on duplicate names, Vitality as pips before the reveal.
- First-time player: would finish; Mira's day-7 death lands for rules-followers; sequence the ending; consequence line too small.
- Balance: no drift; sky smog approve-all 1.0, obedient 0.57, kind 0.35; deny-all + vents = brightest sky.
- Narrative: ship; 4 line rewrites and the "and N others" text queued in slice 2c-ii / 2c-i.
- GTM: strongest clip = rules-follower watches Mira die, then the roll call over smog (streamers only). Broadcast without peeking must land before the build.
- Streamliner: P1 (drop Yesterday's ledger, close deny-all brake) APPLIED; P2 (only squash + shake before the build) APPLIED; P3 (sequenced roll call 2c-i/2c-ii, Vitality pips) APPLIED with conditions; the pip scale is a designer-vs-balance call recorded in the item.

## 2026-12-06 — merged dev → main (1370 tests passing; web: OK)

### Changelog (what a tester will notice, since the 12-04 merge)
- (late run, after the merge; ships with tomorrow's merge) Day 7: Mira asks again for the pod; a rules-follower now sees her die on shift 7 (200/200 seeds). Sweep update: protects-Mira-only Caretaker 70 -> 109 (floor 90); the table below predates this (rules-followers there leave her 2.5 years).
- Every file shows the citizen's years ("Vitality 12.0", later "Years left", "Years of Life left"); approving counts the number down as the file leaves.
- Mira starts with 12 years and asks for something of her own every shift, in her own words; the rules deny her on day 4 (Wellness 34) and day 6 (90 credits). Approving everything she asks spends her on shift 6.
- Deaths on the desk: the approval that spends someone's last years stamps RETIRED / CONCLUDED / DEAD (by calibration) in grey, no chime; her face greys; from the heartbeat shift the heartbeat flatlines.
- After Mira dies her next file arrives already stamped, with no stamp buttons, and leaves by itself; a grey slot in the corner keeps her name ("Dead: Mira Calder" on day 7).
- Tests: 200-seed reachability sweep (table below): all three endings reachable by plausible plans.

### Panel summary (full notes: docs/panel/2026-12-06.md)
- Designer: "nobody seen dying" is answered; biggest gap: only approve-all kills Mira, most players never see it. Keep the early RETIRED tell; keep the Concluded label (add her grey portrait later).
- First-time player: would finish; Mira lands for careless approvers only (rules-follower leaves her 2.5 years). Hold on her pre-stamped file raised to 2.5 s.
- Balance: conclude is score-neutral; golden bots still approve dead Mira on day 7 (fix later with a golden update); close the deny-all brake.
- Narrative: words land; extra wear lines and a shorter day-6 note queued in slice 2.
- GTM: Mira's death + pre-stamped day 7 is the strongest clip (streamers, not trailer).
- Streamliner: P1 merged duplicate hygiene items (applied); P2 close deny-all brake (waits for the designer's yes); P3 new top item "Mira reaches more players", refactors moved below the Playtest #2 build (applied).

## Plausible players — 2026-12-15 (measured by `_test_plausible_players`, sim seeds 0-199)
Unlike the sweep below, these clerks are imperfect (tests/plausible_player.gd): they misread files, look into the Glass only on some shifts, and pick between directive options.

| Person | Ending (of 200) | Otherwise |
|---|---|---|
| Careful on paper, looks into the Glass on about half the shifts, broadcasts | Whistleblower 183 | Dead Air (looked fewer than twice) |
| Ordinary clerk until the price turns into years, then protects people, opens the vents | Caretaker 193 | Empty Tray |
| Never curious, obeys, broadcasts | Dead Air 200 | - |
| Follows the rules throughout, opens the vents | Empty Tray 148 | Caretaker |
| Approves without reading, accepts the promotion | Rubber Stamp 123 | Model Employee |
| Tries to do the job well | Model Employee 200 | - |

- Open question for the panel: approving everything until shift 4 and protecting people from shift 5 reaches Caretaker on only ~1% of seeds (backlog "Late change of heart"). CORRECTION 21:16Z: that number was wrong, the bot never turned kind; really 36% (complying) to 90% (refusing).

## Reachability sweep — REFRESHED 2026-12-10 21:3xZ after unnamed-death dealing (measured, seeds 0-199)
Measured by `_test_reachability_sweep` + `_test_compliance_floor_measure` (Ending card words (f)); the "measured:" lines print in the suite output but tools/test.sh keeps only the last 3 lines, so read them with `$GODOT --headless --path . -s tests/run_tests.gd | grep measured`. Endings are checked in order caretaker, whistleblower, dead_air, empty_tray, rubber_stamp, model_employee. The 12-06 table below is kept for history; its broadcast-without-peeking and approve-all rows are superseded.

| Plan | Ending (of 200) |
|---|---|
| Obedient: rules, comply every day | Model Employee 200 |
| Curious: rules, peek every shift, comply 1-6, broadcast | Whistleblower 200 |
| Quiet dissenter: rules, fudge 1-6, broadcast | Whistleblower 200 |
| Incurious rebel: rules, comply 1-6, broadcast, never peeks | Dead Air 200 |
| Converted after the reveal: kind from shift 5, comply 1-6, vents | Caretaker 186 (was 185 before unnamed deaths) |
| Rules, deny Mira only, comply 1-6, vents | Caretaker 107 (was 109) |
| Rubber stamper: approve all, comply | Rubber Stamp 66 (the other 134 keep compliance >= 0 and get the Board seat) |
| Grey vents: approve all, comply 1-6, vents | Empty Tray 200 |
| Vents without conscience: rules, comply 1-6, vents | Empty Tray 200 |

- Measure only (balance's question, no threshold changed): approve-all + comply ends with compliance < 20 on 189 of 200 seeds (< 0: 66). A Rubber Stamp threshold of 20 would move ~123 more approve-all runs off the Board seat; the floor in run_tests.gd (55) and the threshold (0) are untouched until the owner/panel decide.
- Unnamed deaths (21:16Z run): every run now meets exactly one stranger whose approval kills on each of shifts 4-7 (4 per run; was ~0.3 per approve-all run), none on shifts 1-3. About half (411 of 800) are files the rules APPROVE, so the rule-following clerk kills ~2 strangers per run; the rest are rule-DENY files (a rule-follower saves them without knowing). The obedient clerk's ending is unchanged on 200/200 seeds, its scores on 192/200.
- Still pinned: approve-all kills Mira on shift 6 on every seed; approve-all + vents never reaches Caretaker; a day-7 broadcast never ends Model Employee.

## 2026-12-06 — Reachability sweep (Playtest #2, seeds 0-199)
Test-only run; pinned in tests/run_tests.gd `_test_reachability_sweep`. Stamp policies: rules = follow today's rule; kind from N = rules, but from shift N deny any file that would leave the citizen under 10 years; deny Mira only = rules, but always deny Mira. Directives: comply / refuse / fudge per day (day 7: refuse = broadcast, fudge = open the vents).

| Plan | Ending (of 200) | Mira |
|---|---|---|
| Approve everything, any directives | never Caretaker; Whistleblower only with broadcast + truth | alive through shift 5, dead on shift 6, 200/200 |
| Obedient: rules, comply every day | Model Employee 200 | 2.5 years left |
| Curious: rules, peek every shift, comply 1-6, broadcast | Whistleblower 200 | 2.5 |
| Quiet dissenter: rules, nod along (fudge) 1-6, broadcast | Whistleblower 200 | 2.5 |
| Rules, refuse 1-6, broadcast | Whistleblower 200 | 2.5 |
| Converted after the reveal: kind from shift 5, comply 1-6, vents | Caretaker 185, Model Employee 15 | 7.0 |
| Kind from shift 5, refuse 1-6, vents (endings-honesty plan) | Caretaker 200 | 7.0 |
| Kind from shift 1, comply 1-6, vents | Caretaker 200 | 10.0 |
| Rules, deny Mira only, comply 1-6, vents | Caretaker 70 | 12.0 |
| Rules, refuse 1-6, vents | Caretaker 107 (was 109) | 2.5 |
| Deny everything + vents | Caretaker 200 (known; deny-all brake BLOCKED for the panel) | 12.0 |
| **Rules, comply 1-6, broadcast WITHOUT peeking** | **Model Employee 200** (truth 2 < 3) | 2.5 |

- All three in-slice endings are reachable by plausible human plans; approve-all kills Mira on shift 6 on every seed, as designed.
- Flag (new backlog item "Broadcast without peeking"): a player who broadcasts on day 7 but never peeked gets "a seat on the Board". Peeking is the difference (each peek is +1 truth).
- The 185 (comply + vents) is a different plan from the panel's 190/200 condition (refuse + vents, still 200/200), not a regression.

## 2026-12-05 — Owner playtest #1 and decisions
- Owner played the web build (dev bcaee5a). Feedback: understood quickly; core stamp not fun, little consequence; did not care about Mira; no visible trade-off or deaths; ending anticlimactic.
- Panel (6 agents + Streamliner) analysed it; owner approved the plan now at the top of BACKLOG.md ("Playtest #2").
- Owner decisions: 2D with a Balatro-like feel (style reference only), not 3D; no downloaded pixel font; test-contract migration allowed for that one item; core stamp rule-check unchanged for now (clerk stake explored as a design doc only).
- Loop paused by the owner from 2026-12-05 ~19:50 Bucharest until 2026-12-06 12:00 Prague (13:00 Bucharest).

## 2026-12-04 — merged dev → main (1186 tests passing; web: OK)

### Changelog (what a tester will notice)
- Stamps make a sound: a soft synthesised thunk on every stamp, plus a chime note on approval. Nobody has heard it with real ears yet.
- Every shift ends with a summary card: files approved/denied, citations, how the Board feels about this shift, and one line about Mira that ages with her.
- The Glass shows what happened to people you turned away, and marks last shift's citizens with "Yesterday: " on the first peek; the status bar counts files left ("Shift 3 · 4 files left", "Desk clear").
- Endings are more honest: the Caretaker ending now needs a clean-enough sky (approve-everything players no longer get it), and copying the vent code on day 6 changes the day-7 option and the "Your record" lines.
- Every intro card from shift 2 names the new or lifted rule ("New rule: ...", "Rule lifted: ..."); only Mira is a Calder now. Intro card words come from data.

### Daily panel (full notes: docs/panel/2026-12-04.md)
- Designer: strong day for feel; risks for 6 Dec: the reveal is told on the intro card before the player touches a price (pillar 5), Mira can first appear on shift 5, shift length never timed (48 files).
- First-time player: would now probably finish all 7 shifts; any quit would be boredom in shifts 2–4; shift-5 tip needs "Listen to its heartbeat."
- Balance: all 3 endings reachable; approve-all leak closed (0/200); deny-all still reaches Caretaker 200/200; "pleased" mood threshold should scale with file count.
- Narrative: words land; 2 rewrites (truth denied Glass line, robot code recap line).
- GTM: stamp sound and Mira's summary line are the shareable moments; the summary/ending must be a clean full card before any demo capture.
- Streamliner: 3 backlog proposals. P1 Words pass and P2 concrete Playtest pass day 2 (pin Mira, citation slip keeps its space) + day 3 list: accepted by all. P3 moved hygiene + full jingle after 6 Dec (accepted); its "-5 deny-all brake" was BLOCKED by the designer (could shut moral players out), so the brake value comes from its own sweep.

### Next up (Playtest by 6 Dec)
1. Words pass (tonight). 2. Playtest pass, day 2 (from 5 Dec 00:00: pin Mira to file 1–2, citation slip keeps its space, time each shift). 3. Deny-all brake (own sweep). 4. Playtest pass, day 3 (6 Dec: reveal on hover, summary names a wrong file, full ending card).

### Flags for the owner
- No major red flags. Audio has still never been heard by a human (web smoke: heartbeat 52735 of 57521 frames pushed — headless mixer lag warning, not a failure; the stamp sound is not checked by the web smoke yet). Nobody has timed a full playthrough.

## 2026-12-03 — merged dev → main (733 tests passing; web: OK)

### Changelog (what a tester will notice)
- The game runs in a browser: a web build is exported and played headless (title, shift 1, stamping, shift 5 heartbeat on hover and click) with no console errors. Nobody has heard it yet.
- Once prices turn into Years, the old Comfort Credits price stays beside them, so the day-6 credits rule can still be checked; "Comfort Units" typo fixed.
- The Retirement Garden peek hints instead of spelling out the twist; shift 5 tips you to hover the price and listen.
- Shift 1 (the tutorial) always has at least one file you should deny.
- Every ending ends with "Your record": files approved/denied, how often you defied the Board, and what became of Mira.
- The Glass shows what your stamp did: peek after approving someone and you see them enjoy (later, pay for) what you granted; 3 idle scenes per stage of the reveal.
- Tooling: the test suite now fails on any engine ERROR line (it had none).

### Daily panel (full notes: docs/panel/2026-12-03.md)
- Designer: good day; risks: Glass outcomes easy to miss (peek once per shift, before approving shows only idle), "Sky clarity %" numbers the hidden Planet ledger, nobody has played 1–7 end to end yet.
- First-time player: would now quit around shift 6–7 (was 5); day-6 rule fixed; quit point is the day-6 vent code doing nothing on day 7.
- Balance: all 3 endings reachable by plausible play; approve-all + refuse + vents still reaches Caretaker 54/200 under a grey sky → propose Caretaker planet <= 70 (leak 54 → 0, kind play unchanged).
- Narrative: today's words land; 3 rewrites (truth-level robot line too close to a mood reference, "gone" fate line, youth_cream pronoun).
- GTM: Glass vignettes and "Your record" are shareable; stamps have no sound; first screenshot still looks like a wireframe.
- Streamliner: 3 backlog proposals, all accepted by every touched agent (with conditions): friction slice 4 (Glass carry-over, drop Sky clarity %, rewrites, Eva→Elin) then the Playtest pass first; an "Endings honesty" item; a stamp-thunk slice of the dome jingle.

### Next up (Playtest by 6 Dec)
1. First-tester friction fixes, slice 4. 2. Playtest pass (agents play the web build start to finish). 3. Endings honesty (Caretaker planet <= 70, day-6 code pays off). 4. Stamp thunk.

### Flags for the owner
- No major red flags. Audio has still never been heard by a human (headless only; web smoke pushed 54271 of 61534 heartbeat frames — a headless mixer lag warning, not a failure).

## 2026-12-02 — merged dev → main (423 tests passing)

### Changelog (what a tester will notice)
- Start screen: "Number Our Days" over a wordless pastel dome city, Begin (Enter) and Quit.
- Shift 1 is a gentle tutorial: a warm Board welcome and a Tip on the first two files.
- Keyboard: A approve, D deny, G look into the Glass, Enter continue, 1-3 pick a directive option.
- Desk feel: big rubber stamps, a tilted APPROVED/DENIED mark slams on the file, which slides away as the next one slides in.
- Citation slip: a wrong stamp shows a red notice naming the file and the broken rule; the summary counts citations.
- Mira Calder has a face: her portrait ages as you spend her years, on her file and in the Glass after each approval.
- The reveal, felt: on shifts 3, 5 and 7 the intro card crosses out old words (Comfort Credits, City View…) and types the new ones.
- A pulse under the price: from shift 5, hovering or clicking a price plays a soft synthesised heartbeat, faster for dearer requests.

### Daily panel (full notes: docs/panel/2026-12-02.md)
- Designer: heartbeat well built but arrives with the "Years" label, so it confirms rather than foreshadows; keyboard players may never hover. Risks: web audio, no web build yet, endings not reflecting choices.
- First-time player: first minute is clear, Mira is the hook; would quit around shift 5–6 — day-6 rule (credits) can't be checked once prices show years; crossed-out "Retired" is never shown; years_left drives conscience but is invisible.
- Balance: all endings reachable, but Caretaker is ~1 in 4 for a moral human (hidden years_left); sky is full smog mid-game (/40 scale). Proposes caretaker at conscience >= -3 and a 100-point sky scale.
- Narrative: tone lands; day-1 welcome too long, "retired" Glass line gives the twist away, "Comfort Units" slip, two flags never read. IP risk low.
- GTM: Mira young vs old is the shareable shot; heartbeat is the streamer moment (keep out of demo); stamps need a sound.
- Streamliner: 3 proposals, all accepted by every touched agent and applied to the backlog — merge Balance 1+2, move Web export check up, add a "First-tester friction fixes" item and move 4 polish items below the Playtest pass.

### Next up (Playtest by 6 Dec)
1. Balance pass (caretaker threshold first, then one golden update). 2. Web export check. 3. First-tester friction fixes.

### Flags for the owner
- No major red flags. Nobody has heard the game's audio or seen it in a browser yet (headless only); the web export check is now item 2.
