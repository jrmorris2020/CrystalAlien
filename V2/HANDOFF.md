# Read this first in a new chat

*CrystAlien Conflict* is LEGO's 2008 Flash strategy game (Mars Mission). This repository turns it into a PC game for the browser and an iPhone game. The owner plays and decides; Claude builds, tests and publishes.

## Where it stands (28 December 2026)
| Version | Source | Live address |
|---|---|---|
| PC | `V1/pc/src` | https://jrmorris2020.github.io/CrystalAlien/pc/ |
| Phone, in Safari | `V2/mobile/src` and `V2/mobile/play` | https://jrmorris2020.github.io/CrystalAlien/mobile/play/ |
| Phone, a file for FlashArch | `V2/mobile/src` | https://jrmorris2020.github.io/CrystalAlien/mobile/ |
| Phone, first version | `V1/mobile/src`, frozen | https://jrmorris2020.github.io/CrystalAlien/mobile/v1/ |

Both phone versions are the same game: one build, packed twice. `V2/pc` has not started. The phone is an iPhone 12 on iOS 15.6.1.

**Newest change, phone only,** from the owner's patch notes of 27 December: skirmish map 5 with rules of its own, a box for every miner, miners that obey at once, blue ground that shows where a building may stand, an ARMY key, 16-bit pictures, and a Lunatic that no longer cheats on maps 3, 4 and 5. `V2/mobile/README.md` describes all of it. On 28 December, after the owner had played it: map 5 starts with a troop transport instead of a landing strip, a bar shows how full a transport is, an engineer takes two places, aircraft are worth their money, and lines that only announced something are gone. With them came a bin for unwanted buildings, no cancelling past 75%, and a debug mode for testing (code `beeblebrox`). PC has none of this yet.

**On trial, phone only, branch `claude/trap-fog-pulse`:** ground out of sight goes dim, the satellite sends a pulse every minute instead of lifting the fog, and a Scout can set a bear trap by crystals. After playing it on 29 December the owner chose the dim fog and asked for more: buildings hide in it, whoever fires shows, every power plant adds 5% build speed, further Radar Stations make pulses more frequent, and on map 5 towers stand side by side and a new headquarters keeps out of the fog. In `soft.as`, `trap.as`, `match.as` and `bases.as`; `V2/mobile/README.md` says how they work, the balance notes what they change. Not live.

**Also on trial, phone only, branch `claude/tech-center`:** the Technology Centre as a second age, `tech.as`. Built on `claude/trap-fog-pulse`. Not live, and the owner has not played it yet.

**Also new, phone only, not live:** skirmish map 4 has a ground of its own, `map4.py`, because one lost fight used to decide it. Not played by the owner yet.

**The change before, both versions:** cheap ways to win a skirmish, above all turrets walked up to the enemy or round the crystals in the middle, no longer work. New building borders, starting places and a smarter computer; `V2/balance-notes.md` says what was found and how. The rules live twice, in `V1/pc/src` and in `V2/mobile/src`, because the versions share no code.

**Not proven yet:** a real iPhone cannot be tested from here. The browser version of 26 December ran in the engine of Safari 15.4 on a computer; that of 27 December only in Chromium, because Safari's engine could not be downloaded. The file for FlashArch now runs in Ruffle, the player inside FlashArch, on a computer (`tools/test/ruffle.js`). Before the browser version, the game ran in Ruffle, and Safari on the owner's phone threw that page out after a minute. So ask how the new one does on the phone: does it stay open through a long match, does it lag, does it get hot?

## What the owner has asked for
- PC and mobile stay independent. Nothing goes from one to the other by itself. The plan is one chat for each.
- Before an update, ask which version it is for. After the yes: check that the game loads the way that device opens it, then push it live.
- Push to GitHub instead of handing files over in the chat.
- Changes are small and true to the original. New art, screens and sounds must not clash with the rest of the game.
- Keep rollback multiplayer possible: `design/multiplayer.md` has the rules for new code.
- Phone: no clutter on the screen, no voice lines, no saved unit groups, no saving in the middle of a mission. New sounds are off until switched on. It must not run hotter or slower than before.
- Story missions play as they always did, except that Hard has a smarter computer and Lunatic also cheats.
- Skirmish is to be a real challenge, without cheap ways to win. Vehicles that block tiles are to stay interesting: walls of them are a strategy, not a fault.
- One step at a time: "Let's not be too hasty."
- The computer should not cheat. The model is Age of Empires II: DE: no gifts on any skill, the lower ones are held back, the higher ones play better. Maps 3, 4 and 5 on the phone are the trial; if the owner likes it, the other maps and PC could follow.
- Turrets that walk up to the enemy stay impossible, and a player should see why a building may not stand somewhere.
- Map 5 is to be more like a classic strategy game such as Age of Empires II or 0 A.D.; its rules count only there. A rush should beat greed, greed should beat sitting still, and a solid defence should beat a rush.

## Ideas that are parked, not decided
A very heavy vehicle, walls, upgrades, more skirmish maps, cheat codes, a miner on foot, multiplayer (PC in the browser first), a campaign with a computer that builds, new music with a skip button, five graphics settings, a fast-forward for testing. `V2/samples` shows some of them. PC and phone may differ, for example in how many units a side can have.

## How Lunatic cheats
**Not at all on skirmish maps 3, 4 and 5 of the phone version**, the owner's trial since 27 December. A map whose line in `ccMaps` (`skirmish.as`) has a `fair` list gives Lunatic no gifts, and the list names its own ways to play. Take the list out and the map is as it was. Everywhere else:

| | Skirmish | Story missions |
|---|---|---|
| Sees the whole map from the start | phone: no, since 27 December it explores with scouts like Hard | - |
| Income | +15% | +25% where the enemy builds a base |
| Building and training | 25% faster (`yard.speed` 10 instead of 8) | the same, where the enemy builds a base |
| Damage it does to you | +5% | +35%, or +15% where it has an economy or you have few units |
| Damage you do to it | normal | -20%, or -10% in those same missions |

It pays full prices and follows the same building borders. `ccSkCheat` in `skirmish.as`, `ccHurt` and `ccHit` in `cc.as`, `ccFew` and `cmStart` in `missions.as`.

## Lessons that cost time
- In Flash 8, `undefined >= 4` is true: `>=` is compiled to "not less than". Give every new variable a value before comparing it.
- The game multiplies mined money by five. A miner brings $1,100 to 1,400 a minute and pays for itself in about one.
- The PC and phone copies of `brain.as` are alike but not the same. Carry a change over by hand and test both: turrets are a good answer to an attack on the phone and a bad one on PC.
- Search for tricks again after every fix. One fix on PC opened a new trick that won 45 of 48 matches, and only the next search showed it.
- Compare whole matches in the real file with the simulator (`match.js`) before trusting simulated results.
- The first browser version lost units from the screen in battle although every rule was right. `shown.js` checks that everything is drawn, also in the engine of Safari 15.4.
- A picture or sound can be wrong although every rule is right. After a change, look at the screen while something is selected, built, dragged and dropped, in the browser version and in Ruffle.
- A vehicle that is shot in the turn it steps on to the next tile kept that tile for the rest of the match, a fault of the original. Repaired on the phone (`setBlock` in `edits.py`), still there on PC.
- What a side owns from the start must also be on the computer's building list, or it never builds it again. That is how it went with the landing strips that map 5 used to start with.
- A function in the sources must not have the name of one in `solo.as`: the simulator does not load that file, and the browser version stays black without an error. So start a real build after adding functions.
- What stands first in the building tree decides more than any number. Jet troopers that came with the Radar Station won 45 of 48 matches on map 4 by flying straight at the headquarters; behind the Technology Centre the same flight wins 1 of 24.
- Never give a clip on the map the name of a command of movie clips, such as "clear": the browser version cannot reach it then.
- Flash cannot remove a clip that lies below depth 0. Things above the upper edge of a map used to land there and stayed on the screen, invisible or not (`getZ`).
- When a timeline jumps back, both players keep a clip that a later frame put there, unless its frame number is written down. `stamp` in `build.py` writes it for all of them.
- The owner agreed to taking the original's scripts apart for private work only. That is why they must never be published.

## Working on it
- The original's scripts are taken out of `original/game.swf` on the first build. They stay in `out/` and `imp/`, which git ignores. Never commit or publish them.
- **Build the phone version:** `FFDEC=/path/to/ffdec-cli.jar python3 V2/mobile/src/build.py`, then `python3 V2/mobile/src/web.py`, which packs the same file for the browser. Run `web.py` again after any change in `play/` too: it stamps the version that tells phones to fetch the new files. Needs Java, JPEXS 22, and Python with numpy, Pillow and opencv.
- **Build the PC version:** the same with `V1/pc/src/build.py`. It has no `web.py`; it runs in Ruffle.
- **Test:** `V2/tools/test/README.md`. It has a simulator that plays whole matches in seconds, and a way to drive the page with fingers.
- **After a change to units, prices, building rules or the computer:** play the known tricks against it, `tricks/panel.js` in `V2/tools/test`. Nothing should win three matches in four against Hard.
- **Publish:** commit to `main`, push, run `tools/publish.sh`. The website is the `docs/` folder of the `ios-port` branch; never edit it by hand.
- `V2/mobile/README.md` lists what is new and where it is, `V2/balance-notes.md` the measurements.
