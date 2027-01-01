# CrystAlien Conflict for mobile

[All mobile builds](https://jrmorris2020.github.io/CrystalAlien/builds/mobile/) · [Play the latest test](https://jrmorris2020.github.io/CrystalAlien/builds/mobile/test/) · [Play live](https://jrmorris2020.github.io/CrystalAlien/builds/mobile/live/)

| Channel | Folder | Browser | FlashArch |
| --- | --- | --- | --- |
| Test | [v2.1.0-test.1](test/v2.1.0-test.1/) | [Play Skirmish test](https://jrmorris2020.github.io/CrystalAlien/builds/mobile/test/v2.1.0-test.1/) | [Get the test file](https://jrmorris2020.github.io/CrystalAlien/builds/mobile/test/v2.1.0-test.1/flasharch/) |
| Live | [V2](live/) | [Play V2](https://jrmorris2020.github.io/CrystalAlien/mobile/play/) | [Download V2](https://jrmorris2020.github.io/CrystalAlien/builds/mobile/live/CrystAlien.swf) |
| Archive | [V1](archive/v1/) | FlashArch only | [Download V1](https://jrmorris2020.github.io/CrystalAlien/builds/mobile/archive/v1/CrystAlien.swf) |

## Adding a test

Add a new folder under `test/` with its full version number. Leave prior tests at their original addresses. Give each version its own storage keys, manifest scope and offline cache. Update the directory, the latest-test link in `test/index.html` and this table.

## Changing the live version

Before a promotion, snapshot the outgoing release in `archive/<version>/`. Keep each archive intact. Update the canonical mobile release and the live download together. The browser link under `live/` leads to the stable `/mobile/play/` URL so installed web apps and saved progress continue to work.

The publishing script copies the playable files to GitHub Pages. Run `DRY=1 sh tools/publish.sh` after committing to preview the file list and tree hash. It also carries forward the independently maintained previews at `/mobile/test/` and `/pc/test/`.
