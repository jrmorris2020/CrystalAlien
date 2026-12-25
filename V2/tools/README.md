# How V2's art and music are made, and how it is tested

| Folder | What it does |
|---|---|
| `art/swfart.py` | Reads any picture straight out of `original/game.swf` |
| `art/gfx.py` | Turns a picture into its 8-bit, 16-bit, 2x and 4x versions |
| `art/models/` | 3D models of the proposed units and buildings, drawn as sprites in the original's angle and light (Blender's `bpy`) |
| `art/models/go2.py`, `icons2.py` | The scouts, the Crystal Ravager and the Crystal Leech in all directions, and their sidebar icons (`art/iconbg.py` holds the sky behind them). They write to `V2/mobile/src/new` |
| `art/hud.py` | The bigger pause, sell, repair and deselect buttons and the volume sliders |
| `art/two.py` | The larger set of the new pictures, for IMAGES: AI UPSCALED (`new/fine.zip`) |
| `music/build_sf2.py`, `build_perc.py` | Build `CrystAlien.sf2`, 43 instruments. `music/cut/` holds the drums, drones and sounds cut out of the game's own music by `scrape.py` |
| `music/band.py` | Plays a written song with the soundfont and mixes it |
| `music/crust_breaker.py` | The first song |
| `test/` | The simulator and the page tester, see `test/README.md` |

The soundfont itself (97 MB) is not in the repository. To build it, put these CC0 recordings into one folder and set `LIB` to it: VSCO-2-CE and VCSL (Versilian Studios), virtuosity_drums, karoryfer.black-and-green-guitars and karoryfer.growlybass (sfzinstruments). The guitars also need the two amp captures named in `build_sf2.py`, in a folder `x_NAM_models`. Clone the guitar library with `git -c core.autocrlf=false` and read its files with `git cat-file` into `raw/`, because its settings damage them on a normal checkout.
