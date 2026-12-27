# Read this first in a new chat

*CrystAlien Conflict* is LEGO's 2008 Flash strategy game (Mars Mission). This repository turns it into a PC game for the browser and an iPhone game. The owner plays and decides; Claude builds, tests and publishes.

## Where it stands (27 December 2026)
| Version | Source | Live address |
|---|---|---|
| PC | `V1/pc/src` | https://jrmorris2020.github.io/CrystalAlien/pc/ |
| Phone, in Safari | `V2/mobile/src` and `V2/mobile/play` | https://jrmorris2020.github.io/CrystalAlien/mobile/play/ |
| Phone, a file for FlashArch | `V2/mobile/src` | https://jrmorris2020.github.io/CrystalAlien/mobile/ |
| Phone, first version | `V1/mobile/src`, frozen | https://jrmorris2020.github.io/CrystalAlien/mobile/v1/ |

Both phone versions are the same game: one build, packed twice. `V2/pc` has not started. The phone is an iPhone 12 on iOS 15.6.1.

**Newest change, phone only:** a bin for unwanted buildings, no cancelling past 90%, Lunatic explores like everyone else, and a debug mode for testing (code `beeblebrox`, see `V2/mobile/README.md`). Also repaired: the deselect key that the browser version never showed, the wipe over a build icon after its first run, troops that went on leaning after a turn, a failure sound that was heard when a building was picked up. PC has none of this yet.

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

## Ideas that are parked, not decided
A very heavy vehicle, walls, upgrades, more skirmish maps, cheat codes, a miner on foot, multiplayer (PC in the browser first), a campaign with a computer that builds, new music with a skip button, five graphics settings, a fast-forward for testing. `V2/samples` shows some of them. PC and phone may differ, for example in how many units a side can have.

## How Lunatic cheats
| | Skirmish | Story missions |
|---|---|---|
| Sees the whole map from the start | no, since 27 December it explores with scouts like Hard | - |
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
- Never give a clip on the map the name of a command of movie clips, such as "clear": the browser version cannot reach it then.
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
