# Read this first in a new chat

*CrystAlien Conflict* is LEGO's 2008 Flash strategy game (Mars Mission). This repository turns it into a PC game for the browser and an iPhone game. The owner plays and decides; Claude builds, tests and publishes.

## Where it stands (30 December 2026)
| Version | Source | Live address |
|---|---|---|
| Phone, in Safari | `V2/mobile/src` and `V2/mobile/play` | https://jrmorris2020.github.io/CrystalAlien/mobile/play/ |
| Phone, a file for FlashArch | `V2/mobile/src` | https://jrmorris2020.github.io/CrystalAlien/mobile/ |
| PC | still `V1/pc/src`; `V2/pc` with the sources of the phone takes its place once the owner says so | https://jrmorris2020.github.io/CrystalAlien/pc/ |
| Phone, first version | `V1/mobile/src`, frozen | https://jrmorris2020.github.io/CrystalAlien/mobile/v1/ |

**One game now, branch `claude/unified-online`, not live.** On 29 December the owner asked for four things, and this branch has them. It contains and replaces `claude/trap-fog-pulse`, `claude/tech-center`, `claude/map4-comeback`, `claude/16-bit-fix` and `claude/balance-2x2`.
1. **The desktop gets everything the phone has.** Both games come from `V2/mobile/src` since then; `V1/pc` is frozen. See `V2/pc/README.md`.
2. **16-bit pictures repaired.** The setting did work, but OPTIONS looked almost the same in it, so nothing seemed to happen. Now everything on the screen is drawn anew in 16-bit.
3. **Skirmish against another person,** phone against desktop too, with rollback. See `design/online.md`.
4. **Balance:** miners work in two by two tiles on every map, map 5 has 32 crystal tiles instead of 68, and prices, speeds and starting places were set anew around that. See `V2/balance-notes.md`.

Test pages, for the owner to play before anything goes live: https://jrmorris2020.github.io/CrystalAlien/mobile/test/ and https://jrmorris2020.github.io/CrystalAlien/pc/test/. They keep their own saves.

**Not proven yet:** a real iPhone cannot be tested from here. The browser version runs in the engine of Safari 15.4 on a computer, also in a match against another person. The connection between two people was tested against stand-ins for the services it uses, never over the real internet, because the machines Claude works on cannot reach them. So ask how both do: does the match open, over the same Wi-Fi and with the phone on mobile data, does it stay smooth, does the phone get hot?

## What the owner has asked for
- PC and mobile are one game since 29 December: "unify the versions". Before that they were to stay independent. What is about hands and screens still differs, see `target.py`.
- A change goes to the test pages first and live only after the owner's yes. Check that the game loads the way each device opens it.
- Push to GitHub instead of handing files over in the chat.
- Changes are small and true to the original. New art, screens and sounds must not clash with the rest of the game.
- Matches between two people have to stay in step: `design/multiplayer.md` and `design/online.md` have the rules for new code, `V2/tools/test/twin.js` checks them.
- Phone: no clutter on the screen, no voice lines, no saved unit groups (the desktop has them), no saving in the middle of a mission. New sounds are off until switched on. It must not run hotter or slower than before.
- Story missions play as they always did, except that Hard has a smarter computer and Lunatic also cheats.
- Skirmish is to be a real challenge, without cheap ways to win. Vehicles that block tiles are to stay interesting: walls of them are a strategy, not a fault.
- One step at a time: "Let's not be too hasty."
- The computer should not cheat. The model is Age of Empires II: DE: no gifts on any skill, the lower ones are held back, the higher ones play better. Maps 3, 4 and 5 on the phone are the trial; if the owner likes it, the other maps and PC could follow.
- Turrets that walk up to the enemy stay impossible, and a player should see why a building may not stand somewhere.
- Map 5 is to be more like a classic strategy game such as Age of Empires II or 0 A.D.; its rules count only there. A rush should beat greed, greed should beat sitting still, and a solid defence should beat a rush.

## Ideas that are parked, not decided
A very heavy vehicle, walls, upgrades, more skirmish maps, cheat codes, a miner on foot, multiplayer (PC in the browser first), a campaign with a computer that builds, new music with a skip button, five graphics settings, a fast-forward for testing. `V2/samples` shows some of them. PC and phone may differ, for example in how many units a side can have.

## How Lunatic cheats
**Not at all on skirmish maps 3, 4 and 5**, the owner's trial since 27 December. A map whose line in `ccMaps` (`skirmish.as`) has a `fair` list gives Lunatic no gifts, and the list names its own ways to play. Take the list out and the map is as it was. Everywhere else:

| | Skirmish | Story missions |
|---|---|---|
| Sees the whole map from the start | no, since 27 December it explores with scouts like Hard (in V1 it does) | - |
| Income | +15% | +25% where the enemy builds a base |
| Building and training | 25% faster (`yard.speed` 10 instead of 8) | the same, where the enemy builds a base |
| Damage it does to you | +5% | +35%, or +15% where it has an economy or you have few units |
| Damage you do to it | normal | -20%, or -10% in those same missions |

It pays full prices and follows the same building borders. `ccSkCheat` in `skirmish.as`, `ccHurt` and `ccHit` in `cc.as`, `ccFew` and `cmStart` in `missions.as`.

## Lessons that cost time
- In Flash 8, `undefined >= 4` is true: `>=` is compiled to "not less than". Give every new variable a value before comparing it.
- The game multiplies mined money by five. A miner brings $1,100 to 1,400 a minute and pays for itself in about one.
- V1 and V2 have a `brain.as` each, alike but not the same: turrets are a good answer to an attack in V2 and a bad one in V1.
- Search for tricks again after every fix. One fix on PC opened a new trick that won 45 of 48 matches, and only the next search showed it.
- Compare whole matches in the real file with the simulator (`match.js`) before trusting simulated results.
- The first browser version lost units from the screen in battle although every rule was right. `shown.js` checks that everything is drawn, also in the engine of Safari 15.4.
- A picture or sound can be wrong although every rule is right. After a change, look at the screen while something is selected, built, dragged and dropped, in the browser version and in Ruffle.
- A vehicle that is shot in the turn it steps on to the next tile kept that tile for the rest of the match, a fault of the original. Repaired in V2 (`setBlock` in `edits.py`), still there in V1.
- What a side owns from the start must also be on the computer's building list, or it never builds it again. That is how it went with the landing strips that map 5 used to start with.
- A function in the sources must not have the name of one in `solo.as`: the simulator does not load that file, and the browser version stays black without an error. So start a real build after adding functions.
- What stands first in the building tree decides more than any number. Jet troopers that came with the Radar Station won 45 of 48 matches on map 4 by flying straight at the headquarters; behind the Technology Centre the same flight wins 1 of 24.
- Never give a clip on the map the name of a command of movie clips, such as "clear": the browser version cannot reach it then.
- Flash cannot remove a clip that lies below depth 0. Things above the upper edge of a map used to land there and stayed on the screen, invisible or not (`getZ`).
- When a timeline jumps back, both players keep a clip that a later frame put there, unless its frame number is written down. `stamp` in `build.py` writes it for all of them.
- What the match has written into a clip, or into a variable outside the level, is not taken back when an online match goes back a few turns, and the two devices drift apart minutes later. `twin.js` finds such things within a minute; run it after every change to the rules.
- A clip of a building may stand elsewhere than its tile says, by half a tile, depending on its size. Whoever makes one from a list of tiles has to add that (`ccMirBuilding` in `roll.as`).
- Not every player keeps the order of `for ... in`, and a deleted member that comes back stands at the end. No rule may depend on it.
- The owner agreed to taking the original's scripts apart for private work only. That is why they must never be published.

## Working on it
- The original's scripts are taken out of `original/game.swf` on the first build. They stay in `out/` and `imp/`, which git ignores. Never commit or publish them.
- **Build the phone's game:** `FFDEC=/path/to/ffdec-cli.jar python3 V2/mobile/src/build.py`, then `python3 V2/mobile/src/web.py`, which packs the same file for the browser. Run `web.py` again after any change in `play/` too: it stamps the version that tells phones to fetch the new files. Needs Java, JPEXS 22, and Python with numpy, Pillow and opencv.
- **Build the desktop's game** after it: the same two with `--pc` behind them. Always build both, or a phone and a desktop cannot meet in a match.
- **Test:** `V2/tools/test/README.md`. It has a simulator that plays whole matches in seconds, and a way to drive the page with fingers.
- **After a change to units, prices, building rules or the computer:** play the known tricks against it, `tricks/panel.js` in `V2/tools/test`. Nothing should win three matches in four against Hard.
- **Test pages:** build both, then `python3 tools/testpage.py /tmp/pages push`. It works from any branch and leaves the live games alone.
- **Go live,** after the owner's yes: commit to `main`, push, run `tools/publish.sh`. The website is the `docs/` folder of the `ios-port` branch; never edit it by hand.
- `V2/mobile/README.md` lists what is new and where it is, `V2/pc/README.md` what is different on the desktop, `V2/balance-notes.md` the measurements.
