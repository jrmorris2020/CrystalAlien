# One game for desktop and phone, with online skirmish

Started 2026-12-29 on branch `claude/unified-online`. This page says who does what and how the parts talk to each other. `design/multiplayer.md` holds the older rules for all code; they still apply.

## One source, two builds
- `V2/mobile/src` is the only source of the game. `build.py` makes the phone's game and, with `--pc`, the desktop's: other sizes, mouse and keys instead of fingers. Everything that decides a match is the same code in both.
- Both run in the same player, `V2/mobile/play/*.js`. Ruffle stays only for the old V1 pages.
- Rules never ask for the size of the stage, the zoom, `ccPC`, options, the selection or the camera. Two builds from one commit must play the same match turn for turn.
- `P.rules` (a short text, stamped by `web.py` from the sources) names the rules. Two games play each other only when it is the same.

## Rollback
A turn has two parts. `SIM` changes the match and is the same on both machines. `VIEW` shows it and may differ. While `SIM` runs, the player notes every write (`$H.log`), so any number of turns can be taken back and played again with the orders that came late.

| file | what it does |
| --- | --- |
| `play/net.js` | finds the other player and carries messages. Knows nothing of the game |
| `play/roll.js` | turns, undo, prediction, clocks, checksums. Knows nothing of the network but `P.net` |
| `src/online.as` | the online screens: host, join, waiting, result, notices during a match |
| `src/roll.as` | the match's side of it: splits a turn into `SIM` and `VIEW`, effects that must not repeat |

## net.js
```
P.net.host()            // asks for a code and waits for a guest
P.net.join(code)        // text of six digits
P.net.close()
P.net.send(o)           // a small plain object, arrives once and in order, also across a short loss of the connection
P.net.fast(o)           // may get lost, arrive twice or out of order. For what is out of date a moment later
P.net.on(what, f)       // 'state' (state, detail), 'msg' (o), 'fast' (o). One listener each; null takes it away
P.net.state             // '' | 'opening' | 'waiting' | 'joining' | 'open' | 'lost' | 'closed'
P.net.code  P.net.rtt   // the code; the way there and back in ms, smoothed
P.net.via               // 'direct' | 'relay' | ''
```
- `lost`: it was open and is being repaired. `send` keeps what has not arrived. After 60 seconds it becomes `closed` with detail `lost`.
- Errors come as `closed` with a detail: `nocode` (nobody waits under that code), `full`, `offline`, `services` (no service answered), `left` (the other one closed), `lost`.
- What goes over a public service is encrypted with a key made from the code, and names neither the game nor its players.

## Between the screens and the match
- `ccOnOpen` … in `online.as` use `flash.external.ExternalInterface.call("ccNet", …)`; `net.js` answers through `P.calls.cc("net", …)`.
- Only the browser player can do this. In FlashArch the call gives nothing back: then the button is not there.
- The host chooses map, sides and superweapon as on the skirmish screen. The guest sees them.
- `ccRollStart(cfg)` begins a match on both machines: `cfg = {map, side (this machine's), sup, seed, host (1 or 0)}`. `ccRollEnd(why)` comes back when it is over.
- Speed is normal, cheats are off, nothing pauses the match. A phone that is put away stops it for both for up to a minute.
