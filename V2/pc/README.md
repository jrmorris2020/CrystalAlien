# V2 for the desktop

The same game as on the phone, made from the same sources (`V2/mobile/src`), with everything the phone version has learnt: the new units, the Technology Centre, soft fog, bear traps, maps 4 and 5 with their own ground, the miners' boxes, the debug mode, all three sets of pictures and matches against another person. [`V2/mobile/README.md`](../mobile/README.md) describes all of that; here stands only what is different.

| File | What it holds |
|---|---|
| `index.html`, `main.js` | The page: size, loading, mouse, keys, full screen, sleep, and the save of the version before this one |
| `game.bin`, `retro.bin` | Made by `web.py --pc`: the game, and the 16-bit pictures. The upscaled ones are the phone's |
| `../mobile/play/*.js` | The player, the connection and the match against another person, shared with the phone |
| `../mobile/src/pc/` | What the game does with the mouse and the keys (`control.as`), the list of controls and the notes on the screen (`hands.as`) |

**Build it** after the phone's: `python3 V2/mobile/src/build.py --pc`, then `python3 V2/mobile/src/web.py --pc`.

- **No Ruffle.** V1 ran in Ruffle, a Flash player for browsers. This one runs in the player written for the phone: only there can a match go back a few turns and be played again in a fraction of a picture, which is what matches against another person need.
- **The stage** is 712 by 400, as in V1, drawn as large as the window allows.
- **Hands:** as in V1. Left click selects, right click gives orders, the wheel zooms, the map scrolls near its edges. MOUSE: CLASSIC brings back the original's one-button way. Options, Controls lists everything.
- **Keys that V1 does not have:** T picks everybody on foot, D unloads a transport or sets a Scout's trap, Delete gives a finished building in hand back for its price, + and - zoom.
- **Your old progress comes along.** At the first start the page reads what the version before it saved at the same address: medals, times, scores, options.
- **A window out of sight** rests and goes on where it was. A match against another person goes on there, without sound.

Test it with `desk.js`, see `V2/tools/test/README.md`.
