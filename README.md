# CrystAlien Conflict

- **Play on PC:** https://jrmorris2020.github.io/CrystalAlien/pc/
- **Get for iPhone (FlashArch):** https://jrmorris2020.github.io/CrystalAlien/mobile/

| Folder | What it is |
|---|---|
| `pc/` | PC version: web page, game and its own source in `pc/src` |
| `mobile/` | iPhone version: `CrystAlien.swf` for FlashArch and its own source in `mobile/src` |
| `original/` | The untouched 2008 offline edition. Both versions are built from it |
| `design/` | Notes that steer future work, such as the multiplayer rules |
| `site/`, `index.html`, `sw.js` | Art and front page for the website |
| `tools/` | `publish.sh`, which puts `main` on the live website |

`pc` and `mobile` share no code. A change to one never reaches the other unless it is made there too.

## What the versions add to the original
- **Skirmish:** one base each against a computer commander, four maps, either side, four skills, superweapons on or off.
- **Skill:** Normal plays like the original, and Easy lets your side hit harder. On Hard the enemy thinks: it gathers its attackers, goes for weak spots, pulls out of losing fights and answers calls for help. Lunatic does the same and cheats. Astronaut missions 1, 2 and 9, alien missions 1, 2, 3 and 7, and the extra missions Lost, J'adoube and Green give the enemy nothing to command, so there Hard is the same as Normal.
- **PC:** 16:9 stage, mouse and keyboard, zoom, full screen. The full list is under Options, Controls.
- **iPhone:** 866 x 400 stage and touch controls for FlashArch.
- Build queue, rally points, attack alerts, mission list, medals, high scores and optional new sounds in both.

## Where things are in `src`
| File | What it holds |
|---|---|
| `build.py`, `edits.py` | Turn `original/game.swf` into the finished game |
| `match.as` | Orders, repeatable random numbers and build rules for both sides |
| `brain.as` | The computer commander |
| `missions.as` | How the commander behaves in each story mission on Hard and Lunatic |
| `skirmish.as` | Skirmish maps, rules and screens |
| `cc.as` | Menus, medals and options |
| `control.as` | Touch (mobile) or mouse and keyboard (pc) |
| `hooks.as` | Test builds only, never in a release |

## Releasing
1. Agree which version gets the update: PC, mobile or both.
2. Edit that folder's `src`, then build it: `FFDEC=/path/to/ffdec-cli.jar python3 pc/src/build.py` (or `mobile/src/build.py`). Needs Java and JPEXS 22.
3. Check that the game loads and a mission starts.
4. Commit to `main`, push, then run `tools/publish.sh`.

The website is served from `docs/` on the `ios-port` branch. That branch is a published copy, so never edit it by hand.

Ruffle 0.8.0 is included under its MIT/Apache-2.0 licences. The game belongs to The LEGO Group; this is a personal, non-commercial project.
