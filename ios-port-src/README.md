# iPhone port

`../docs/` is the playable web app. This folder rebuilds its `game.swf` and `dialogue.xml` from the untouched originals in the repo root.

- `cc.as`, `control.as`: the added touch layer, screens, queue, rally points and debrief
- `edits.py`: the small edits applied to the original scripts and text
- `build.py`: widens the art to 866x400 and assembles the result

Build: `FFDEC=/path/to/ffdec-cli.jar python3 build.py` (needs Java and JPEXS 22). The decompiled original scripts are regenerated locally and are not committed.
After any change, raise the `cac-1` version in both `docs/sw.js` and `docs/index.html`, or phones keep the old offline copy.

Ideas for later: difficulty select (normal only for now).
Ruffle 0.8.0 is included under its MIT/Apache-2.0 licences. The game belongs to The LEGO Group; this is a personal, non-commercial port.
