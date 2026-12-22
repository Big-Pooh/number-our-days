# Direction B — "The Desk Remembers" (owner-chosen 2026-12-22)

Owner, 2026-12-22, after seeing the current build: "I like B. My core gameplay philosophy is tension plus morality plus thrill of the game. Make the player feel alive taking these decisions."

This file sets the direction. docs/DESIGN.md stays the source of truth for the pillars, the IP rule and art; where they differ on the **loop**, this file wins once the owner starts the build (see "Status").

## Status
- Direction chosen by the owner. **Building waits for the owner's go-ahead** on two things he froze or held: (1) the stamp rule-check freeze ("explore, don't change yet"), (2) the playtest #2 hold. The build loop must not start Milestone B1 until the owner says so in chat or in the scheduled task's prompt.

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
- **B1 "Feel alive" (one shift, the core test).** Commission onto your clock, a visible clock and audible heartbeat, auto-approve timer, tips only on the first 2 files, 2-3 consenting citizens, big aging portrait. Gate: the owner plays one shift and says whether the stamp now feels tense. **If not, stop and rethink before B2.**
- **B2 Risk.** The forged stamp, audits, the Glass as a gamble, close-call dealing.
- **B3 The run.** A 5-shift week, clerk death ends the run, Start over = next clerk.
- **B4 The desk remembers.** Save between runs (user://, never in the repo): memorial wall, drawer notes, scratches, the cross-run truth track.
- **B5 Breadth.** Trait-based citizens, request pool to 25+, directive pool, Mira's family.
- **B6 The deeper layers + the real ending.**

## What this changes (needs the owner's yes)
- The stamp rule-check and the score per verdict (owner freeze).
- Shift count and length, so the golden replay and the reachability numbers change (golden updates logged per item).
- Protected tests that pin today's loop must be migrated, never weakened in intent (as the Test contract item allowed).
