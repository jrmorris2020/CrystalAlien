# Read this first in a new chat

*CrystAlien Conflict* is LEGO's 2008 Flash strategy game (Mars Mission). This repository turns it into a PC game for the browser and an iPhone game. The owner plays and decides; Claude builds, tests and publishes.

## Where it stands
| Version | Source | Live address |
|---|---|---|
| PC | `V1/pc/src` | https://jrmorris2020.github.io/CrystalAlien/pc/ |
| Phone, a file for FlashArch | `V2/mobile/src` | https://jrmorris2020.github.io/CrystalAlien/mobile/ |
| Phone, first version | `V1/mobile/src`, frozen | https://jrmorris2020.github.io/CrystalAlien/mobile/v1/ |

`V2/pc` has not started. The phone is an iPhone 12 on iOS 15.6.1.

## What the owner has asked for
- PC and mobile stay independent. Nothing goes from one to the other by itself.
- Before an update, ask which version it is for. After the yes: check that the game loads the way that device opens it, then push it live.
- Push to GitHub instead of handing files over in the chat.
- Changes are small and true to the original. New art, screens and sounds must not clash with the rest of the game.
- Keep rollback multiplayer possible: `design/multiplayer.md` has the rules for new code.
- Phone: no clutter on the screen, no voice lines, no saved unit groups, no saving in the middle of a mission. New sounds are off until switched on. It must not run hotter or slower than before.
- Story missions play as they always did, except that Hard has a smarter computer and Lunatic also cheats.
- One step at a time: "Let's not be too hasty."

## Ideas that are parked, not decided
A very heavy vehicle, walls, upgrades, more skirmish maps, cheat codes, a miner on foot, multiplayer (PC in the browser first), a campaign with a computer that builds, new music with a skip button, five graphics settings, a fast-forward for testing. `V2/samples` shows some of them.

## Working on it
- The original's scripts are taken out of `original/game.swf` on the first build. They stay in `out/` and `imp/`, which git ignores. Never commit them.
- Build: `FFDEC=/path/to/ffdec-cli.jar python3 V2/mobile/src/build.py`. Needs Java, JPEXS 22, and Python with numpy, Pillow and opencv.
- Publish: commit to `main`, push, run `tools/publish.sh`. The website is the `docs/` folder of the `ios-port` branch; never edit it by hand.
- `V2/mobile/README.md` lists what is new and where it is, `V2/balance-notes.md` the measurements.
