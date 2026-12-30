# One game for desktop and phone, with online skirmish

Started 2026-12-29 on branch `claude/unified-online`. This page says who does what and how the parts talk to each other. `design/multiplayer.md` holds the older rules for all code; they still apply.

## One source, two builds
- `V2/mobile/src` is the only source of the game. `build.py` makes the phone's game and, with `--pc`, the desktop's: other sizes, mouse and keys instead of fingers. Everything that decides a match is the same code in both.
- Both run in the same player, `V2/mobile/play/*.js`. Ruffle stays only for the old V1 pages.
- Rules never ask for the size of the stage, the zoom, `ccPC`, options, the selection or the camera. Two builds from one commit must play the same match turn for turn.
- `P.rules` (a short text, stamped by `web.py` from the sources) names the rules. Two games play each other only when it is the same.

## A match between two people
Every device holds the match twice.

- **The twin** is the match itself: the game's own scripts a second time, in a world without pictures, sounds, hands or options (`ccTwo`). "good" is always the astronauts there, whoever plays them. It is the same on both devices, bit for bit: sine and the like are worked out by its own code because browsers differ in the last digit, and the dice for what does not matter to the match are set anew for every turn. Its scripts are compiled so that every write first notes the old value, so a turn can be taken back (`T.back(t)`) and played again. A turn costs about 0.1 ms, taking one back less.
- **The window** is an ordinary level that has no life of its own (`ccMir`). After every turn it is made to look like the twin. It only reads the twin's things. What the player orders goes to the twin; the light and the "yes sir" come at once.
- **Rollback** keeps the two twins together. An order takes effect two turns after it was given (87 ms). Nobody waits for the other's orders: a device plays on as if there were none, and when one comes late it takes the twin back to that turn and plays on from there within the same picture. After 23 turns without a word from the other side it waits. Every second both compare a sum of their twins.
- Nothing but orders goes over the line, 1 to 3 KB a second, with the turns they belong to. Each packet repeats every order that has not been confirmed. Both devices put orders through the same check (`P.cleanOrder`), so a changed page can give silly orders but nothing the rules do not allow.

| file | what it does |
| --- | --- |
| `play/net.js` | finds the other player and carries messages. Knows nothing of the game |
| `play/link.js` | hands messages to the screens or to the match, the link that joins, typed codes |
| `play/twin.js` | a world for the scripts without pictures, turns that can be taken back, sums |
| `play/roll.js` | whose orders belong to which turn, prediction, clocks, comparing; what the scripts ask for (`ccRoll`) |
| `src/twin.as` | what is different for a match without a screen: both build yards, notes for eyes and ears |
| `src/roll.as` | the window |
| `src/online.as` | the online screens: host, join, waiting, result, notices during a match |
| `src/edits.py`, `two()` | where the game's own scripts ask for `ccTwo` or `ccMir` |

**What a rule has to keep to.** It runs in both worlds: no clip, no clock, no option, no `CC` in it. What a player should hear or read goes through `ccSay(L, side, sound, line, about)`, what he should see through `ccNote`. Chance comes from `ccRnd`. `edits.py` stops the build when a rule file asks for `ccPC`. Then run `tools/test/twin.js` and `duel.js`.

**What is seen and heard** comes out of a turn as a list: shot, boom, nuke, noise, say, gift. A turn that is played again makes the same list again; what was shown already is known by its name and not shown twice, what is new is shown late, and what should not have been cannot be taken back.

**Out of sight.** A page in the background gets no pictures; the match goes on there with the clock of a worker as long as the browser lets it. A phone stops everything after a moment. The other side then waits, up to a minute.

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
- `online.as` asks with `flash.external.ExternalInterface.call("ccNet", …)`; `link.js` answers and calls back through `P.calls.cc("net", …)`. The match asks with `"ccRoll"`: start, give (an order), tick (once per picture), gave (I give up), stop.
- Only the browser player can do this. In FlashArch and Ruffle the call gives nothing back, and the button ONLINE is not there.
- The host chooses map, sides and superweapon as on the skirmish screen. The guest sees them and can ask for the other side. Both press READY, and again after every change.
- `ccRollStart(cfg)` begins a match on both devices: `cfg = {map, side (this device's), sup, seed, host (1 or 0)}`. It ends by itself, or with `ccRollEnd(why)`: `gave`, `beat` (the other one gave up), `left`, `lost`, `apart` (the twins differ and could not be healed). `ccOnDebrief` shows the result; the last two count for nobody.
- Speed is normal, cheats are off, nothing pauses the match.
- Both need the same rules: `P.rules`, a mark that `web.py` makes from the sources, travels with the first message, and with it `P.made`, when they were finished. Where the marks differ, the older game offers UPDATE: the page waits until its new version is there (`renew` in `link.js`), starts again and comes back under the same code, as host (`#h123456`) or as guest (`#123456`). The newer game waits for it there.

## Services in between
Two pages in browsers cannot find each other without help. Free public ones are used, one after the other until one answers; what passes through them is encrypted with a key made from the code.
- Meeting place, and detour when no direct way opens: `broker.emqx.io`, `mqtt.eclipseprojects.io`, `test.mosquitto.org` (MQTT over web sockets, public test brokers without any promise).
- Finding the own address: the STUN servers of Cloudflare and Google.
Should they ever stop answering, a small broker of one's own can take their place: one line in `net.js`.

## Tests
`V2/tools/test/README.md`: `twin.js` and `roll.js` without a browser, `duel.js`, `yard.js` and `lobby.js` with two real pages, also of different browsers and with the phone's page against the desktop's.
