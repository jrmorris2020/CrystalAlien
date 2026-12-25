# Balance notes for V2

Measured on 25 December 2026 in a simulator that plays by the game's own rules; the real file and the simulator gave the same result turn by turn in eight long matches. "Matches" are computer against computer with equal commanders. "Fights" are equal money on open ground.

# The phone version as it is now

| | V1 (80 matches) | V2 (260 matches) |
|---|---|---|
| Damage done by ClawTanks | 80% | 51% |
| Unit money spent on ClawTanks | 60% | 35% |
| Length of a match, median | 8.4 min | 8.3 to 9.1 min |
| Matches that never ended | 2 | 0 |
| Astronauts win on maps 1 to 4 | | 36, 33, 37 and 32 of 65 |
| Units on the map, average / most | 17 / 38 | 17 / 51 |

- **Skill still counts:** over two runs Normal beat Easy in 52 of 64 matches, Hard beat Normal in 55 of 64, Lunatic beat Hard in 44 of 64.
- **What beats what, $7,200 a side:** Reapers beat infantry and Trikes. ClawTanks beat Reapers, Explorers and Switch Fighters. Infantry beats ClawTanks two times in three. Trikes beat infantry and draw with ClawTanks. Explorers and Switch Fighters beat everything that has only lasers.
- **One side with, the other without (40 matches each, 50% means no difference):** Reaper 45%, Astro Fighter 45%, Trike 50%, driller 53%, scout 58%, Switch Fighter 63%, turrets 40%, ClawTank 93%. So nothing new is a must, and the ClawTank is still the backbone.
- **Rushing** the enemy base in the first minutes wins 0 to 5 of 16 matches.
- **When things first appear, in minutes:** scout 0.6, Reaper 1.8, turret 1.9, ClawTank 2.3, driller 4, Switch Fighter 5.5.
- **Money per side and minute:** miners about $3,900, drillers about $800, crates about $160.

## Correction
Earlier notes gave income five times too low, because the game multiplies what a miner or driller brings by five. A miner really brings $1,100 to $1,400 a minute and has paid for itself after about one minute, not five or six. A driller on full crystals brings $2,300 a minute and pays for itself in 80 seconds, not six and a half minutes. That is why drillers now cost $3,000, come late, stop at two and earn by the crystals under them.

# How V1 plays: the measurements V2 started from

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
- MT-201 Driller: $500 every 13 s, so with its original price it pays for itself in about a minute, like a miner.
- Foot scout at speed 10: 11 s base to base, like a Trike. Infantry takes 46 s. Today the first fast unit costs $3,900 with everything it needs.
- A miner with 1,500 health survives one Trike for 40 s. With a soldier's 125 health it would last under 3 s.
- The superweapon does at most 1,000 damage. A skirmish headquarters has 6,000 health. Five ClawTanks need 17 s for it.
