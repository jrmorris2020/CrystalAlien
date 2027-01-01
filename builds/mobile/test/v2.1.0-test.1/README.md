# Mobile Skirmish playtest · v2.1.0-test.1

[Play in Safari](https://jrmorris2020.github.io/CrystalAlien/builds/mobile/test/v2.1.0-test.1/) · [Download for FlashArch](https://jrmorris2020.github.io/CrystalAlien/builds/mobile/test/v2.1.0-test.1/flasharch/)

Open Skirmish and tap **V2 PRICES** to cycle through the three setups. Each variant changes one price. Keep the side, difficulty and map the same to compare openings.

| Setting | Change |
| --- | --- |
| V2 PRICES | Current V2 prices |
| MINER | Miner costs $1,750 |
| FACTORY | Vehicle Factory costs $2,500 |

This is a playable snapshot. Browser saves, launch flags and the offline cache are scoped to this version. The FlashArch page joins the two download parts and verifies the complete file before enabling the download.

## Checking a checkout

From this directory, the following commands assemble the FlashArch file and reproduce the browser data using the repository's existing packer. They write to a new temporary directory.

```sh
out=$(mktemp -d)
cat flasharch/part-0 flasharch/part-1 > "$out/CrystAlien.swf"
python3 ../../../../V2/mobile/src/web.py "$out/CrystAlien.swf" "$out"
cmp game.bin "$out/game.bin"
cmp fine.bin "$out/fine.bin"
```

| File | SHA-256 |
| --- | --- |
| CrystAlien.swf | `7bd316cc993db84cdd07b3ac641eaeebb07d6f85d16388f8d6af69ef6e739e41` |
| game.bin | `20921cf0f98eabd4d5826e8c985f49ace861b5be9bbc55b99a9f76cf72b36272` |
| fine.bin | `bc2b2e099866b7262ff191ca34403d7e46d8b74a0ba9b6ce2cc39e260d101204` |
