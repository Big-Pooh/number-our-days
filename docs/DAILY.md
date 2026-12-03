# Daily build log (newest day on top)

Written by the first build-loop run after 18:00 Europe/Bucharest, which merges a green `dev` into `main` (owner override 2026-12-02: no reviews, no PRs).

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
