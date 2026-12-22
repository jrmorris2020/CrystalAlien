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

## Releasing
1. Agree which version gets the update: PC, mobile or both.
2. Edit that folder's `src`, then build it: `FFDEC=/path/to/ffdec-cli.jar python3 pc/src/build.py` (or `mobile/src/build.py`). Needs Java and JPEXS 22.
3. Check that the game loads and a mission starts.
4. Commit to `main`, push, then run `tools/publish.sh`.

The website is served from `docs/` on the `ios-port` branch. That branch is a published copy, so never edit it by hand.

Ruffle 0.8.0 is included under its MIT/Apache-2.0 licences. The game belongs to The LEGO Group; this is a personal, non-commercial project.
