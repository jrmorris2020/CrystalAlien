# V2 for the phone

One game, two ways to play it on a phone:
- **In Safari:** `play/`, live at https://jrmorris2020.github.io/CrystalAlien/mobile/play/
- **In FlashArch:** `CrystAlien.swf`, to download from https://jrmorris2020.github.io/CrystalAlien/mobile/

It starts from V1's phone version and shares no code with V1 or with the PC version.

## What is new
**Skirmish only.** Both sides get the same numbers; story missions keep the original's units, prices and strengths.

| Astronauts | Aliens | Price | Health | Limit | What has to stand first | Good for |
|---|---|---|---|---|---|---|
| Pathfinder Scout (new) | Skitter Scout (new) | $300 | 75 | 2 | Training Camp | Finding the enemy and fetching supply crates. As fast as a Trike |
| Crystal Reaper | Crystal Ravager (new) | $900 | 500 | 3 | Vehicle Factory | Cutting down soldiers and Trikes. Loses to ClawTanks |
| MT-201 Driller | Crystal Leech (new) | $3,000 | 3,000 | 2 | Headquarters, Vehicle Factory and Radar Station | Steady money. Has to be defended where it stands |
| Switch Fighter | Alien Infiltrator | $1,200 | 400 | 2 | Radar Station and Technology Centre | Flying over walls of vehicles. Lasers cannot reach it, rockets can |

- **Drillers** go on explored ground with at least two crystal tiles under their two by three, and may not narrow a road. Every 13 seconds they pay $165 for two crystal tiles, $250 for three, $335 for four, $415 for five and $500 for six. The place shows its pay before you let go.
- **Supply crates** come down near the middle of the map, the first after 80 seconds, one more every 80 seconds, two at most. Any ground unit of either side picks one up: $500. They are gold dots on the radar.
- **ClawTanks** are quicker (speed 7, was 5) and frailer (625 health, was 800).
- **Cheaper or better, because nobody bought them:** Trike $450 (was $600), Explorer speed 6 (was 5), turret $1,200 with 900 health (was $1,500 with 600).
- **Headquarters** have 9,000 health (was 6,000). Two maps have new starting places.
- **The computer** uses all of it by the same rules, and picks one of four ways to play each match.

**Everywhere.**
- Pause sits in the top right corner. The deselect key shows in the lower right corner only while something is selected. Sell, repair and pause are half as big again.
- Options and the pause menu have one slider for music and one for sound effects.
- The build queue is switched on once for everybody; its toggle stays.

`V2/balance-notes.md` has the measurements behind the numbers.

## Where things are in `src`
As in V1 (see the table in the main README), and:

| File | What it holds |
|---|---|
| `extras.as` | Everything skirmish adds: numbers, what unlocks what, drillers, crates, sounds |
| `skirmish.as` | Maps, starting places, first attack |
| `brain.as` | The computer commander, now with scouts, drillers and four ways to play (`cbPlansX`, `cbTaste`) |
| `cc.as` | Sliders and the keys on the map |
| `new/`, `newart.py` | The new pictures, and what puts them into the game |

Build it with `FFDEC=/path/to/ffdec-cli.jar python3 V2/mobile/src/build.py`, then run `python3 V2/mobile/src/web.py`, which packs the same file for the browser. `build.py` with a file name behind it builds a test copy with the hooks from `hooks.as`.

## The browser version
`play/` has no Flash emulator in it. It is a small player of its own, 90 KB of script written for this one game. It reads the game's file, turns its scripts into JavaScript when they are first needed and draws on a canvas. So every change to the game reaches both ways to play, and nothing of the original's source is published.

| File | What it holds |
|---|---|
| `player.js` | Reads the packed game: pictures, shapes, fonts, texts |
| `script.js` | Turns the compiled scripts into JavaScript |
| `stage.js` | Clips and timelines, drawing, filters, sound, the built-in classes the scripts use, touches |
| `main.js`, `index.html` | The page: loading, fingers, sleep and waking, saving |
| `sw.js` | Keeps the game on the phone, so that it starts without a connection |
| `game.bin`, `fine.bin` | Made by `src/web.py`: the game, and the upscaled pictures, which load when they are first switched on |

- **Fingers:** as in FlashArch, and two fingers move the map and pinch to zoom.
- **Same rules:** four skirmishes of 9,000 turns and 30 of the 31 missions gave exactly the same result as the simulator, which matches the game in Ruffle. The other mission, Commander, sets some things up by chance.
- **Work per turn** is about a twentieth of what Ruffle needs.
- **Safari 15** is the oldest engine it is tested with. Newer JavaScript, such as lookbehind in regular expressions, stops the whole page there.
- Saved games live in the browser. Safari clears them after a week without a visit, a game on the home screen keeps them.
