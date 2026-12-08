# Clerk stake: exploration (design only, no code)

Backlog item "Clerk-stake exploration", 2026-12-08 run. **The owner decides after playtest #2.** Nothing here is built. The stamp rule-check stays unchanged, as the owner asked ("explore, don't change yet").

## The problem
Owner playtest #1: the core stamp is not fun and consequences feel small. Today the clerk has no stake in a stamp. The clerk does have a hidden score, `clock` (scripts/sim/shift_sim.gd: START_CLOCK 10). It drops by 1 at each shift end, by 1 per Glass peek, by 1 on d_quota fudge and d_rebalance fudge, and by 2 on both d_overtime comply and fudge, and it is clamped at 0. **No ending or UI reads it; only the golden replay pins its end value.** Golden end values are 1 (approve_all), 0 (kind_rebel) and 1 (obedient). A curious clerk who peeks every shift and works the overtime would reach -6 and gets clamped to 0. In practice the score is dead.

## The three options

| | (A) Paid per approval, buys own comforts with own years | (B) Daily approval quota vs lives | (C) No change |
|---|---|---|---|
| Stamp moment | Every APPROVE pays the clerk, so a DENY costs them something. A temptation without touching the rule-check | Each file becomes a count toward a target ("hesitation becomes maths") | Unchanged: "still stamping a spreadsheet" |
| Pillar 1 (lifespan hidden) | Holds if the clerk's wallet shows only as Comfort Credits until calibration "years" | Neutral | Holds |
| Pillar 5 (the reveal is done by the player) | Stronger: at "years" the clerk's own receipts relabel, so the player finds out "wait, I'm dying too" | Neutral | Unchanged |
| Mira | Can mirror her (your comforts beside her trip outside), and some of her requests could pay for yours | She becomes one more number toward the quota | Unchanged (owner: didn't care) |
| Endings | Gives Model Employee's "seat is warm" and the *planned* Empty Desk (clock at 0; BACKLOG, not in the slice) something behind them | Overlaps the existing d_quota directive | Clock stays filler |
| Balance | START_CLOCK must rise to at least 17 or the curious-clerk Whistleblower path clamps at 0. Needs a sink. Every golden clock value changes. Credits per approval reward approve-all on a second axis | Checked at end_shift, so decide() is untouched. Quota about 60%, -2 compliance, never the clock. Golden: only kind_rebel's compliance moves | None |
| Market read | Hook: "Every stamp pays you. Every comfort costs you." Streamer moment at calibration | Reads like the familiar border-checkpoint paperwork pattern (quota, salary, penalty): clone risk | Clean, but no new hook |
| Risks / tests | Clock hits 0 mid-run: a purchase must refuse to spend below 0 (or end the run on purpose via the planned Empty Desk); the offer must never block Clock out / Enter / the summary button; Start over resets wallet + objects; the day's object fixed in data, no rng; every in_slice ending reachable after the START_CLOCK change; roll call with 7 object lines passes the 1280x720 no-wrap check | A missed quota lowers compliance, so Model Employee can become unreachable for a strict player; interacts with the deny-all brake; obedient must miss 0/200 | Unhappy owner verdict stays |
| Cost | Medium: sim tick, one data file, desk objects, roll-call lines, golden update | Small: one end_shift check and a sweep check | Zero |

## Panel views (consulted this run, 2026-12-08)
- **Senior game designer:** A-lite. +1 credit per approval. One optional purchase at shift end from 3 items in a new data file, each costing clock and putting an object on the desk. Not B: it repeats d_quota and pushes approve-all. Not C. *Condition:* one purchase choice per shift taking 15 s or less, and the balance is never shown as years before calibration.
- **Game balance:** C for the stamp, plus a soft B: a quota checked at end_shift that costs compliance (60%, -2), never the clock. A only if START_CLOCK is 17 or more and there is a credit sink, because credits per approval reward approve-all. *Condition for B:* the obedient plan misses the quota 0/200 seeds, and every sweep floor holds (kind-from-5 Caretaker 170, Mira-only 90).
- **Narrative writer:** A, done small. Wordless desk objects are bought from the clock, and each owned object gets a roll-call line after Mira's ("Your lamp - 1 year."). B makes the clerk a forced worker, which lets the player off the hook, and it comes close to a hidden deny-penalty change to the rule-check. Sample lines: "Approved. A little plant arrives for your desk." / "The plant is thriving. Mira Calder paid two years for it." *Condition:* the price is labelled Comfort Credits until the "years" level.
- **First-time player:** A, but only if a "+N CC" tick shows on every APPROVE. A shop menu between shifts would not be connected to the stamp. B feels like homework and gets preachy. C loses me in shifts 2-4. *Would quit if* my wallet showed as years before the reveal.
- **GTM lead:** A. It has the hook and the streamer clip. B carries the clone read. *Condition:* no years number for the clerk before shift 4: not in the UI, the trailer or the store copy. The demo (shifts 1-3) shows credits only.
- **Streamliner (80/20, after reading the above):** recommends **minimal A**. The 20% that matters is the "I'm dying too" moment, built from three parts: (1) a visible "+N CC" tick on every APPROVE, (2) bought comforts that stay on the desk, (3) one roll-call line per owned object at the ending. Cut B entirely. Cut the 3-item shop: one take-it-or-leave-it object per shift. Objects cost clock only, so credits are flavour and give no second reason to approve everything. Raise START_CLOCK to 17 or more in the same change.

## Recommendation to put in front of the owner
**Minimal A**, as the streamliner framed it, with no change to the rule-check:
1. Each APPROVE shows a "+N Comfort Credits" tick in the clerk's wallet. This is flavour only: credits buy nothing directly.
2. At the end of each shift, one optional desk object (take it or leave it, 15 s or less) is paid from the clerk's hidden clock and stays on the desk. Labels follow calibration, so its price reads in years only from the "years" level on.
3. The ending roll call adds one line per owned object after Mira's, e.g. "Your lamp - 1 year."
4. START_CLOCK rises to 17 or more in the same change. This needs a golden update, a 200-seed sweep in which no strategy gains a free edge, and every existing floor holding.

**Recorded dissent**
- Balance: credits per approval still read as a reward for approving everything, and every golden clock value moves. Balance prefers C plus a soft end-of-shift quota on compliance.
- Designer: wants 3 choices per shift, because a single offer is only a yes/no.
- First-time player: will quit if the clerk's wallet shows years before the reveal. Every panelist except balance (who did not address it) shares this condition.

**If the owner picks C:** fix the d_overtime text anyway. Its prompt says overtime is "rewarded with Comfort Credits" and its payoff says "paid in credits", but comply actually costs the clerk 2 clock. Narrative's suggested line is "You worked the overtime. Two of your own years, paid back in credits." Under A, the current text becomes literally true.

**Not recommended:** B as a standing system (all panelists except balance). It could stay a one-shift directive moment, as d_quota already is.

## If chosen, the first slice
Sim + data only: `ShiftSim.wallet` (+N per APPROVE, display-only) and `data/desk_objects.json` (one object per day, fixed in data, no rng: id, clock cost); the +N amount and START_CLOCK become data tunables, not new literals. `ShiftSim.buy_object()` returns the object id and cost and refuses to take clock below 0; the sim returns numbers only and scripts/ui words them through the calibration years_label. Tests: the UI shows no years label for the clerk before "years"; Start over resets wallet and objects; every sweep floor and in_slice ending holds after the START_CLOCK change; golden update logged (only clock values should move). Minimal A would replace or merge the existing backlog item "Your clock: show it only as the music tempo..." (Milestone 2) so the two do not conflict. The desk objects and roll-call lines come in a second slice.
