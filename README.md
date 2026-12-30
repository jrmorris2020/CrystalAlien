# CrystAlien Conflict

- **Play on PC:** https://jrmorris2020.github.io/CrystalAlien/pc/
- **Play on iPhone in Safari:** https://jrmorris2020.github.io/CrystalAlien/mobile/play/
- **Get for iPhone (FlashArch):** https://jrmorris2020.github.io/CrystalAlien/mobile/ (the earlier version stays at [/mobile/v1/](https://jrmorris2020.github.io/CrystalAlien/mobile/v1/))

| Folder | What it is |
|---|---|
| `V1/pc/` | The first PC version, live until V2 takes its place: web page, game and its own source in `V1/pc/src` |
| `V1/mobile/` | The first iPhone version: `CrystAlien.swf` for FlashArch and its own source in `V1/mobile/src` |
| `V2/mobile/` | The game now: the sources for iPhone and PC, and the iPhone version, for Safari and for FlashArch. See its README |
| `V2/pc/` | The PC version made from the same sources. A PC and an iPhone can play a skirmish against each other |
| `original/` | The untouched 2008 offline edition. Both V1 games are built from it. `hd.zip` holds its pictures upscaled to twice the size |
| `design/` | Notes that steer future work, such as the multiplayer rules |
| `site/`, `index.html`, `sw.js` | Art and front page for the website |
| `tools/` | `publish.sh` puts the games on the live website, at the addresses above. `testpage.py` puts them on test pages next to those. `upscale.py` made `hd.zip` |

In V1 `pc` and `mobile` share no code. In V2 both games come from `V2/mobile/src`.

## What V1 adds to the original
- **Skirmish:** one base each against a computer commander, four maps, either side, four skills, superweapons on or off.
- **Skirmish on PC, since 26 December 2026:** each side builds on its own part of the map only, and turrets stay back so far that their reach ends about half way. So nobody can walk turrets up to a base or close the crystals in the middle with them. An engineer gives a headquarters back 1,500 of its 6,000 health, not everything. On Hard and Lunatic the computer attacks early if it sees no defence, stays out of the reach of turrets until it is strong enough, and opens a road closed by turrets with the superweapon. `V2/balance-notes.md` has the reasons and the measurements. V1's phone version stays as it was.
- **Skill:** Normal plays like the original, and Easy lets your side hit harder. On Hard the enemy thinks: it gathers its attackers, goes for weak spots, pulls out of losing fights and answers calls for help. Lunatic does the same and cheats. Astronaut missions 1, 2 and 9, alien missions 1, 2, 3 and 7, and the extra missions Lost, J'adoube and Green give the enemy nothing to command, so there Hard is the same as Normal.
- **PC:** 16:9 stage, mouse and keyboard, zoom, full screen. The map scrolls near its edges, also over black bars. Left click selects, right click gives orders, and a click on empty ground deselects. MOUSE: CLASSIC brings back the original's one-button way. The full list is under Options, Controls.
- **iPhone:** 866 x 400 stage and touch controls for FlashArch. A finished building comes along with the finger and settles at the nearest place where it fits.
- **Images:** Options and the pause menu switch between the original pictures and AI-upscaled ones, also in mid battle.
- Build queue, rally points, attack alerts, mission list, medals, high scores and optional new sounds in both.

## Where things are in V1's `src` folders
| File | What it holds |
|---|---|
| `build.py`, `edits.py` | Turn `original/game.swf` into the finished game |
| `art.py` | Cuts the empty space off the pictures, and adds the upscaled set |
| `fast.as`, `fog.as`, `route.as`, `swaps.as` | Drawing and route finding, reworked so that Ruffle has little to do. See below |
| `site.as` | A finished building looking for its place |
| `match.as` | Orders, repeatable random numbers and build rules for both sides |
| `brain.as` | The computer commander |
| `missions.as` | How the commander behaves in each story mission on Hard and Lunatic |
| `skirmish.as` | Skirmish maps, rules and screens |
| `cc.as` | Menus, medals and options |
| `control.as` | Touch (mobile) or mouse and keyboard (pc). `solo.as` reads the finger in FlashArch |
| `hooks.as` | Test builds only, never in a release |

## Keeping V1 fast
Ruffle draws the whole picture again every frame, and every clip with a filter is worked out again whenever anything in it changes. So:
- Nothing with a glow, a blur or `cacheAsBitmap` may change every frame. The title uses ready-made steps instead.
- Still things (rocks, crystals, scorch marks, fog, the radar's map) are painted once into pictures, block by block, when first seen.
- A full screen on top hides what lies behind it.
- Scripts touch a clip only when a value changes, and avoid `shift()` and `sortOn()` on long lists.
- PC only: in a browser that draws without a graphics chip, `V1/pc/index.html` has Ruffle use its plain canvas, 3 to 15 times faster there. It does the same if the title stays below fourteen pictures a second. The plain canvas knows no glows, so `outlines()` in `V1/pc/src/build.py` gives light texts dark copies for that case. `?draw=plain` and `?draw=chip` after the address force either way.

## Releasing
1. Edit `V2/mobile/src`, then build both games: `FFDEC=/path/to/ffdec-cli.jar python3 V2/mobile/src/build.py` and `python3 V2/mobile/src/web.py`, then the same two with `--pc`. Needs Java, JPEXS 22, and Python with numpy, Pillow and opencv.
2. Test: `V2/tools/test/README.md`.
3. Put it on the test pages: `python3 tools/testpage.py /tmp/pages push`. They are at [/mobile/test/](https://jrmorris2020.github.io/CrystalAlien/mobile/test/) and [/pc/test/](https://jrmorris2020.github.io/CrystalAlien/pc/test/).
4. When it is to go live: commit to `main`, push, then run `tools/publish.sh`.

The website is served from `docs/` on the `ios-port` branch. That branch is a published copy, so never edit it by hand.

Ruffle 0.8.0 is included under its MIT/Apache-2.0 licences. The game belongs to The LEGO Group; this is a personal, non-commercial project.
