# Number Our Days — design (source of truth)

Owner-approved plan: https://claude.ai/artifact/3vrwqcVeX9Y3BZEFikCFq6 . If this file and the plan disagree, ask in the PR and follow this file.

## One line
Your first job in paradise: approve citizens' comforts at the Comfort Bureau. Every stamp quietly spends their years and poisons the planet outside the dome.

## Pillars
1. **Lifespan is the currency, and nobody can see it.** Prices show as "Comfort Credits" until Calibration reveals the exchange rate in years. Never show a number labelled lifespan early.
2. **Pollution is the hidden ledger.** Approvals raise the Planet score; the Glass and the sky darken.
3. **Wordless first, words later.** Images, routines and sound before exposition (WALL-E as inspiration only).
4. **Reality you can't fully trust.** A faceless Board, a sealed room, one shift where the interface lies (Evangelion as inspiration only).
5. **The reveal is something the player does,** never a cutscene.

**IP rule:** WALL-E and Neon Genesis Evangelion are thematic inspiration ONLY. No characters, names, designs, logos, recognisable shots or quotes. Never mention either in game text or store copy.

## Core loop (one shift, ~5 minutes)
1. Shift intro: today's rules (DENY rules).
2. Files: each citizen file shows name, age, district, wellness and a comfort request with a price. Stamp APPROVE or DENY.
3. The Glass (optional, once per shift): look into the city. Costs your own clock, adds Truth.
4. Board directive: comply, refuse or fudge.
5. Shift summary. After shift 7: ending.

## Scores (hidden)
compliance, conscience, planet, clock (yours, starts at 10), truth. Flags from directives (e.g. vents_opened, broadcast).

## Calibration (the reveal)
Labels peel away by shift: none → retired ("Retired" becomes "Concluded") → years ("Comfort Credits" becomes "Years", Ambience becomes Heartbeat) → truth ("Years of Life", "Dead"). See data/calibration.json.

## Mira Calder (the named citizen)
Appears once every shift. Her years fall with each comfort you approve for her. She is the face of the currency.

## Endings
Day-7 slice, checked in this order: Caretaker (vents + conscience >= -3 + planet <= 70), Whistleblower (broadcast + truth >= 3), Dead Air (broadcast + truth < 3: the broadcast goes out, nobody can read it), The Empty Desk (the clerk's own clock at 0: it ends the run at once, on any shift), Empty Tray (vents opened otherwise: the robot has nothing left to plant), Rubber Stamp (compliance < 0), Model Employee (fallback: only a run that opened nothing, broadcast nothing and kept compliance >= 0 gets the Board seat). Later: Unification, Secret ending. Data: data/endings.json. Every in_slice ending must stay reachable (tested hourly).

## Sound (later milestones)
No rhythm mechanics. The soundtrack's tempo rises as lifespan is spent: the music is the only lifespan meter before the reveal. The dome jingle slowly becomes a heartbeat. Outside the dome: silence, wind, the robot's servo. One exception (Direction B1.2c): the clerk's own heartbeat goes on under the robot interlude.

## Art direction
No downloaded assets. Godot shapes, StyleBoxes, shaders and built-in fonts. Pastel paradise palette (cream #f4efe6, ink #2b2a33, pink #d9708f) that greys toward smog #6f6a5e as Planet rises.
