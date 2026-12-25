# Balance notes for V2

Measured on 25 December 2026 in a simulator that plays by V1's own rules. "Matches" are computer against computer with equal commanders. "Fights" are equal money on open ground.

## ClawTanks decide the game
- 16 matches: ClawTanks dealt 77% of all damage by value and took 57% of the money spent on units.
- Fights for the same money, $1,200 to $14,400 a side: ClawTanks won 90 to 100% against infantry and 100% against Trikes. Five of them also beat ten Explorers and cleared four turrets with 58% of their value left.
- One side's ClawTank changed, 64 matches each (50% means no difference):

| Change | That side wins |
|---|---|
| Speed 5 to 7 (base to base 26 s to 19 s) | 61% |
| Speed 7, health 800 to 725 | 53% |
| Speed 7, health 600 | 16% |
| Speed 7, health 500 | 2% |
| Health 1,000 | 92% (63 matches) |
| Gun 20% slower | 19% |

So health matters far more than speed. Speed 7 with 725 health is close to an even trade. Limits must not go up before something beats ClawTanks.

## Vehicles are walls
- Five parked vehicles shut every road between the bases on maps 1 and 2, ten on map 3, three on map 4 (`samples/vehicle_walls.png`). Checked by sending a Trike across.
- Eight parked vehicles around a tile trap anything on the ground, soldiers too. Flyers get out. Gaps at the corners let units through.
- The computer commander does not use this: its fighters were blocked about 1% of the time.

## First numbers for new units
- Super-heavy: $3,000, 3,000 health, speed 3 (38 s base to base), 25 damage every 3 turns, range 250. Two narrowly beat five ClawTanks and cleared four turrets with about half their health left. It should not hit aircraft.
- Crystal Reaper with its original numbers loses to ClawTanks for the same money. With a laser instead of rockets it beats infantry and still loses to ClawTanks.
- MT-201 Driller: $100 every 13 s, so it pays for itself in about 6.5 minutes. A miner takes 5 to 6.
- Foot scout at speed 10: 11 s base to base, like a Trike. Infantry takes 46 s. Today the first fast unit costs $3,900 with everything it needs.
- A miner with 1,500 health survives one Trike for 40 s. With a soldier's 125 health it would last under 3 s.
- The superweapon does at most 1,000 damage. A skirmish headquarters has 6,000 health. Five ClawTanks need 17 s for it.
