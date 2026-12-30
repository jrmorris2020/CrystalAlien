# V2: one game for the phone and the desktop

The sources in `src` make both. The rules are the same to the last number, so a phone and a desktop can play each other. What differs is the stage, the hands and the page around the game: `src/target.py` holds the numbers that differ, `src/pc/` the mouse and the keys, and [`../pc/`](../pc/README.md) the desktop's page.

On a phone there are two ways to play it:
- **In Safari:** `play/`, live at https://jrmorris2020.github.io/CrystalAlien/mobile/play/
- **In FlashArch:** `CrystAlien.swf`, to download from https://jrmorris2020.github.io/CrystalAlien/mobile/. Everything but matches against other people, which need the browser

It starts from V1's phone version and shares no code with V1.

## What is new
**Skirmish only.** Both sides get the same numbers; story missions keep the original's units, prices and strengths.

| Astronauts | Aliens | Price | Health | Limit | What has to stand first | Good for |
|---|---|---|---|---|---|---|
| Pathfinder Scout (new) | Skitter Scout (new) | $300 | 75 | 2 | Training Camp | Finding the enemy and fetching supply crates. Faster than a Trike |
| Crystal Reaper | Crystal Ravager (new) | $900 | 500 | 5 | Vehicle Factory | Cutting down Trikes. Loses to soldiers and ClawTanks |
| MT-201 Driller | Crystal Leech (new) | $3,000 | 3,000 | 2 | Headquarters, Vehicle Factory, Radar Station and Technology Centre | Steady money. Has to be defended where it stands |
| Switch Fighter | Alien Infiltrator | $1,200 | 400 | 2 | Radar Station and Technology Centre | Flying over walls of vehicles. Lasers cannot reach it, rockets can |

**The Technology Centre is the step into a second age** (`tech.as`; the aliens' is the Experiment Lab). It costs $2,500 (was $2,000) and takes 60 seconds at the yard's bare speed (was 11), less with power plants, more while money is short. The yard can build nothing else meanwhile, no turret and no power plant: that minute is the enemy's chance. It still needs a Vehicle Factory and a Radar Station and has 1,200 health (was 500). While it stands,
- jet troopers, Switch Fighters, the Satellite Uplink with the superweapon, and now drillers can be ordered,
- ClawTanks can be ordered, three at most,
- the limits go up: Reapers 5 to 6, soldiers 7 to 10, fighters 2 to 4 (`ccXMore`),
- machines mend twice as fast at home, 4% of their health a second instead of 2%, unless power is low.

If it falls, all of that stops until the next one stands; troops above the old limits stay. Whoever has had one builds the next for $1,250 in half the time. The computer on Hard and Lunatic has ways that go for it at once, after three ClawTanks, or after an army of five has attacked, and it calls the building off only in the first fifth.

**Aircraft** are there for raids: over the ridges, one hard strike at something that cannot shoot back, and away. All of them in a skirmish:

| Astronauts | Aliens | Price | Health | Speed | Limit | What has to stand first |
|---|---|---|---|---|---|---|
| Recon Dropship | Hyper Carrier | $800 (was $1,000) | 400 (was 300) | 8 (was 6) | 2 | Radar Station (was also Vehicle Factory and Technology Centre) |
| Astro Fighter | Strike Fighter | $1,000 (was $1,200) | 300 (was 150) | 10 | 2, with a Technology Centre 4 (was 4) | Radar Station |
| JetPack Explorer | Viper Attack | $600 | 125 | 6 (was 5) | 5 | Training Camp and Technology Centre |
| Switch Fighter | Alien Infiltrator | $1,200 (was $1,500) | 400 | 10 | 2 | Radar Station and Technology Centre |

- **Drillers** go on explored ground with at least two crystal tiles under their two by three, and may not narrow a road. Every 13 seconds they pay $165 for two crystal tiles, $250 for three, $335 for four, $415 for five and $500 for six. On map 1 more than four bring nothing extra (`dig` in `ccMaps`), because only the astronauts have a place for six there. The place shows its pay before you let go.
- **Supply crates** come down near the middle of the map, the first after 80 seconds, one more every 80 seconds, two at most. Any ground unit of either side picks one up: $500. They are gold dots on the radar.
- **Machines mend at home,** for both sides and from the first minute: whatever stands within five tiles of one of its own buildings (turrets do not count) and has not been hit for eight seconds gets 2% of its health back every second. So whoever loses a fight and pulls back in time is not beaten yet, and an attack far from home has to be worth it.
- **What beats what** (`arms.as`). In the missions every shot does the same damage to everything. In a skirmish it depends on who shoots at whom:

  | | Strong against | Weak against |
  |---|---|---|
  | Soldier ($200) | Reapers and ClawTanks, with the grenade | Trikes |
  | Trike ($450) | Soldiers (3 times the damage) | Reapers, ClawTanks |
  | Reaper ($900) | Trikes (2.2 times the damage) | Soldiers (half the damage), ClawTanks |
  | ClawTank ($2,400) | Reapers (1.3 times), buildings and turrets (1.25 times) | Soldiers (half the damage) |

  For the same result the right answer costs a half to two thirds of what it beats. Aircraft, scouts and turrets do even damage as before.
- **The anti-tank grenade:** a soldier throws one at a Reaper or ClawTank instead of a shot, within the soldier's own range, and has the next one after seven seconds. It does as much as 3.6 shots and flies like a rocket, so whoever keeps moving can dodge it.
- **The ClawTank is a goliath of the late game:** $2,400 (was $1,200), 1,500 health (was 625), it shoots faster, needs a Technology Centre and there are three at most. Speed 5 as before.
- **Troops that nobody commands** shoot first at what they are good against.
- **Speeds:** Reapers and ClawTanks 5, Trikes 8 (was 10).
- **Cheaper or better, because nobody bought them:** Trike $450 (was $600), turret $1,200 with 900 health (was $1,500 with 600).
- **Headquarters** have 9,000 health (was 6,000). An engineer gives one back 1,500 of them, not everything.
- **Own ground:** a building has to stand clearly nearer to its own headquarters than to the enemy's, at most 0.8 times as many steps away over the ground. Turrets stay further back, 0.6 times, so that their reach ends about half way (`gun` in `ccMaps` can set another share for one map; none does now). Only drillers may go a little past half way, up to 1.25 times. Further out the squares turn red: "Too close to the enemy". Without this rule a row of turrets walks up to any base, or shuts the enemy off from the crystals in the middle.
- **Miners** unload at the headquarters. One that finds its road closed tries for a quarter of a minute before it unloads where it stands.
- **A miner has a box** of two by two tiles. Sent to a crystal it works in the best box with that crystal in it and comes back there. The box never grows: where nothing is ripe the miner takes home what it has, or nibbles at what is growing. So where you send it matters. A selected miner shows its box in yellow with hash marks. Several miners sent to the same crystals, together or one after the other, get a box each. In the original a miner wandered up to sixteen tiles, often enough over to the enemy. The computer's miners follow the same rule. Rules and drawing are in `miner.as`.
- **Starting places** give two equal commanders about the same chance on every map.
- **Build speed:** every power plant that stands adds 5% to the speed of both sidebars, from the first one on (`ccPlant` in `match.as`); lose it and the speed is gone again. Low power still halves what comes out.
- **The computer** uses all of it by the same rules. On Hard and Lunatic it picks one of several ways to play that suit the map: miners and a few soldiers first where the bases are close, vehicles first where they are far apart. It attacks after about two minutes if it sees no defence. It keeps its units and miners out of the reach of turrets until it is strong enough for them, opens a road closed by turrets with the superweapon, puts everything into turrets and fighters when its base is overrun, lets its machines mend before the next attack, does not turn back when it is far ahead, and leaves single scouts to a few units. `V2/balance-notes.md` has the tricks it was tested against.
- **Lunatic on maps 3, 4 and 5 gets nothing for free,** a trial: no extra income, no faster yard, no harder hits. It explores, pays and builds like you, and is only better at it than Hard, with ways to play that a search found for these maps (`fair` in `ccMaps`, `cbOwn` in `brain.as`). Maps 1 and 2 still have the Lunatic with gifts.

**Soft fog, the satellite's pulse and the bear trap** (skirmish only, a trial; `soft.as` and `trap.as`).
- **Ground out of sight goes dim** after a minute (`ccSoftT`). It never turns black again: the ground stays drawn. Enemy troops and buildings in it vanish, on the radar too; you have to remember what stood where. Units and buildings keep the ground round them in the open as far as they can shoot, at least three tiles, a Scout five. The edge of the fog hides nobody: a unit shows as long as a tile next to it is in the open. Whoever fires at you shows from that moment on for five seconds, wherever it stands or drives, out of black ground too.
- **The satellite no longer lifts the fog.** It sends a pulse every minute (`ccPulseT`), the first as soon as it stands. A ring runs out over the map: what it passes gives itself away at that moment. For three seconds a red box marks every enemy building in the fog, and a red bubble every enemy unit, without saying which kind. It works over black ground as well but uncovers none. No pulse while power is low. **More of them, a little more often:** a side may have three Radar Stations, and each one after the first, like each further Satellite Uplink, makes pulses 10% more frequent (`ccPulseMore`): every 60 seconds, then 55, then 50. The radar of the Landing Strip stays as it was.
- **The bear trap:** pick one Scout and tap it again (on the desktop click it again, or press D). It sets a trap on its tile if it can stand still there for three seconds, next to crystals only. It is live 15 seconds later (faint until then) and gone 45 seconds after it was set, so it takes a guess where and when the enemy will drive. The first enemy vehicle that drives onto the tile while it is live is held for ten seconds, unhurt, and can still shoot. A trap costs nothing; a side has two at most, and a third takes the place of the oldest. An enemy Scout within two and a half tiles uncovers it, and soldiers then shoot it. An engineer next to the vehicle frees it at once: tap the vehicle with the engineer picked. All numbers are in the first line of `trap.as`, `ccTrap`: `arm` is the wait, `life` the end, both in turns, 23 a second. The message on the screen follows them.
- **The computer** forgets, gets pulses and is caught like you, on every skill. It remembers an army it lost sight of where it last saw it, for three minutes. Hard and Lunatic set traps beside miners that work unguarded.

**Skirmish map 4 has a ground of its own** (`map4.py`). It used to be the ground of mission 5, whose only crystals lie on its only road, so whoever won the first fight had won the match. Three things changed: each side has a field of crystals at home, there is one more in the far south-west, and a pass two tiles wide goes through the ridge between the bases, so there are two ways to the enemy. The field in the middle is smaller. The map is one row higher and both headquarters stand a little differently. Mission 5 itself is as it was. Won and lost matches on the old map 4 are not counted on this one.

**Skirmish map 5, Twin Ridges.** Larger than the others, 40 by 40 tiles, after a drawing of the owner's, and with rules of its own, which are to make it more like a classic strategy game. They are in `bases.as` and only count there (`ccBig`); the map itself is written down in `map5.py`.
- **Both sides start with a troop transport** beside the headquarters. Soldiers and engineers can cross the ridges from the first minute; whoever wants the radar, ClawTanks, fighters or another transport builds a Radar Station (the landing strip), as on every other map.
- **More headquarters:** $3,000, 4,500 health, three at most, once a Training Camp stands. Miners unload at the nearest one, and every new one allows two more miners. Tap one, and new miners come out there. A side has lost when its last one falls.
- **Building next to troops:** a building may lie in the four by four tiles round one of your fighters or engineers, however far from home. It may also go on top of your own troops and miners, who step aside; enemy troops block it. Turrets and landing strips are left out of both, or they could walk to the enemy again.
- **Towers stand side by side:** a turret has to touch another turret of yours, corners too. A line of them begins at a headquarters, with at most one free tile between (`ccTower`). Each further headquarters begins a line of its own.
- **A new headquarters keeps out of the fog:** all of its ground and one tile round it have to be in the open, neither dim nor black (`ccFogBy`). Bring somebody who looks at the place first. It also needs a building or troops of yours within two tiles. When it is finished, tapped or picked up, a line at the bottom sums this up for six seconds (`ccBaseSay`), and a refused place gets the one reason that applies.
- **Own ground** ends at 0.85 times as many steps to your first headquarters as to the enemy's first, for the whole match and for every building. So nobody creeps forward from base to base.
- **The computer** founds its second headquarters behind its first soldiers and its factory, at about minute two (Lunatic only when its first army stands): the garrison goes there first, and two turrets follow. What it loses it builds again, camp and factory before anything else. Its first soldiers wait between the buildings behind the headquarters for two minutes, because engineers may land there (`cbAtDoor`). From about minute four on it uses its own transport: four or five soldiers land beside miners, power plants or drillers that no turret covers (`cbDrop`). When its scout sees more fighters than it has itself, wherever that is, it arms before it grows.
- **Crystals run out:** there are 32 tiles of them on the whole map, in small groups. One at home grows back nine times, one in the middle twenty-four times, then the ground is bare (`ccBigOre`). Drillers use them up too. A miner whose crystals are gone says so and waits at home.

**Everywhere.**
- A finished building in hand can go into the bin in the lower right corner: its whole price comes back. What is more than three quarters done can no longer be cancelled, the superweapon included (`ccLate` in `match.as`); before that all the money put into it comes back.
- **Blue ground:** while a building is in hand, everything the map shows in blue is a place where it may stand (`ccZone` in `site.as`). It asks the same rule as the building itself, so it is right for turrets, landing strips and drillers as well.
- **ARMY key** (phone) in the lower right corner while nothing is selected: a tap selects the fighters on the screen, two taps those on the whole map, holding it only soldiers, engineers and jetpacks. Miners are never among them.
- **A loaded transport shows how full it is:** a small dark grey bar on its right fills up with yellow, and is gone when nobody is aboard (`ccLoadBar` in `extras.as`). In a skirmish an engineer takes two of the six places, everybody else one; the story missions count as they always did.
- **Fewer lines on the screen:** nothing is said any more when something new can be ordered, a crate is collected or a refund is paid. Goals, warnings and the reasons why something cannot be done stay. "New miners come out here" comes three times, then never again.
- **Miners obey at once.** One that was mining when it is sent elsewhere drops what it does and goes. In the original it finished its bite first, and forgot half of the orders that came during one.
- **No more invisible walls:** in the original a vehicle shot while it moved on to the next tile could block that tile for good.
- Phone: pause sits in the top right corner. The deselect key shows in the lower right corner only while something is selected. Sell, repair and pause are half as big again.
- Options and the pause menu have one slider for music and one for sound effects.
- **IMAGES has three settings:** ORIGINAL, 16-BIT and UPSCALED, in this order. 16-BIT shows the game as a console of the early nineties would have, menus, side panel, films and all: a dot covers two by two points of the stage, each unit and building has 15 colours, a film scene 63. Only letters, the drifting haze and snowflakes stay smooth. The file for FlashArch holds all three sets. The browser versions load 16-BIT (1 MB) and UPSCALED (10 MB) when they are first switched on and keeps one of the two in memory; when a set cannot be loaded, a line on the screen says so and the original pictures come back.
- The build queue is switched on once for everybody; its toggle stays.

`V2/balance-notes.md` has the measurements behind the numbers.

## Against another person
In the browser, on the phone and on the desktop: SKIRMISH, then ONLINE. One player taps HOST and passes on a code of six digits or a link, the other taps JOIN and types it in. The host chooses the map, the side and whether there is a superweapon; both tap READY.
- **Any pair will do:** phone and phone, phone and desktop, desktop and desktop. Both need the same version of the game; when they differ, the older one offers to update and comes back into the same room by itself. A link opened on the other kind of device leads to the version made for it.
- **It is a skirmish like any other,** by the same rules, without a computer player. Nobody can pause it; the menu opens over it. A match counts as won when the other side's last headquarters falls, when the other player surrenders or closes the game. Won and lost matches are counted apart from those against the computer.
- **When the line goes** both see it and the match waits. If it does not come back within a minute, the match ends without a result. A phone that is put away for a moment is waited for in the same way; a desktop's window out of sight plays on.
- **The line** goes straight from one device to the other where that is possible, otherwise by way of free public services, encrypted. There is no server of our own and no account.
- **Rollback:** both devices run the whole match. An order counts two turns later, a twelfth of a second, on both. When one of the other side comes later than that, the device goes back to the turn it was meant for and plays on from there, in a fraction of a picture, and only the result shows.

[`design/online.md`](../../design/online.md) says how all of it works and what to look out for when changing the rules.

## Debug mode
The code `beeblebrox` on the title screen switches it on until the game is loaded again, `1337` switches it off. What the code did before still works with a keyboard: hold 4 and press + or - for another level, / to lift the fog, * for money and speed, Page Up or Page Down to win or lose. At the foot of the map there are now four keys, and the turn, the time and the frames per second next to them.

| Key | What it does |
|---|---|
| Arrow left, arrow right | The level before or after this one. In a skirmish that is the next map |
| Wand | Lights up and time stops. The side panel offers every troop and building of your side; drag one onto any open ground, near a base or not, and it stands there at once and for nothing. A driller needs crystals, a strike fighter its landing pad. Orders given meanwhile are carried out when time runs again |
| Two arrows in a ring | You change sides with the enemy: money, what is being built, what has been explored. In a skirmish the computer takes over your old side with the skill you had chosen. In a mission your old side only goes and looks for a fight, because it has no commander |

Results do not count and give no medals while it is on.

## Where things are in `src`
As in V1 (see the table in the main README), and:

| File | What it holds |
|---|---|
| `extras.as` | Everything skirmish adds: numbers, what unlocks what, drillers, crates, sounds |
| `target.py` | The two games these sources make: every number that differs between phone and desktop |
| `pc/` | The desktop's mouse and keys, and its list of controls |
| `match.as` | Orders, and where a building may stand (`ccCanPlace`, `ccBeyond`) |
| `miner.as` | The miners' boxes: which crystals belong to whom, the next bite, the yellow picture |
| `site.as`, `control.as` | The building in hand with its blue ground; the ARMY key and everything else fingers do on the map |
| `skirmish.as` | Maps, starting places, first attack |
| `bases.as`, `map5.py` | Skirmish map 5: its rules, how the computer plays with them, and its ground |
| `map4.py` | The ground of skirmish map 4, drawn with the same signs |
| `brain.as` | The computer commander, with scouts, drillers and its ways to play (`cbPlansX`, `cbTaste`; `ccMaps` in `skirmish.as` says which suit a map). What each skill does is in `cbLv` |
| `tech.as` | The Technology Centre: price, time and what it gives |
| `soft.as` | What each side remembers of the ground (`ccFog`), the satellite's pulse, and how both are drawn |
| `trap.as` | The bear trap, and how the computer uses it |
| `online.as` | The screens of a match against another person, from the code to the result |
| `twin.as`, `roll.as` | The match itself, run a second time without pictures so that it can go back and forth, and the window on the screen that follows it |
| `debug.as` | The debug mode |
| `cc.as` | Sliders and the keys on the map |
| `new/`, `newart.py` | The new pictures, and what puts them into the game |
| `art.py`, `retro.py` | The three sets of pictures: how they get into the file and are switched, and how the 16-bit one is painted. What kind of picture gets how many colours is in `KINDS` and `PICS` |

Build the phone's game with `FFDEC=/path/to/ffdec-cli.jar python3 V2/mobile/src/build.py`, then run `python3 V2/mobile/src/web.py`, which packs the same file for the browser. The desktop's is made by the same two commands with `--pc` behind them; build it after the phone's, because it takes the upscaled pictures from there. **Always build both:** two players can only meet when both games were made from the same sources. `build.py` with a file name behind it builds a test copy with the hooks from `hooks.as`.

**Rules for new code** (`edits.py` checks the first two, `V2/tools/test/twin.js` the rest):
- Nothing that decides a match may ask which device it runs on (`ccPC`), who sits at it, what is on the screen, or the clock.
- Chance comes from `ccRnd` and `ccRndF`, the match's own numbers, never from Flash's dice (`random`).
- What the match remembers belongs to the level or its units, not to a clip and not to a variable outside, or it is not taken back with the rest.
- New JavaScript has to run in Safari 15.4.

## The browser version
`play/` has no Flash emulator in it. It is a small player of its own, written for this one game. The desktop's page uses it too. It reads the game's file, turns its scripts into JavaScript when they are first needed and draws on a canvas. So every change to the game reaches both ways to play, and nothing of the original's source is published.

| File | What it holds |
|---|---|
| `player.js` | Reads the packed game: pictures, shapes, fonts, texts |
| `script.js` | Turns the compiled scripts into JavaScript |
| `stage.js` | Clips and timelines, drawing, filters, sound, the built-in classes the scripts use, touches |
| `sets.js` | Loads the upscaled and the 16-bit pictures when they are switched on, and lets go of the set that is no longer in use. The desktop's page takes it too |
| `net.js`, `link.js` | Finding the other player and carrying messages, and what the online screens ask of it |
| `twin.js`, `roll.js` | The match that can go back and be played again, and when it does |
| `main.js`, `index.html` | The phone's page: loading, fingers, sleep and waking, saving |
| `sw.js` | Keeps the game on the phone, so that it starts without a connection |
| `game.bin`, `fine.bin`, `retro.bin` | Made by `src/web.py`: the game with the original pictures, the upscaled ones and the 16-bit ones. The first knows the numbers of the other two, so files of two versions never mix |

- **Fingers:** as in FlashArch, and two fingers move the map and pinch to zoom.
- **Same rules:** four skirmishes of 9,000 turns and 30 of the 31 missions gave exactly the same result as the simulator, which matches the game in Ruffle. The other mission, Commander, sets some things up by chance.
- **Work per turn** is about a twentieth of what Ruffle needs.
- **Safari 15** is the oldest engine it is tested with. Newer JavaScript, such as lookbehind in regular expressions, stops the whole page there.
- Saved games live in the browser. Safari clears them after a week without a visit, a game on the home screen keeps them.
