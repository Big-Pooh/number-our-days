# Direction B — "The Desk Remembers" (owner-chosen 2026-12-22)

Owner, 2026-12-22, after seeing the current build: "I like B. My core gameplay philosophy is tension plus morality plus thrill of the game. Make the player feel alive taking these decisions."

This file sets the direction. docs/DESIGN.md stays the source of truth for the pillars, the IP rule and art; where they differ on the **loop**, this file wins once the owner starts the build (see "Status").

## Status
- **GO (owner, 2026-12-22, in chat): "Remove all blockage, full permission to go ahead."** The stamp rule-check freeze and the playtest #2 hold are lifted. The loop builds the "Direction B" milestone in docs/BACKLOG.md top-down. Golden updates and migrating protected checks are allowed for Direction B items when the item says so (log each; never weaken a check's intent).
- The owner cannot playtest: every gate below is a **simulated playtest** (first-time-player on the exported web build + panel), always labelled simulated.

## The test for every feature
Each feature must raise at least one of these, and lower none:
1. **Tension** — something is at stake *for the player*, and they decide under pressure or uncertainty.
2. **Morality** — no option is simply right. Both stamps hurt someone, the player included.
3. **Thrill** — risk you chose, a close call, a reveal you caused, a stamp that lands with weight.
"Feel alive" = the player's own life is on the desk too, and they can hear it.

## Diagnosis of today's build (why B)
- The stamp is a lookup: one document, 1-3 rules, and a tip that gives the answer. No clock, no cost to the clerk.
- The twist is easy to guess (title, "Vitality" dots on shift 1) and paid off late (shift 5, ~20 min).
- The clerk has nothing to lose (the clerk stake is design-only, docs/CLERK_STAKE.md).
- A second run is the same story: 7 request types, fixed directives, fixed Mira, nothing carries over between runs.

## The core change: your life is on the desk too
1. **Commission (from docs/CLERK_STAKE.md option A, made central).** An APPROVE moves the citizen's years to the Board, and the Board pays the clerk a cut of them onto **your clock**. A DENY pays nothing. Your clock also drains on its own each shift. So you stay alive by approving, and every DENY is a small sacrifice. Before the reveal it shows as credits ("+3 CC"). At the reveal your own receipts change label: *you have been living on them.*
2. **Your heartbeat is audible.** Your clock drives the music's tempo and a heartbeat you hear all the time. Low clock = fast, loud heart, the screen edges dim. At 0 you are "concluded" at your desk and the run ends (the planned Empty Desk ending).
3. **Inaction is an approval.** Files arrive on a slow conveyor. A file left past its time stamps itself APPROVED ("Paradise takes care of the rest"). Hesitation has a price, and freezing up is a moral choice too.
4. **Consent.** Some citizens *know* and ask anyway ("It's my life. Let me spend it on the sea."). Denying them is safe for your conscience score but takes away their choice. Rules no longer line up with kindness.
5. **The forged stamp (thrill).** A third stamp, hidden in a drawer: it looks like APPROVE to the Board but moves no years. It saves the citizen and pays you nothing. Each use raises the **audit risk**. An audit pulls a random earlier file. A caught forgery costs years off your clock, live, on screen.
6. **The Glass as a gamble.** A look costs your own clock and shows one file's real years left, or what a stamp actually did. Pay to know, or stamp blind.
7. **Close calls.** The sim deals citizens near the edge. Approving someone at 0.6 years who pays 0.5 survives *just*; the desk shows it (heartbeat stutters, then holds). The thrill is earned, never random punishment.

## Two masters: the Board and the Unstamped (owner, 2026-12-22)
Owner: "depending on your choices being pro resistance and attending their secret meets which give you a power, or being a Board slave which makes the game easier but resistance interferes."

**Neither side is good.** The Board sells comfort that kills slowly. The Unstamped save some people by spending others. Every faction choice must cost the player something they care about.

### Three hidden tracks (shown as desk objects, never as bars)
- **Board Favor** (0-10): directives complied, quota met, notes reported, the Board's evening reviews attended. Shown as commendation pins on your lapel.
- **Unstamped Trust** (0-10): secret meets attended, marked files denied or forged, reports burned, messages carried. Shown as a chalk mark under the desk, a thread on your wrist.
- **Suspicion** (0-10): how closely the Board watches you. Rises with meets, forgeries and refused directives. Drives audit odds. Shown as the inspector's chair moving closer to your desk.

### Where do you go tonight? (after every shift, one card, 15 s or less)
- **The Board's evening review:** +Favor, a perk at thresholds; you watch something you can't unsee (-conscience), and the Unstamped notice (-Trust).
- **The Unstamped meet** (the place is hidden in a file that day: a coded note, a district number, a drawing): +Trust, a power at thresholds; it costs clock (no sleep) and +Suspicion. A missed clue = you can't find the meet.
- **Home:** recover some clock. Nobody notices you. Every night at home is a night someone else decided for you.

### Board perks: the easier path ("Board slave")
- **Fast-track:** files that clearly match a rule stamp themselves correctly.
- **Longer timer** on the conveyor.
- **Commission bonus:** a bigger cut of every approval.
- **Audit pass:** one free audit a week.
- **The official Glass:** free looks, but it shows the Board's version, and sometimes it lies (pillar 4).
Cost: directives escalate (raise the quota, approve a child's request, report a named citizen), and **the Unstamped interfere**:
- notes inside files ("She's one of ours. Deny her.");
- sabotaged files: the ID doesn't match the file (a mistake costs you at audit);
- a blackout: the lamp dies and you read by the glow of your own heartbeat;
- a stolen commission: one approval pays your cut to them;
- the Glass hijacked to show the faces of everyone you approved;
- at high Favor, an agent sits across your desk as a citizen. A tense confrontation, not a cutscene.

### Unstamped powers: the harder, stronger path
- **The forged stamp:** looks like APPROVE to the Board, moves no years (raises Suspicion).
- **Whisper:** see one file's true years left, before the reveal. The player earns the reveal (pillar 5).
- **Jam:** stop the conveyor for 10 s, once a shift.
- **Warn:** slip a note so a citizen withdraws the request. No stamp, no cost, but it is noticed.
- **Tap the Glass:** an extra look, true view.
Cost: Suspicion rises and **the Board interferes**: more audits; a plant (a citizen who offers to join; forge their file and you are caught); an inspector shift (an inspector sits beside you, every stamp is watched, the timer runs faster); your commission cut.
**The grey missions:** the Unstamped ask for things a good person wouldn't do: approve a Board informer's request that will kill him; deny an old man's last wish because his years "keep our people alive". Late reveal: the Unstamped trade years too.

### Double agent (the thrill path)
High Favor and high Trust at once: the biggest payoff and the biggest risk. Both sides test you. On the last shift you must betray one of them.

### New endings (on top of the six)
- **Board Seat:** high Favor. The seat is warm.
- **The Uprising:** high Trust + the vents opened.
- **Double Agent:** both high; whoever you betray decides the epilogue.
- **Disappeared:** Suspicion at 10. You are concluded by the Board, and the next clerk finds your desk.

### Across runs
The Unstamped remember clerks who helped (the next clerk starts with a contact and a meet password in the drawer). The Board remembers traitors (the next clerk starts with Suspicion 2, and the inspector's chair is already closer).

## The roguelite layer: why you come back
- **A run is one clerk's week** (target 5 shifts, about 4 minutes each, 20-25 minutes). It ends at the end of the week, or at your death.
- **The next clerk inherits the desk.** It keeps:
  - **Memorial wall.** Names of the dead from earlier runs, pinned above the desk.
  - **Drawer notes.** Short notes "from the last clerk", generated from that run's choices ("Don't trust the Glass on Thursdays." "I forged 4. They caught the 5th.").
  - **Scratches.** Once a clerk has seen the reveal, later clerks find "CREDITS = YEARS" carved into the desk, so run 2 starts with the exchange rate known, and new layers take over the mystery.
- **Truth persists across runs.** It opens deeper layers in order: the sealed room, who the Board is, what is outside the dome, what the robot is planting. The real ending only opens after several clerks.
- **Endings per run stay** (the six of today), and become chapters of the bigger story.
- **Variety per run.** Citizens are dealt from traits (age, family, consent, wellness, years, district) and a request pool grown from 7 to at least 25. Directives are drawn from a larger pool. Mira stays the recurring face (later clerks meet her family).
- **Not a score chase.** No points, no multipliers, no shop of power-ups. Unlocks are *knowledge and tools* (a magnifier, the forged stamp, a contact behind the Glass), never stats.

## Feel (the thrill must be felt)
Style reference only: a Balatro-like FEEL (never its font, frames, layouts, assets or name). No 3D, no downloaded fonts.
- The stamp slams: short hit-pause, screen shake scaled to the years moved, ink spread.
- On approval the face *ages on screen* (the portrait greys over a second) — the money shot; make the portrait big.
- Numbers tick, never jump: their years down, your clock up.
- Your heartbeat underneath everything; silence for a beat after a death.

## Build order (each milestone ends with something the owner can play)
- **B1 "Feel alive" (the core test).** Commission onto your clock, a visible clock and audible heartbeat, auto-approve timer, tips only on the first 2 files, consenting citizens, big aging portrait, stamp slam. Gate: a simulated playtest says the stamp now has stakes; if it reads as still a lookup, rethink before B2 and log why.
- **B2 Two masters.** The three tracks, the "where do you go tonight?" card, one Board perk (Fast-track), one Unstamped power (the forged stamp), Suspicion and audits.
- **B3 Interference and grey missions.** Notes in files, sabotaged files, blackout, plant, inspector shift, the grey missions, more perks and powers, close-call dealing, the Glass as a gamble.
- **B4 The run.** A 5-shift week, clerk death ends the run, Start over = next clerk; faction endings.
- **B5 The desk remembers.** Save between runs (user://, never in the repo): memorial wall, drawer notes, scratches, faction memory, the cross-run truth track.
- **B6 Breadth.** Trait-based citizens, request pool to 25+, directive pool, Mira's family.
- **B7 The deeper layers + the real ending** (who the Board is, that the Unstamped trade years too, what is outside the dome).

## What this changes (owner said yes, 2026-12-22)
- The stamp rule-check and the score per verdict (owner freeze).
- Shift count and length, so the golden replay and the reachability numbers change (golden updates logged per item).
- Protected tests that pin today's loop must be migrated, never weakened in intent (as the Test contract item allowed).

## Finished means (the loop's end point, written 2026-12-22)
Direction B is finished when all of these hold:
1. B1-B7 are ticked in docs/BACKLOG.md.
2. A headless test plays a 5-shift week to an ending card for every persona, and the web smoke (extended to play a full week) is OK; the clock, heartbeat, conveyor timer, consent files, the night choice, perks, powers, audits and interference are each reached in at least one tested run.
3. Every ending (the six of the old slice, the Empty Desk, Board Seat, The Uprising, Double Agent, Disappeared, and the B7 endings, named when B7 is split) is reached by at least one persona in tests/plausible_player.gd (incl. board_loyalist, unstamped, double_agent from B2.5) in the 200-seed sweep, and no single ending takes more than 60% of all persona x seed runs.
4. Cross-run memory works over 3 consecutive runs in tests (memorial wall, drawer notes, scratches, faction memory, truth track), and a fresh save starts clean.
5. The last simulated playtest (labelled simulated) reports no shift as "boring" or "a chore", and names at least one tense decision on every shift.
6. tools/test.sh is green, and no IP-rule breach (names, characters, designs, lines, Balatro's font or frames).
Then write a line starting "LOOP DONE" and recommend stopping the loop.
