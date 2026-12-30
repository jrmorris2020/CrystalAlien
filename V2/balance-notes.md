# Balance notes for V2

Measured on 25 and 26 December 2026 in a simulator that plays by the game's own rules; the real file and the simulator gave the same result turn by turn in eight long matches. "Matches" are computer against computer with equal commanders. "Fights" are equal money on open ground.

# Cheap ways to win, and what answers them

26 December 2026, PC and phone. It began with a clip from the owner: turrets round the crystals in the middle, each one a step nearer to the enemy, while the computer sends its units into them one by one.

**How it was searched.** A simulated person plays skirmish against the computer. It is the computer's own commander at Hard with its building order, building places, army and engineers replaced, see `tools/test/tricks`. It played 34 ways made up by hand, and more than 6,000 that it invented itself, keeping what won. The numbers in the table are from 32 matches each: every map, both sides, Hard and Lunatic. For comparison, the same commander without a trick wins three to five matches in ten against Hard and about one in ten against Lunatic.

| The person | Phone, before | Phone, now | PC, before | PC, now |
|---|---|---|---|---|
| walks turrets up to the enemy | 52% | 3% | 55% | 8% |
| the same on maps 2 and 3 alone | 100% | 3% | 100% | 13% |
| walks turrets up, with engineers behind them | 58% | 5% | 44% | 2% |
| puts turrets round the crystals in the middle | 44% | 6% | 22% | 14% |
| puts turrets on the crystals the enemy lives from | 48% | 3% | 36% | 16% |
| puts all its money into growth first and attacks late | 56% | 8% | 70% | 28% |
| keeps one scout (PC: two Trikes) dancing round the enemy base | 41% | 6% | 50% | 22% |
| sends engineers into the enemy base as early as possible | 22% | 0% | 28% | 3% |
| closes all roads with buildings and gets rich behind them | 19% | 0% | 6% | 3% |
| sends cheap soldiers at once, no ClawTanks | 0% | 16% | 0% | 3% |
| all of them together | 21% | 4% | 18% | 6% |

The best ways that were left at the end win 25 to 63% of fresh matches on the phone, depending on the map, and 33 to 54% on PC. They are ordinary mixed armies that lose about as much as they destroy. On Easy and Normal nobody needs a trick: playing straight wins nearly every match.

**What was wrong**
- Nothing outranges a turret, and a building could stand anywhere near another building of its side. So a base could walk.
- The computer did not know that a turret is dangerous. It sent units past them one at a time, dug crystals under them and gave each new unit to the same fire.
- One $300 scout in its base called the whole army home, for as long as it lived.
- It attacked late, after four to five and a half minutes, so until then a fast economy or a fast attack was safe.
- One $500 engineer gave a headquarters back all of its health.
- Miners whose road home was closed unloaded where they stood, and earned more that way.

**Rules, skirmish only, the same for both sides**
- **Own ground** (`ccBeyond` in `match.as`): a building stands where it has at most 0.8 times as many steps to its own headquarters as to the enemy's. Drillers may go up to 1.25 times as far. Turrets have to stay within 0.6. With 0.8 for turrets as well, the aliens could cover 21 of the 25 crystals of map 4 from their own ground. The computer had nothing left to dig, and the three best ways found won 28 of 30 matches like that; with 0.6 they won 5 of 30. The squares turn red and the game says "Too close to the enemy".
- An engineer gives a headquarters 1,500 health back.
- A miner whose road is closed tries again for 14 seconds before it unloads where it stands.
- New starting places where two equal commanders did not have about the same chance. Now the first place wins 38 to 58% on the phone's maps and 45 to 58% on the PC's.

**The computer** (`brain.as`, what each skill does is in `cbLv`)
- It knows the reach of every turret it has seen or been hit by. Units wait outside it, miners dig elsewhere, flyers go round it. It takes a turret down with everybody at once or leaves it alone.
- Turrets along the road count in the odds of an attack. When they shut the road, it saves for the superweapon and opens it.
- It attacks after about two minutes if it sees no defence.
- When a bigger army stands near its base, or overruns it, defence comes before growth: turrets and fighters on the phone, fighters alone on PC, where a turret costs more and stands less (`cbAnswer`).
- One or two intruders get a few units, not the army. Engineers and transports near its buildings are shot first.
- Its way to play depends on the map. On the phone it starts with soldiers where the bases are close and with vehicles where they are far apart. On PC it always starts with three miners and then five ClawTanks without a break, because that start beat all others: five ClawTanks after three and a half minutes had won 45 of 48 matches on the fourth map against its older starts. On the third map, whose bases are closest, it puts its factory in front.
- Easy plays as before. Normal learned what is about turrets, single intruders and an overrun base, but not the early attack.

**Tried and dropped:** miners that keep to their own half (the middle then belongs to the other side), a waiting place that is always nearer to home (it turned map 4 into 17:83), more than 15% extra income for Lunatic (hardly any difference).

**Looked at and left alone:** walls of buildings or parked vehicles, engineers by transport, armies of flyers only, superweapon after superweapon, hunting miners, storming the headquarters past everything else. None of them wins often enough to be cheap, and walls make good strategies.

**What this cannot show:** the simulated person gives orders as fast as a computer and as cleverly as one. A trick that needs a person's eye may still be there. A clip is the best way to report it.

# The phone version as it is now

Two equal computers at Hard. The numbers of the units are those of 25 December; the building rules, the starting places and the computer are from the 26th.

| | V1 (80 matches) | V2, 25 December (260) | V2 now (100) |
|---|---|---|---|
| Damage done by ClawTanks | 80% | 51% | 40% |
| Unit money spent on ClawTanks | 60% | 35% | 33% |
| Length of a match, median | 8.4 min | 8.3 to 9.1 min | 7.4 min |
| Matches that never ended | 2 | 0 | 0 |
| Units on the map, average / most | 17 / 38 | 17 / 51 | 18 / 65 |

- **Skill still counts:** Normal beat Easy in 26 of 32 matches, Hard beat Normal in 25 of 32, Lunatic beat Hard in 24 of 32.
- **When things first appear, in minutes:** scout 0.8, Reaper 1.6, ClawTank 2.1, turret 2.3, Switch Fighter 7.4, driller 9.3. The computer buys its driller later than before, because an early one loses the match. In the three ways to play that put crystals first it comes earlier.
- **Money per side and minute:** miners about $3,700, drillers and crates about $150 each.
- **What beats what, $7,200 a side:** Reapers beat infantry and Trikes. ClawTanks beat Reapers, Explorers and Switch Fighters. Infantry beats ClawTanks two times in three. Trikes beat infantry and draw with ClawTanks. Explorers and Switch Fighters beat everything that has only lasers.
- **One side with, the other without (25 December, 40 matches each, 50% means no difference):** Reaper 45%, Astro Fighter 45%, Trike 50%, driller 53%, scout 58%, Switch Fighter 63%, turrets 40%, ClawTank 93%. So nothing new is a must, and the ClawTank is still the backbone.

## Counters and the late ClawTank (30 December 2026, phone and desktop)

The owner wanted the half-time leader to win less often than 90%, and picked the triangle: soldiers beat medium vehicles, those beat light ones, light ones beat soldiers, with the ClawTank as a goliath of the late game. Code: `arms.as`. Hard against Hard, all numbers from the simulator; "half" leaves out matches undecided after 40 minutes.

| | Before | Now |
|---|---|---|
| Half-time leader wins | 90% of 480 | 85% of 154; 86% of 1,061 with every version that has the counters at full strength |
| Leader at minute 5 wins | 82% | 78% |
| How much a lead grows in two minutes, minute 2 to 7 | 43% | 22% |
| The same from minute 7 to 15 | 49% | 51% |

- **Equal fights in the open:** soldiers need 56 to 58% of the money to beat Reapers or ClawTanks (first draft, grenade 60; it is 90 now), Trikes 68% to beat soldiers, Reapers 50% to beat Trikes, ClawTanks 53% to beat Reapers or Trikes.
- **Tried without effect on "half":** faster driving near home with an earlier retreat (90% of 97), raids of a side that is behind (85% of 93), both (89% of 95), Trikes that do double damage to miners (87% of 97), soldiers with speed 3 (87 and 88%). All of it is out again.
- **Left out one at a time, 60 matches each:** ClawTanks, superweapon, fighters, drillers. None of them is the reason why a lead grows late.
- **Extremes, 100 matches each:** units that cannot hurt miners, 91% and 21 undecided; 40% less damage near home, 87%; both sides share all mining income, 81% and 47 undecided. So sheltering miners would not lower it, and about 80% is the floor of this game. A fair random walk of the lead, where being ahead helps nothing, gives 73%.
- **Not even yet:** with these rules the astronauts win about 40% on maps 3 to 5 and about two thirds on map 2 (some 30 matches each).

## Lunatic without the map (27 December 2026, phone)
Lunatic used to see the whole map from the start. Now it explores with scouts like Hard; its other advantages stayed.

| | Sees the map | Explores |
|---|---|---|
| Lunatic beats Hard, of 320 matches | 203 (63%) | 228 (71%) |
| Length of a match, median | 7.0 min | 6.6 min |
| The 34 known tricks against Lunatic, of 272 matches | 2% won | 2% won |

So it lost nothing. It still chooses its crystals without looking at the fog, as every skill does (`cbOre` in `brain.as`).

## The patch notes of 27 December 2026 (phone)
**A box for every miner.** Three miners sent one by one to the same crystals bring $1,300 a minute each on map 1 (it was $490 while they shared a box) and $1,500 to 1,750 on maps 2 to 4. Without a box a miner strays up to 16 tiles, with one at most two. The box helped the astronauts more, so the places on maps 2, 3 and 4 moved. Hard against Hard, the astronauts now win 45% of 74 matches on map 1, 42% of 206 on map 2, 47% of 74 on map 3 and 49% of 140 on map 4.

**Where turrets may stand.** The owner asked about a circle round the centre of all buildings, weighted by their price. With a radius of six tiles the turret tricks won 13 of 44 matches on map 3, with the border as it is 2 of 44, because whoever builds in one direction pulls the circle along. So the border stays, everything the border allows is shown in blue, and map 5 adds warmth: a turret needs buildings near it, and turrets warm nothing. (Since 29 December the owner's simpler rule replaces the warmth: a tower touches another tower, a line begins at a headquarters.)

**A Lunatic without gifts (maps 3, 4 and 5).** With its bonuses Lunatic beats Hard in 89% of 160 matches; without them and with Hard's own plans in 53%. So it needed better play. A search let plans, tastes and habits change at random, kept what won, and tried the best again in fresh matches (`tools/test/tricks/lunatic.js`). What came out:

| Map | Beats Hard | As astronauts / aliens | Known tricks beat it |
|---|---|---|---|
| 3 | 65% of 208 | 57% / 73% | 4% of 64 |
| 4 | 73% of 244, with the later ways 74% of 80 | 75% / 71% | 2% of 64 |
| 5 | 62% of 156, with the later ways 79% of 80 | 67% / 56% | 6% of 48 |

The last matches of these, played after the ways had been chosen, gave 64% of 64, 76% of 64 and 58% of 48.

- What the winners have in common: on maps 3 and 4 the openings are Hard's best ones, soldiers before the factory. The rest is habits: they go for the second round of attacks with a little less (`wave`, `few`), start to dodge rockets earlier (`dK`), and once the list is done they buy almost only ClawTanks (`cbTaste`). On map 5 an early attack with ClawTanks, and the second headquarters behind it, did best (70% of 78).
- Tried and dropped, by how often the side with it won: units that shoot further keep out of the reach of the others (44, 51 and 53% of 72 matches on maps 2, 3 and 4), what is badly hurt pulls back (54%), the garrison waits by the crystals (53%), miners shun every fighter in sight (39%).

**Skirmish map 5.** (All of this section was measured with a landing strip on both sides from the start. Since 28 December it is a transport, see the next section.) Two equal computers need 15 minutes, the median; the astronauts win 49% of 48. Seven ways to play met each other in 168 matches there. This is how often each won:

| When the second headquarters comes | Wins |
|---|---|
| right behind the factory, with four soldiers | 69% |
| after five ClawTanks and an attack with them | 65% |
| after three ClawTanks | 63% |
| after four soldiers, before the factory | 56% |
| after five Trikes and an attack with them | 52% |
| before there is an army | 32% |
| only when the crystals at home run low | 14% |

(Later matches changed the first line, see "army first" below.) So whoever never expands falls behind, and whoever expands without an army is punished, as the owner wants it. The computer first did it the last way, and a player who simply expanded early beat it 15 times in 16. It sends its garrison to the place first, founds when it holds it, and puts two turrets there. Landing soldiers from the transport costs the computer more than it brings (33 to 46% against the same play without), so only one of its ways does it, late. Crystals at home last about ten minutes.

**Two faults the playtest found there.** The landing strip stood on nobody's building list because it is there from the start, so the computer never built a lost one again. Three engineers flown in at minute 1.3 took it and won 24 of 32 matches against Hard; with the strip on the lists they win none of 12. And a vehicle shot in the very turn it steps on to the next tile kept that tile for the rest of the match, a fault of the original that is on every map: 12 tiles in 6 matches on map 5, 8 in 8 on map 3. Now none.

**Two cheap wins the playtest found in the finished state.**
- Map 4 as aliens, turrets on the crystals (`starve`): 11 of 12 against Lunatic, 14 of 14 against Hard. The turrets stood on the aliens' own ground, about 6 steps from their base and 12 from the other, and still reached 57% of what the astronauts live from. A computer that attacks such turrets at once changed nothing. With turrets at 0.45 instead of 0.6 of the way they reach 15%, and the trick wins 3 of 28. Map 3 is near the limit too (41%), but there it does not work.
- Map 5, the first $4,500 of fighters all at the landing strip (`striptank`): 65 to 70%, against 38% for the same army without that. The scout saw them half a minute before they arrived, and nothing came of it. Arming at that sight brought it to 49%, a strip three times as tough to 42%, both together to 36% of 136. Tried and dropped, because they changed nothing: no early attack of its own, a garrison closer to home, waiting at the headquarters, calling the attack group back into the garrison, no new strip while the attack lasts.

**And two more, against Lunatic, after those were closed.**
- Map 4 (`jump`): soldiers, three Reapers and five Trikes that stay at home and never buy a landing strip, 37 of 40 for both sides. There is only one field of crystals. Lunatic bought strip, turrets and ClawTanks too early, lost the fight for the field and then its miners, and stayed at $0 for good, with two half paid orders that it never took back. Now its three ways hold the field first (a second "!!" before `BF1`), and a side without a miner takes orders back or sells a building for a new one (`cbBroke`). The trick wins 54% of 80, an even fight. Against Hard it still wins 21 of 24. Tried and dropped: miners that flee (51% against 46% without), other tastes, later attacks.
- Map 5, army first (`tankcamp`, like `striptank` at the training camp): about 70%. The second headquarters right behind the factory cost Lunatic $3,000 just before the attack came, $5,000 of fighters against $11,000. With "!!" before `BA2` it founds only when its first army stands. Then the rush wins 5 of 32 at the camp and 2 of 32 at the strip, and Hard's plain play 21% of 80 (it was 40%). Two turrets first stop the rush too (15%), but lose to plain play (69%), so greed still beats a wall there.
- Hard keeps its plans: it is the level below, and those two ways are honest play.

## The transport and the aircraft (28 December 2026, phone)
The owner wanted map 5 to start with a troop transport instead of a landing strip, an engineer to take two of its six places, and the aircraft looked at: health, price, speed, damage, limits and what unlocks them.

**What the aircraft gave back.** Hard against Hard, 50 matches on all five maps, damage done in dollars for every dollar spent. Before: ClawTank 1.24, jet trooper 0.90, Switch Fighter 0.83, fighter 0.43. The fighter was the worst buy in the game, two thirds were shot down, and a side that never bought any aircraft won 52% of 50 matches. Five fighters were tried:

| Fighter | Damage for a dollar | Shot down |
|---|---|---|
| $1,200, 150 health, as before | 0.43 | 65% |
| $900, 150 | 0.66 | 77% |
| $1,200, 250 | 0.62 | 65% |
| $900, 250 | 0.86 | 75% |
| $1,000, 300, as it is now | 0.78 | 70% |

With the last one a side that buys no fighters wins 43% of 100, a side without any aircraft 36% of 100. (Without soldiers it is 33%, without ClawTanks 23%.) So they are worth having now, and nobody has to open with them: every way to play that starts with fighters wins 0 to 4 of 24 matches against Lunatic on maps 3 and 4. Four of them added late to a normal army and sent together at miners, factory or headquarters are no cheap win either: 39.5 of 144 on maps 3 to 5, the same armies without them 19 of 48.

- **Limits:** two fighters with a Radar Station, four with a Technology Centre, on all maps. Four at minute two were once enough for the headquarters on map 4; two are not. Two take a Training Camp or a Technology Centre in one flight, four a Vehicle Factory or a Satellite Uplink.
- **The transport** needs only the Radar Station, on every map, and got quicker (speed 8), tougher (400 health) and cheaper ($800). Engineers flown in early win 13 of 96 matches on maps 1 to 4.
- **Tried and dropped: jet troopers that come with the Radar Station** instead of the Technology Centre. On map 4 whoever sent them with two fighters straight to the headquarters (`airhq`) won 45 of 48 against Lunatic. With the Technology Centre in front it is 1 of 24.

**A cheap win with the free transport, and what answers it.** Two or three engineers bought right after the camp and flown to the enemy's camp at second 60 (`engtwo`, `engthree`) won 60 of 96 matches against Lunatic (63%); the same play without them (`own24`) 29 of 64. Its first soldiers stood in front of the headquarters, the camp behind it, and the factory in the works was lost with all its money. Now
- the first soldiers wait between the buildings behind the headquarters for 3,000 turns or until a second headquarters is due (`cbAtDoor`),
- what the computer was building when the building it needed fell gives its money back, as it always did for a person (`ccYardRun`),
- camp and factory come before the turrets of the second headquarters.

The two ways then won 19 of 64, the same play without them 12.5 of 32. Without the guard, with the other two alone, it was 31.5 of 64. The second tester's own count agrees: 15 of 48 for the two, 10 of 28 without them. Landings that leave later do best, 23 of 48 with two engineers from turn 3,300 on and 21.5 of 48 with three bought after the first army, and stay below half. **Hard** is no safer than it was: two engineers win 58.5 of 76, but the same play without them wins 35.5 of 52 as well, so the play beats Hard, not the landing. Two of Hard's soldiers who stay at the camp while the others hold the new site: 41 of 72 for the person instead of 48 of 72, over three ways to play; too little to tell, not taken over.

**The computer on map 5 after the change.**
- Lunatic's three ways there had been found with a landing strip at the start. Eight were compared, 24 matches each against Hard: 54 to 83%. The three it has win 79, 54 and 83%; the second one got the habits of the others and then wins 70% of 64 instead of 59%. With everything above in place Lunatic beats Hard in 63% of 60 there, on map 3 in 64% of 32, on map 4 in 78% of 32. A search of twelve minutes found nothing clearly better.
- It uses the transport it starts with: soldiers from turn 5,000 on (`drop`). Against the same play without, that wins 55% of 40 on Hard and 53% of 40 on Lunatic, so it is not stronger for it, but it is not idle either. Only one way (`ferry`) buys a second transport when the first is lost.
- Both sides are even: the astronauts win 53 of 112 with two Hards and 20 of 48 with two Lunatics. On map 1 it is 29 of 55, on map 4 28 of 56.

**Where the original's numbers come from.** Its makers left no comments: a compiled Flash file keeps none, and `dialogue.xml` has none. The numbers follow the Allies of Red Alert 2 almost one to one, prices and mostly health too: soldier and GI ($200, 125), engineer ($500, 75), JetPack Explorer and Rocketeer ($600, 125), Trike and IFV ($600, 200), fighter and Harrier ($1,200, 150), transport and Nighthawk ($1,000), miner and Chrono Miner ($1,400); Training Camp, Vehicle Factory, Radar Station and Technology Centre cost what Barracks, War Factory, Airforce Command and Battle Lab cost there. So the fighter was meant as a Harrier, four to a strip, one strike and home, and the transport as a way to bring an engineer behind the lines. The missions use them like that: mission 9 flies in an engineer, 16 answers jet troopers with fighters, 19 flies infiltrators over the defences.

## Soft fog, the pulse and the bear trap (28 December 2026, phone, a trial)
Built because the owner wants longer matches in which tactics can turn the middle of the game. Two computers at Hard, all five maps, 200 matches each:

| | Before | With all three |
|---|---|---|
| Length, median | 11.4 min | 11.8 min |
| Whoever leads at minute 3 wins | 79% | 78% |
| Whoever leads at half time wins | 89% | 90% |
| Won from more than 10% / 20% behind | 31 / 8 | 34 / 8 |

So between computers nothing changed. They do not plan an attack round a caught miner, or sneak through the dim; whether people do is for people to find out. Not worse either: the known tricks win 9% against Hard and 4% against Lunatic (576 matches), and three that looked stronger at first won 19% of 192 on the old rules and 17% on these. Lunatic beats Hard in 102 of 159 matches, 97 of 159 before.

- **How often a trap beside a working miner catches something:** the first version, live at once for two minutes, 65 of 82 (79%), because a miner visits every crystal of its small box. Now it is live after 15 seconds and gone after 45 (`ccTrap.arm`, `ccTrap.life`): 83 of 144 (58%), half of them within about 7 seconds of going live. An earlier count of 31 in 71 was too small and too kind. Gone after 30 seconds would be 60 of 144 (42%). The owner decides by playing.
- All the other numbers here were measured with the first version of the trap, which catches more.
- A side whose computer sets traps against one that does not wins 51% of 119. Of 64 caught miners 6 were destroyed within 20 seconds, 9%; at any other time it is about 2%.
- Map 5: a second headquarters before the factory loses about three in four matches to an early attack, with traps (29% of 48 won) and without (23%).
- A pulse every 30, 60 or 120 seconds makes no difference between computers (60 matches each).
- Speed: the rules take as long as before. A picture with dim ground on it took about 3 ms more on a computer without a graphics chip (11 instead of 8); without dim ground on the screen the layer is off.
- The computer still picks its crystals without looking at the fog (`cbOre`), as before.
- With the two fixes above merged in: `striptank` on map 5 wins 37% of 142 against Lunatic, with the fog and without it, and `starve` on map 4 3 of 28 (4 of 28 without). `cbFear` counts fighters it only remembers, for up to three minutes; leaving out those not seen for 20 seconds, or all of them, changed nothing (37% and 36% of 142), so it stays as it is.
- With `jump` and `tankcamp` closed as well: Lunatic beats Hard's plain play in 71 of 100 matches on map 4 and 72 of 100 on map 5; without fog, pulse and trap in 66 and 77. `jump` wins 49% of 80 (48% without), `tankcamp` 21% of 48 (14%), `striptank` 13% of 48 (9%). None of these differences is larger than chance.
- With the transport and the new aircraft as well (200 matches without and 200 with fog, pulse and trap, Hard against Hard): median 11.6 and 11.5 minutes, whoever leads at half time wins 92% and 92%, won from more than 10% behind 33 and 29. Lunatic beats Hard in 91.5 and 96 of 144 matches on maps 3 to 5. Early engineers by air (`engtwo`, `engthree`) win 18.5 and 20 of 64 against Lunatic, `jump` 16 and 17 of 32, `airhq` 2.5 and 2 of 32.

**The owner's changes of 29 December** (buildings hidden in the dim, whoever fires shows, 5% build speed for every power plant, up to three Radar Stations, towers side by side and new headquarters out of the fog on map 5), against the version before:
- Hard against Hard, 244 matches each on all five maps: median 10.9 minutes before, 11.9 after; whoever leads at half time wins 94% and 91%, at minute 5 93% and 82% (the one difference clearly beyond chance), at minute 2 70% and 70%. Won from more than 20% behind: 3 and 11 matches.
- Power plants for speed: two more than usual right after the camp win 10 of 60, four more 5 of 60. From minute 4 on, two more win 54 of 105 and four more 45 of 100: neither too strong nor a trap.
- Lunatic beats Hard in 69 of 113 before and 69 of 112 after (maps 3 to 5), and in 27 of 30 on map 5 with the last fixes.
- Turret tricks on map 5: a chain of towers from the headquarters gets to 0.46 of the way instead of 0.25, up to the border every building has (`ccBigOurs`), and still wins none of 40. From home it cannot reach the crystals in the middle, because the way into that hollow is one tile high and a tower needs two. Beginning a line at a second headquarters (`nestring`) wins 9 of 60 with the final rules, 7 of 48 before in the same kind of match.
- The computer founds a second headquarters as often as before (82 and 75 of 100 sides) but later, at minute 3.0 instead of 2.4, because the place has to be looked at first (`cbLight`). A turret beside it comes at minute 5.1 instead of 3.3. One of 50 matches on map 5 stood still until minute 40.

## The Technology Centre as a second age (29 December 2026, phone)
The owner wants it to be like a new age in Age of Empires: dear, slow, worth it, and with attacking instead as a real choice. The rules are in `V2/mobile/README.md`. Hard against Hard, all five maps, 60 matches a line unless it says otherwise; plus or minus 13 points is chance.

| One side | The other | Wins |
|---|---|---|
| Centre first, right after the Radar Station | never builds it | 54% |
| Centre after three ClawTanks | never | 60% |
| Centre after five | never | 56% |
| Centre first | after five ClawTanks | 50% |
| attacks early instead | Centre first | 54% (53% before power plants made building faster) |
| Centre first | sits behind turrets, never builds it | 83% (76% before) |

- The first four lines are from before the 5% a power plant. So no timing is a must, and sitting still loses.
- Order to standing takes 1.9 minutes in practice, the median, not one: the money runs short.
- In 100 matches with the new building lists it stood for at least one side in 87, first at about minute 4.7; the median match lasts 9.9 minutes. On map 4 it stood in only 8 of 20. 38 of 121 were lost again. The winner had it first in 71 of 87, partly because whoever is ahead gets to finish it.
- One number changed at a time (price $4,500, 8,000 or 14,000 turns of work, no mending, only the fighters' limit, drillers without it), 30 matches each: 58 to 70%, nothing that stands out from chance.
- The new lists win 51% of 120 against the old ones under the same rules. Lunatic beats Hard in 67% of 48 on maps 3 to 5.
- **Mending only at home.** At first machines mended themselves anywhere, and matches got shorter. Of the upgrades only that one had a clear effect; the higher limits had none. Hard against Hard, 200 matches each with the same seeds:

| Machines mend themselves | Median, all maps | Map 3 | Map 5 | Half-time leader wins | Won from more than 10% behind |
|---|---|---|---|---|---|
| anywhere, as at first | 9.9 min | 12.6 | 12.0 | 93% | 25 |
| near own buildings, as now | 10.5 min | 13.4 | 14.9 | 96% | 22 |
| never | 11.1 min | 16.8 | 15.4 | 94% | 23 |

  Match by match, home is 0.9 minutes longer than anywhere (plus or minus 0.3, one standard error) and 0.8 shorter than never (0.4). Leads and comebacks do not differ beyond chance: none of this gives a side that is behind a better chance. Mending at home stayed because it makes pulling back worth something to a person; the computer does not plan for it. Taking it out is `heal:0` in `ccTech`.
- The known tricks, all 49 in 784 matches with mending at home: none wins 60%, the best is plain play with 5 of 16. Map 4 stays the weak one, `jump` won 3 of 4 there. More matches on it, played with mending anywhere: `jump` wins 8 of 8 against Hard there (21 of 24 before) and 6.5 of 8 against Lunatic (43 of 80 before), `own20` 11 of 12 and 6 of 12.

**Everything together** (`b431f93`: the rules above and the Technology Centre as a second age, at its true price of $3,500; the matches in the section on the Centre were played while it took up to $4,231). Hard against Hard, 200 matches without and 200 with the new Centre, same seeds:
- Median length 11.4 minutes without, 9.9 with it; on map 5 16.2 and 11.5 (the one map where it is clearly shorter), map 2 13.3 and 10.8, map 4 4.8 and 5.2.
- Whoever leads at half time wins 93% and 93%, at minute 5 84% and 87%. Won from more than 10% behind 29 and 18 matches, which chance could do.
- A side has a Centre in 172 of 200, the first at minute 4.3 (map 4: 17 of 40). Whoever has the first wins 82%, but it mostly goes to the side that leads already; if both get one, the first wins 46 of 74. A side that is behind when its Centre stands wins 20 of 46, with the old one 9 of 30.
- Lunatic beats Hard in 29 of 48 on maps 3 to 5.

## Skirmish map 4, a new ground (29 December 2026, phone)
The owner won there at once after one early fight and a dead miner, on Lunatic too. The cause was the ground: 25 crystals in one field on the only road. Hard against Hard, the same 120 matches on the old and the new ground, both with the new fog, towers and Technology Centre:

| | Old | New |
|---|---|---|
| Length, median | 5.0 min | 12.6 min |
| Over within 5 minutes | 61 | 4 |
| Whoever leads at minute 3 wins | 114 of 120 | 81 of 119 |
| Whoever leads at half time wins | 118 of 120 | 99 of 119 |
| Won from more than 10% / 20% behind | 3 / 0 | 45 / 4 |
| Behind on losses at minute 3 (fighters by $1,000 and half as much again, or miners) and still won | 6 of 81 | 21 of 51 |
| A Technology Centre stood | 46 | 119 |
| Astronauts win | 76 | 71 of 119; 61 of 119 in other matches, so 55% together |

- **What did it:** crystals at home alone made matches longer, but the leader at minute 3 still won 80 to 95%. The pass through the ridge brought that down to about 60 to 70%. About 60 layouts were tried.
- **A narrow win still snowballs late:** only 4 of 120 came back from more than 20% behind.
- **Nearly all early losers there are astronauts** (46 of 50; 21 of them still won). The four aliens all lost. Nobody lost fighters and a miner by minute 3, so that case is not tested on the new ground.
- **Touchy:** one tile more or less for a headquarters, or a few crystals at home, moved the astronauts from 30% to 60% and further. Play 120 matches after every change.
- **Lunatic** has new ways there (20 to 22 in `cbPlansX`): four miners first. With its old ones a person who only made money at first (`boom`, `pester`) won 28 of 32 as astronauts, now 20 of 48. `jump` wins 1 of 48, `starve` none. What is left: its own former way 20 played by a person (`own20`) wins 62 of 96 as astronauts, 11 of 96 as aliens.
- A miner can stand still for a minute or more when its own buildings and units block its way at home; before the last changes that happened in 13 of 120 matches (2 on the old ground).

## The small miner box and fewer crystals (30 December 2026, phone and desktop)
The owner had the miner's box made two by two tiles on every map and the crystals of map 5 cut from 68 tiles to 32, and asked for the balance to be put right after that. What was wanted: longer matches, the leader at half time winning less often, a lost miner that is no lost match, both sides even. About 14,000 matches, Hard against Hard unless it says otherwise.

| | Small box, nothing else changed (300 matches) | Now (500 matches) |
|---|---|---|
| Astronauts win, maps 1 to 5 | 54, 77, 60, 18, 70% | 46, 43, 42, 51, 41% (plus or minus 10) |
| Median length | 11.3 min | 14.6 min |
| Over in less than 6 minutes | 9% | 4% |
| Leader at minute 5 wins | 89% | 82% |
| Leader at half time wins | 92% | 90% |
| Won from more than 10% behind | 13% | 20% |
| Not decided after 40 minutes | 1% | 4% (11 of 100 on map 1) |

**What was tried and what stayed** (120 matches a line at first, so 5 points either way are chance)
- **Mending at home from the start,** not only with a Technology Centre: the leader at minute 5 won 77 to 82% instead of 89%, and up to twice as many matches turned round. While only the Centre gave it, it helped whoever was ahead. The Centre now doubles it.
- **ClawTanks and Reapers at speed 5, Trikes at 8:** on map 1 matches grew from 7 to 12 minutes, because new troops come out before the winner of a fight arrives.
- **Technology Centre $2,500 instead of $3,500:** more sides that are behind get one.
- **No help, or worse:** miners for $1,000 (shorter matches), tougher units (shorter), tougher buildings (the half-time leader won 98%), turrets for $900, lower unit limits, a headquarters that shoots, a weaker headquarters. Turrets twice as strong left 31 of 77 matches undecided.
- **Crystals on map 5** give 900 at home and 2,400 in the middle instead of 600 and 1,500: about two minutes more.
- **Starting places:** map 2 astronauts, map 4 both, map 1 and map 5 aliens moved by one tile. Map 4 goes from 0 to 76% within one tile, so play it again after every change.
- **Map 1:** only the astronauts have a place for a driller on six crystals, theirs earned twice as much, and they won 62 to 67% wherever the headquarters stood. More than four crystals now bring nothing extra there (`dig`).

**The computer.** It sent hurt tanks into the next attack and turned back with three times the enemy's army, so one match in five on maps 1 and 3 took more than 25 minutes. Now it waits until its machines have mended, does not turn back when it has twice what it knows of the enemy, and buys the superweapon without waiting for spare money after minute nine. Four miners first (ways 10 to 12) beat the old ways of maps 2 to 4 in about 65%, so Hard plays those there.

**Rush, greed, turtle, solid defense,** as building lists for equal commanders on all maps: greed beats turtling 85% of 30, solid defense beats a rush 94% of 25 and turtling 73% of 35. A rush beats greed only with three ClawTanks at once, and only on maps 3 to 5 (11 of 13); on maps 1 and 2 greed wins 8 of 10. Solid defense beats greed in 28%.

**Tricks:** ten of the best known, 80 matches each on all maps against Hard and Lunatic (before the last changes to maps 1, 3 and 5): none over 39%. `own24` and `landmen` win 12 of 16 on map 4.

**Lunatic** beats Hard in 70 of 120: 19, 15, 10, 10 and 16 of 24 on maps 1 to 5. So on maps 3 and 4 it is no better than Hard now, because Hard has learned its ways. **Still weak:** the half-time leader wins as often as before; long matches on map 1; greed is hardly punished on the two maps with long roads.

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
