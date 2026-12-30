# CrystAlien Conflict · V3

**Make skirmish a competitive RTS that still feels like LEGO Mars Mission in 2008.**

The campaign teaches you what a transport can carry. Twin Ridges lets you decide whether to send it across the ridge, keep it home against a drop, or use it to establish a second base. Committing the same transport to one job costs you the other two. That is the kind of choice we want more of.

## First playable change

Win the last Astronaut or Alien campaign mission and press **Continue**. The game saves the score under the usual rules and shows the original victory screen. **Skirmish** opens the existing setup with your faction selected. **Play Again** still returns to the title. Both title menus keep direct skirmish access.

Press **Map** until it reads **5 of 5** to play **Twin Ridges**. This is the unified build's actual 40 × 40 battlefield with starting transports, additional headquarters and finite crystals. The same five maps are available to either side. This change leaves mission rules, combat, balance, match results and online simulation alone.

## Run the browser preview

From the repository root, with Python 3.9 or newer, run `python V3/preview.py`. On Windows, `py V3/preview.py` also works. Open [PC](http://127.0.0.1:8064/pc/) or [phone layout](http://127.0.0.1:8064/mobile/play/) on that computer. Stop the server with Ctrl+C.

To stage static files instead, run `python V3/preview.py --build v3-preview` with a new output directory. Both targets load the same UI extension. The preview uses its own browser storage and mobile cache. No changes to the published site or the FlashArch SWF are needed.

## Provenance

- [V6.4 in the original import](https://github.com/jrmorris2020/CrystalAlien/blob/5d587092ddcd08340ff214d6772d0dcad594b418/game%28original%29.swf) is the reference for the game’s identity. Its Git blob is `b6e2e0b5f44d9f1f60f84dd763a10566597f02b7`. The [offline readme](../original/ReadMe.txt) identifies the separate `game.swf` as the version with a dialog disabled. Keep both untouched.
- [Unified V2 at 2538aeb](https://github.com/jrmorris2020/CrystalAlien/commit/2538aebcc4412ec3e416eba6615ff45e5e7a7383) provides the two existing game packs and the shared rules. The preview checks that their rules agree and adds the button through the same stage and hit testing as the other menus.

## Regression check

With Node 22 or later, install the two test dependencies locally and run against the staged directory.

```sh
npm install --prefix V3 --no-save --package-lock=false @napi-rs/canvas@0.1.100 xml-js@1.6.11
node V3/test.cjs v3-preview pc 10
node V3/test.cjs v3-preview phone 20
```

Swap 10 and 20 to test the other side. The engine test triggers victory in the penultimate and final missions, clicks through both choices, checks the saved score and faction, and verifies the opening state on Twin Ridges. It supplies a local substitute for online availability. It does not play out the campaigns or test real matchmaking.
